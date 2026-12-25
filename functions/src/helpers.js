/** Fonctions pures (testées dans functions/test). */

const LANGUAGES = ['fr', 'en', 'ar'];
const TIERS = ['standard', 'vip'];
const GATEWAYS = ['stripe', 'konnect'];
const MAX_TICKETS = 10;

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const TUNISIAN_PHONE = /^(?:\+216|00216)?[234579]\d{7}$/;
const EASTERN_DIGIT = /[\u0660-\u0669\u06F0-\u06F9]/g;
// Séparateur de milliers arabe et marques de direction invisibles (numéro copié
// depuis les contacts du téléphone) : ignorés dans un nombre.
const IGNORED_IN_NUMBERS = /[\u066C\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]/g;

/**
 * Chiffres arabes-indiens (٠-٩) ou persans (۰-۹) → chiffres ASCII et « ٫ » → « . »,
 * comme `Validators.normalizeDigits` dans l'application.
 */
function normalizeDigits(value) {
  return String(value)
    .replace(EASTERN_DIGIT, (digit) => {
      const code = digit.charCodeAt(0);
      return String(code >= 0x06f0 ? code - 0x06f0 : code - 0x0660);
    })
    .replace(/\u066B/g, '.')
    .replace(IGNORED_IN_NUMBERS, '');
}

function normalizeLanguage(value) {
  const code = String(value || '').slice(0, 2).toLowerCase();
  return LANGUAGES.includes(code) ? code : 'fr';
}

/** Texte multilingue `{fr, en, ar}` → texte dans la langue demandée. */
function localized(values, language) {
  if (!values) return '';
  if (typeof values === 'string') return values;
  return values[language] || values.fr || values.en || values.ar || '';
}

/** Arrondi au millime (3 décimales, comme le dinar). */
function roundMillimes(amount) {
  return Math.round(amount * 1000) / 1000;
}

const DECIMAL = /^[+-]?(?:\d+(?:\.\d+)?|\.\d+)(?:e[+-]?\d+)?$/i;

/**
 * Nombre d'un document saisi à la main, lu comme dans l'application (`_number`
 * de lib/models/event.dart) : « 40,5 » et « 2 000 » sont acceptés. Renvoie
 * `null` si la valeur est absente ou illisible, jamais `NaN`.
 */
function toNumber(value) {
  if (typeof value === 'string') {
    const text = value.replace(/\s/g, '').replaceAll(',', '.');
    return DECIMAL.test(text) ? toNumber(Number(text)) : null;
  }
  return Number.isFinite(value) ? value : null;
}

/**
 * Places d'un type de billet. Comme dans l'application (`TicketTier.fromMap`),
 * un champ absent vaut 0. Un champ illisible donne `null` : on ne vend pas des
 * places que l'on ne sait pas compter.
 */
function readSeats(tier) {
  const capacity = toNumber(tier?.capacity ?? 0);
  const sold = toNumber(tier?.sold ?? 0);
  if (capacity === null || sold === null) return null;
  return { sold: Math.trunc(sold), available: Math.trunc(capacity) - Math.trunc(sold) };
}

/** Montant TND → centimes d'euro, minimum 50 centimes (seuil Stripe). */
function tndToEurCents(amountTnd, rate) {
  const eurPerTnd = 1 / Number(rate || 3.4);
  return Math.max(50, Math.round(amountTnd * eurPerTnd * 100));
}

/**
 * Valide le corps de `POST /bookings/checkout`.
 * @returns {{ok: true, value: object} | {ok: false, field: string}}
 */
function validateCheckout(body) {
  const { eventId, tierId, quantity, attendee, gateway } = body || {};
  if (typeof eventId !== 'string' || !eventId.trim()) return { ok: false, field: 'eventId' };
  if (!TIERS.includes(tierId)) return { ok: false, field: 'tierId' };
  if (!Number.isInteger(quantity) || quantity < 1 || quantity > MAX_TICKETS) {
    return { ok: false, field: 'quantity' };
  }
  if (!GATEWAYS.includes(gateway)) return { ok: false, field: 'gateway' };
  const name = String(attendee?.name || '').trim();
  const email = String(attendee?.email || '').trim();
  const phone = normalizeDigits(attendee?.phone || '').replace(/[\s.\-()]/g, '');
  if (name.length < 3 || name.length > 60 || /\d/.test(name)) return { ok: false, field: 'attendee.name' };
  if (!EMAIL.test(email)) return { ok: false, field: 'attendee.email' };
  if (!TUNISIAN_PHONE.test(phone)) return { ok: false, field: 'attendee.phone' };
  return {
    ok: true,
    value: { eventId: eventId.trim(), tierId, quantity, gateway, attendee: { name, email, phone } },
  };
}

/** Durée de vie d'un lien de paiement Konnect (`lifespan`), en minutes. */
const KONNECT_LINK_MINUTES = 15;

/**
 * Le lien Konnect créé à `createdAt` peut-il encore aboutir ? Cinq minutes de
 * marge pour un paiement commencé juste avant l'expiration du lien.
 */
function konnectLinkOpen(createdAt, now = new Date()) {
  if (!createdAt) return true;
  return now.getTime() - createdAt.getTime() < (KONNECT_LINK_MINUTES + 5) * 60 * 1000;
}

/** Annulation possible jusqu'à 24 h avant l'événement. */
function canCancel(eventDate, now = new Date()) {
  return eventDate.getTime() - now.getTime() > 24 * 60 * 60 * 1000;
}

/** La Tunisie n'applique pas l'heure d'été : UTC+1 toute l'année. */
const TUNIS_OFFSET = '+01:00';
const ISO_DATE = /^(\d{4}-\d{2}-\d{2})(?:[T ](\d{2}:\d{2}(?::\d{2}(?:\.\d+)?)?)(Z|[+-]\d{2}:?\d{2})?)?$/i;

function validDate(date) {
  return Number.isNaN(date.getTime()) ? null : date;
}

/**
 * Date d'un événement, dans les formats acceptés par l'application
 * (`parseDate` de lib/core/utils/dates.dart) : Timestamp Firestore,
 * millisecondes, chaîne ISO 8601 (sans fuseau : heure de Tunis) ou objet
 * `{_seconds}`. Renvoie `null` si la valeur est absente ou invalide.
 */
function toEventDate(value) {
  if (value == null) return null;
  if (typeof value.toDate === 'function') return validDate(value.toDate());
  if (value instanceof Date) return validDate(new Date(value.getTime()));
  if (typeof value === 'number') return Number.isFinite(value) ? validDate(new Date(value)) : null;
  if (typeof value === 'string') {
    const match = ISO_DATE.exec(value.trim());
    if (!match) return null;
    const [, day, time = '00:00:00', zone = TUNIS_OFFSET] = match;
    const offset = zone.length === 5 ? `${zone.slice(0, 3)}:${zone.slice(3)}` : zone;
    return validDate(new Date(`${day}T${time}${offset}`));
  }
  const seconds = value._seconds ?? value.seconds;
  return typeof seconds === 'number' ? validDate(new Date(seconds * 1000)) : null;
}

/** Même texte multilingue (chaîne ou map `{fr, en, ar}`), quel que soit l'ordre des clés. */
function sameText(a, b) {
  const key = (value) =>
    JSON.stringify(value && typeof value === 'object' ? Object.entries(value).sort() : (value ?? ''));
  return key(a) === key(b);
}

/**
 * Champs d'un événement recopiés dans ses réservations (date, titre, affiche,
 * lieu). Renvoie ceux que l'organisateur a modifiés, ou `null` si aucun : une
 * vente de billets, qui ne touche que `tickets`, ne change rien.
 */
function eventBookingPatch(before, after) {
  const patch = {};
  const oldDate = toEventDate(before?.startDate);
  const newDate = toEventDate(after?.startDate);
  if (newDate && oldDate?.getTime() !== newDate.getTime()) patch.eventDate = newDate;
  if (!sameText(before?.title, after?.title)) patch.eventTitle = after?.title ?? '';
  for (const [field, target] of [['imageUrl', 'eventImage'], ['venue', 'venue'], ['city', 'city']]) {
    const value = after?.[field] || '';
    if ((before?.[field] || '') !== value) patch[target] = value;
  }
  return Object.keys(patch).length > 0 ? patch : null;
}

/** sendEachForMulticast refuse plus de 500 jetons par appel. */
const MAX_FCM_TOKENS = 500;

/**
 * Jetons FCM utilisables d'un profil : chaînes non vides, sans doublon, les
 * 500 plus récents au plus (arrayUnion ajoute en fin de liste).
 */
function usableTokens(value) {
  if (!Array.isArray(value)) return [];
  const tokens = value.filter((token) => typeof token === 'string' && token.length > 0);
  return [...new Set(tokens)].slice(-MAX_FCM_TOKENS);
}

/** Secondes à attendre avant une nouvelle demande (0 : demande autorisée). */
function retryAfterSeconds(lastMillis, nowMillis, intervalMs) {
  if (typeof lastMillis !== 'number') return 0;
  const remaining = lastMillis + intervalMs - nowMillis;
  return remaining > 0 ? Math.ceil(remaining / 1000) : 0;
}

/** Délai de la notification de test : entre 0 et 10 secondes. */
const MAX_TEST_PUSH_DELAY_SECONDS = 10;

function testPushDelay(value) {
  return Math.min(Math.max(Number(value) || 0, 0), MAX_TEST_PUSH_DELAY_SECONDS);
}

module.exports = {
  LANGUAGES,
  MAX_TICKETS,
  MAX_FCM_TOKENS,
  KONNECT_LINK_MINUTES,
  normalizeLanguage,
  normalizeDigits,
  localized,
  roundMillimes,
  toNumber,
  readSeats,
  tndToEurCents,
  validateCheckout,
  konnectLinkOpen,
  canCancel,
  toEventDate,
  eventBookingPatch,
  usableTokens,
  retryAfterSeconds,
  testPushDelay,
};
