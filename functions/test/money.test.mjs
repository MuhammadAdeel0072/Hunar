import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const { commissionPaisa } = require('../lib/finance/money.js');
const { hasModule } = require('../lib/shared/auth.js');

test('commission matches the shared values', () => {
  const { cases } = JSON.parse(readFileSync(new URL('../../test-vectors/commission.json', import.meta.url), 'utf8'));
  assert.ok(cases.length > 0);
  for (const c of cases) assert.equal(commissionPaisa(c.pricePkr, c.bps), c.commissionPaisa, JSON.stringify(c));
});

test('module aliases match moduleAlias() in firestore.rules', () => {
  const rules = readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8');
  const body = rules.slice(rules.indexOf('function moduleAlias('));
  const pairs = [...body.slice(0, body.indexOf(';')).matchAll(/m == '(\w+)'\s*\?\s*'(\w+)'/g)];
  assert.ok(pairs.length >= 8, `found ${pairs.length} aliases in the rules`);
  for (const [, module, alias] of pairs) {
    assert.equal(hasModule('operations', [alias], module), true, `${alias} should open ${module}`);
  }
  assert.equal(hasModule('operations', ['payments'], 'bookings'), false);
  assert.equal(hasModule('operations', ['bookings'], 'payments'), false);
  assert.equal(hasModule('operations', undefined, 'bookings'), false);
  assert.equal(hasModule(undefined, ['bookings'], 'bookings'), false);
});

test('only the reviewed functions are exported', () => {
  const src = readFileSync(new URL('../src/index.ts', import.meta.url), 'utf8');
  assert.deepEqual([...src.matchAll(/^export \{ (\w+) \}/gm)].map((m) => m[1]).sort(),
    ['adminBookingAction', 'decideTopUp']);
  assert.ok(!/export \*|export const/.test(src));
});
