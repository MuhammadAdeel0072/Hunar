import { test, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { admin, setup } from './helpers.mjs';

const t = setup('topups');
beforeEach(t.clear);

const ID = 'w1_trx-1';
const staff = admin('p1', 'paymentsReviewer', ['payments']);
const decide = (decision, auth = staff, rest = {}) =>
  t.call('decideTopUp', { fundingRequestId: ID, decision, ...rest }, auth);

async function start({ available = -20000, request = {} } = {}) {
  await t.put({
    [`walletFundingRequests/${ID}`]: {
      workerId: 'w1', method: 'bank_transfer', amountPaisa: 20000, currency: 'PKR',
      reference: 'TRX-1', senderName: 'Worker', status: 'pending', ...request,
    },
    'workers/w1': { status: 'approved', feeStatus: 'unpaid' },
    'wallets/w1': { workerId: 'w1', availablePaisa: available, reservedPaisa: 700, currency: 'PKR' },
  });
}

test('approval credits the stored amount and leaves the fee unpaid', async () => {
  await start();
  assert.deepEqual(await decide('approve'),
    { ok: true, status: 'approved', availablePaisa: 0, alreadyApplied: false });
  const w = await t.read('wallets/w1');
  assert.deepEqual([w.availablePaisa, w.reservedPaisa], [0, 700]);
  assert.deepEqual(await t.read('workers/w1'), { status: 'approved', feeStatus: 'unpaid' });
  const entries = await t.list('walletTransactions');
  assert.deepEqual(entries.map((e) => [e.id, e.type, e.amountPaisa, e.reference]),
    [[`${ID}_credit`, 'bank_topup', 20000, 'TRX-1']]);
  assert.equal((await t.read(`auditLog/wallet_topup_${ID}`)).action, 'wallet_topup_approve');
  assert.equal((await t.list('notifications'))[0].userId, 'w1');
});

test('an amount sent by the caller is ignored', async () => {
  await start({ available: 0 });
  assert.equal((await decide('approve', staff, { amountPaisa: 9999999 })).availablePaisa, 20000);
});

test('100 approvals, ten at a time, credit once', async () => {
  await start({ available: 0 });
  const results = [];
  for (let round = 0; round < 10; round++) {
    results.push(...await Promise.all(Array.from({ length: 10 }, () => decide('approve'))));
  }
  assert.equal(results.filter((r) => !r.alreadyApplied).length, 1);
  assert.equal((await t.read('wallets/w1')).availablePaisa, 20000);
  assert.equal((await t.list('walletTransactions')).length, 1);
});

test('rejection needs a reason, credits nothing and is final', async () => {
  await start();
  await t.refused('invalid-argument', () => decide('reject'));
  await decide('reject', staff, { reason: 'Not received' });
  const r = await t.read(`walletFundingRequests/${ID}`);
  assert.deepEqual([r.status, r.reason], ['rejected', 'Not received']);
  assert.equal((await t.read('wallets/w1')).availablePaisa, -20000);
  assert.equal((await t.list('walletTransactions')).length, 0);
  await t.refused('failed-precondition', () => decide('approve'));
  assert.equal((await decide('reject', staff, { reason: 'Again' })).alreadyApplied, true);
});

test('refuses the wrong person', async () => {
  await start();
  await t.refused('unauthenticated', () => t.call('decideTopUp', { fundingRequestId: ID, decision: 'approve' }));
  await t.refused('permission-denied', () => decide('approve', admin('w1')));
  await assert.rejects(decide('approve', admin('b1', 'operations', ['bookings'])), { code: 'permission-denied' });
  assert.equal((await t.read('wallets/w1')).availablePaisa, -20000);
});

test('refuses card payments, bad amounts and unknown requests', async () => {
  for (const request of [
    { method: 'safepay', status: 'pending_verification' }, { method: 'safepay' },
    { amountPaisa: 0 }, { amountPaisa: -1 }, { amountPaisa: 10.5 },
    { amountPaisa: 100000001 }, { amountPaisa: '20000' },
  ]) {
    await start({ request });
    await t.refused('failed-precondition', () => decide('approve'));
  }
  await t.refused('not-found', () => decide('approve', staff, { fundingRequestId: 'none' }));
  await t.refused('invalid-argument', () => decide('pay'));
});
