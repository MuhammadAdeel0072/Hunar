// Where people live and work (FR-SYS-009, FR-SYS-010, FR-PRO-003,
// FR-PRO-021, NFR-PRI-003, NFR-PRI-008, AT-10).
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  doc, getDoc, setDoc, updateDoc, writeBatch, serverTimestamp, GeoPoint,
  Timestamp, deleteDoc, collection, getDocs, query, where,
} from 'firebase/firestore';
import {
  useRules, assertSucceeds, assertFails, hoursFromNow, bookingsAdmin,
  booking, requestStatusFor, newRequest, postRequest as post, exactPlace as exact, area,
} from './helpers.mjs';

const { as, put, read } = useRules('privacy');
const PLACE = 'requests/r1/private/location';
const worker = (rest = {}) => ({
  displayName: 'Worker', mainTrade: 'Electrician', categories: ['Electrician'],
  status: 'approved', available: true, radiusKm: 10,
  base: new GeoPoint(33.68, 73.05), ...rest,
});
const people = {
  'users/c1': { status: 'active', roles: ['customer'] },
  'users/w1': { status: 'active', roles: ['worker'] },
  'users/w2': { status: 'active', roles: ['worker'] },
  'workers/w1': worker(), 'workers/w2': worker(),
  'settings/system': { maintenanceMode: false },
};
const stored = (rest = {}) => ({
  ...newRequest(), createdAt: Timestamp.now(), ...rest,
});
const booked = (status, rest = {}) => ({
  ...people, [PLACE]: exact,
  'requests/r1': stored({
    status: requestStatusFor(status),
    bookingId: 'booking_r1', assignedWorkerId: 'w1', attempt: 1,
  }),
  'bookings/booking_r1': booking({ status, ...rest }),
});

test('publishing stores the address apart from the request', async () => {
  await put(people);
  await assertSucceeds(post(as('c1')));
  const shared = JSON.stringify(await read('requests/r1'));
  for (const secret of ['House 5', 'Blue gate', '33.70153']) {
    assert.ok(!shared.includes(secret), secret);
  }
});

test('publishing is refused when the public request says too much', async () => {
  await put(people);
  const db = as('c1');
  await assertFails(post(db, newRequest({ location: exact })));
  await assertFails(post(db, newRequest({ location: { areaLabel: 'G-9', address: 'House 5' } })));
  await assertFails(post(db, newRequest({ geo: exact.geo })));
  await assertFails(post(db, newRequest({ address: 'House 5' })));
  await assertFails(post(db, newRequest(), null));
});

test('publishing is refused when area and exact point do not match', async () => {
  await put(people);
  await assertFails(post(as('c1'), newRequest(),
    { ...exact, geo: new GeoPoint(31.52, 74.35) }));
});

test('a budget is optional but never zero or negative', async () => {
  await put(people);
  const db = as('c1');
  for (const proposedPrice of [0, -5, '100']) {
    await assertFails(post(db, newRequest({ proposedPrice })));
  }
  await assertSucceeds(post(db, newRequest({ proposedPrice: null })));
  await assertSucceeds(updateDoc(doc(db, 'requests/r1'),
    { proposedPrice: 900, updatedAt: serverTimestamp() }));
  await assertSucceeds(updateDoc(doc(db, 'requests/r1'),
    { proposedPrice: null, updatedAt: serverTimestamp() }));
  await assertFails(updateDoc(doc(db, 'requests/r1'), { proposedPrice: 0 }));
});

test('a schedule is as soon as possible or a future window', async () => {
  await put(people);
  const db = as('c1');
  const at = (from, to) => ({
    timing: 'scheduled', scheduledAt: hoursFromNow(from),
    scheduledUntil: to === null ? null : hoursFromNow(to),
  });
  for (const bad of [at(-2, 2), at(5, 4), at(5, null), at(5, 40),
    { timing: 'scheduled' }, { timing: 'soon' }, { ...at(5, 7), timing: 'asap' }]) {
    await assertFails(post(db, newRequest(bad)));
  }
  await assertSucceeds(post(db, newRequest(at(5, 7))));
  const edit = (data) => updateDoc(doc(db, 'requests/r1'), data);
  await assertFails(edit(at(-3, 1)));
  await assertSucceeds(edit(at(24, 27)));
  await assertSucceeds(edit({ timing: 'asap', scheduledAt: null, scheduledUntil: null }));
});

test('before confirmation only the customer and staff read the address', async () => {
  for (const seed of [
    { ...people, 'requests/r1': stored(), [PLACE]: exact },
    booked('awaiting_acceptance'),
  ]) {
    await put(seed);
    await assertSucceeds(getDoc(doc(as('c1'), PLACE)));
    await assertSucceeds(getDoc(doc(as('a1', bookingsAdmin), PLACE)));
    await assertFails(getDoc(doc(as('w1'), PLACE)));
    await assertFails(getDoc(doc(as('w2'), PLACE)));
    await assertFails(getDocs(collection(as('w1'), 'requests/r1/private')));
  }
  // The matched professional still reads the request; others do not.
  await assertSucceeds(getDoc(doc(as('w1'), 'requests/r1')));
  await assertFails(getDoc(doc(as('w2'), 'requests/r1')));
});

test('after confirmation only the selected professional reads it', async () => {
  for (const status of ['booked', 'on_the_way', 'in_progress', 'done_by_worker', 'disputed']) {
    await put(booked(status));
    await assertSucceeds(getDoc(doc(as('w1'), PLACE)));
    await assertFails(getDoc(doc(as('w2'), PLACE)));
  }
});

test('access ends with a cancellation, and 7 days after completion', async () => {
  const daysAgo = (d) => hoursFromNow(-24 * d);
  await put(booked('completed', { completedAt: daysAgo(6) }));
  await assertSucceeds(getDoc(doc(as('w1'), PLACE)));
  await put(booked('completed', { completedAt: daysAgo(8) }));
  await assertFails(getDoc(doc(as('w1'), PLACE)));
  await assertSucceeds(getDoc(doc(as('c1'), PLACE)));
  await put(booked('cancelled'));
  await assertFails(getDoc(doc(as('w1'), PLACE)));
});

test('the access period follows the setting', async () => {
  await put({
    ...booked('completed', { completedAt: hoursFromNow(-24 * 3) }),
    'settings/system': { maintenanceMode: false, addressAccessDays: 2 },
  });
  await assertFails(getDoc(doc(as('w1'), PLACE)));
});

test('a professional from an earlier attempt loses the address', async () => {
  await put({
    ...booked('booked'),
    'requests/r1': stored({
      status: 'booked', bookingId: 'booking_r1_2', assignedWorkerId: 'w2', attempt: 2,
    }),
    'bookings/booking_r1': booking({ status: 'cancelled' }),
    'bookings/booking_r1_2': booking({ status: 'booked', workerId: 'w2', offerId: 'r1_w2' }),
  });
  await assertFails(getDoc(doc(as('w1'), PLACE)));
  await assertSucceeds(getDoc(doc(as('w2'), PLACE)));
});

test('nobody rewrites a published address', async () => {
  await put(booked('booked'));
  for (const db of [as('c1'), as('w1'), as('a1', bookingsAdmin)]) {
    await assertFails(updateDoc(doc(db, PLACE), { address: 'House 9' }));
    await assertFails(deleteDoc(doc(db, PLACE)));
  }
});

test('a professional outside the service area cannot add themselves', async () => {
  const join = (uid) => updateDoc(doc(as(uid), 'requests/r1'),
    { notifiedWorkerIds: ['w1', uid], notifiedCount: 2 });
  await put({
    ...people, 'requests/r1': stored(), [PLACE]: exact,
    'workers/w2': worker({ base: new GeoPoint(31.52, 74.35) }),
    'workers/w3': worker(), 'users/w3': { status: 'active' },
  });
  await assertFails(join('w2'));
  await assertSucceeds(join('w3'));
});

const BASE = 'workers/w1/private/location';
test('an exact base point is private; the public one is rounded', async () => {
  await put(people);
  const db = as('w1');
  const save = (geo) => {
    const batch = writeBatch(db);
    batch.set(doc(db, BASE), { geo: exact.geo, updatedAt: serverTimestamp() });
    batch.update(doc(db, 'workers/w1'), { base: geo, areaLabel: 'G-9' });
    return batch.commit();
  };
  await assertFails(save(exact.geo));
  await assertSucceeds(save(area.geo));
  await assertSucceeds(getDoc(doc(db, BASE)));
  await assertSucceeds(getDoc(doc(as('a1', { adminRole: 'x', adminModules: ['approvals'] }), BASE)));
  await assertFails(getDoc(doc(as('c1'), BASE)));
  await assertFails(setDoc(doc(as('w2'), BASE), { geo: exact.geo, updatedAt: serverTimestamp() }));
});

test('an old exact base does not block other profile edits', async () => {
  await put({ ...people, 'workers/w1': worker({ base: exact.geo }) });
  await assertSucceeds(updateDoc(doc(as('w1'), 'workers/w1'), { bio: 'Ten years of work' }));
});

test('a profile without a base point cannot be submitted', async () => {
  const draft = worker({ status: 'draft', available: false });
  const submit = () => updateDoc(doc(as('w1'), 'workers/w1'), { status: 'under_review' });
  await put({ ...people, 'workers/w1': draft });
  await assertFails(submit());
  await put({ [BASE]: { geo: exact.geo, updatedAt: Timestamp.now() } });
  await assertSucceeds(submit());
});

test('which requests a professional passed on is private', async () => {
  await put(people);
  const path = 'workers/w1/private/requests';
  const db = as('w1');
  await assertSucceeds(setDoc(doc(db, path), { dismissed: ['r1'], quoted: [] }));
  await assertSucceeds(getDoc(doc(db, path)));
  await assertFails(setDoc(doc(db, path), { dismissed: 'r1' }));
  await assertFails(getDoc(doc(as('c1'), path)));
  await assertFails(updateDoc(doc(db, 'workers/w1'), { declinedRequestIds: ['r1'] }));
});

test('customers find approved professionals without private records', async () => {
  await put({ ...people, [BASE]: { geo: exact.geo, updatedAt: Timestamp.now() } });
  const found = await assertSucceeds(getDocs(query(
    collection(as('c1'), 'workers'), where('status', '==', 'approved'))));
  assert.equal(found.size, 2);
});
