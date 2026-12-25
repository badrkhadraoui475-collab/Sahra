/**
 * Parcours de réservation avec Firestore, Firebase Auth, Stripe et Konnect en
 * mémoire : ni projet Firebase, ni passerelle, ni réseau.
 */
const test = require('node:test');
const assert = require('node:assert/strict');
const { ApiError } = require('../src/errors');

/** Remplace un module avant le chargement de ../src/app et ../src/bookings. */
function stub(id, exports) {
  const file = require.resolve(id);
  require.cache[file] = { id: file, filename: file, loaded: true, exports };
}

// --- Firestore : « collection/id » → données
const documents = new Map();
let nextId = 0;

class Timestamp {
  constructor(ms) {
    this.ms = ms;
  }
  static fromMillis = (ms) => new Timestamp(ms);
  static fromDate = (date) => new Timestamp(date.getTime());
  static now = () => new Timestamp(Date.now());
  toDate = () => new Date(this.ms);
}

const DELETE = Symbol('delete');
const SERVER_TIME = Symbol('serverTimestamp');

/** Copie d'un document (structuredClone ne garde pas la classe Timestamp). */
const copy = (value) =>
  value?.constructor === Object
    ? Object.fromEntries(Object.entries(value).map(([key, item]) => [key, copy(item)]))
    : value;

function write(path, changes) {
  const data = copy(documents.get(path)) ?? {};
  for (const [key, value] of Object.entries(changes)) {
    assert.notEqual(value, undefined, `undefined refusé par Firestore : ${path}.${key}`);
    const parents = key.split('.');
    const field = parents.pop();
    const target = parents.reduce((node, part) => (node[part] ??= {}), data);
    if (value === DELETE) delete target[field];
    else target[field] = value === SERVER_TIME ? Timestamp.now() : value;
  }
  documents.set(path, data);
}

function reference(path) {
  return {
    path,
    id: path.split('/')[1],
    async get() {
      const data = documents.get(path);
      return { id: this.id, ref: this, exists: data !== undefined, data: () => data };
    },
    update: async (changes) => write(path, changes),
  };
}

function query(collection, filters = []) {
  return {
    doc: (id) => reference(`${collection}/${id ?? `auto${++nextId}`}`),
    where: (field, _equals, value) => query(collection, [...filters, [field, value]]),
    async get() {
      const paths = [...documents.keys()].filter(
        (path) =>
          path.startsWith(`${collection}/`) &&
          filters.every(([field, value]) => documents.get(path)[field] === value),
      );
      return { docs: await Promise.all(paths.map((path) => reference(path).get())) };
    },
  };
}

const db = {
  collection: query,
  batch() {
    const batch = {
      set: (ref, data) => {
        write(ref.path, data);
        return batch;
      },
      commit: async () => {},
    };
    return batch;
  },
  runTransaction: (run) => run({ get: (ref) => ref.get(), update: (ref, changes) => write(ref.path, changes) }),
};

// --- Passerelles : référence du paiement → statut
const gateway = new Map();
let gatewayDown = false;

function gatewayStatus(ref) {
  if (gatewayDown) throw new ApiError(502, 'gateway_unavailable');
  return gateway.get(ref);
}

stub('firebase-admin/firestore', {
  getFirestore: () => db,
  FieldValue: { serverTimestamp: () => SERVER_TIME, delete: () => DELETE },
  Timestamp,
});
stub('firebase-admin/auth', { getAuth: () => ({ verifyIdToken: async (uid) => ({ uid }) }) });
stub('firebase-functions/logger', { info() {}, warn() {}, error() {} });
stub('../src/notifications', { notifyUser: async () => {}, sendTestPush: async () => {} });
stub('../src/payments', {
  async createStripeIntent({ amountCents }) {
    assert.ok(Number.isInteger(amountCents));
    const id = `pi_${gateway.size}`;
    gateway.set(id, 'requires_payment_method');
    return { id, client_secret: `${id}_secret` };
  },
  async cancelStripeIntent(ref) {
    if (gateway.get(ref) === 'requires_payment_method') gateway.set(ref, 'canceled');
  },
  async verifyStripe(ref) {
    const status = gatewayStatus(ref);
    return { paid: status === 'succeeded', status, processing: status === 'processing' };
  },
  async refundStripe(ref) {
    gateway.set(ref, 'refunded');
  },
  async initKonnectPayment() {
    const paymentRef = `kref_${gateway.size}`;
    gateway.set(paymentRef, 'pending');
    return { payUrl: `https://konnect.test/${paymentRef}`, paymentRef };
  },
  async verifyKonnect(ref) {
    const status = gatewayStatus(ref);
    return { paid: status === 'completed', status, processing: false };
  },
});

const bookings = require('../src/bookings');
const { app } = require('../src/app');

const read = (collection, id) => documents.get(`${collection}/${id}`);
const sold = () => read('events', 'concert').tickets.standard.sold;
const paymentOf = (session) => read('transactions', session.transactionId).providerRef;
const count = (collection) => [...documents.keys()].filter((path) => path.startsWith(`${collection}/`)).length;

function order(gatewayName, { uid = 'a', eventId = 'concert', quantity = 1 } = {}) {
  const attendee = { name: 'Test Un', email: 'test@example.com', phone: '22123456' };
  return bookings.checkout(uid, { eventId, tierId: 'standard', quantity, gateway: gatewayName, attendee }, 'fr');
}

/** Vieillit la réservation de [minutes] : le lien Konnect dure 15 minutes. */
function age(session, minutes) {
  const createdAt = Timestamp.fromMillis(Date.now() - minutes * 60 * 1000);
  write(`bookings/${session.bookingId}`, { createdAt });
}

function useTier(tier) {
  for (const id of ['concert', 'festival']) {
    documents.set(`events/${id}`, {
      title: { fr: 'Concert' },
      startDate: Timestamp.fromMillis(Date.now() + 10 * 24 * 3600 * 1000),
      tickets: { standard: tier },
    });
  }
}

test.beforeEach(() => {
  documents.clear();
  gateway.clear();
  gatewayDown = false;
  useTier({ price: 40, capacity: 100, sold: 10 });
});

test('paiement abouti mais pas confirmé : un nouveau paiement donne le billet, sans second débit', async () => {
  for (const [name, paid] of [['stripe', 'succeeded'], ['konnect', 'completed']]) {
    const first = await order(name);
    gateway.set(paymentOf(first), paid);
    const [payments, before] = [gateway.size, sold()];
    await assert.rejects(order(name), {
      status: 409,
      code: 'booking_already_paid',
      data: { bookingId: first.bookingId, gateway: name, ...(first.payUrl && { payUrl: first.payUrl }) },
    });
    assert.equal(read('bookings', first.bookingId).status, 'confirmed');
    assert.equal(sold(), before + 1);
    assert.equal(gateway.size, payments, 'aucun autre paiement créé');
    // Billet émis : une autre commande redevient possible.
    await bookings.abandonBooking((await order(name)).bookingId, 'a', 'cancelled');
  }
});

test("paiement précédent d'issue inconnue : refusé, avec de quoi le reprendre", async () => {
  const stripe = await order('stripe');
  gateway.set(paymentOf(stripe), 'processing');
  await assert.rejects(order('stripe'), { code: 'booking_payment_pending' });

  const konnect = await order('konnect', { eventId: 'festival' });
  gatewayDown = true;
  await assert.rejects(order('stripe', { eventId: 'festival' }), { code: 'booking_payment_pending' });
  gatewayDown = false;
  assert.equal(count('bookings'), 2);

  // Réponse HTTP lue par l'application (CheckoutSession.fromJson).
  const server = app.listen(0, '127.0.0.1');
  try {
    await new Promise((resolve) => server.once('listening', resolve));
    const response = await fetch(`http://127.0.0.1:${server.address().port}/bookings/checkout`, {
      method: 'POST',
      headers: { Authorization: 'Bearer a', 'Content-Type': 'application/json' },
      body: JSON.stringify({
        eventId: 'festival',
        tierId: 'standard',
        quantity: 2,
        gateway: 'konnect',
        attendee: { name: 'Test Un', email: 'test@example.com', phone: '22123456' },
      }),
    });
    assert.equal(response.status, 409);
    const { message, ...body } = await response.json();
    assert.equal(typeof message, 'string');
    assert.deepEqual(body, {
      error: 'booking_payment_pending',
      bookingId: konnect.bookingId,
      gateway: 'konnect',
      payUrl: konnect.payUrl,
    });
  } finally {
    server.close();
  }
  assert.equal(read('bookings', konnect.bookingId).status, 'pending');
});

test('paiement précédent non payé : annulé, la nouvelle commande continue', async () => {
  const other = await order('stripe', { uid: 'b' });
  const stripe = await order('stripe');
  const konnect = await order('konnect');
  assert.equal(gateway.get(paymentOf(stripe)), 'canceled');
  assert.equal(read('bookings', stripe.bookingId).status, 'cancelled');
  assert.equal(read('transactions', stripe.transactionId).status, 'failed');

  // Lien Konnect expiré : il ne bloque plus une autre commande.
  age(konnect, 14);
  await assert.rejects(order('stripe'), { code: 'booking_payment_pending' });
  age(konnect, 21);
  await order('stripe');
  assert.equal(read('bookings', konnect.bookingId).status, 'cancelled');
  assert.equal(read('bookings', other.bookingId).status, 'pending', 'réservation de quelqu\'un d\'autre');
});

test('Konnect encore ouvert : seul un abandon explicite clôt la réservation', async () => {
  const first = await order('konnect');
  await assert.rejects(bookings.confirmBooking(first.bookingId, 'a'), { code: 'payment_not_completed' });
  assert.equal((await bookings.abandonBooking(first.bookingId, 'a', 'not_completed')).status, 'pending');
  // Payé juste après : le webhook confirme cette réservation, la seule créée.
  gateway.set(paymentOf(first), 'completed');
  assert.equal((await bookings.abandonBooking(first.bookingId, 'a', 'not_completed')).status, 'confirmed');

  const second = await order('konnect');
  assert.equal((await bookings.abandonBooking(second.bookingId, 'a', 'cancelled')).status, 'cancelled');
  const third = await order('konnect');
  age(third, 21);
  assert.equal((await bookings.abandonBooking(third.bookingId, 'a', 'not_completed')).status, 'failed');
});

test('prix et places saisis en texte dans la console Firestore', async () => {
  useTier({ price: '40,5', capacity: '2 000', sold: '12' });
  const session = await order('stripe', { quantity: 2 });
  assert.equal(session.amount, 81);
  gateway.set(paymentOf(session), 'succeeded');
  await bookings.confirmBooking(session.bookingId, 'a');
  assert.equal(sold(), 14, 'ajouté au compteur, qui devient un nombre');
  useTier({ price: '40,5', capacity: '2 000', sold: '14' });
  await bookings.cancelBooking(session.bookingId, 'a');
  assert.equal(sold(), 12);

  useTier({ price: 40, capacity: '2 000', sold: 1999 });
  await assert.rejects(order('stripe', { quantity: 2 }), { status: 409, code: 'sold_out' });

  const before = count('bookings');
  for (const tier of [
    { price: 'gratuit', capacity: 100, sold: 0 },
    { price: 0, capacity: 100, sold: 0 },
    { capacity: 100, sold: 0 },
    { price: 40, capacity: 'illimitée', sold: 0 },
    { price: 40, capacity: 100, sold: 'aucun' },
  ]) {
    useTier(tier);
    await assert.rejects(order('stripe'), { status: 422, code: 'invalid_event' }, JSON.stringify(tier));
  }
  assert.equal(count('bookings'), before, "rien n'est écrit");
});
