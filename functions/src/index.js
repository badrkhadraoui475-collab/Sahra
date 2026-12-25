/**
 * Cloud Functions de Sahra (2e génération, région europe-west1 comme la
 * base Firestore).
 *
 * - api : API REST de paiement et de réservation (Express) ;
 * - testPush : notification de test, à part pour que son attente n'occupe
 *   jamais les instances de l'API de paiement ;
 * - assistant : réponses de Gemini, avec sa propre clé ;
 * - onBookingStatusChanged : notification push quand une réservation est
 *   confirmée ou annulée (déclenchée par l'action de l'utilisateur) ;
 * - onEventUpdated : les réservations suivent la date, le lieu, le titre et
 *   l'affiche d'un événement modifié par l'organisateur ;
 * - bookingMaintenance : toutes les heures, rappels de la veille et
 *   expiration des réservations non payées (après vérification auprès de la
 *   passerelle).
 */
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const { setGlobalOptions } = require('firebase-functions/v2');
const { onRequest } = require('firebase-functions/v2/https');
const { onDocumentUpdated } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const logger = require('firebase-functions/logger');

const { REGION, STRIPE_SECRET_KEY, KONNECT_API_KEY, GEMINI_API_KEY } = require('./config');
const { app, testPushApp, assistantApp } = require('./app');
const { notifyUser } = require('./notifications');
const { expirePendingBookings, syncEventBookings } = require('./bookings');
const { eventBookingPatch, toEventDate } = require('./helpers');

initializeApp();
setGlobalOptions({ region: REGION, maxInstances: 10 });

exports.api = onRequest(
  {
    secrets: [STRIPE_SECRET_KEY, KONNECT_API_KEY],
    timeoutSeconds: 60,
    memory: '256MiB',
    cors: true,
  },
  app,
);

exports.testPush = onRequest(
  {
    maxInstances: 2,
    timeoutSeconds: 30,
    memory: '256MiB',
    cors: true,
  },
  testPushApp,
);

exports.assistant = onRequest(
  {
    secrets: [GEMINI_API_KEY],
    maxInstances: 3,
    timeoutSeconds: 60,
    memory: '256MiB',
  },
  assistantApp,
);

exports.onBookingStatusChanged = onDocumentUpdated('bookings/{bookingId}', async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after || before.status === after.status) return;

  const bookingId = event.params.bookingId;
  const params = {
    quantity: after.quantity,
    date: toEventDate(after.eventDate),
    venue: after.venue,
  };
  const notify = (type) =>
    notifyUser(after.userId, {
      type,
      bookingId,
      eventId: after.eventId,
      params: {
        ...params,
        eventTitle: after.eventTitle,
        // Les paiements Stripe (test) sont remboursés automatiquement.
        refunded: after.gateway === 'stripe',
      },
    });

  // Depuis « pending », ou depuis « failed »/« expired » quand un paiement
  // arrivé en retard confirme finalement la réservation.
  if (after.status === 'confirmed') {
    await notify('booking_confirmed');
  } else if (before.status === 'confirmed' && after.status === 'cancelled') {
    await notify('booking_cancelled');
  }
});

/**
 * Le client ne peut pas écrire dans `bookings` (règles Firestore) : c'est ce
 * trigger qui recopie la nouvelle date (et le lieu, le titre, l'affiche)
 * dans les réservations en cours. Une vente de billets, qui ne modifie que
 * `tickets`, ne fait rien.
 */
exports.onEventUpdated = onDocumentUpdated('events/{eventId}', async (event) => {
  const patch = eventBookingPatch(event.data?.before.data(), event.data?.after.data());
  if (!patch) return;
  const updated = await syncEventBookings(event.params.eventId, patch);
  logger.info("Réservations mises à jour après modification de l'événement", {
    eventId: event.params.eventId,
    fields: Object.keys(patch),
    updated,
  });
});

exports.bookingMaintenance = onSchedule(
  {
    schedule: 'every 60 minutes',
    timeZone: 'Africa/Tunis',
    // Clés des passerelles : chaque réservation est vérifiée avant d'expirer.
    secrets: [STRIPE_SECRET_KEY, KONNECT_API_KEY],
    timeoutSeconds: 540,
  },
  async () => {
    // Isolée : une passerelle ou une requête en échec ne bloque pas les rappels.
    let expiration = {};
    try {
      expiration = await expirePendingBookings();
    } catch (error) {
      logger.error('Expiration des réservations impossible', { error: error.message });
    }

    // Rappel unique pour les événements qui commencent dans 20 à 28 heures.
    const from = Timestamp.fromMillis(Date.now() + 20 * 3600 * 1000);
    const to = Timestamp.fromMillis(Date.now() + 28 * 3600 * 1000);
    const snapshot = await getFirestore()
      .collection('bookings')
      .where('status', '==', 'confirmed')
      .where('eventDate', '>=', from)
      .where('eventDate', '<=', to)
      .limit(500)
      .get();
    let reminded = 0;
    for (const doc of snapshot.docs) {
      const booking = doc.data();
      if (booking.reminderSent) continue;
      try {
        await notifyUser(booking.userId, {
          type: 'event_reminder',
          bookingId: doc.id,
          eventId: booking.eventId,
          params: {
            eventTitle: booking.eventTitle,
            date: toEventDate(booking.eventDate),
            venue: booking.venue,
          },
        });
        reminded++;
      } catch (error) {
        // Un compte en erreur ne doit priver personne d'autre de son rappel.
        logger.error('Rappel impossible', { bookingId: doc.id, error: error.message });
      }
      // Marqué même en cas d'échec : le passage suivant ne rejoue pas l'erreur.
      await doc.ref.update({ reminderSent: true });
    }
    logger.info('Maintenance des réservations', { ...expiration, reminded });
  },
);
