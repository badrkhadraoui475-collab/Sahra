/**
 * Assistant conversationnel (IA générative) : Gemini, appelé par le serveur.
 *
 * L'application n'envoie que la question, les échanges précédents et les
 * catégories préférées. Les consignes et le catalogue, lu dans Firestore à
 * chaque question, sont ajoutés ici : la clé GEMINI_API_KEY reste dans Secret
 * Manager, et un compte ne peut pas s'en servir pour autre chose que Sahra.
 */
const { getFirestore, Timestamp } = require('firebase-admin/firestore');
const logger = require('firebase-functions/logger');
const { GEMINI_API_KEY, GEMINI_MODEL } = require('./config');
const { ApiError } = require('./errors');
const { localized, normalizeLanguage, readSeats, toEventDate, toNumber } = require('./helpers');

const GEMINI_URL = 'https://generativelanguage.googleapis.com/v1beta/models';
const LANGUAGE_NAMES = { fr: 'French', en: 'English', ar: 'Modern Standard Arabic' };
const CATEGORIES = ['concert', 'festival', 'theatre', 'sport', 'conference', 'comedy'];

/** Longueur d'une question : la même limite que dans l'application. */
const MAX_QUESTION = 500;
const MAX_TURN = 4000;
/** Dix échanges (question + réponse) : au-delà, les plus anciens sont oubliés. */
const MAX_TURNS = 20;
const MAX_EVENTS = 40;
/** Questions par compte et par jour : protège le quota de la clé Gemini. */
const DAILY_QUESTIONS = 100;

/**
 * Valide le corps de la requête et met la conversation au format de Gemini.
 * @returns {{ok: true, value: object} | {ok: false, field: string}}
 */
function parseQuestion(body) {
  const { message, history = [], language, favoriteCategories = [] } = body || {};
  const question = typeof message === 'string' ? message.trim() : '';
  if (!question || question.length > MAX_QUESTION) return { ok: false, field: 'message' };
  const validTurn = (turn) =>
    ['user', 'assistant'].includes(turn?.role) &&
    typeof turn.text === 'string' &&
    turn.text.trim().length > 0 &&
    turn.text.length <= MAX_TURN;
  if (!Array.isArray(history) || !history.every(validTurn)) return { ok: false, field: 'history' };

  const turns = history.slice(-MAX_TURNS);
  // Une conversation commence toujours par une question.
  while (turns[0]?.role === 'assistant') turns.shift();
  return {
    ok: true,
    value: {
      language: normalizeLanguage(language),
      categories: Array.isArray(favoriteCategories)
        ? CATEGORIES.filter((category) => favoriteCategories.includes(category))
        : [],
      contents: [...turns, { role: 'user', text: question }].map(({ role, text }) => ({
        role: role === 'user' ? 'user' : 'model',
        parts: [{ text }],
      })),
    },
  };
}

const tunisFormat = new Intl.DateTimeFormat('en-GB', {
  timeZone: 'Africa/Tunis',
  weekday: 'long',
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
  hour: '2-digit',
  minute: '2-digit',
  hourCycle: 'h23',
});

/** Jour et heure à Tunis : `{weekday: 'Friday', day: '2026-12-25', time: '17:30'}`. */
function tunisTime(date) {
  const parts = Object.fromEntries(tunisFormat.formatToParts(date).map(({ type, value }) => [type, value]));
  return {
    weekday: parts.weekday,
    day: `${parts.year}-${parts.month}-${parts.day}`,
    time: `${parts.hour}:${parts.minute}`,
  };
}

/**
 * Ligne du catalogue donnée à Gemini, ou `null` pour un événement que
 * l'application n'affiche pas non plus (passé, prix ou places illisibles).
 */
function catalogEntry(event, language, now) {
  const date = toEventDate(event.startDate);
  const tiers = Object.values(event.tickets || {});
  const prices = tiers.map((tier) => toNumber(tier?.price ?? 0));
  const seats = tiers.map(readSeats);
  if (!date || date <= now || prices.includes(null) || seats.includes(null)) return null;
  const { weekday, day, time } = tunisTime(date);
  const tags = Array.isArray(event.tags) ? event.tags : [];
  return {
    id: event.id,
    title: localized(event.title, language),
    category: event.category,
    city: event.city,
    venue: event.venue,
    date: `${day} ${time}`,
    weekday,
    priceFromTnd: prices.length > 0 ? Math.min(...prices) : 0,
    seatsLeft: seats.reduce((total, tier) => total + Math.max(0, tier.available), 0),
    ...(event.artist ? { artist: event.artist } : {}),
    ...(tags.length > 0 ? { tags } : {}),
  };
}

function buildSystemPrompt({ events, language, firstName, categories, now }) {
  const catalog = events.map((event) => catalogEntry(event, language, now)).filter(Boolean);
  const { weekday, day, time } = tunisTime(now);
  return [
    'You are "Sahra", the friendly assistant of an event ticketing app in Tunisia.',
    `Always answer in ${LANGUAGE_NAMES[language]}, in at most 120 words, as plain text without markdown. Use short paragraphs or lines starting with "- ".`,
    `Today is ${weekday} ${day} ${time}, Tunisian time, like all the dates in the catalog.`,
    firstName ? `The user is called ${firstName}.` : '',
    categories.length > 0 ? `The user often likes these categories: ${categories.join(', ')}.` : '',
    'Recommend only events from the JSON catalog below. Never invent events, dates, venues or prices.',
    'Each time you recommend an event, write the tag [[event:ID]] right after its title, with the ID from the catalog. Recommend at most 3 events.',
    'City names in the catalog are in French: write them in the language of your answer.',
    'Prices are in Tunisian dinars (DT). Never recommend an event whose seatsLeft is 0.',
    'If nothing matches, say so and suggest the closest alternative from the catalog.',
    'If the question has nothing to do with going out, events or the app, answer in one sentence and steer back to events.',
    'Booking happens in the app: the user taps the event card, then "Book".',
    'The catalog below is the current one and replaces anything said about the catalog earlier in the conversation.',
    `Catalog: ${JSON.stringify(catalog)}`,
  ]
    .filter(Boolean)
    .join('\n');
}

/** Compte une question dans la limite du jour (429 `assistant_quota` au-delà). */
async function countQuestion(uid, now) {
  const db = getFirestore();
  const ref = db.collection('rateLimits').doc(uid);
  const { day } = tunisTime(now);
  await db.runTransaction(async (transaction) => {
    const data = (await transaction.get(ref)).data() || {};
    const count = data.assistantDay === day ? data.assistantCount : 0;
    if (count >= DAILY_QUESTIONS) {
      throw new ApiError(429, 'assistant_quota', `${DAILY_QUESTIONS} questions par jour au plus.`);
    }
    transaction.set(ref, { assistantDay: day, assistantCount: count + 1 }, { merge: true });
  });
}

async function upcomingEvents(now) {
  const snapshot = await getFirestore()
    .collection('events')
    .where('startDate', '>', Timestamp.fromDate(now))
    .orderBy('startDate')
    .limit(MAX_EVENTS)
    .get();
  return snapshot.docs.map((doc) => ({ ...doc.data(), id: doc.id }));
}

async function firstNameOf(uid) {
  const user = (await getFirestore().collection('users').doc(uid).get()).data();
  return String(user?.displayName || '').trim().split(/\s+/)[0].slice(0, 40);
}

/** Refus de Gemini → erreur comprise par l'application, sans le détail. */
function geminiError(status, detail) {
  if (status === 429) return new ApiError(429, 'assistant_quota');
  // Clé absente, révoquée ou refusée, modèle retiré : à corriger sur le serveur.
  if ([401, 403, 404].includes(status) || /API[ _]key/i.test(detail)) {
    return new ApiError(503, 'assistant_not_configured');
  }
  return new ApiError(502, 'assistant_unavailable');
}

async function openStream(payload, signal) {
  const model = encodeURIComponent(GEMINI_MODEL.value());
  let response;
  try {
    response = await fetch(`${GEMINI_URL}/${model}:streamGenerateContent?alt=sse`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'x-goog-api-key': GEMINI_API_KEY.value() },
      body: JSON.stringify(payload),
      signal,
    });
  } catch (error) {
    logger.error('Gemini injoignable', { error: error.message });
    throw new ApiError(502, 'assistant_unavailable');
  }
  if (!response.ok) {
    const detail = (await response.text().catch(() => '')).slice(0, 500);
    logger.error('Gemini a refusé la question', { status: response.status, detail });
    throw geminiError(response.status, detail);
  }
  return response.body;
}

/** Texte d'une ligne `data: {…}` du flux de Gemini ('' pour les autres lignes). */
function textOfLine(line) {
  if (!line.startsWith('data:')) return '';
  const data = JSON.parse(line.slice(5));
  if (data.error) throw geminiError(data.error.code, String(data.error.message || ''));
  const candidate = data.candidates?.[0];
  const text = (candidate?.content?.parts ?? [])
    .filter((part) => !part.thought)
    .map((part) => part.text ?? '')
    .join('');
  const stop = data.promptFeedback?.blockReason ?? candidate?.finishReason ?? 'STOP';
  if (!text && !['STOP', 'MAX_TOKENS'].includes(stop)) {
    throw new ApiError(502, 'assistant_blocked', `Réponse bloquée par Gemini : ${stop}`);
  }
  return text;
}

/** Morceaux de texte du flux de Gemini, au fur et à mesure de leur arrivée. */
async function* readTexts(body) {
  const decoder = new TextDecoder();
  let buffer = '';
  for await (const bytes of body) {
    buffer += decoder.decode(bytes, { stream: true });
    const lines = buffer.split(/\r?\n/);
    // La dernière ligne n'est peut-être pas arrivée en entier.
    buffer = lines.pop();
    for (const line of lines) {
      const text = textOfLine(line);
      if (text) yield text;
    }
  }
  const text = textOfLine(buffer + decoder.decode());
  if (text) yield text;
}

/**
 * Répond à une question : renvoie les morceaux de texte de Gemini. Une erreur
 * connue avant le premier morceau (question invalide, limite du jour, refus de
 * Gemini) lève une `ApiError` tout de suite.
 */
async function ask(uid, body, { signal, now = new Date() } = {}) {
  const question = parseQuestion(body);
  if (!question.ok) throw new ApiError(400, 'invalid_question', `Champ invalide : ${question.field}`);
  if (['', 'none'].includes(GEMINI_API_KEY.value().trim())) {
    throw new ApiError(503, 'assistant_not_configured');
  }
  const { language, categories, contents } = question.value;
  const [events, firstName] = await Promise.all([upcomingEvents(now), firstNameOf(uid), countQuestion(uid, now)]);
  const stream = await openStream(
    {
      systemInstruction: {
        parts: [{ text: buildSystemPrompt({ events, language, firstName, categories, now }) }],
      },
      contents,
      generationConfig: { maxOutputTokens: 1024 },
    },
    signal,
  );
  return readTexts(stream);
}

module.exports = { ask, buildSystemPrompt, parseQuestion, readTexts, DAILY_QUESTIONS };
