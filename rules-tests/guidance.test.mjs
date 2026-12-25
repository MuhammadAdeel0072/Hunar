// Price guidance set by staff (FR-ADM-012, FR-CUS-017).
import test from 'node:test';
import { Timestamp } from 'firebase/firestore';
import { useRules, assertSucceeds, assertFails, audited } from './helpers.mjs';

const { as, put } = useRules('guidance');
const staff = { adminRole: 'content', adminModules: ['categories'] };
const guide = (rest = {}) => ({
  service: 'Fan', minPkr: 500, maxPkr: 1500, unit: 'per visit',
  from: Timestamp.now(), ...rest,
});
const save = (claims, priceGuides) => audited(as('a1', claims),
  'categories/electrician', { priceGuides }, { action: 'price_guide_changed' });

test('staff set and remove an indicative range', async () => {
  await put({ 'categories/electrician': { name: 'Electrician', active: true } });
  await assertSucceeds(save(staff, { Fan: guide() }));
  await assertSucceeds(save(staff, {}));
  await assertFails(save({}, { Fan: guide() }));
});

test('guidance must be a map of a sensible size', async () => {
  await put({ 'categories/electrician': { name: 'Electrician', active: true } });
  await assertFails(save(staff, [guide()]));
  await assertFails(save(staff, Object.fromEntries(
    Array.from({ length: 31 }, (_, i) => [`s${i}`, guide()]))));
});
