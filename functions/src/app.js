/**
 * API REST de Sahra (Express), exposée par la Cloud Function `api`.
 *
 *   GET  /health
 *   GET  /payments/konnect/webhook?payment_ref=…   (public, appelé par Konnect)
 *   POST /bookings/checkout                         (authentifié ; 409 si un
 *     paiement précédent pour le même événement est abouti ou en cours, voir
 *     settlePendingBookings)
 *   POST /bookings/:id/confirm
 *   POST /bookings/:id/abandon
 *   POST /bookings/:id/cancel
 *
 * La notification de test est une Cloud Function à part, `testPush`
 * (`POST /`, authentifiée, voir `testPushApp`) : son attente de quelques
 * secondes n'occupe jamais les instances de l'API de paiement.
 *
 * L'assistant (Gemini) est aussi une fonction à part, `assistant`
 * (`POST /`, authentifiée, voir `assistantApp`).
 *
 * Les routes authentifiées exigent `Authorization: Bearer <ID token Firebase>`.
 */
const express = require('express');
const { getAuth } = require('firebase-admin/auth');
const logger = require('firebase-functions/logger');
const { ApiError } = require('./errors');
const bookings = require('./bookings');
const { ask } = require('./assistant');
const { sendTestPush } = require('./notifications');

/** Vérifie le jeton Firebase de l'utilisateur. */
async function authenticate(req, res, next) {
  const match = (req.get('Authorization') || '').match(/^Bearer (.+)$/);
  if (!match) {
    res.status(401).json({ error: 'unauthenticated' });
    return;
  }
  try {
    req.user = await getAuth().verifyIdToken(match[1]);
    next();
  } catch {
    res.status(401).json({ error: 'unauthenticated' });
  }
}

function notFound(_req, res) {
  res.status(404).json({ error: 'not_found' });
}

// Express 5 transmet ici les erreurs des routes asynchrones.
// eslint-disable-next-line no-unused-vars
function handleErrors(error, _req, res, _next) {
  if (error instanceof ApiError) {
    if (error.retryAfter) res.set('Retry-After', String(error.retryAfter));
    res.status(error.status).json({ ...error.data, error: error.code, message: error.message });
    return;
  }
  if (error?.type === 'entity.parse.failed') {
    res.status(400).json({ error: 'invalid_json' });
    return;
  }
  logger.error('Erreur inattendue', { message: error?.message, stack: error?.stack });
  res.status(500).json({ error: 'internal' });
}

const app = express();
app.disable('x-powered-by');
app.use(express.json({ limit: '50kb' }));

app.get('/health', (_req, res) => {
  res.json({ ok: true, service: 'sahra-api' });
});

app.get('/payments/konnect/webhook', async (req, res) => {
  const result = await bookings.handleKonnectWebhook(req.query.payment_ref);
  const confirmed = result.status === 'confirmed';
  res
    .status(200)
    .type('html')
    .send(`<!doctype html><html lang="fr"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sahra</title><body style="font-family:sans-serif;text-align:center;padding:48px 24px;background:#F3F5F9;color:#16203A">
<h1>${confirmed ? 'Paiement reçu' : 'Paiement en cours de vérification'}</h1>
<p>${confirmed ? 'Votre billet est prêt.' : 'Le statut sera mis à jour dans quelques instants.'} Vous pouvez revenir à l'application Sahra.</p>
</body></html>`);
});

app.use(authenticate);

app.post('/bookings/checkout', async (req, res) => {
  const session = await bookings.checkout(req.user.uid, req.body, req.get('Accept-Language'));
  res.status(201).json(session);
});

app.post('/bookings/:id/confirm', async (req, res) => {
  res.json(await bookings.confirmBooking(req.params.id, req.user.uid));
});

app.post('/bookings/:id/abandon', async (req, res) => {
  res.json(await bookings.abandonBooking(req.params.id, req.user.uid, req.body?.reason));
});

app.post('/bookings/:id/cancel', async (req, res) => {
  res.json(await bookings.cancelBooking(req.params.id, req.user.uid));
});

app.use(notFound);
app.use(handleErrors);

/**
 * Cloud Function `testPush` : `POST /` `{delaySeconds}` (authentifié).
 * Push de test envoyée après un délai (10 s au plus) pour pouvoir passer
 * l'app en arrière-plan ; une demande par utilisateur toutes les 30 s
 * (sinon 429 `too_many_requests`). Répond `{sent, devices}`.
 */
const testPushApp = express();
testPushApp.disable('x-powered-by');
testPushApp.use(express.json({ limit: '1kb' }));
testPushApp.use(authenticate);

testPushApp.post('/', async (req, res) => {
  res.json(await sendTestPush(req.user.uid, req.body?.delaySeconds));
});

testPushApp.use(notFound);
testPushApp.use(handleErrors);

/**
 * Cloud Function `assistant` : `POST /`
 * `{message, history: [{role: 'user' | 'assistant', text}], language, favoriteCategories}`
 * (authentifié). La réponse arrive morceau par morceau (Server-Sent Events) :
 *
 *   data: {"text": "…"}       autant de fois que nécessaire
 *   data: {"done": true}      fin normale
 *   data: {"error": "code"}   panne au milieu de la réponse
 *
 * Une erreur connue avant le premier morceau répond comme le reste de l'API
 * (`{error, message}` avec son statut HTTP).
 */
const ASSISTANT_TIMEOUT_MS = 50 * 1000;
const assistantApp = express();
assistantApp.disable('x-powered-by');
assistantApp.use(express.json({ limit: '200kb' }));
assistantApp.use(authenticate);

assistantApp.post('/', async (req, res) => {
  // Application fermée ou conversation effacée : inutile de continuer.
  const closed = new AbortController();
  res.on('close', () => closed.abort());
  const signal = AbortSignal.any([closed.signal, AbortSignal.timeout(ASSISTANT_TIMEOUT_MS)]);

  const texts = await ask(req.user.uid, req.body, { signal });
  res.set({ 'Content-Type': 'text/event-stream; charset=utf-8', 'Cache-Control': 'no-cache, no-transform' });
  const send = (data) => res.write(`data: ${JSON.stringify(data)}\n\n`);
  try {
    for await (const text of texts) send({ text });
    send({ done: true });
  } catch (error) {
    if (closed.signal.aborted) return;
    logger.error('Réponse de Gemini interrompue', { error: error.message });
    send({ error: error instanceof ApiError ? error.code : 'assistant_unavailable' });
  }
  res.end();
});

assistantApp.use(notFound);
assistantApp.use(handleErrors);

module.exports = { app, testPushApp, assistantApp };
