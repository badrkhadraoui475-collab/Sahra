/**
 * Passerelles de paiement en mode test uniquement :
 * - Stripe (clé `sk_test_…`) : PaymentIntent payé dans la PaymentSheet de l'app ;
 * - Konnect sandbox : page de paiement ouverte dans une WebView.
 */
const Stripe = require('stripe');
const { ApiError } = require('./errors');
const { KONNECT_LINK_MINUTES } = require('./helpers');
const {
  STRIPE_SECRET_KEY,
  KONNECT_API_KEY,
  KONNECT_WALLET_ID,
  KONNECT_BASE_URL,
} = require('./config');

let stripeClient;

function stripe() {
  const key = (STRIPE_SECRET_KEY.value() || '').trim();
  // Garde-fou : le projet ne doit jamais encaisser de vrais paiements.
  if (!key.startsWith('sk_test_')) {
    throw new ApiError(503, 'stripe_not_configured', 'Une clé Stripe de test (sk_test_…) est requise.');
  }
  // 15 s par appel et un seul nouvel essai (au lieu de 80 s et deux) : l'API
  // répond avant le délai de l'application (45 s) et de la fonction (60 s).
  if (!stripeClient) stripeClient = new Stripe(key, { timeout: 15000, maxNetworkRetries: 1 });
  return stripeClient;
}

/**
 * Vérification impossible (réseau coupé, délai dépassé, réponse inattendue) :
 * le paiement a peut-être abouti, rien ne doit être conclu.
 */
function verificationUnavailable(gateway, error) {
  const timeout = error?.name === 'TimeoutError' || error?.status === 504;
  return new ApiError(timeout ? 504 : 502, 'gateway_unavailable', `${gateway} : ${error?.message || error}`);
}

async function createStripeIntent({ amountCents, bookingId, transactionId, userId, eventId, amountTnd, description }) {
  return stripe().paymentIntents.create(
    {
      amount: amountCents,
      currency: 'eur',
      automatic_payment_methods: { enabled: true },
      description,
      metadata: { bookingId, transactionId, userId, eventId, amountTnd: String(amountTnd) },
    },
    { idempotencyKey: `checkout-${bookingId}` },
  );
}

/**
 * Le paiement est-il réellement encaissé pour cette réservation ?
 * `processing` : débit en cours, ni payé ni abandonné.
 */
async function verifyStripe(paymentIntentId, bookingId) {
  const client = stripe();
  let intent;
  try {
    intent = await client.paymentIntents.retrieve(paymentIntentId);
  } catch (error) {
    throw verificationUnavailable('Stripe', error);
  }
  return {
    paid: intent.status === 'succeeded' && intent.metadata?.bookingId === bookingId,
    status: intent.status,
    processing: intent.status === 'processing',
  };
}

async function cancelStripeIntent(paymentIntentId) {
  try {
    await stripe().paymentIntents.cancel(paymentIntentId);
  } catch {
    // Déjà annulé ou jamais confirmé : rien à faire.
  }
}

async function refundStripe(paymentIntentId) {
  try {
    return await stripe().refunds.create(
      { payment_intent: paymentIntentId },
      { idempotencyKey: `refund-${paymentIntentId}` },
    );
  } catch (error) {
    // Nouvel essai après l'expiration de la clé d'idempotence (24 h) : le
    // remboursement précédent a bien eu lieu.
    if (error?.code === 'charge_already_refunded') return { status: 'succeeded' };
    throw error;
  }
}

function konnectConfig() {
  const apiKey = (KONNECT_API_KEY.value() || '').trim();
  const walletId = (KONNECT_WALLET_ID.value() || '').trim();
  const baseUrl = KONNECT_BASE_URL.value().replace(/\/$/, '');
  if (!apiKey || apiKey === 'none' || !walletId) {
    throw new ApiError(503, 'konnect_not_configured', 'Clé API et wallet Konnect sandbox requis.');
  }
  if (!baseUrl.includes('sandbox')) {
    throw new ApiError(503, 'konnect_not_configured', 'Seul le mode sandbox de Konnect est autorisé.');
  }
  return { apiKey, walletId, baseUrl };
}

async function konnectRequest(path, options = {}) {
  const { apiKey, baseUrl } = konnectConfig();
  let response;
  let text;
  try {
    response = await fetch(`${baseUrl}${path}`, {
      ...options,
      headers: { 'Content-Type': 'application/json', 'x-api-key': apiKey, ...(options.headers || {}) },
      signal: AbortSignal.timeout(20000),
    });
    text = await response.text();
  } catch (error) {
    // Réseau coupé ou délai de 20 s dépassé (TimeoutError).
    const timeout = error?.name === 'TimeoutError';
    throw new ApiError(timeout ? 504 : 502, 'gateway_error', `Konnect injoignable : ${error.message}`);
  }
  let body;
  try {
    body = text ? JSON.parse(text) : {};
  } catch {
    body = { raw: text };
  }
  if (!response.ok) {
    const error = new ApiError(502, 'gateway_error', `Konnect ${response.status}: ${text.slice(0, 200)}`);
    error.details = body;
    throw error;
  }
  return body;
}

/** https://docs.konnect.network — POST /payments/init-payment (montant en millimes). */
async function initKonnectPayment({ amountMillimes, orderId, description, attendee, webhook }) {
  const { walletId } = konnectConfig();
  const [firstName, ...rest] = attendee.name.split(/\s+/);
  const body = await konnectRequest('/payments/init-payment', {
    method: 'POST',
    body: JSON.stringify({
      receiverWalletId: walletId,
      token: 'TND',
      amount: amountMillimes,
      type: 'immediate',
      description,
      acceptedPaymentMethods: ['wallet', 'bank_card', 'e-DINAR'],
      lifespan: KONNECT_LINK_MINUTES,
      checkoutForm: false,
      addPaymentFeesToAmount: false,
      firstName,
      lastName: rest.join(' ') || firstName,
      phoneNumber: attendee.phone.replace(/^(\+216|00216)/, ''),
      email: attendee.email,
      orderId,
      webhook,
      theme: 'light',
    }),
  });
  if (!body.payUrl || !body.paymentRef) {
    throw new ApiError(502, 'gateway_error', 'Réponse Konnect incomplète.');
  }
  return { payUrl: body.payUrl, paymentRef: body.paymentRef };
}

/**
 * GET /payments/:paymentRef — seul `payment.status === "completed"` vaut
 * paiement. Konnect répond « pending » aussi bien avant le paiement qu'après
 * un refus : le même lien peut alors encore être payé (voir konnectLinkOpen).
 */
async function verifyKonnect(paymentRef) {
  let body;
  try {
    body = await konnectRequest(`/payments/${encodeURIComponent(paymentRef)}`);
  } catch (error) {
    if (error.code === 'konnect_not_configured') throw error;
    throw verificationUnavailable('Konnect', error);
  }
  const status = body?.payment?.status;
  return { paid: status === 'completed', status, processing: false };
}

module.exports = {
  createStripeIntent,
  verifyStripe,
  cancelStripeIntent,
  refundStripe,
  initKonnectPayment,
  verifyKonnect,
};
