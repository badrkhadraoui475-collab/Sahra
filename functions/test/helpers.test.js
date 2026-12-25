const test = require('node:test');
const assert = require('node:assert/strict');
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
  normalizeDigits,
  toEventDate,
  eventBookingPatch,
  usableTokens,
  retryAfterSeconds,
  testPushDelay,
} = require('../src/helpers');
const { message, tickets } = require('../src/i18n');

const validBody = {
  eventId: 'derby-capitale',
  tierId: 'standard',
  quantity: 2,
  gateway: 'stripe',
  attendee: { name: 'Ramzi Ben Ali', email: 'ramzi@example.com', phone: '+216 22 123 456' },
};

test('validateCheckout accepte une commande correcte et normalise le téléphone', () => {
  const result = validateCheckout(validBody);
  assert.equal(result.ok, true);
  assert.equal(result.value.attendee.phone, '+21622123456');
});

test('validateCheckout refuse les champs invalides', () => {
  assert.equal(validateCheckout({ ...validBody, quantity: 11 }).field, 'quantity');
  assert.equal(validateCheckout({ ...validBody, quantity: 1.5 }).field, 'quantity');
  assert.equal(validateCheckout({ ...validBody, tierId: 'gold' }).field, 'tierId');
  assert.equal(validateCheckout({ ...validBody, gateway: 'paypal' }).field, 'gateway');
  assert.equal(
    validateCheckout({ ...validBody, attendee: { ...validBody.attendee, phone: '12345678' } }).field,
    'attendee.phone',
  );
  assert.equal(validateCheckout(undefined).ok, false);
});

test('téléphone saisi en chiffres arabes-indiens ou copié avec des marques de direction', () => {
  assert.equal(normalizeDigits('٢٢١٢٣٤٥٦'), '22123456');
  assert.equal(normalizeDigits('۹۸ ۷۶۵'), '98 765');
  assert.equal(normalizeDigits('٣٥٫٥'), '35.5');
  const withPhone = (phone) => validateCheckout({ ...validBody, attendee: { ...validBody.attendee, phone } });
  assert.equal(withPhone('+٢١٦ ٢٢ ١٢٣ ٤٥٦').value.attendee.phone, '+21622123456');
  // Contacts iOS : numéro entouré de LRE (U+202A) et PDF (U+202C), invisibles.
  const pasted = String.fromCharCode(0x202a) + '+216 98 765 432' + String.fromCharCode(0x202c);
  assert.equal(withPhone(pasted).value.attendee.phone, '+21698765432');
  assert.equal(withPhone('١٢٣٤٥٦٧٨').field, 'attendee.phone');
});

test('montants : arrondi au millime et conversion Stripe en centimes', () => {
  assert.equal(roundMillimes(35.5 * 3), 106.5);
  assert.equal(tndToEurCents(34, 3.4), 1000);
  assert.equal(tndToEurCents(0.5, 3.4), 50, 'minimum Stripe de 0,50 €');
});

test("nombres d'un événement saisis en texte, lus comme dans l'application", () => {
  assert.deepEqual(['40,5', ' 40.5 ', '2 000', '2\u00a0000', 15, '1e3', '-3'].map(toNumber), [40.5, 40.5, 2000, 2000, 15, 1000, -3]);
  for (const invalid of ['', ' ', 'gratuit', '1,000.5', '5.', '0x10', 'Infinity', NaN, Infinity, true, null, undefined, {}]) {
    assert.equal(toNumber(invalid), null, String(invalid));
  }
  assert.deepEqual(readSeats({ capacity: '2 000', sold: '12' }), { sold: 12, available: 1988 });
  assert.deepEqual(readSeats({ capacity: 100 }), { sold: 0, available: 100 });
  assert.deepEqual(readSeats(undefined), { sold: 0, available: 0 });
  assert.equal(readSeats({ capacity: 100, sold: 'aucun' }), null);
  assert.equal(readSeats({ capacity: 'illimitée' }), null);
});

test('lien Konnect : payable 15 minutes, plus une marge de 5', () => {
  const now = new Date('2026-12-25T20:00:00Z');
  const minutesAgo = (minutes) => new Date(now.getTime() - minutes * 60 * 1000);
  assert.equal(konnectLinkOpen(minutesAgo(1), now), true);
  assert.equal(konnectLinkOpen(minutesAgo(19), now), true);
  assert.equal(konnectLinkOpen(minutesAgo(20), now), false);
  assert.equal(konnectLinkOpen(null, now), true, 'date inconnue : rien ne prouve que le lien est expiré');
});

test('annulation possible seulement plus de 24 h avant', () => {
  const now = new Date('2026-07-01T12:00:00Z');
  assert.equal(canCancel(new Date('2026-07-03T12:00:00Z'), now), true);
  assert.equal(canCancel(new Date('2026-07-02T10:00:00Z'), now), false);
});

test('textes multilingues et langue par défaut', () => {
  assert.equal(localized({ fr: 'Derby', ar: 'دربي' }, 'ar'), 'دربي');
  assert.equal(localized({ fr: 'Derby' }, 'en'), 'Derby');
  assert.equal(normalizeLanguage('ar-TN'), 'ar');
  assert.equal(normalizeLanguage('de'), 'fr');
});

test('notifications traduites', () => {
  const date = new Date('2026-07-12T20:00:00Z');
  const fr = message('booking_confirmed', 'fr', { quantity: 2, event: 'Derby', date });
  assert.equal(fr.title, 'Réservation confirmée');
  assert.match(fr.body, /2 billets pour « Derby »/);
  assert.equal(message('test', 'en').title, 'Test notification');
  assert.equal(message('event_reminder', 'ar', { event: 'دربي', date, venue: 'رادس' }).title, 'الموعد غدًا!');
  assert.equal(tickets(2, 'ar'), 'تذكرتان');
});

test("notifications : heure de Tunis sur 24 h, texte de l'autre écriture isolé", () => {
  const params = {
    quantity: 2,
    event: 'Prêts à danser ?',
    date: new Date('2026-07-12T20:00:00Z'),
    venue: 'Salle 2',
  };
  for (const language of ['fr', 'en', 'ar']) {
    assert.match(message('booking_confirmed', language, params).body, /21:00/, language);
    assert.match(message('event_reminder', language, params).body, /21:00/, language);
  }
  const { body } = message('event_reminder', 'ar', params);
  assert.ok(body.startsWith('«\u2068Prêts à danser ?\u2069» تبدأ غدًا'), body);
  assert.ok(body.includes('(\u2068Salle 2\u2069)'), body);
  // Même écriture que la phrase : rien n'est ajouté.
  const arabic = { ...params, event: 'دربي؟', venue: 'رادس' };
  assert.doesNotMatch(message('event_reminder', 'ar', arabic).body, /[\u2068\u2069]/);
  assert.doesNotMatch(message('event_reminder', 'fr', params).body, /[\u2068\u2069]/);
  assert.match(message('event_reminder', 'fr', arabic).body, /« \u2068دربي؟\u2069 »/);
});

test("date d'événement : Timestamp, millisecondes et chaînes ISO (heure de Tunis sans fuseau)", () => {
  const iso = (value) => toEventDate(value)?.toISOString() ?? null;
  const timestamp = { toDate: () => new Date('2026-12-20T20:00:00Z') };
  assert.equal(iso(timestamp), '2026-12-20T20:00:00.000Z');
  assert.equal(iso(Date.UTC(2026, 11, 20, 20)), '2026-12-20T20:00:00.000Z');
  assert.equal(iso('2026-12-20T21:00:00'), '2026-12-20T20:00:00.000Z');
  assert.equal(iso('2026-12-20 21:00'), '2026-12-20T20:00:00.000Z');
  assert.equal(iso('2026-12-20T21:00:00Z'), '2026-12-20T21:00:00.000Z');
  assert.equal(iso('2026-12-20T21:00:00+0200'), '2026-12-20T19:00:00.000Z');
  assert.equal(iso('2026-12-20'), '2026-12-19T23:00:00.000Z');
  assert.equal(iso({ _seconds: 1766260800, _nanoseconds: 0 }), '2025-12-20T20:00:00.000Z');
  for (const invalid of [null, undefined, '', 'demain', '20/12/2026', NaN, Infinity, {}]) {
    assert.equal(toEventDate(invalid), null, String(invalid));
  }
});

test("modification d'un événement : champs recopiés dans les réservations", () => {
  const event = {
    title: { fr: 'Derby', ar: 'دربي' },
    startDate: { toDate: () => new Date('2026-12-20T20:00:00Z') },
    venue: 'Radès',
    city: 'Tunis',
    imageUrl: 'https://exemple.tn/a.jpg',
    tickets: { standard: { price: 15, capacity: 100, sold: 4 } },
  };
  // Vente de billets ou clés dans un autre ordre : rien à recopier.
  assert.equal(eventBookingPatch(event, { ...event, tickets: { standard: { price: 15, capacity: 100, sold: 6 } } }), null);
  assert.equal(eventBookingPatch(event, { ...event, title: { ar: 'دربي', fr: 'Derby' } }), null);
  const moved = eventBookingPatch(event, { ...event, startDate: '2026-12-01T21:00:00', venue: 'Menzah' });
  assert.deepEqual(Object.keys(moved).sort(), ['eventDate', 'venue']);
  assert.equal(moved.eventDate.toISOString(), '2026-12-01T20:00:00.000Z');
  // Nouvelle date invalide : l'ancienne est conservée.
  assert.equal(eventBookingPatch(event, { ...event, startDate: 'bientôt' }), null);
});

test('jetons FCM : chaînes non vides, sans doublon, 500 au plus', () => {
  assert.deepEqual(usableTokens(['a', '', 'a', 3, null, 'b']), ['a', 'b']);
  assert.deepEqual(usableTokens('a'), []);
  const many = usableTokens(Array.from({ length: 600 }, (_, i) => `t${i}`));
  assert.equal(many.length, 500);
  assert.equal(many[0], 't100', 'les plus récents sont gardés');
});

test('notification de test : délai borné et une demande toutes les 30 s', () => {
  assert.equal(testPushDelay(5), 5);
  assert.equal(testPushDelay('7'), 7);
  assert.equal(testPushDelay(-3), 0);
  assert.equal(testPushDelay(60), 10);
  assert.equal(testPushDelay('x'), 0);
  assert.equal(retryAfterSeconds(undefined, 1000, 30000), 0);
  assert.equal(retryAfterSeconds(0, 10000, 30000), 20);
  assert.equal(retryAfterSeconds(0, 30000, 30000), 0);
});
