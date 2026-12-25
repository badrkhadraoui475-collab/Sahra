/**
 * Paramètres et secrets des Cloud Functions.
 *
 * Les clés ne sont jamais dans l'application ni dans Git :
 *   firebase functions:secrets:set STRIPE_SECRET_KEY   (sk_test_…)
 *   firebase functions:secrets:set KONNECT_API_KEY     (clé API sandbox)
 *   firebase functions:secrets:set GEMINI_API_KEY      (assistant)
 * Les valeurs non secrètes sont dans functions/.env (voir .env.example).
 */
const { defineSecret, defineString } = require('firebase-functions/params');

const REGION = 'europe-west1';

const STRIPE_SECRET_KEY = defineSecret('STRIPE_SECRET_KEY');
const KONNECT_API_KEY = defineSecret('KONNECT_API_KEY');
const GEMINI_API_KEY = defineSecret('GEMINI_API_KEY');
const GEMINI_MODEL = defineString('GEMINI_MODEL', { default: 'gemini-3.5-flash-lite' });
const KONNECT_WALLET_ID = defineString('KONNECT_WALLET_ID', { default: '' });
const KONNECT_BASE_URL = defineString('KONNECT_BASE_URL', {
  default: 'https://api.sandbox.konnect.network/api/v2',
});
/** Stripe ne gère pas le dinar : en mode test on débite l'équivalent en euros. */
const EUR_TO_TND = defineString('EUR_TO_TND', { default: '3.4' });

function projectId() {
  if (process.env.GCLOUD_PROJECT) return process.env.GCLOUD_PROJECT;
  try {
    return JSON.parse(process.env.FIREBASE_CONFIG || '{}').projectId;
  } catch {
    return undefined;
  }
}

/** URL publique de l'API, utilisée comme webhook Konnect. */
function apiBaseUrl() {
  const id = projectId();
  if (process.env.FUNCTIONS_EMULATOR === 'true') {
    return `http://127.0.0.1:5001/${id}/${REGION}/api`;
  }
  return `https://${REGION}-${id}.cloudfunctions.net/api`;
}

module.exports = {
  REGION,
  STRIPE_SECRET_KEY,
  KONNECT_API_KEY,
  GEMINI_API_KEY,
  GEMINI_MODEL,
  KONNECT_WALLET_ID,
  KONNECT_BASE_URL,
  EUR_TO_TND,
  apiBaseUrl,
};
