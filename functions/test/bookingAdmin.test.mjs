import { test, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { admin, setup } from './helpers.mjs';

const t = setup('booking');
beforeEach(t.clear);

const ID = 'booking_r1';
const superUser = admin('a1');
const staff = admin('a2', 'operations', ['bookings']);
const act = (action, auth = superUser, rest = {}) =>
  t.call('adminBookingAction', { bookingId: ID, action, reason: 'Checked by phone', ...rest }, auth);

async function start({ status = 'in_progress', wallet = { availablePaisa: 95000, reservedPaisa: 5000 }, booking = {} } = {}) {
  await t.put({
    [`bookings/${ID}`]: {
      requestId: 'r1', customerId: 'c1', workerId: 'w1', category: 'Electrician',
      offerId: 'r1_w1', agreedPrice: 1000, commissionPaisa: 5000, commissionBps: 500,
      commissionState: status === 'awaiting_acceptance' ? 'pending' : 'reserved', status, ...booking,
    },
    'requests/r1': {
      customerId: 'c1', bookingId: ID, round: 2,
      status: status === 'awaiting_acceptance' ? 'awaiting_professional' : 'booked',
    },
    'offers/r1_w1': { requestId: 'r1', workerId: 'w1', status: 'accepted' },
    'wallets/w1': { workerId: 'w1', currency: 'PKR', ...wallet },
  });
}
const balance = async () => {
  const w = await t.read('wallets/w1');
  return [w.availablePaisa, w.reservedPaisa];
};

test('force-complete settles once, from every accepted state, for both roles', async () => {
  for (const auth of [superUser, staff]) {
    for (const status of ['booked', 'on_the_way', 'in_progress']) {
      await t.clear();
      await start({ status });
      assert.deepEqual(await act('forceComplete', auth),
        { ok: true, bookingId: ID, status: 'completed', alreadyApplied: false });
      const b = await t.read(`bookings/${ID}`);
      assert.equal(b.status, 'completed');
      assert.equal(b.commissionState, 'deducted');
      assert.equal(b.forcedComplete, true);
      assert.ok(b.completedAt);
      assert.deepEqual(await balance(), [95000, 0]);
      const deduction = await t.read(`walletTransactions/${ID}_commission_deduction`);
      assert.equal(deduction.amountPaisa, 5000);
      assert.equal(deduction.commissionBps, 500);
      assert.equal((await t.read(`walletTransactions/${ID}_earnings_record`)).amountPaisa, 100000);
      assert.equal((await t.list('walletTransactions')).length, 2);
      assert.equal((await t.read('requests/r1')).status, 'completed');
      const audits = await t.list('auditLog');
      assert.equal(audits.length, 1);
      assert.equal(audits[0].id, `booking_admin_complete_${ID}`);
      assert.equal(audits[0].actorId, auth.uid);
      assert.equal(audits[0].amountPaisa, 5000);
      assert.equal(audits[0].reason, 'Checked by phone');
      assert.deepEqual((await t.list('notifications')).map((n) => n.userId).sort(), ['c1', 'w1']);
    }
  }
});

test('cancel after acceptance returns exactly the reserved amount', async () => {
  await start({ status: 'on_the_way' });
  await act('cancel', staff);
  const b = await t.read(`bookings/${ID}`);
  assert.equal(b.status, 'cancelled');
  assert.equal(b.commissionState, 'released');
  assert.deepEqual(await balance(), [100000, 0]);
  const entries = await t.list('walletTransactions');
  assert.deepEqual(entries.map((e) => [e.id, e.amountPaisa]), [[`${ID}_commission_release`, 5000]]);
  // The customer can choose again; the confirmed booking ended the old quotations.
  const request = await t.read('requests/r1');
  assert.deepEqual([request.status, request.round], ['action_needed', 3]);
  assert.equal((await t.read('offers/r1_w1')).status, 'cancelled');
});

test('cancel before acceptance moves no money', async () => {
  await start({ status: 'awaiting_acceptance', wallet: { availablePaisa: 100000, reservedPaisa: 0 } });
  await act('cancel');
  assert.equal((await t.read(`bookings/${ID}`)).status, 'cancelled');
  assert.equal((await t.read(`bookings/${ID}`)).commissionState, 'pending');
  assert.deepEqual(await balance(), [100000, 0]);
  assert.equal((await t.list('walletTransactions')).length, 0);
  assert.equal((await t.read(`auditLog/booking_admin_cancel_${ID}`)).amountPaisa, 0);
});

test('force-complete before acceptance, or on a finished booking, is refused', async () => {
  for (const status of ['awaiting_acceptance', 'cancelled', 'declined', 'completed', 'disputed']) {
    await start({ status });
    await t.refused('failed-precondition', () => act('forceComplete'));
  }
});

test('100 calls, ten at a time, settle once', async () => {
  await start();
  const results = [];
  for (let round = 0; round < 10; round++) {
    results.push(...await Promise.all(Array.from({ length: 10 }, () => act('forceComplete'))));
  }
  assert.equal(results.filter((r) => !r.alreadyApplied).length, 1);
  assert.deepEqual(await balance(), [95000, 0]);
  assert.equal((await t.list('walletTransactions')).length, 2);
  assert.equal((await t.list('notifications')).length, 2);
  assert.equal((await t.list('auditLog')).length, 1);
});

test('one administrator cancels while another completes: one succeeds', async () => {
  await start();
  const results = await Promise.allSettled([act('cancel', superUser), act('forceComplete', staff)]);
  const failed = results.filter((r) => r.status === 'rejected');
  assert.equal(failed.length, 1);
  assert.equal(failed[0].reason.code, 'failed-precondition');
  const cancelled = (await t.read(`bookings/${ID}`)).status === 'cancelled';
  assert.deepEqual(await balance(), cancelled ? [100000, 0] : [95000, 0]);
  assert.equal((await t.list('walletTransactions')).length, cancelled ? 1 : 2);
});

test('refuses anyone without the permission, and own bookings', async () => {
  await start();
  await t.refused('unauthenticated', () => t.call('adminBookingAction', { bookingId: ID, action: 'cancel', reason: 'x' }));
  await t.refused('permission-denied', () => act('cancel', { uid: 'x', token: {} }));
  await t.refused('permission-denied', () => act('cancel', admin('w1')));
  await t.refused('permission-denied', () => act('cancel', admin('c1')));
  await t.put({ 'users/a1': { status: 'suspended' } });
  await t.refused('permission-denied', () => act('cancel'));
});

test('a refused administrator call is recorded and changes nothing else', async () => {
  await start();
  await assert.rejects(act('cancel', admin('p1', 'paymentsReviewer', ['payments'])), { code: 'permission-denied' });
  assert.equal((await t.read(`bookings/${ID}`)).status, 'in_progress');
  assert.deepEqual((await t.list('auditLog')).map((a) => [a.action, a.actorId]), [['denied:bookings', 'p1']]);
});

test('accepts the same module alias as the rules', async () => {
  await start();
  assert.equal((await act('cancel', admin('a3', 'operations', ['requests']))).status, 'cancelled');
});

test('refuses bad input', async () => {
  await start();
  await t.refused('invalid-argument', () => act('cancel', superUser, { reason: '   ' }));
  await t.refused('invalid-argument', () => act('cancel', superUser, { reason: 'x'.repeat(1001) }));
  await t.refused('invalid-argument', () => act('refund'));
  await t.refused('invalid-argument', () => act('cancel', superUser, { bookingId: 'a/b/c' }));
  await t.refused('not-found', () => act('cancel', superUser, { bookingId: 'none' }));
});

test('refuses a wrong commission, a small reserve or a state that does not match', async () => {
  for (const s of [
    { booking: { commissionPaisa: 4000 } },
    { booking: { commissionBps: 5001 } },
    { booking: { agreedPrice: '1000' } },
    { booking: { commissionState: 'pending' } },
    { status: 'awaiting_acceptance', booking: { commissionState: 'reserved' } },
    { wallet: { availablePaisa: 95000, reservedPaisa: 4999 } },
    { wallet: { availablePaisa: 95000, reservedPaisa: 'many' } },
  ]) {
    await t.clear();
    await start(s);
    await t.refused('failed-precondition', () => act('cancel'));
  }
});

test('zero commission completes with 0-amount entries', async () => {
  await start({ booking: { commissionBps: 0, commissionPaisa: 0 }, wallet: { availablePaisa: 0, reservedPaisa: 0 } });
  await act('forceComplete');
  assert.deepEqual(await balance(), [0, 0]);
  assert.equal((await t.read(`walletTransactions/${ID}_commission_deduction`)).amountPaisa, 0);
});
