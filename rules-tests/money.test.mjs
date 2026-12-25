// Booking and wallet writes against the real rules. Every allowed
// financial write must succeed: one refused by Firestore's limit of
// 1,000 rule expressions fails this suite.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { doc, setDoc, updateDoc, deleteDoc } from 'firebase/firestore';
import {
  useRules, assertSucceeds, assertFails, superAdmin, paymentsAdmin,
  bookingsAdmin, wallet, booking, topUp, acceptBooking, completeBooking,
  cancelBooking, request, requestStatusFor, adminBooking, forceComplete, approveTopUp, rejectTopUp,
} from './helpers.mjs';

const { as, put, read, clear } = useRules('money');
const ID = 'booking_r1';
const FUND = 'w1_trx-1';

/** Starts from an empty database, so a loop never meets its own ledger entry. */
async function start(b, w, extra = {}) {
  await clear();
  await put({
    'workers/w1': { status: 'approved', feeStatus: 'unpaid' },
    'wallets/w1': w, [`bookings/${ID}`]: b,
    'requests/r1': request({ status: requestStatusFor(b.status) }),
    'offers/r1_w1': { requestId: 'r1', workerId: 'w1', price: b.agreedPrice, status: 'accepted' }, ...extra,
  });
  return { b, w };
}
const balance = async () => {
  const w = await read('wallets/w1');
  return [w.availablePaisa, w.reservedPaisa];
};

test('accept: reserves the exact commission', async () => {
  const s = await start(booking(), wallet('w1', 100000));
  await assertSucceeds(acceptBooking(as('w1'), s));
  assert.deepEqual(await balance(), [95000, 5000]);
});

test('accept: commission matches the shared values', async () => {
  const cases = JSON.parse(readFileSync(
    new URL('../test-vectors/commission.json', import.meta.url), 'utf8')).cases;
  for (const c of cases) {
    const b = booking({ price: c.pricePkr, bps: c.bps });
    b.commissionPaisa = c.commissionPaisa;
    const s = await start(b, wallet('w1', 100000),
      { 'settings/system': { commissionBps: c.bps } });
    await assertSucceeds(acceptBooking(as('w1'), s));
    const wrong = { ...b, commissionPaisa: c.commissionPaisa + 1 };
    await start(b, s.w, { 'settings/system': { commissionBps: c.bps } });
    await assertFails(acceptBooking(as('w1'), { b: wrong, w: s.w }));
  }
});

test('accept: allowed down to minus Rs 250, refused below', async () => {
  let s = await start(booking(), wallet('w1', -20000));
  await assertSucceeds(acceptBooking(as('w1'), s));
  assert.deepEqual(await balance(), [-25000, 5000]);
  s = await start(booking(), wallet('w1', -20001));
  await assertFails(acceptBooking(as('w1'), s));
  assert.deepEqual(await balance(), [-20001, 0]);
});

test('accept: a repeat is refused and changes nothing', async () => {
  const s = await start(booking(), wallet('w1', 100000));
  await assertSucceeds(acceptBooking(as('w1'), s));
  await assertFails(acceptBooking(as('w1'), { b: s.b, w: wallet('w1', 95000, 5000) }));
  assert.deepEqual(await balance(), [95000, 5000]);
});

test('complete: deducts the reserve once', async () => {
  const s = await start(booking({ status: 'in_progress' }), wallet('w1', 95000, 5000));
  await assertSucceeds(completeBooking(as('w1'), s));
  assert.deepEqual(await balance(), [95000, 0]);
  await assertFails(completeBooking(as('w1'), { b: s.b, w: wallet('w1', 95000, 5000) }));
});

test('cancel after acceptance: either party releases the reserve', async () => {
  for (const actor of ['c1', 'w1']) {
    const s = await start(booking({ status: 'booked' }), wallet('w1', 95000, 5000));
    await assertSucceeds(cancelBooking(as(actor), { ...s, actor }));
    assert.deepEqual(await balance(), [100000, 0]);
  }
});

test('admin cancel: allowed by direct write for both roles', async () => {
  for (const claims of [superAdmin, bookingsAdmin]) {
    for (const status of ['awaiting_acceptance', 'booked', 'on_the_way', 'in_progress']) {
      const b = booking({ status });
      const w = b.commissionState === 'reserved' ? wallet('w1', 95000, 5000) : wallet('w1', 100000);
      const s = await start(b, w);
      await assertSucceeds(adminBooking(as('a1', claims), { ...s, actor: 'a1', action: 'cancel' }));
      assert.deepEqual(await balance(), [100000, 0]);
    }
  }
});

test('force-complete by direct write is refused: the function does it', async () => {
  for (const claims of [superAdmin, bookingsAdmin]) {
    const s = await start(booking({ status: 'in_progress' }), wallet('w1', 95000, 5000));
    await assertFails(forceComplete(as('a1', claims), { ...s, actor: 'a1' }));
    assert.deepEqual(await balance(), [95000, 5000]);
  }
});

test('top-up: a payments administrator credits it once', async () => {
  const req = topUp(20000);
  const s = await start(booking(), wallet('w1', 1000), { [`walletFundingRequests/${FUND}`]: req });
  const db = as('p1', paymentsAdmin);
  await assertSucceeds(approveTopUp(db, { req, w: s.w, actor: 'p1' }));
  assert.deepEqual(await balance(), [21000, 0]);
  await assertFails(approveTopUp(db, { req, w: wallet('w1', 21000), actor: 'p1' }));
  assert.deepEqual(await balance(), [21000, 0]);
});

test('top-up clearing a negative balance leaves the fee unpaid', async () => {
  for (const claims of [superAdmin, paymentsAdmin]) {
    const req = topUp(20000);
    const s = await start(booking(), wallet('w1', -20000), { [`walletFundingRequests/${FUND}`]: req });
    await assertSucceeds(approveTopUp(as('p1', claims), { req, w: s.w, actor: 'p1' }));
    assert.deepEqual(await balance(), [0, 0]);
    assert.equal((await read('workers/w1')).feeStatus, 'unpaid');
    assert.equal(await read('walletTransactions/regfee_w1'), undefined);
  }
});

test('top-up can never mark the registration fee paid', async () => {
  for (const claims of [superAdmin, paymentsAdmin]) {
    const req = topUp(20000);
    const s = await start(booking(), wallet('w1', -20000), { [`walletFundingRequests/${FUND}`]: req });
    await assertFails(approveTopUp(as('p1', claims), { req, w: s.w, actor: 'p1', markFee: true }));
    assert.deepEqual(await balance(), [-20000, 0]);
  }
});

test('top-up: own request refused; rejection needs a reason and credits nothing', async () => {
  const req = topUp(20000);
  const s = await start(booking(), wallet('w1', 0), { [`walletFundingRequests/${FUND}`]: req });
  await assertFails(approveTopUp(as('w1', paymentsAdmin), { req, w: s.w, actor: 'w1' }));
  await assertFails(rejectTopUp(as('p1', paymentsAdmin), { req, actor: 'p1', reason: '' }));
  await assertSucceeds(rejectTopUp(as('p1', paymentsAdmin), { req, actor: 'p1' }));
  assert.deepEqual(await balance(), [0, 0]);
});

test('a professional cannot edit a wallet or any ledger entry', async () => {
  await start(booking(), wallet('w1', 1000), {
    'walletTransactions/t1': { workerId: 'w1', type: 'bank_topup', amountPaisa: 1000 },
  });
  const db = as('w1');
  await assertFails(updateDoc(doc(db, 'wallets/w1'), { availablePaisa: 999999 }));
  await assertFails(updateDoc(doc(db, 'walletTransactions/t1'), { amountPaisa: 1 }));
  await assertFails(deleteDoc(doc(db, 'walletTransactions/t1')));
  await assertFails(setDoc(doc(db, 'walletTransactions/t2'),
    { workerId: 'w1', type: 'bank_topup', amountPaisa: 1000 }));
});
