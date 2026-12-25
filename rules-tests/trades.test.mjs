// Identity and trade approval (FR-PRO-004, 007 to 011, FR-ADM-004 to 007,
// FR-SYS-007, FR-SYS-040, NFR-SEC-010, AT-06, AT-28, AT-36).
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  doc, getDoc, setDoc, updateDoc, writeBatch, serverTimestamp, Timestamp,
  deleteField, arrayUnion, increment, collection, getDocs, query, where,
} from 'firebase/firestore';
import {
  useRules, assertSucceeds, assertFails, approvalsAdmin, bookingsAdmin,
  auditIn, audited, request, booking, hoursFromNow,
} from './helpers.mjs';

const { as, anonymous, put, read } = useRules('trades');
const vectors = JSON.parse(readFileSync(new URL('../test-vectors/trade_checks.json', import.meta.url), 'utf8'));
const checkedOn = Timestamp.fromMillis(Date.now() - 86400e3);

const worker = (rest = {}) => ({
  displayName: 'Worker', status: 'approved', available: true, mainTrade: 'Painter',
  categories: ['Painter', 'Electrician'], approvedTrades: ['Painter'],
  feeStatus: 'unpaid', ...rest,
});
const submitted = (rest = {}) => ({
  workerId: 'w1', categoryId: 'electrician', trade: 'Electrician', status: 'submitted',
  evidence: { references: 'Two people who know my work' }, submittedAt: Timestamp.now(), ...rest,
});
const APP = 'tradeApplications/w1_electrician';
const ID = 'workers/w1/private/identity';
const passed = { decision: 'passed', method: 'in_person', checkedOn, reason: '', decidedBy: 'a9', decidedAt: Timestamp.now(), history: [] };
const base = {
  'users/w1': { status: 'active', roles: ['worker'] }, 'users/c1': { status: 'active', roles: ['customer'] },
  'settings/system': { maintenanceMode: false },
  'categories/electrician': { name: 'Electrician', active: true, riskLevel: 'high' },
  'categories/painter': { name: 'Painter', active: true, riskLevel: 'standard' },
  'categories/closed': { name: 'Closed', active: false },
  'workers/w1': worker(), [ID]: passed,
};

const apply = (db, rest = {}, id = 'w1_electrician') =>
  setDoc(doc(db, `tradeApplications/${id}`), submitted({ submittedAt: serverTimestamp(), ...rest }));

/** Staff decide one trade, as decideTrade() does in the app. */
async function decide(db, status, {
  actor = 'a1', checks = vectors.required.high, exception = '', reason = status === 'approved' ? '' : 'Reason shown',
  validUntil, app = {}, wk = {}, skipWorker = false, audit = true, change = status !== 'rejected',
} = {}) {
  const before = await read(APP);
  const w = await read('workers/w1');
  const old = w.approvedTrades ?? [w.mainTrade];
  const batch = writeBatch(db);
  const lastAudit = audit
    ? auditIn(batch, db, { target: APP, action: `trade_${status}`, actor, ...(reason ? { reason } : {}) }) : 'missing';
  batch.update(doc(db, APP), {
    status, decision: status, checks, exception, reason, assessor: 'Hunar office', checkedOn,
    ...(validUntil ? { validUntil } : {}),
    decidedBy: actor, decidedAt: serverTimestamp(), lastAudit,
    history: before.decision ? [...(before.history ?? []), {
      decision: before.decision, reason: before.reason ?? '', checks: before.checks ?? [],
      decidedBy: before.decidedBy, decidedAt: before.decidedAt,
    }] : (before.history ?? []),
    ...app,
  });
  if (change && !skipWorker) {
    const all = { ...(w.tradeChecks ?? {}) };
    delete all.Electrician;
    if (status === 'approved') all.Electrician = { checks, checkedOn, ...(validUntil ? { validUntil } : {}) };
    batch.update(doc(db, 'workers/w1'), {
      approvedTrades: status === 'approved' ? [...new Set([...old, 'Electrician'])] : old.filter((t) => t !== 'Electrician'),
      tradeChecks: all, lastTradeApplication: 'w1_electrician', updatedAt: serverTimestamp(), ...wk,
    });
  }
  return batch.commit();
}

const quote = (db, category = 'Electrician') => setDoc(doc(db, 'offers/r1_w1'), {
  requestId: 'r1', workerId: 'w1', workerName: 'Worker', category, price: 900,
  status: 'pending', createdAt: serverTimestamp(), round: 1,
});

test('each trade is its own application for an active category', async () => {
  await put({ ...base });
  const db = as('w1');
  await assertSucceeds(apply(db));
  await assertSucceeds(apply(db, { categoryId: 'painter', trade: 'Painter' }, 'w1_painter'));
  await assertFails(apply(db, { categoryId: 'closed', trade: 'Closed' }, 'w1_closed'));
  await assertFails(apply(db, { trade: 'Painter' }));
  await assertFails(apply(db, { status: 'approved' }));
  await assertFails(apply(db, { decision: 'approved' }));
  await assertFails(apply(db, { evidence: {} }));
  await assertFails(apply(as('w2')));
});

test('evidence holds text only, never an image field', async () => {
  await put(base);
  for (const field of ['cnicImage', 'photoData', 'documentUrl']) {
    await assertFails(apply(as('w1'), { evidence: { references: 'Two people who know me', [field]: 'data:image/jpeg;base64,AAAA' } }));
    await assertFails(apply(as('w1'), { [field]: 'https://example.com/cnic.jpg' }));
  }
});

test('only the owner and verification staff read an application', async () => {
  await put({ ...base, [APP]: submitted() });
  await assertSucceeds(getDoc(doc(as('w1'), APP)));
  await assertSucceeds(getDocs(query(collection(as('w1'), 'tradeApplications'), where('workerId', '==', 'w1'))));
  await assertSucceeds(getDoc(doc(as('a1', approvalsAdmin), APP)));
  for (const db of [as('c1'), as('w2'), as('a2', bookingsAdmin), anonymous()]) await assertFails(getDoc(doc(db, APP)));
});

test('a pending trade gives no right to quote, join or be selected (AT-28)', async () => {
  await put({
    ...base, [APP]: submitted(),
    'requests/r1': request({ status: 'open', notifiedWorkerIds: ['w1'], notifiedCount: 1 }),
    'requests/r2': request({ status: 'open', notifiedWorkerIds: [], notifiedCount: 0 }),
  });
  await assertFails(quote(as('w1')));
  await assertFails(updateDoc(doc(as('w1'), 'requests/r2'), { notifiedWorkerIds: arrayUnion('w1'), notifiedCount: increment(1) }));
  await assertSucceeds(decide(as('a1', approvalsAdmin), 'approved'));
  await assertSucceeds(quote(as('w1')));
  await assertSucceeds(updateDoc(doc(as('w1'), 'requests/r2'), { notifiedWorkerIds: arrayUnion('w1'), notifiedCount: increment(1) }));
});

test('an unavailable professional cannot join a request (FR-PRO-011)', async () => {
  await put({
    ...base, 'workers/w1': worker({ approvedTrades: ['Electrician'], available: false }),
    'requests/r2': request({ status: 'open', notifiedWorkerIds: [], notifiedCount: 0 }),
  });
  await assertFails(updateDoc(doc(as('w1'), 'requests/r2'), { notifiedWorkerIds: arrayUnion('w1'), notifiedCount: increment(1) }));
});

test('before migration only the main trade counts (decision D2)', async () => {
  const { approvedTrades, ...legacy } = worker();
  await put({ ...base, 'workers/w1': legacy, 'requests/r1': request({ status: 'open' }) });
  await assertFails(quote(as('w1')));
  await assertFails(updateDoc(doc(as('w1'), 'workers/w1'), { mainTrade: 'Electrician' }));
  await put({ 'requests/r1': request({ status: 'open', category: 'Painter' }) });
  await assertSucceeds(quote(as('w1'), 'Painter'));
});

test('a professional cannot approve a trade or an identity for themselves', async () => {
  await put({ ...base, [APP]: submitted() });
  const db = as('w1');
  await assertFails(updateDoc(doc(db, 'workers/w1'), { approvedTrades: ['Painter', 'Electrician'] }));
  await assertFails(updateDoc(doc(db, 'workers/w1'), { tradeChecks: { Electrician: { checks: ['references'] } } }));
  await assertFails(updateDoc(doc(db, 'workers/w1'), { identityCheck: { method: 'in_person', checkedOn } }));
  await assertFails(updateDoc(doc(db, 'workers/w1'), { lastAudit: 'x' }));
  await assertFails(updateDoc(doc(db, 'workers/w1'), { mainTrade: 'Electrician' }));
  await assertFails(updateDoc(doc(db, APP), { status: 'approved' }));
  await assertFails(setDoc(doc(db, ID), passed));
  // Even as an administrator, never their own case.
  await assertFails(decide(as('w1', approvalsAdmin), 'approved', { actor: 'w1' }));
  await assertFails(setDoc(doc(as('w3'), 'workers/w3'), {
    status: 'draft', displayName: 'New', approvedTrades: ['Electrician'],
  }));
});

test('approval needs the checks of the risk level or a logged exception', async () => {
  for (const [level, required] of Object.entries(vectors.required)) {
    await put({ ...base, [APP]: submitted(), 'categories/electrician': { name: 'Electrician', active: true, riskLevel: level } });
    const db = as('a1', approvalsAdmin);
    for (const missing of required) {
      await assertFails(decide(db, 'approved', { checks: required.filter((c) => c !== missing) }));
    }
    await assertSucceeds(decide(db, 'approved', { checks: required }));
  }
  await put({ ...base, [APP]: submitted() });
  await assertFails(decide(as('a1', approvalsAdmin), 'approved', { checks: ['invented'], exception: 'Known to staff' }));
  await assertSucceeds(decide(as('a1', approvalsAdmin), 'approved', { checks: ['references'], exception: 'Known to staff for years' }));
});

test('a category without a risk level needs the checks of the highest', async () => {
  await put({ ...base, [APP]: submitted(), 'categories/electrician': { name: 'Electrician', active: true } });
  await assertFails(decide(as('a1', approvalsAdmin), 'approved', { checks: vectors.required.medium }));
  await assertSucceeds(decide(as('a1', approvalsAdmin), 'approved', { checks: vectors.required.high }));
});

test('a trade cannot be approved before identity and profile are', async () => {
  await put({ ...base, [APP]: submitted(), [ID]: { ...passed, decision: 'failed' } });
  await assertFails(decide(as('a1', approvalsAdmin), 'approved'));
  await put({ [ID]: passed, 'workers/w1': worker({ status: 'under_review' }) });
  await assertFails(decide(as('a1', approvalsAdmin), 'approved'));
});

test('a decision changes exactly one trade and is audited', async () => {
  await put({ ...base, [APP]: submitted() });
  const db = as('a1', approvalsAdmin);
  await assertFails(decide(db, 'approved', { audit: false }));
  await assertFails(decide(db, 'approved', { skipWorker: true }));
  await assertFails(decide(db, 'approved', { wk: { approvedTrades: ['Painter', 'Electrician', 'Plumber'] } }));
  await assertFails(decide(db, 'approved', { wk: { approvedTrades: ['Electrician'] } }));
  await assertFails(decide(db, 'approved', { wk: { ratingAvg: 5 } }));
  await assertFails(decide(db, 'approved', { app: { decidedBy: 'someone' } }));
  await assertFails(decide(as('a2', bookingsAdmin), 'approved', { actor: 'a2' }));
  await assertSucceeds(decide(db, 'approved'));
  const w = await read('workers/w1');
  assert.deepEqual(w.approvedTrades, ['Painter', 'Electrician']);
  assert.deepEqual(w.tradeChecks.Electrician.checks, vectors.required.high);
});

test('a rejection needs a reason; resubmitting keeps the earlier decision', async () => {
  await put({ ...base, [APP]: submitted() });
  const db = as('a1', approvalsAdmin);
  await assertFails(decide(db, 'rejected', { reason: '  ' }));
  await assertSucceeds(decide(db, 'rejected', { checks: [], reason: 'Certificate missing' }));
  const mine = doc(as('w1'), APP);
  await assertFails(updateDoc(mine, { status: 'submitted', submittedAt: serverTimestamp(), reason: '' }));
  await assertSucceeds(updateDoc(mine, {
    status: 'submitted', submittedAt: serverTimestamp(),
    evidence: { references: 'Two people who know my work', certificate: 'Number 123' },
  }));
  await assertFails(decide(db, 'approved', { app: { history: [] } }));
  await assertSucceeds(decide(db, 'approved'));
  const a = await read(APP);
  assert.deepEqual(a.history.map((h) => [h.decision, h.reason, h.decidedBy]), [['rejected', 'Certificate missing', 'a1']]);
});

test('one trade is suspended, the other keeps working (FR-ADM-004)', async () => {
  await put({
    ...base, [APP]: submitted({ status: 'approved', decision: 'approved', decidedBy: 'a9', decidedAt: Timestamp.now() }),
    'workers/w1': worker({ approvedTrades: ['Painter', 'Electrician'], tradeChecks: { Electrician: { checks: [], checkedOn } } }),
    'requests/r1': request({ status: 'open' }),
  });
  const db = as('a1', approvalsAdmin);
  await assertFails(decide(db, 'suspended', { reason: '' }));
  await assertSucceeds(decide(db, 'suspended', { reason: 'Unsafe wiring reported' }));
  assert.deepEqual((await read('workers/w1')).approvedTrades, ['Painter']);
  await assertFails(quote(as('w1')));
  // The professional cannot restore it, staff can.
  await assertFails(updateDoc(doc(as('w1'), APP), { status: 'submitted', submittedAt: serverTimestamp() }));
  await put({ 'requests/r1': request({ status: 'open', category: 'Painter' }) });
  await assertSucceeds(quote(as('w1'), 'Painter'));
  await assertSucceeds(decide(db, 'approved', { reason: 'Inspected again' }));
});

test('an approval that has expired gives no right to quote', async () => {
  const w = (validUntil) => worker({
    approvedTrades: ['Electrician'], tradeChecks: { Electrician: { checks: [], checkedOn, validUntil } },
  });
  await put({ ...base, 'requests/r1': request({ status: 'open' }), 'workers/w1': w(hoursFromNow(-1)) });
  await assertFails(quote(as('w1')));
  await put({ 'workers/w1': w(hoursFromNow(24)) });
  await assertSucceeds(quote(as('w1')));
});

/** Staff record the result of an identity check, as the app does. */
async function identity(db, decision, { actor = 'a1', reason = decision === 'failed' ? 'Name differs' : '', doc: d = {}, wk = {}, audit = true } = {}) {
  const before = await read(ID);
  const w = await read('workers/w1');
  const batch = writeBatch(db);
  const lastAudit = audit ? auditIn(batch, db, { target: ID, action: `identity_${decision}`, actor }) : 'missing';
  batch.set(doc(db, ID), {
    decision, method: 'in_person', checkedOn, reason, decidedBy: actor, decidedAt: serverTimestamp(), lastAudit,
    history: before ? [...before.history, {
      decision: before.decision, reason: before.reason, checks: [], decidedBy: before.decidedBy, decidedAt: before.decidedAt,
    }] : [], ...d,
  });
  const review = ['under_review', 'pending'].includes(w.status);
  batch.update(doc(db, 'workers/w1'), {
    ...(decision === 'passed' ? { identityCheck: { method: 'in_person', checkedOn } }
      : { identityCheck: deleteField(), ...(review ? { status: 'rejected', rejectReason: reason } : {}) }),
    updatedAt: serverTimestamp(), ...wk,
  });
  return batch.commit();
}
const reviewCase = { ...base, 'workers/w1': worker({ status: 'under_review', available: false, approvedTrades: [] }) };
delete reviewCase[ID];

test('identity: method, date, result and person are recorded, never an image', async () => {
  await put(reviewCase);
  const db = as('a1', approvalsAdmin);
  for (const field of ['cnicImage', 'cnicNumber', 'photoData', 'documentUrl']) await assertFails(identity(db, 'passed', { doc: { [field]: 'x' } }));
  await assertFails(identity(db, 'passed', { doc: { method: 'guess' } }));
  await assertFails(identity(db, 'passed', { doc: { checkedOn: hoursFromNow(48) } }));
  await assertFails(identity(db, 'passed', { doc: { decidedBy: 'other' } }));
  await assertFails(identity(db, 'passed', { audit: false }));
  await assertFails(identity(db, 'passed', { wk: { status: 'approved' } }));
  await assertFails(identity(as('w1', approvalsAdmin), 'passed', { actor: 'w1' }));
  await assertFails(identity(as('a2', bookingsAdmin), 'passed', { actor: 'a2' }));
  await assertSucceeds(identity(db, 'passed'));
});

test('identity: a failed check needs a reason and returns the profile', async () => {
  await put(reviewCase);
  const db = as('a1', approvalsAdmin);
  await assertFails(identity(db, 'failed', { reason: '' }));
  await assertSucceeds(identity(db, 'failed'));
  assert.deepEqual([(await read('workers/w1')).status, (await read('workers/w1')).rejectReason], ['rejected', 'Name differs']);
  await put({ 'workers/w1': worker({ status: 'under_review' }) });
  await assertSucceeds(identity(db, 'passed'));
  assert.equal((await read(ID)).history[0].decision, 'failed');
});

test('identity evidence is refused to every other reader (FR-SYS-040)', async () => {
  await put(base);
  await assertSucceeds(getDoc(doc(as('w1'), ID)));
  await assertSucceeds(getDoc(doc(as('a1', approvalsAdmin), ID)));
  for (const db of [as('c1'), as('w2'), as('a2', bookingsAdmin), anonymous()]) {
    await assertFails(getDoc(doc(db, ID)));
    await assertFails(getDocs(collection(db, 'workers/w1/private')));
  }
});

const approve = (db, rest = {}, actor = 'a1') => audited(db, 'workers/w1', {
  status: 'approved', approvedAt: serverTimestamp(), updatedAt: serverTimestamp(),
  feeOverride: true, feeStatusAtApproval: 'unpaid', approvedBy: actor, approvedTrades: [], ...rest,
}, { action: 'approveWorker', actor, workerId: 'w1' });

test('a profile is approved only after identity, and gives no trade', async () => {
  const { approvedTrades, ...fresh } = reviewCase['workers/w1'];
  await put({ ...reviewCase, 'workers/w1': fresh });
  const db = as('a1', approvalsAdmin);
  await assertFails(approve(db));
  await put({ [ID]: passed });
  await assertFails(approve(db, { approvedTrades: ['Painter'] }));
  await assertFails(approve(db, { approvedTrades: deleteField() }));
  await assertSucceeds(approve(db));
});

test('no new selection of a professional whose trade was suspended', async () => {
  const select = (db) => {
    const batch = writeBatch(db);
    const b = booking();
    batch.set(doc(db, 'bookings/booking_r1'), { ...b, createdAt: serverTimestamp(), attempt: 1 });
    batch.update(doc(db, 'offers/r1_w1'), { status: 'accepted' });
    batch.update(doc(db, 'requests/r1'), {
      status: 'awaiting_professional', bookingId: 'booking_r1', attempt: 1, assignedWorkerId: 'w1', statusUpdatedAt: serverTimestamp(),
    });
    return batch.commit();
  };
  const docs = {
    ...base, 'requests/r1': request({ status: 'open' }),
    'offers/r1_w1': { requestId: 'r1', workerId: 'w1', category: 'Electrician', price: 1000, status: 'pending' },
  };
  await put(docs);
  await assertFails(select(as('c1')));
  await put({ 'workers/w1': worker({ approvedTrades: ['Painter', 'Electrician'] }) });
  await assertSucceeds(select(as('c1')));
});

test('the professional records the arrival once (FR-PRO-022)', async () => {
  await put({ ...base, 'bookings/booking_r1': booking({ status: 'on_the_way' }) });
  const arrive = (db, at = serverTimestamp()) => updateDoc(doc(db, 'bookings/booking_r1'), { arrivedAt: at });
  await assertFails(arrive(as('c1')));
  await assertFails(arrive(as('w1'), hoursFromNow(-1)));
  await assertSucceeds(arrive(as('w1')));
  await assertFails(arrive(as('w1')));
});

test('a completed booking counts once towards the completed jobs', async () => {
  await put({
    ...base,
    'bookings/done': booking({ status: 'completed' }), 'bookings/open': booking({ status: 'in_progress' }),
    'bookings/other': booking({ status: 'completed', workerId: 'w2' }),
  });
  const w1 = as('w1');
  const count = (id, n, { mark = true, rest = {}, db = w1 } = {}) => {
    const batch = writeBatch(db);
    batch.update(doc(db, 'workers/w1'), { completedJobs: n, lastCountedBooking: id, ...rest });
    if (mark) batch.update(doc(db, `bookings/${id}`), { jobCounted: true });
    return batch.commit();
  };
  await assertFails(count('open', 1));
  await assertFails(count('other', 1));
  await assertFails(count('done', 5));
  await assertFails(count('done', 1, { mark: false }));
  await assertFails(count('done', 1, { rest: { reviewCount: 9 } }));
  await assertFails(count('done', 1, { db: as('c1') }));
  await assertFails(updateDoc(doc(w1, 'bookings/done'), { jobCounted: true }));
  await assertSucceeds(count('done', 1));
  assert.equal((await read('workers/w1')).completedJobs, 1);
  await assertFails(count('done', 2));
  await assertFails(updateDoc(doc(w1, 'workers/w1'), { completedJobs: 50, bio: 'x' }));
});
