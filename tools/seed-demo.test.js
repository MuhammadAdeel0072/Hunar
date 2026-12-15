'use strict';
const test = require('node:test');
const assert = require('node:assert');
const { buildSeedDocuments, CATEGORIES } = require('./seed-demo');

const now = new Date('2026-12-15T00:00:00Z');
const docs = buildSeedDocuments(now);
const byPath = new Map(docs.map((d) => [d.path, d.data]));

test('deterministic unique IDs, all demo-marked', () => {
  assert.strictEqual(byPath.size, docs.length);
  for (const d of docs) assert.strictEqual(d.data.demoSeed, true, d.path);
});

test('idempotent: same input builds identical paths', () => {
  assert.deepStrictEqual(
    buildSeedDocuments(now).map((d) => d.path),
    docs.map((d) => d.path));
});

test('recovered physical categories, no Tutor/More', () => {
  const names = CATEGORIES.map((c) => c[1]);
  assert.deepStrictEqual(names, ['Electrician', 'Plumber', 'AC Repair',
    'Mechanic', 'Painter', 'Carpenter', 'Cleaning', 'Tailor', 'Cook', 'Gardener']);
  for (const [slug] of CATEGORIES) {
    const c = byPath.get(`categories/${slug}`);
    assert.strictEqual(c.active, true);
    assert.ok(Number.isInteger(c.sortOrder));
  }
});

test('approved workers discoverable shape', () => {
  const w = byPath.get('workers/demo_worker_1');
  assert.strictEqual(w.status, 'approved');
  assert.deepStrictEqual(w.categories, ['Electrician']);
  assert.strictEqual(w.mainTrade, 'Electrician');
  assert.ok(w.base.__geo);
  assert.strictEqual(byPath.get('workers/demo_worker_6').status, 'under_review');
});

test('request/offer/booking linkage consistent', () => {
  const r = byPath.get('requests/demo_request_3');
  assert.strictEqual(r.customerId, 'demo_customer_3');
  const o = byPath.get('offers/demo_request_3_demo_worker_3');
  assert.strictEqual(o.status, 'accepted');
  const b = byPath.get('bookings/booking_demo_request_3');
  assert.strictEqual(b.offerId, 'demo_request_3_demo_worker_3');
  assert.strictEqual(b.agreedPrice, o.price);
});

test('no credentials or claims seeded', () => {
  const all = JSON.stringify(docs).toLowerCase();
  for (const bad of ['password', 'adminrole', 'adminmodules', 'customclaims'])
    assert.ok(!all.includes(bad), bad);
});

test('open requests expire in future relative to seed time', () => {
  const r = byPath.get('requests/demo_request_1');
  assert.ok(new Date(r.expiresAt.__ts) > now);
});
