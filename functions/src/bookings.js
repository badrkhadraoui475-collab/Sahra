/**
 * Cycle de vie d'une réservation :
 *   pending → confirmed (paiement vérifié auprès de la passerelle)
 *   pending → cancelled / failed (paiement annulé ou en échec)
 *   pending → expired (après 1 h, seulement si la passerelle confirme
 *     qu'aucun paiement n'a abouti ; sinon la réservation est confirmée)
 *   failed / expired → confirmed (paiement arrivé en retard et places
 *     disponibles) ; à défaut, le paiement tardif est remboursé
 *   confirmed → cancelled (annulation > 24 h avant, remboursement Stripe)
 * Chaque paiement est tracé dans `transactions`.
 */
const { getFirestore, FieldValue, Timestamp } = require('firebase-admin/firestore');
const logger = require('firebase-functions/logger');
const { ApiError } = require('./errors');
const { EUR_TO_TND, apiBaseUrl } = require('./config');
const payments = require('./payments');
const {
  localized,
  roundMillimes,
  toNumber,
  readSeats,
  tndToEurCents,
  validateCheckout,
  konnectLinkOpen,
  canCancel,
  normalizeLanguage,
  toEventDate,
} = require('./helpers');

const PENDING_LIFETIME_MS = 60 * 60 * 1000;

/**
 * Passages horaires pendant lesquels une passerelle injoignable repousse
 * l'expiration (≈ 24 h), avant d'expirer quand même la réservation.
 */
const MAX_EXPIRY_CHECKS = 24;

/** Temps accordé à l'expiration à chaque passage : les rappels partent ensuite. */
const EXPIRY_BUDGET_MS = 2 * 60 * 1000;

/** Transaction soldée : billet payé, ou argent rendu ou à rendre. */
const SETTLED_TX = ['succeeded', 'refunded', 'refund_pending'];

function db() {
  return getFirestore();
}

function now() {
  return FieldValue.serverTimestamp();
}

async function loadBooking(bookingId, requesterUid) {
  const ref = db().collection('bookings').doc(bookingId);
  const snapshot = await ref.get();
  if (!snapshot.exists) throw new ApiError(404, 'booking_not_found');
  const booking = snapshot.data();
  if (requesterUid && booking.userId !== requesterUid) throw new ApiError(403, 'forbidden');
  const txRef = db().collection('transactions').doc(booking.transactionId);
  const tx = (await txRef.get()).data() || {};
  return { ref, booking, txRef, tx };
}

/**
 * Applique `changes` à la réservation (et `txChanges` à sa transaction)
 * seulement si elle est toujours « pending » : une confirmation arrivée
 * entre-temps (webhook, application) n'est jamais écrasée. Renvoie le
 * statut final de la réservation.
 */
async function updateIfPending(ref, changes, txRef, txChanges) {
  return db().runTransaction(async (transaction) => {
    const current = (await transaction.get(ref)).data();
    if (current?.status !== 'pending') return current?.status;
    transaction.update(ref, changes);
    if (txChanges) transaction.update(txRef, txChanges);
    return changes.status || current.status;
  });
}

/**
 * Paiements déjà lancés par cet utilisateur pour cet événement, à solder avant
 * d'en créer un autre : sinon un paiement abouti mais pas encore confirmé
 * (réseau coupé, application fermée) serait débité une seconde fois.
 *   - payé : le billet est émis, puis 409 `booking_already_paid` ;
 *   - issue inconnue (débit en cours, lien Konnect encore ouvert, passerelle
 *     injoignable) : 409 `booking_payment_pending` ;
 *   - non payé : le PaymentIntent Stripe et la réservation sont annulés, et la
 *     nouvelle commande continue.
 * L'erreur 409 porte de quoi reprendre le premier paiement (`bookingId`,
 * `gateway`, `payUrl`). Des égalités seulement : aucun index composite requis.
 */
async function settlePendingBookings(uid, eventId) {
  const snapshot = await db()
    .collection('bookings')
    .where('userId', '==', uid)
    .where('eventId', '==', eventId)
    .where('status', '==', 'pending')
    .get();
  for (const doc of snapshot.docs) {
    const booking = doc.data();
    const txRef = db().collection('transactions').doc(booking.transactionId);
    const tx = (await txRef.get()).data() || {};
    // Paiement jamais créé chez la passerelle : rien n'a pu être débité.
    if (!tx.providerRef) continue;

    const previous = { bookingId: doc.id, gateway: booking.gateway };
    if (tx.payUrl) previous.payUrl = tx.payUrl;
    let status;
    try {
      status = await closeUnpaid(
        doc.id,
        { ref: doc.ref, booking, txRef, tx },
        { status: 'cancelled', failureReason: 'replaced', keepOpenLink: true },
      );
    } catch (error) {
      if (error.code !== 'gateway_unavailable') throw error;
      status = 'pending';
    }
    if (status === 'confirmed') {
      throw new ApiError(409, 'booking_already_paid', 'Un paiement précédent a abouti.', previous);
    }
    if (status === 'pending') {
      throw new ApiError(409, 'booking_payment_pending', 'Un paiement précédent est en cours.', previous);
    }
  }
}

/** Crée la réservation « pending », la transaction et le paiement. */
async function checkout(uid, body, language) {
  const validation = validateCheckout(body);
  if (!validation.ok) throw new ApiError(400, 'invalid_request', `Champ invalide : ${validation.field}`);
  const { eventId, tierId, quantity, gateway, attendee } = validation.value;
  const lang = normalizeLanguage(language);

  // Avant les contrôles de l'événement : un premier paiement abouti donne un
  // billet, même si l'événement s'est rempli depuis.
  await settlePendingBookings(uid, eventId);

  const eventSnapshot = await db().collection('events').doc(eventId).get();
  if (!eventSnapshot.exists) throw new ApiError(404, 'event_not_found');
  const event = eventSnapshot.data();
  // Timestamp, millisecondes ou chaîne ISO, comme dans l'application ; la
  // réservation reçoit toujours un Timestamp.
  const startDate = toEventDate(event.startDate);
  if (!startDate) throw new ApiError(422, 'invalid_event', "Date de l'événement invalide.");
  if (startDate < new Date()) throw new ApiError(409, 'event_past');
  const tier = event.tickets?.[tierId];
  if (!tier) throw new ApiError(400, 'invalid_tier');
  // Le montant est toujours calculé ici, jamais envoyé par l'application.
  const seats = readSeats(tier);
  const unitPrice = toNumber(tier.price);
  const total = roundMillimes(unitPrice * quantity);
  if (!seats || !(total > 0)) throw new ApiError(422, 'invalid_event', 'Prix ou places illisibles.');
  if (seats.available < quantity) throw new ApiError(409, 'sold_out');

  const bookingRef = db().collection('bookings').doc();
  const txRef = db().collection('transactions').doc();
  const titleFr = localized(event.title, 'fr');

  await db()
    .batch()
    .set(bookingRef, {
      userId: uid,
      eventId,
      eventTitle: event.title,
      eventImage: event.imageUrl || '',
      eventDate: Timestamp.fromDate(startDate),
      venue: event.venue || '',
      city: event.city || '',
      tierId,
      quantity,
      unitPrice,
      total,
      currency: 'TND',
      attendee,
      status: 'pending',
      gateway,
      transactionId: txRef.id,
      locale: lang,
      createdAt: now(),
      updatedAt: now(),
      expiresAt: Timestamp.fromMillis(Date.now() + PENDING_LIFETIME_MS),
    })
    .set(txRef, {
      userId: uid,
      bookingId: bookingRef.id,
      eventId,
      eventTitle: localized(event.title, lang),
      // Toutes les langues : « Mes paiements » suit la langue de l'application.
      eventTitles: event.title || {},
      gateway,
      amount: total,
      currency: 'TND',
      status: 'pending',
      createdAt: now(),
      updatedAt: now(),
    })
    .commit();

  const base = {
    bookingId: bookingRef.id,
    transactionId: txRef.id,
    gateway,
    amount: total,
    currency: 'TND',
  };
  try {
    if (gateway === 'stripe') {
      const amountCents = tndToEurCents(total, EUR_TO_TND.value());
      const intent = await payments.createStripeIntent({
        amountCents,
        bookingId: bookingRef.id,
        transactionId: txRef.id,
        userId: uid,
        eventId,
        amountTnd: total,
        description: `Sahra – ${titleFr} (${quantity} × ${tierId})`,
      });
      await txRef.update({
        providerRef: intent.id,
        chargedAmount: amountCents / 100,
        chargedCurrency: 'EUR',
        updatedAt: now(),
      });
      return { ...base, chargedAmount: amountCents / 100, chargedCurrency: 'EUR', clientSecret: intent.client_secret };
    }

    const { payUrl, paymentRef } = await payments.initKonnectPayment({
      amountMillimes: Math.round(total * 1000),
      orderId: bookingRef.id,
      description: `Sahra – ${titleFr}`,
      attendee,
      webhook: `${apiBaseUrl()}/payments/konnect/webhook`,
    });
    await txRef.update({
      providerRef: paymentRef,
      payUrl,
      chargedAmount: total,
      chargedCurrency: 'TND',
      updatedAt: now(),
    });
    return { ...base, chargedAmount: total, chargedCurrency: 'TND', payUrl, paymentRef };
  } catch (error) {
    const code = error instanceof ApiError ? error.code : 'gateway_error';
    await Promise.all([
      bookingRef.update({ status: 'failed', failureReason: code, updatedAt: now(), expiresAt: FieldValue.delete() }),
      txRef.update({ status: 'failed', failureReason: code, updatedAt: now() }),
    ]);
    if (error instanceof ApiError) throw error;
    logger.error('Création du paiement impossible', { gateway, error: error.message });
    throw new ApiError(502, 'gateway_error', error.message);
  }
}

/** Interroge la passerelle : le paiement est-il encaissé ? */
function verifyPayment(bookingId, booking, tx) {
  if (!tx.providerRef) return Promise.resolve({ paid: false, status: 'missing_reference' });
  return booking.gateway === 'stripe'
    ? payments.verifyStripe(tx.providerRef, bookingId)
    : payments.verifyKonnect(tx.providerRef);
}

/**
 * Comme verifyPayment, mais une passerelle injoignable ou trop lente donne
 * toujours une erreur claire (`gateway_unavailable`) : le paiement a peut-être
 * abouti, la réservation reste en l'état.
 */
async function verifyOrThrow(bookingId, booking, tx) {
  try {
    return await verifyPayment(bookingId, booking, tx);
  } catch (error) {
    logger.warn('Vérification du paiement impossible', { bookingId, error: error.message });
    if (error instanceof ApiError) throw error;
    throw new ApiError(502, 'gateway_unavailable', error.message);
  }
}

async function refund(booking, tx, txRef, reason) {
  if (booking.gateway === 'stripe' && tx.providerRef) {
    await payments.refundStripe(tx.providerRef);
    await txRef.update({ status: 'refunded', refundReason: reason, refundedAt: now(), updatedAt: now() });
    return true;
  }
  // Konnect sandbox : pas d'API de remboursement, traitement manuel.
  await txRef.update({ status: 'refund_pending', refundReason: reason, updatedAt: now() });
  return false;
}

/**
 * Rembourse sans lever d'erreur. Renvoie `true` si l'argent est rendu
 * (Stripe), `false` s'il reste à rendre : Konnect (manuel) ou échec de
 * l'appel Stripe, la transaction passe alors en `refund_pending`.
 */
async function refundSafely(bookingId, ref, booking, tx, txRef, reason) {
  let refunded = false;
  try {
    refunded = await refund(booking, tx, txRef, reason);
  } catch (error) {
    logger.error('Remboursement impossible', { bookingId, reason, error: error.message });
    await txRef.update({ status: 'refund_pending', refundReason: reason, updatedAt: now() });
  }
  await ref.update({ refunded });
  return refunded;
}

/**
 * Réservation close que l'on peut encore confirmer si son paiement aboutit
 * en retard : échouée (hors « complet ») ou expirée, jamais annulée par
 * l'utilisateur, et dont l'argent n'a pas déjà été rendu.
 */
function reopenable(booking, tx) {
  return ['failed', 'expired'].includes(booking.status)
    && booking.failureReason !== 'sold_out'
    && !SETTLED_TX.includes(tx.status);
}

/**
 * Paiement vérifié auprès de la passerelle : émet le billet dans une
 * transaction Firestore (contrôle des places), ou rembourse s'il n'y a plus
 * de place ou si la réservation a été close entre-temps. Chemin commun à
 * /confirm, à /abandon, au webhook Konnect et à l'expiration planifiée ; le
 * passage à « confirmed » déclenche la notification push.
 */
async function settlePaidBooking(bookingId, ref, booking, txRef, tx) {
  const eventRef = db().collection('events').doc(booking.eventId);
  const result = await db().runTransaction(async (transaction) => {
    const [bookingSnapshot, eventSnapshot, txSnapshot] = await Promise.all([
      transaction.get(ref),
      transaction.get(eventRef),
      transaction.get(txRef),
    ]);
    const current = bookingSnapshot.data();
    const currentTx = txSnapshot.data() || {};
    if (current.status === 'confirmed') return { outcome: 'confirmed' };
    const event = eventSnapshot.exists ? eventSnapshot.data() : null;
    if (current.status !== 'pending') {
      // Réservation close (abandon, expiration, annulation) : on ne la
      // rouvre que si c'est permis et que l'événement n'a pas commencé.
      const startDate = toEventDate(event?.startDate);
      if (!reopenable(current, currentTx) || !startDate || startDate < new Date()) {
        return { outcome: 'closed', txStatus: currentTx.status };
      }
    }
    const seats = readSeats(event?.tickets?.[current.tierId]);
    if (!seats || seats.available < current.quantity) {
      transaction.update(ref, { status: 'failed', failureReason: 'sold_out', updatedAt: now() });
      transaction.update(txRef, { status: 'failed', failureReason: 'sold_out', updatedAt: now() });
      return { outcome: 'sold_out' };
    }
    // Valeur calculée (l'événement vient d'être lu dans cette transaction) :
    // FieldValue.increment remplacerait un compteur saisi en texte, « 12 ».
    transaction.update(eventRef, {
      [`tickets.${current.tierId}.sold`]: seats.sold + current.quantity,
    });
    transaction.update(ref, {
      status: 'confirmed',
      confirmedAt: now(),
      updatedAt: now(),
      expiresAt: FieldValue.delete(),
      failureReason: FieldValue.delete(),
    });
    transaction.update(txRef, {
      status: 'succeeded',
      paidAt: now(),
      updatedAt: now(),
      failureReason: FieldValue.delete(),
    });
    return { outcome: 'confirmed' };
  });

  if (result.outcome === 'confirmed') return { bookingId, status: 'confirmed' };
  if (result.outcome === 'sold_out') {
    const refunded = await refundSafely(bookingId, ref, booking, tx, txRef, 'sold_out');
    throw new ApiError(409, refunded ? 'sold_out_refunded' : 'sold_out_refund_pending');
  }
  // Paiement encaissé pour une réservation close : l'argent est rendu une
  // seule fois (Stripe : nouvel essai si le remboursement avait échoué).
  if (result.txStatus === 'refunded') throw new ApiError(409, 'booking_not_pending', booking.status);
  if (result.txStatus === 'refund_pending' && booking.gateway !== 'stripe') {
    throw new ApiError(409, 'booking_closed_refund_pending', 'Réservation close : remboursement en attente.');
  }
  logger.warn('Paiement reçu pour une réservation close', { bookingId, status: booking.status });
  const refunded = await refundSafely(bookingId, ref, booking, tx, txRef, 'paid_after_close');
  throw new ApiError(
    409,
    refunded ? 'booking_closed_refunded' : 'booking_closed_refund_pending',
    refunded ? 'Réservation close : paiement remboursé.' : 'Réservation close : remboursement en attente.',
  );
}

/**
 * Vérifie le paiement auprès de la passerelle puis confirme la réservation
 * (voir settlePaidBooking). Idempotent : appelé par l'application et par le
 * webhook Konnect, y compris pour une réservation déjà close dont le
 * paiement aboutit en retard.
 */
async function confirmBooking(bookingId, requesterUid) {
  const { ref, booking, txRef, tx } = await loadBooking(bookingId, requesterUid);
  if (booking.status === 'confirmed') return { bookingId, status: 'confirmed' };
  // Réservation close dont l'argent est déjà rendu : rien à vérifier.
  if (booking.status !== 'pending' && tx.status === 'refunded') {
    throw new ApiError(409, 'booking_not_pending', booking.status);
  }

  const verification = await verifyOrThrow(bookingId, booking, tx);
  if (!verification.paid) {
    if (booking.status !== 'pending') throw new ApiError(409, 'booking_not_pending', booking.status);
    throw new ApiError(409, 'payment_not_completed', `Statut : ${verification.status}`);
  }
  return settlePaidBooking(bookingId, ref, booking, txRef, tx);
}

/**
 * Clôt une réservation « pending » dont le paiement n'a pas abouti. Renvoie
 * son statut final : `confirmed` si elle est payée (le billet est émis),
 * `pending` si l'issue n'est pas encore connue, sinon `status`.
 * `keepOpenLink` : un paiement Konnect reste ouvert tant que son lien peut
 * encore être payé, au lieu d'être clos puis payé une seconde fois.
 */
async function closeUnpaid(bookingId, { ref, booking, txRef, tx }, { status, failureReason, keepOpenLink }) {
  if (tx.providerRef) {
    // Stripe : annuler d'abord ferme la fenêtre de paiement (un PaymentIntent
    // annulé ne peut plus être débité) ; s'il a déjà abouti, l'annulation
    // échoue et la vérification le dit.
    if (booking.gateway === 'stripe') await payments.cancelStripeIntent(tx.providerRef);
    // Vérification impossible : rien n'est conclu, la réservation reste
    // « pending » (le webhook ou l'expiration vérifiée trancheront).
    const verification = await verifyOrThrow(bookingId, booking, tx);
    // Sécurité : si le paiement est passé malgré tout, on confirme.
    if (verification.paid) {
      return (await settlePaidBooking(bookingId, ref, booking, txRef, tx)).status;
    }
    if (verification.processing) return 'pending';
    if (keepOpenLink && booking.gateway === 'konnect' && konnectLinkOpen(toEventDate(booking.createdAt))) {
      return 'pending';
    }
  }
  return updateIfPending(
    ref,
    { status, failureReason, updatedAt: now(), expiresAt: FieldValue.delete() },
    txRef,
    { status: 'failed', failureReason, updatedAt: now() },
  );
}

/**
 * Paiement abandonné ou en échec : la réservation est libérée, sauf si le
 * paiement a abouti (`confirmed`) ou peut encore aboutir (`pending`).
 */
async function abandonBooking(bookingId, requesterUid, reason) {
  const loaded = await loadBooking(bookingId, requesterUid);
  if (loaded.booking.status !== 'pending') return { bookingId, status: loaded.booking.status };

  const cancelledByUser = reason === 'cancelled';
  const status = await closeUnpaid(bookingId, loaded, {
    status: cancelledByUser ? 'cancelled' : 'failed',
    failureReason: cancelledByUser ? 'cancelled_by_user' : String(reason || 'payment_failed').slice(0, 40),
    // De retour de la page Konnect sans confirmation, l'utilisateur a peut-être
    // payé : seul un abandon explicite clôt un lien encore ouvert.
    keepOpenLink: reason === 'not_completed',
  });
  return { bookingId, status };
}

/** Annulation d'un billet confirmé (plus de 24 h avant l'événement). */
async function cancelBooking(bookingId, requesterUid) {
  const { ref, booking, txRef, tx } = await loadBooking(bookingId, requesterUid);
  if (booking.status !== 'confirmed') throw new ApiError(409, 'booking_not_confirmed');

  const eventRef = db().collection('events').doc(booking.eventId);
  const outcome = await db().runTransaction(async (transaction) => {
    const [bookingSnapshot, eventSnapshot] = await Promise.all([
      transaction.get(ref),
      transaction.get(eventRef),
    ]);
    if (bookingSnapshot.data().status !== 'confirmed') return 'not_confirmed';
    // Règle des 24 h sur la date actuelle de l'événement (il a pu être
    // reprogrammé) ; à défaut (événement supprimé), sur la copie du billet.
    const event = eventSnapshot.exists ? eventSnapshot.data() : null;
    const eventDate = toEventDate(event?.startDate) || toEventDate(booking.eventDate);
    if (!eventDate || !canCancel(eventDate)) return 'too_late';
    const tier = event?.tickets?.[booking.tierId];
    const seats = tier && readSeats(tier);
    if (seats) {
      transaction.update(eventRef, {
        [`tickets.${booking.tierId}.sold`]: Math.max(0, seats.sold - booking.quantity),
      });
    }
    transaction.update(ref, { status: 'cancelled', cancelledAt: now(), updatedAt: now() });
    return 'cancelled';
  });
  if (outcome === 'too_late') throw new ApiError(409, 'cancel_too_late');
  if (outcome === 'not_confirmed') throw new ApiError(409, 'booking_not_confirmed');

  const refunded = await refundSafely(bookingId, ref, booking, tx, txRef, 'cancelled');
  return { bookingId, status: 'cancelled', refunded };
}

/** Webhook Konnect : GET ?payment_ref=… (redirection du payeur ou appel serveur). */
async function handleKonnectWebhook(paymentRef) {
  if (!paymentRef) return { status: 'missing_reference' };
  const snapshot = await db()
    .collection('transactions')
    .where('providerRef', '==', String(paymentRef))
    .limit(1)
    .get();
  if (snapshot.empty) return { status: 'unknown_payment' };
  const { bookingId } = snapshot.docs[0].data();
  try {
    return await confirmBooking(bookingId);
  } catch (error) {
    logger.warn('Webhook Konnect : réservation non confirmée', { bookingId, error: error.message });
    return { bookingId, status: error.code || 'error' };
  }
}

/**
 * Événement modifié par l'organisateur (date, titre, affiche, lieu) : ses
 * réservations en cours suivent, car la règle des 24 h, les rappels et les
 * billets s'appuient sur ces copies. `patch` vient de eventBookingPatch.
 */
async function syncEventBookings(eventId, patch) {
  const snapshot = await db().collection('bookings').where('eventId', '==', eventId).get();
  const docs = snapshot.docs.filter((doc) => ['pending', 'confirmed'].includes(doc.get('status')));
  const changes = { ...patch, updatedAt: now() };
  if (patch.eventDate) {
    changes.eventDate = Timestamp.fromDate(patch.eventDate);
    // Nouvelle date : le rappel de la veille doit repartir.
    changes.reminderSent = false;
  }
  // Par lots, sous la limite de 500 écritures de Firestore.
  for (let start = 0; start < docs.length; start += 400) {
    const batch = db().batch();
    for (const doc of docs.slice(start, start + 400)) batch.update(doc.ref, changes);
    await batch.commit();
  }
  return docs.length;
}

/**
 * Expire une réservation « pending » échue, après avoir interrogé la
 * passerelle. Renvoie 'expired', 'paid' (paiement abouti : confirmée, ou
 * remboursée s'il n'y a plus de place), 'deferred' (passerelle injoignable :
 * nouvel essai au passage suivant) ou 'skipped' (statut changé entre-temps).
 */
async function expireBooking(doc) {
  const booking = doc.data();
  const txRef = db().collection('transactions').doc(booking.transactionId);
  const tx = (await txRef.get()).data() || {};
  let txReason = 'expired';
  if (tx.providerRef) {
    let verification = null;
    try {
      // Stripe : un PaymentIntent annulé ne peut plus être débité, même par
      // une PaymentSheet restée ouverte. S'il a déjà abouti, l'annulation
      // échoue et la vérification le dit.
      if (booking.gateway === 'stripe') await payments.cancelStripeIntent(tx.providerRef);
      verification = await verifyPayment(doc.id, booking, tx);
    } catch (error) {
      logger.warn('Vérification avant expiration impossible', { bookingId: doc.id, error: error.message });
    }
    if (verification?.paid) {
      // Même chemin que /confirm : places, transaction, notification push.
      await settlePaidBooking(doc.id, doc.ref, booking, txRef, tx).catch((error) => {
        // Complet ou réservation close : le remboursement est déjà traité.
        if (!(error instanceof ApiError)) throw error;
      });
      return 'paid';
    }
    if (!verification || verification.processing) {
      const checks = (booking.expiryChecks || 0) + 1;
      if (checks < MAX_EXPIRY_CHECKS) {
        await updateIfPending(doc.ref, { expiryChecks: checks });
        return 'deferred';
      }
      // Plafond atteint : on expire, en signalant que rien n'a pu être vérifié.
      logger.error('Paiement invérifiable : réservation expirée sans réponse de la passerelle', {
        bookingId: doc.id,
        checks,
      });
      txReason = 'expired_unverified';
    }
  }
  const status = await updateIfPending(
    doc.ref,
    { status: 'expired', failureReason: 'expired', updatedAt: now(), expiresAt: FieldValue.delete() },
    txRef,
    { status: 'failed', failureReason: txReason, updatedAt: now() },
  );
  return status === 'expired' ? 'expired' : 'skipped';
}

/**
 * Tâche planifiée : réservations « pending » de plus d'une heure, chacune
 * vérifiée auprès de la passerelle avant d'expirer (voir expireBooking). Une
 * erreur sur l'une n'arrête pas les suivantes.
 */
async function expirePendingBookings() {
  const deadline = Date.now() + EXPIRY_BUDGET_MS;
  const snapshot = await db()
    .collection('bookings')
    .where('status', '==', 'pending')
    .where('expiresAt', '<=', Timestamp.now())
    .limit(200)
    .get();
  const counts = { expired: 0, paid: 0, deferred: 0, skipped: 0, failed: 0 };
  for (const doc of snapshot.docs) {
    // Passerelle lente : le reste attendra le passage suivant.
    if (Date.now() > deadline) break;
    try {
      counts[await expireBooking(doc)]++;
    } catch (error) {
      counts.failed++;
      logger.error('Expiration impossible', { bookingId: doc.id, error: error.message });
    }
  }
  return counts;
}

module.exports = {
  checkout,
  confirmBooking,
  abandonBooking,
  cancelBooking,
  handleKonnectWebhook,
  syncEventBookings,
  expirePendingBookings,
};
