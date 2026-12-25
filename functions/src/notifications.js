/** Envoi des notifications push (FCM) et archivage dans la boîte de réception. */
const { getFirestore, FieldValue, Timestamp } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const logger = require('firebase-functions/logger');
const { ApiError } = require('./errors');
const { message } = require('./i18n');
const {
  normalizeLanguage,
  localized,
  usableTokens,
  retryAfterSeconds,
  testPushDelay,
} = require('./helpers');

/** Une notification de test par utilisateur toutes les 30 secondes au plus. */
const TEST_PUSH_INTERVAL_MS = 30 * 1000;

const INVALID_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);

/**
 * Envoie une notification à tous les appareils de l'utilisateur.
 * `data.bookingId` permet à l'application d'ouvrir le billet au toucher.
 * Renvoie `{sent, devices}` : appareils atteints / appareils enregistrés.
 */
async function notifyUser(uid, { type, bookingId = null, eventId = null, params = {} }) {
  const db = getFirestore();
  const userRef = db.collection('users').doc(uid);
  const user = (await userRef.get()).data() || {};
  const language = normalizeLanguage(user.locale);
  // Le titre de l'événement suit la langue choisie dans l'application.
  const event = params.eventTitle ? localized(params.eventTitle, language) : params.event;
  const { title, body } = message(type, language, { ...params, event });

  await userRef.collection('notifications').add({
    title,
    body,
    type,
    bookingId,
    eventId,
    read: false,
    createdAt: FieldValue.serverTimestamp(),
  });

  // Liste écrite par le client : on la nettoie (au plus 500 jetons par envoi).
  const tokens = usableTokens(user.fcmTokens);
  if (tokens.length === 0) {
    logger.info('Aucun appareil enregistré', { uid, type });
    return { sent: 0, devices: 0 };
  }

  const response = await getMessaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: { type, bookingId: bookingId || '', eventId: eventId || '' },
    android: {
      priority: 'high',
      notification: { channelId: 'sahra_bookings', icon: 'ic_stat_sahra', color: '#1F4FA3' },
    },
    apns: { payload: { aps: { sound: 'default' } } },
  });

  const invalid = response.responses
    .map((result, index) =>
      !result.success && INVALID_TOKEN_CODES.has(result.error?.code) ? tokens[index] : null,
    )
    .filter(Boolean);
  if (invalid.length > 0) {
    await userRef.update({ fcmTokens: FieldValue.arrayRemove(...invalid) });
  }
  logger.info('Push envoyé', { uid, type, sent: response.successCount, failed: response.failureCount });
  return { sent: response.successCount, devices: tokens.length };
}

/**
 * Notification de test (Cloud Function `testPush`), envoyée après un court
 * délai pour laisser le temps de passer l'app en arrière-plan. La limite de
 * fréquence est réservée dans une transaction sur `rateLimits/{uid}`,
 * collection réservée au serveur (aucun accès client dans les règles).
 */
async function sendTestPush(uid, delaySeconds) {
  const db = getFirestore();
  const ref = db.collection('rateLimits').doc(uid);
  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const last = snapshot.data()?.testPushAt?.toMillis?.();
    const wait = retryAfterSeconds(last, Date.now(), TEST_PUSH_INTERVAL_MS);
    if (wait > 0) {
      const error = new ApiError(429, 'too_many_requests', `Nouvelle notification de test possible dans ${wait} s.`);
      error.retryAfter = wait;
      throw error;
    }
    transaction.set(ref, { testPushAt: Timestamp.now() }, { merge: true });
  });
  await new Promise((resolve) => setTimeout(resolve, testPushDelay(delaySeconds) * 1000));
  return notifyUser(uid, { type: 'test' });
}

module.exports = { notifyUser, sendTestPush };
