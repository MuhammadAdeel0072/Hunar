// A request, its booking attempts and its quotations change together
// (SRS 11.16 and 11.17; FR-SYS-014 to 018, FR-CUS-023 to 025, 033, 034).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  doc, setDoc, updateDoc, runTransaction, writeBatch, serverTimestamp, Timestamp,
} from 'firebase/firestore';
import {
  useRules, assertSucceeds, assertFails, wallet, booking, request, hoursFromNow,
} from './helpers.mjs';

const { as, put, read, clear } = useRules('lifecycle');
const { cases } = JSON.parse(readFileSync(
  new URL('../test-vectors/lifecycle.json', import.meta.url), 'utf8'));
const UID = { customer: 'c1', professional: 'w1' };
const real = (m) => Object.fromEntries(Object.entries(m)
  .map(([k, v]) => [k, v === '$now' ? serverTimestamp() : v]));
const quote = (workerId, rest = {}) => ({
  requestId: 'r1', workerId, workerName: 'Worker', category: 'Electrician', price: 1000,
  etaMinutes: null, message: '', status: 'pending', createdAt: Timestamp.now(), ...rest,
});
const worker = { status: 'approved', mainTrade: 'Electrician', categories: ['Electrician'] };

const MONEY = {
  booked: ['commission_reserve', 'reserved', -1, 1],
  completed: ['commission_deduction', 'deducted', 0, -1],
  cancelled: ['commission_release', 'released', 1, -1],
};

/** Commits a case as the app does; `change` can spoil one of the writes. */
function apply(db, c, b, w, change = {}) {
  const uid = UID[c.actor];
  const id = 'booking_r1';
  const writes = { ...c.writes, ...change };
  const batch = writeBatch(db);
  const money = c.to === 'cancelled' && c.booking === 'awaiting_acceptance' ? null : MONEY[c.to];
  const amount = b.commissionPaisa;
  if (money) {
    const [type, , a, r] = money;
    batch.set(doc(db, 'wallets/w1'), {
      workerId: 'w1', availablePaisa: w.availablePaisa + a * amount,
      reservedPaisa: w.reservedPaisa + r * amount, currency: 'PKR',
      lastOp: type, lastOpRef: id, updatedAt: serverTimestamp(),
    }, { merge: true });
    const entry = {
      workerId: 'w1', currency: 'PKR', status: 'completed', reference: id,
      bookingId: id, actorId: uid, createdAt: serverTimestamp(),
    };
    batch.set(doc(db, `walletTransactions/${id}_${type}`), {
      ...entry, type, amountPaisa: amount, commissionBps: b.commissionBps, agreedPricePkr: b.agreedPrice,
    });
    if (c.to === 'completed') {
      batch.set(doc(db, `walletTransactions/${id}_earnings_record`),
        { ...entry, type: 'earnings_record', amountPaisa: b.agreedPrice * 100 });
    }
  }
  batch.update(doc(db, `bookings/${id}`), {
    ...real(writes.booking),
    ...(money ? { commissionState: money[1] } : {}),
    ...(c.to === 'booked' ? { commissionPaisa: amount, commissionBps: b.commissionBps } : {}),
    ...(c.to === 'disputed' ? { commissionState: 'deducted_frozen' } : {}),
  });
  if (c.to === 'disputed') {
    batch.set(doc(db, `disputes/dispute_${id}`), {
      bookingId: id, customerId: 'c1', workerId: 'w1', reason: c.reason,
      status: 'open', commissionState: 'deducted_frozen', createdAt: serverTimestamp(),
    });
  }
  if (writes.request) batch.update(doc(db, 'requests/r1'), real(writes.request));
  if (writes.offer) batch.update(doc(db, 'offers/r1_w1'), { status: writes.offer });
  return batch.commit();
}

async function start(c) {
  await clear();
  const reserved = !['awaiting_acceptance', 'completed'].includes(c.booking);
  const b = booking({
    status: c.booking,
    ...(c.booking === 'completed' ? { commissionState: 'deducted', completedAt: Timestamp.now() } : {}),
  });
  const w = wallet('w1', 100000, reserved ? b.commissionPaisa : 0);
  await put({
    'workers/w1': worker, 'wallets/w1': w, 'bookings/booking_r1': b,
    'requests/r1': request(c.request), 'offers/r1_w1': quote('w1', { status: 'accepted' }),
    'offers/r1_w2': quote('w2'),
  });
  return [b, w];
}

for (const c of cases) {
  test(`${c.name}: booking, request and quotation change together`, async () => {
    let [b, w] = await start(c);
    await assertSucceeds(apply(as(UID[c.actor]), c, b, w));
    const after = await read('requests/r1');
    assert.equal(after.status, c.writes.request?.status ?? c.request.status);
    assert.equal(after.round, c.writes.request?.round ?? c.request.round);

    if (c.writes.request) {
      // Without the request, or with another status, nothing changes.
      for (const change of [
        { request: null },
        { request: { ...c.writes.request, status: 'open' } },
      ]) {
        [b, w] = await start(c);
        await assertFails(apply(as(UID[c.actor]), c, b, w, change));
        assert.equal((await read('bookings/booking_r1')).status, c.booking);
      }
    }
    // The other party and a stranger cannot make this change.
    for (const uid of [c.actor === 'customer' ? 'w1' : 'c1', 'x1']) {
      if (c.to === 'cancelled' && c.booking !== 'awaiting_acceptance' && uid !== 'x1') continue;
      [b, w] = await start(c);
      await assertFails(apply(as(uid), c, b, w));
    }
  });
}

test('decline and cancel need a reason', async () => {
  for (const c of cases.filter((x) => ['declined', 'cancelled'].includes(x.to))) {
    const key = c.to === 'declined' ? 'declineReason' : 'cancelReason';
    const [b, w] = await start(c);
    const { [key]: _, ...without } = c.writes.booking;
    await assertFails(apply(as(UID[c.actor]), c, b, w, { booking: without }));
    await assertFails(apply(as(UID[c.actor]), c, b, w, { booking: { ...without, [key]: '  ' } }));
  }
});

test('a transition outside the table is refused', async () => {
  const allowed = new Set(cases.map((c) => `${c.actor} ${c.booking} ${c.to}`)
    .concat(['professional booked cancelled', 'customer on_the_way cancelled']));
  const states = ['awaiting_acceptance', 'booked', 'on_the_way', 'in_progress', 'completed',
    'disputed', 'cancelled', 'declined'];
  for (const from of states) {
    await put({
      'workers/w1': worker, 'requests/r1': request({ status: 'booked' }),
      'bookings/booking_r1': booking({ status: from, commissionState: 'none' }),
    });
    for (const actor of ['customer', 'professional']) {
      for (const to of states) {
        if (from === to || allowed.has(`${actor} ${from} ${to}`)) continue;
        await assertFails(updateDoc(doc(as(UID[actor]), 'bookings/booking_r1'),
          { status: to, statusUpdatedAt: serverTimestamp() }));
      }
    }
  }
});

/** The customer selects a quotation, as the app does. */
function select(db, { workerId = 'w1', attempt = 1, price = 1000, book = {}, req = {} } = {}) {
  const id = attempt === 1 ? 'booking_r1' : `booking_r1_${attempt}`;
  return runTransaction(db, async (tx) => {
    tx.set(doc(db, `bookings/${id}`), {
      ...booking({ price, workerId, offerId: `r1_${workerId}` }),
      attempt, createdAt: serverTimestamp(), ...book,
    });
    tx.update(doc(db, 'requests/r1'), {
      status: 'awaiting_professional', statusUpdatedAt: serverTimestamp(),
      bookingId: id, attempt, assignedWorkerId: workerId, ...req,
    });
    tx.update(doc(db, `offers/r1_${workerId}`), { status: 'accepted' });
  });
}
const open = (rest = {}) => ({
  'workers/w1': worker, 'workers/w2': worker, 'requests/r1': request({ status: 'open' }),
  'offers/r1_w1': quote('w1'), 'offers/r1_w2': quote('w2'), ...rest,
});
const declined = (rest = {}) => open({
  'requests/r1': request({ status: 'action_needed', declinedWorkerIds: ['w1'], ...rest }),
  'bookings/booking_r1': booking({ status: 'declined' }),
  'offers/r1_w1': quote('w1', { status: 'withdrawn' }),
});

test('selecting creates one booking and leaves other quotations on standby', async () => {
  await put(open());
  await assertSucceeds(select(as('c1')));
  assert.equal((await read('requests/r1')).status, 'awaiting_professional');
  assert.equal((await read('offers/r1_w2')).status, 'pending');
  // While that booking waits, a standby quotation cannot be selected.
  await assertFails(select(as('c1'), { workerId: 'w2', attempt: 2 }));
});

test('two selections at the same moment make one booking', async () => {
  await put(open());
  const results = await Promise.allSettled([
    select(as('c1')), select(as('c1'), { workerId: 'w2' }),
  ]);
  assert.equal(results.filter((r) => r.status === 'fulfilled').length, 1);
});

test('selection is refused with a wrong attempt, price, status or owner', async () => {
  for (const [uid, change] of [
    ['c1', { attempt: 2 }], ['c1', { price: 900 }], ['x1', {}], ['w1', {}],
    ['c1', { req: { status: 'booked' } }], ['c1', { req: { status: 'open' } }],
    ['c1', { req: { assignedWorkerId: 'w2' } }],
    ['c1', { book: { status: 'booked' } }],
  ]) {
    await clear();
    await put(open());
    await assertFails(select(as(uid), change));
  }
  await clear();
  await put(open({ 'requests/r1': request({ status: 'open', expiresAt: hoursFromNow(-1) }) }));
  await assertFails(select(as('c1')));
});

test('after a decline a standby quotation starts a second attempt', async () => {
  await put(declined({ expiresAt: hoursFromNow(-1) }));
  await assertFails(select(as('c1'), { workerId: 'w2' })); // would replace attempt 1
  await assertSucceeds(select(as('c1'), { workerId: 'w2', attempt: 2 }));
  assert.equal((await read('bookings/booking_r1')).status, 'declined');
  assert.equal((await read('requests/r1')).bookingId, 'booking_r1_2');
});

test('a quotation from before a confirmed booking cannot be selected', async () => {
  await put(declined({ round: 2 }));
  await assertFails(select(as('c1'), { workerId: 'w2', attempt: 2 }));
  await put({ 'offers/r1_w2': quote('w2', { round: 2 }) });
  await assertSucceeds(select(as('c1'), { workerId: 'w2', attempt: 2 }));
});

test('an old request without an attempt number starts attempt 2', async () => {
  const { attempt: _, ...old } = request({ status: 'action_needed' });
  await put({ ...declined(), 'requests/r1': old });
  await assertSucceeds(select(as('c1'), { workerId: 'w2', attempt: 2 }));
});

const reopen = (rest = {}) => ({
  status: 'open', statusUpdatedAt: serverTimestamp(), reopenedAt: serverTimestamp(),
  expiresAt: hoursFromNow(24), extensionUsed: false, assignedWorkerId: null,
  notifiedWorkerIds: ['w2'], notifiedCount: 1, ...rest,
});

test('reopening keeps the request and leaves out who declined', async () => {
  await put(declined());
  const ref = doc(as('c1'), 'requests/r1');
  await assertFails(updateDoc(ref, reopen({ notifiedWorkerIds: ['w1', 'w2'], notifiedCount: 2 })));
  await assertFails(updateDoc(ref, reopen({ description: 'Something else' })));
  await assertFails(updateDoc(ref, reopen({ expiresAt: hoursFromNow(200) })));
  await assertFails(updateDoc(ref, reopen({ attempt: 0 })));
  await assertFails(updateDoc(doc(as('x1'), 'requests/r1'), reopen()));
  await assertSucceeds(updateDoc(ref, reopen()));
  const r = await read('requests/r1');
  assert.equal(r.description, 'The fan does not turn');
  // Who declined cannot join or quote again.
  await assertFails(updateDoc(doc(as('w1'), 'requests/r1'),
    { notifiedWorkerIds: ['w2', 'w1'], notifiedCount: 2 }));
  await assertFails(updateDoc(doc(as('w1'), 'offers/r1_w1'),
    { status: 'pending', counterPrice: null, counterAccepted: false }));
});

test('only a request that needs action can be reopened', async () => {
  for (const status of ['awaiting_professional', 'booked', 'completed', 'cancelled', 'disputed']) {
    await put(declined({ status }));
    await assertFails(updateDoc(doc(as('c1'), 'requests/r1'), reopen()));
  }
});

test('the customer can cancel a request that needs action', async () => {
  await put(declined());
  await assertSucceeds(updateDoc(doc(as('c1'), 'requests/r1'), { status: 'cancelled' }));
});

test('a request left as booked by an older app can be corrected', async () => {
  for (const [status, expected] of [
    ['completed', 'completed'], ['declined', 'action_needed'],
    ['cancelled', 'action_needed'], ['disputed', 'disputed'],
  ]) {
    await clear();
    await put(declined({ status: 'booked' }));
    await put({ 'bookings/booking_r1': booking({ status }) });
    const fix = (uid, s) => updateDoc(doc(as(uid), 'requests/r1'),
      { status: s, statusUpdatedAt: serverTimestamp() });
    await assertFails(fix('c1', 'open'));
    await assertFails(fix('x1', expected));
    await assertSucceeds(fix('c1', expected));
  }
});

test('not selected: closed only after the booking is confirmed, never the winner', async () => {
  const close = (id) => updateDoc(doc(as('c1'), `offers/${id}`), { status: 'not_selected' });
  await put(open({ 'requests/r1': request(), 'bookings/booking_r1': booking() }));
  await assertFails(close('r1_w2'));
  await put({ 'requests/r1': request({ status: 'booked' }) });
  await assertFails(close('r1_w1'));
  await assertSucceeds(close('r1_w2'));
});

test('a new time needs the other party and stops once work has started', async () => {
  const later = hoursFromNow(48);
  const propose = (uid) => updateDoc(doc(as(uid), 'bookings/booking_r1'),
    { proposedScheduledAt: later, proposedBy: uid });
  const accept = (uid) => updateDoc(doc(as(uid), 'bookings/booking_r1'),
    { scheduledAt: later, proposedScheduledAt: null, proposedBy: null });
  await put({ 'bookings/booking_r1': booking({ status: 'booked' }) });
  await assertSucceeds(propose('c1'));
  assert.equal((await read('bookings/booking_r1')).scheduledAt, null);
  await assertFails(accept('c1'));
  await assertSucceeds(accept('w1'));
  for (const status of ['on_the_way', 'in_progress', 'completed', 'cancelled']) {
    await put({ 'bookings/booking_r1': booking({ status, proposedScheduledAt: later, proposedBy: 'c1' }) });
    await assertFails(accept('w1'));
    await assertFails(propose('w1'));
  }
  // A proposed time that has passed cannot be accepted.
  const past = hoursFromNow(-1);
  await put({ 'bookings/booking_r1': booking({ status: 'booked', proposedScheduledAt: past, proposedBy: 'c1' }) });
  await assertFails(updateDoc(doc(as('w1'), 'bookings/booking_r1'),
    { scheduledAt: past, proposedScheduledAt: null, proposedBy: null }));
});

test('chat: standby may talk, a professional who was not selected may not', async () => {
  const chat = (workerId) => ({
    participants: ['c1', workerId], participantIds: ['c1', workerId],
    customerId: 'c1', workerId, requestId: 'r1', bookingId: '', blockedBy: [],
  });
  const say = (uid, chatId, n) => setDoc(doc(as(uid), `chats/${chatId}/messages/msg_${uid}_${n}`), {
    senderId: uid, type: 'text', text: 'Hello', reactions: {}, starredBy: [], deletedFor: [],
    deletedForEveryone: false, deliveredTo: [], readBy: [], forwarded: false,
    clientId: `${n}`, createdAt: serverTimestamp(),
  });
  await put(open({
    'requests/r1': request(), 'bookings/booking_r1': booking(),
    'offers/r1_w1': quote('w1', { status: 'accepted' }),
    'chats/c1_w1': chat('w1'), 'chats/c1_w2': chat('w2'),
  }));
  await assertSucceeds(say('w2', 'c1_w2', 1));
  await put({ 'requests/r1': request({ status: 'booked' }), 'bookings/booking_r1': booking({ status: 'booked' }) });
  await assertFails(say('w2', 'c1_w2', 2));
  await assertFails(say('c1', 'c1_w2', 1));
  await put({ 'chats/c1_w1': { ...chat('w1'), bookingId: 'booking_r1' } });
  await assertSucceeds(say('w1', 'c1_w1', 1));
  // A withdrawn selection returns to negotiation.
  await put({
    'requests/r1': request({ status: 'action_needed' }),
    'bookings/booking_r1': booking({ status: 'cancelled' }), 'offers/r1_w1': quote('w1'),
  });
  await assertSucceeds(say('w1', 'c1_w1', 2));
});
