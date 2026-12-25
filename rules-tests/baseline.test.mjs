// Behaviour R0 must not break (docs/R0_IMPLEMENTATION_PLAN.md, Task 10).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  collection, doc, getDoc, getDocs, query, setDoc, updateDoc, where,
  serverTimestamp, Timestamp,
} from 'firebase/firestore';
import {
  useRules, assertSucceeds, assertFails, audited, paymentsAdmin, bookingsAdmin,
  wallet, booking, request, topUp, hoursFromNow, acceptBooking, completeBooking,
  cancelBooking, approveTopUp,
} from './helpers.mjs';

const { as, put, read, seed } = useRules('baseline');
const ID = 'booking_r1';

/** Adds up the ledger of w1 as [available, reserved]. */
async function ledgerTotal() {
  const effect = {
    commission_reserve: [-1, 1], commission_release: [1, -1],
    commission_deduction: [0, -1], bank_topup: [1, 0], earnings_record: [0, 0],
  };
  const total = [0, 0];
  await seed(async (db) => {
    for (const d of (await getDocs(collection(db, 'walletTransactions'))).docs) {
      const { type, amountPaisa } = d.data();
      total[0] += effect[type][0] * amountPaisa;
      total[1] += effect[type][1] * amountPaisa;
    }
  });
  return total;
}
const balances = async () => {
  const { availablePaisa, reservedPaisa } = await read('wallets/w1');
  return { availablePaisa, reservedPaisa };
};

test('FR-PRO-030, FR-PRO-031: the wallet always equals its ledger', async () => {
  const check = async (available, reserved) => {
    const b = await balances();
    assert.deepEqual([b.availablePaisa, b.reservedPaisa], [available, reserved]);
    assert.deepEqual(await ledgerTotal(), [available, reserved]);
  };
  const req = topUp(20000);
  const first = booking();
  const second = booking({ price: 333, requestId: 'r2', offerId: 'r2_w1' });
  await put({
    'workers/w1': { status: 'approved' }, 'wallets/w1': wallet('w1', 0),
    'walletFundingRequests/w1_trx-1': req,
    [`bookings/${ID}`]: first, 'bookings/booking_r2': second,
    'requests/r1': request(), 'requests/r2': request({ bookingId: 'booking_r2' }),
    'offers/r2_w1': { requestId: 'r2', workerId: 'w1', price: 333, status: 'accepted' },
  });
  await check(0, 0); // a pending top-up changes nothing
  await assertSucceeds(approveTopUp(as('p1', paymentsAdmin), { req, w: await balances(), actor: 'p1' }));
  await check(20000, 0);
  await assertSucceeds(acceptBooking(as('w1'), { b: first, w: await balances() }));
  await assertSucceeds(acceptBooking(as('w1'), { id: 'booking_r2', b: second, w: await balances() }));
  await check(13335, 6665);
  await put({ [`bookings/${ID}`]: { ...await read(`bookings/${ID}`), status: 'in_progress' } });
  await assertSucceeds(completeBooking(as('w1'), { b: first, w: await balances() }));
  await check(13335, 1665);
  await assertSucceeds(cancelBooking(as('c1'), { id: 'booking_r2', b: { ...second, status: 'booked' }, w: await balances(), actor: 'c1' }));
  await check(15000, 0);
});

test('FR-PRO-002: a draft profile is still there in the next session', async () => {
  const draft = {
    status: 'draft', displayName: 'Worker', mainTrade: 'Electrician',
    categories: ['Electrician'], feeStatus: 'unpaid', ratingAvg: 0,
    reviewCount: 0, createdAt: serverTimestamp(),
  };
  await assertSucceeds(setDoc(doc(as('w1'), 'workers/w1'), draft));
  await assertSucceeds(updateDoc(doc(as('w1'), 'workers/w1'), { bio: 'Ten years of home wiring' }));
  const next = await assertSucceeds(getDoc(doc(as('w1'), 'workers/w1')));
  assert.equal(next.data().bio, 'Ten years of home wiring');
  assert.equal(next.data().status, 'draft');
  await assertFails(updateDoc(doc(as('w1'), 'workers/w1'), { status: 'approved' }));
});

test('FR-CUS-005, FR-ADM-010: switching a category off leaves old bookings open', async () => {
  await put({
    'categories/electrician': { name: 'Electrician', active: true, sortOrder: 1 },
    'categories/painter': { name: 'Painter', active: true, sortOrder: 2 },
    [`bookings/${ID}`]: booking({ status: 'booked' }),
  });
  const list = async () => (await getDocs(query(collection(as('c1'), 'categories'),
    where('active', '==', true)))).docs.map((d) => d.data().name).sort();
  const staff = as('k1', { adminRole: 'operations', adminModules: ['categories'] });
  assert.deepEqual(await list(), ['Electrician', 'Painter']);
  await assertSucceeds(audited(staff, 'categories/electrician', { active: false }, { action: 'category_toggle', actor: 'k1' }));
  assert.deepEqual(await list(), ['Painter']);
  await assertSucceeds(getDoc(doc(as('c1'), `bookings/${ID}`)));
  await assertSucceeds(audited(staff, 'categories/electrician', { active: true }, { action: 'category_toggle', actor: 'k1' }));
  assert.deepEqual(await list(), ['Electrician', 'Painter']);
});

test('FR-SYS-005: nobody can accept, review or read through their own request', async () => {
  // A booking where the customer is also the professional.
  const own = booking({ customerId: 'w1' });
  await put({
    'workers/w1': { status: 'approved' },
    'requests/r1': {
      customerId: 'w1', category: 'Electrician', status: 'open',
      notifiedWorkerIds: [], expiresAt: hoursFromNow(5),
    },
    'offers/r1_w1': { requestId: 'r1', workerId: 'w1', price: 1000, status: 'pending' },
  });
  await assertFails(setDoc(doc(as('w1'), `bookings/${ID}`), { ...own, createdAt: serverTimestamp() }));
  await put({ [`bookings/${ID}`]: { ...booking({ status: 'completed' }), commissionState: 'deducted' } });
  await assertFails(setDoc(doc(as('w1'), `reviews/review_${ID}`), {
    bookingId: ID, workerId: 'w1', customerId: 'w1', customerName: 'Worker',
    rating: 5, text: 'great', hidden: false, createdAt: serverTimestamp(),
  }));
});

test('FR-ADM-033: maintenance stops new messages for users', async () => {
  const chat = {
    bookingId: ID, customerId: 'c1', workerId: 'w1', participants: ['c1', 'w1'],
    participantIds: ['c1', 'w1'], createdAt: Timestamp.now(),
  };
  const send = (n) => setDoc(doc(as('c1'), `chats/c1_w1/messages/m${n}`), {
    senderId: 'c1', type: 'text', text: 'Hello', createdAt: serverTimestamp(),
  });
  await put({
    [`bookings/${ID}`]: booking({ status: 'booked' }), 'chats/c1_w1': chat,
    'workers/w1': { status: 'approved' },
  });
  await assertSucceeds(send(1));
  await put({ 'settings/system': { maintenanceMode: true } });
  await assertFails(send(2));
  await assertSucceeds(getDoc(doc(as('b1', bookingsAdmin), `bookings/${ID}`)));
});
