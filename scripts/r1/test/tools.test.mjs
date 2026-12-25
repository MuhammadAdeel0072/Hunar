import { test, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { functionsRequire, openProject } from '../../r0/lib.mjs';
import { migrate } from '../migrate.mjs';
import { changeAdmin, listAdmins } from '../admin_roles.mjs';

const { GeoPoint } = functionsRequire('firebase-admin/firestore');
const project = 'demo-hunar-r1-tools';
const db = openProject({ project });
const put = async (docs) => { for (const [p, d] of Object.entries(docs)) await db.doc(p).set(d); };
const read = async (p) => (await db.doc(p).get()).data();
const exact = new GeoPoint(33.68441, 73.04788);
const place = (p) => [p.latitude, p.longitude];

beforeEach(async () => {
  await fetch(`http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${project}/databases/(default)/documents`, { method: 'DELETE' });
});

const old = {
  'categories/plumber': { name: 'Plumber' },
  'categories/painter': { name: 'Painter' },
  'workers/w1': {
    status: 'approved', mainTrade: 'plumber ', categories: ['plumber ', 'painter'], base: exact,
    declinedRequestIds: ['r8'], offeredRequestIds: ['r9'], ratingSum: 14, reviewCount: 4, ratingAvg: 3.5,
  },
  'workers/w2': { status: 'under_review', mainTrade: 'Painter', categories: ['Painter'] },
  'workers/w3': { status: 'approved', mainTrade: 'Astrologer', categories: [] },
  'workers/w4': { status: 'approved', mainTrade: 'Painter', approvedTrades: [] },
  'reviews/a': { workerId: 'w1', rating: 5, hidden: false },
  'reviews/b': { workerId: 'w1', rating: 4 },
  'reviews/c': { workerId: 'w1', rating: 4, hidden: false },
  'reviews/d': { workerId: 'w1', rating: 1, hidden: true },
  'requests/r1': {
    status: 'open', location: { geo: exact, address: 'House 1, Street 2', areaLabel: 'G-9', landmark: 'Mosque' },
  },
  'requests/r2': { status: 'booked', bookingId: 'b2', location: { areaLabel: 'G-9' }, geo: new GeoPoint(33.68, 73.05) },
  'bookings/b2': { status: 'cancelled', commissionState: 'released' },
  'requests/r3': { status: 'booked', bookingId: 'b3' },
  'bookings/b3': { status: 'in_progress', workerId: 'w1' },
  'bookings/b4': { status: 'completed', workerId: 'w1' },
  'bookings/b5': { status: 'completed', workerId: 'w1', jobCounted: true },
};

test('migration: dry run counts and writes nothing', async () => {
  await put(old);
  const counts = await migrate(db);
  assert.deepEqual(counts, {
    addressesMadePrivate: 1, requestStatusesCorrected: 1, basePointsAndListsMadePrivate: 1,
    mainTradesApproved: 1, ratingsRecalculated: 1, completedJobsCounted: 1, tradesToReviewByHand: ['w3'],
  });
  for (const [p, d] of Object.entries(old)) assert.deepEqual(await read(p), d, p);
  assert.equal(await read('requests/r1/private/location'), undefined);
  await assert.rejects(migrate(db, { apply: true }), /operator/);
});

test('migration: moves private data, keeps the main trade only, and runs once', async () => {
  await put(old);
  await migrate(db, { apply: true, operator: 'owner' });

  const r1 = await read('requests/r1');
  assert.deepEqual(r1.location, { areaLabel: 'G-9' });
  assert.deepEqual(place(r1.geo), [33.68, 73.05]);
  const home = await read('requests/r1/private/location');
  assert.deepEqual([home.address, ...place(home.geo)], ['House 1, Street 2', 33.68441, 73.04788]);

  const r2 = await read('requests/r2');
  assert.deepEqual([r2.status, r2.round], ['action_needed', 2]);
  assert.equal((await read('requests/r3')).status, 'booked');

  const w1 = await read('workers/w1');
  assert.deepEqual(w1.approvedTrades, ['Plumber']);
  assert.deepEqual([w1.mainTrade, w1.categories], ['Plumber', ['Plumber', 'Painter']]);
  assert.deepEqual([w1.ratingSum, w1.reviewCount, w1.ratingAvg], [13, 3, 4.3]);
  assert.deepEqual(place(w1.base), [33.68, 73.05]);
  assert.ok(!('declinedRequestIds' in w1) && !('offeredRequestIds' in w1));
  assert.deepEqual(await read('workers/w1/private/requests'), { dismissed: ['r8'], quoted: ['r9'] });
  assert.deepEqual(place((await read('workers/w1/private/location')).geo), [33.68441, 73.04788]);
  assert.equal(w1.completedJobs, 1);
  const record = await read('tradeApplications/w1_plumber');
  assert.deepEqual([record.status, record.decidedBy, record.checks], ['approved', 'owner', []]);
  assert.equal((await read('auditLog/r1_trade_w1')).target, 'tradeApplications/w1_plumber');
  assert.equal(await read('tradeApplications/w1_painter'), undefined);

  // Waiting, unknown and already migrated profiles gain nothing.
  assert.ok(!('approvedTrades' in await read('workers/w2')));
  assert.ok(!('approvedTrades' in await read('workers/w3')));
  assert.deepEqual((await read('workers/w4')).approvedTrades, []);

  const again = await migrate(db, { apply: true, operator: 'owner' });
  assert.deepEqual(Object.values(again), [0, 0, 0, 0, 0, 0, ['w3']]);
});

/** Stands in for Firebase Authentication; only the calls the tool makes. */
function fakeAuth(users) {
  const find = (uid) => {
    if (!users[uid]) throw new Error('no user');
    return { uid, ...users[uid] };
  };
  return {
    users, revoked: [],
    listUsers: async () => ({ users: Object.keys(users).map(find) }),
    getUser: async (uid) => find(uid),
    setCustomUserClaims: async (uid, customClaims) => { users[uid].customClaims = customClaims; },
    updateUser: async (uid, change) => { Object.assign(users[uid], change); },
    revokeRefreshTokens: async function (uid) { this.revoked.push(uid); },
  };
}
const audit = async () => (await db.collection('auditLog').get()).docs.map((d) => d.data());
const by = { operator: 'owner', reason: 'New colleague' };

test('admin roles: add with modules, list, limit; other claims stay', async () => {
  const auth = fakeAuth({ s1: { customClaims: { adminRole: 'superAdmin' } }, u1: { customClaims: { plan: 'x' } } });
  await changeAdmin({ auth, db }, { action: 'set', uid: 'u1', role: 'support', modules: ['support'], ...by });
  assert.deepEqual(auth.users.u1.customClaims, { plan: 'x', adminRole: 'support', adminModules: ['support'] });
  assert.deepEqual(auth.revoked, ['u1']);
  const listed = (await listAdmins(auth)).find((a) => a.uid === 'u1');
  assert.deepEqual([listed.role, listed.modules, listed.authenticator, listed.passwordOnly], ['support', ['support'], false, false]);
  const [entry] = await audit();
  assert.deepEqual([entry.action, entry.actorId, entry.target, entry.reason], ['admin_role_set', 'owner', 'users/u1', 'New colleague']);
});

test('admin roles: password only is an explicit choice and ends with the next change', async () => {
  const auth = fakeAuth({ s1: { customClaims: { adminRole: 'superAdmin' } } });
  const set = (passwordOnly) => changeAdmin({ auth, db }, { action: 'set', uid: 's1', role: 'superAdmin', passwordOnly, ...by });
  await set(true);
  assert.equal(auth.users.s1.customClaims.adminPasswordOnly, true);
  await set(false);
  assert.ok(!('adminPasswordOnly' in auth.users.s1.customClaims));
});

test('admin roles: the last active super administrator cannot be removed or limited', async () => {
  const auth = fakeAuth({
    s1: { customClaims: { adminRole: 'superAdmin' } },
    s2: { customClaims: { adminRole: 'superAdmin' }, disabled: true },
  });
  await assert.rejects(changeAdmin({ auth, db }, { action: 'disable', uid: 's1', ...by }), /last active/);
  await assert.rejects(changeAdmin({ auth, db }, { action: 'set', uid: 's1', role: 'support', modules: ['support'], ...by }), /last active/);
  assert.equal((await audit()).length, 0);
  auth.users.s2.disabled = false;
  await changeAdmin({ auth, db }, { action: 'disable', uid: 's1', ...by });
  assert.deepEqual([auth.users.s1.disabled, auth.users.s1.customClaims], [true, {}]);
});

test('admin roles: wrong input changes nothing', async () => {
  const auth = fakeAuth({ s1: { customClaims: { adminRole: 'superAdmin' } }, u1: {} });
  const bad = (change) => assert.rejects(changeAdmin({ auth, db }, { action: 'set', uid: 'u1', role: 'support', modules: ['support'], ...by, ...change }));
  await bad({ modules: ['everything'] });
  await bad({ modules: [] });
  await bad({ role: undefined });
  await bad({ operator: undefined });
  await bad({ reason: undefined });
  assert.equal(auth.users.u1.customClaims, undefined);
});
