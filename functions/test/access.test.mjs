// A second factor is needed for administrator calls (NFR-SEC-004).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { admin } from './helpers.mjs';
import { requireModule } from '../lib/shared/auth.js';

const call = (token) => requireModule({ auth: { uid: 'a1', token } }, 'payments');

test('a password alone is refused', async () => {
  for (const firebase of [undefined, {}, { sign_in_provider: 'password' }]) {
    await assert.rejects(call({ adminRole: 'superAdmin', firebase }), { code: 'permission-denied' });
  }
});

test('an authenticator code, or the exemption the owner set, is accepted', async () => {
  assert.equal((await call(admin('a1').token)).role, 'superAdmin');
  assert.equal((await call({ adminRole: 'superAdmin', adminPasswordOnly: true })).role, 'superAdmin');
  await assert.rejects(call({ adminRole: 'superAdmin', adminPasswordOnly: 'yes' }), { code: 'permission-denied' });
});
