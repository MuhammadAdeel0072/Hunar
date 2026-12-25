#!/usr/bin/env node
// Moves existing records to the R1 formats. Dry run unless --apply. A second
// run changes nothing. See README.md.
import { fileURLToPath } from 'node:url';
import { all, functionsRequire, openProject, parseArgs } from '../r0/lib.mjs';

const { FieldValue, GeoPoint } = functionsRequire('firebase-admin/firestore');

const round = (v) => Math.round(v * 100) / 100;
const isRounded = (p) => p.latitude === round(p.latitude) && p.longitude === round(p.longitude);
const rounded = (p) => new GeoPoint(round(p.latitude), round(p.longitude));
const now = () => FieldValue.serverTimestamp();

/** Exact addresses leave the document that matched professionals can read. */
async function requestPlace(tx, ref, doc) {
  const { location = {}, geo } = doc.data();
  const exact = location.geo ?? geo;
  const isPrivate = Object.keys(location).every((k) => k === 'areaLabel') && (!geo || isRounded(geo));
  if (isPrivate || !exact) return null;
  const place = ref.collection('private').doc('location');
  const saved = await tx.get(place);
  return () => {
    // What the app already stored privately is newer.
    if (!saved.exists) {
      tx.set(place, {
        geo: exact, address: location.address ?? '', landmark: location.landmark ?? '',
        areaLabel: location.areaLabel ?? '', addressVerified: location.addressVerified === true,
        savedAt: location.savedAt ?? now(),
      });
    }
    tx.update(ref, { location: { areaLabel: location.areaLabel ?? '' }, geo: rounded(exact) });
  };
}

/** The request status that goes with a finished booking, as in lifecycle.dart. */
const REQUEST_STATUS = {
  completed: 'completed', disputed: 'disputed', declined: 'action_needed', cancelled: 'action_needed',
  booked: 'booked', on_the_way: 'booked', in_progress: 'booked', done_by_worker: 'booked',
};

async function requestStatus(tx, ref, doc) {
  const r = doc.data();
  if (!['awaiting_professional', 'booked', 'completed'].includes(r.status) || !r.bookingId) return null;
  const booking = (await tx.get(ref.firestore.doc(`bookings/${r.bookingId}`))).data();
  const expected = REQUEST_STATUS[booking?.status];
  if (!expected || expected === r.status) return null;
  return () => tx.update(ref, {
    status: expected, statusUpdatedAt: now(),
    ...(r.status === 'booked' && booking.commissionState === 'released' ? { round: (r.round ?? 1) + 1 } : {}),
  });
}

/** The exact base point and the lists of answered requests become private. */
async function workerPrivate(tx, ref, doc) {
  const { base, declinedRequestIds, offeredRequestIds } = doc.data();
  const moveBase = base instanceof GeoPoint && !isRounded(base);
  const moveLists = declinedRequestIds !== undefined || offeredRequestIds !== undefined;
  if (!moveBase && !moveLists) return null;
  const place = ref.collection('private').doc('location');
  const lists = ref.collection('private').doc('requests');
  const [savedPlace, savedLists] = [await tx.get(place), await tx.get(lists)];
  return () => {
    if (moveBase && !savedPlace.exists) tx.set(place, { geo: base, updatedAt: now() });
    if (moveLists) {
      const merge = (old = [], current = []) => [...new Set([...old, ...current])].slice(-400);
      tx.set(lists, {
        dismissed: merge(declinedRequestIds, savedLists.get('dismissed')),
        quoted: merge(offeredRequestIds, savedLists.get('quoted')),
      });
    }
    tx.update(ref, {
      ...(moveBase ? { base: rounded(base) } : {}),
      ...(moveLists ? { declinedRequestIds: FieldValue.delete(), offeredRequestIds: FieldValue.delete() } : {}),
    });
  };
}

const PAST_APPROVAL = 'Approved before separate trade checks';

/**
 * Approved professionals keep their main trade only (owner decision D2). It
 * gets a decision record, so staff can add checks to it or suspend it.
 */
async function workerTrades(tx, ref, doc, { categories, operator, unmatched }) {
  const w = doc.data();
  if (w.approvedTrades !== undefined || !['approved', 'suspended'].includes(w.status)) return null;
  const main = `${w.mainTrade ?? ''}`.trim();
  const category = categories.get(main.toLowerCase());
  if (!category) {
    unmatched.push(ref.id);
    return null;
  }
  const { firestore } = ref;
  const application = firestore.doc(`tradeApplications/${ref.id}_${category.id}`);
  const audit = firestore.doc(`auditLog/r1_trade_${ref.id}`);
  const existing = await tx.get(application);
  if (existing.exists) {
    unmatched.push(ref.id); // applied before the migration: staff decide
    return null;
  }
  return () => {
    const spelled = (w.categories ?? []).map((c) => categories.get(`${c}`.trim().toLowerCase())?.name ?? c);
    tx.update(ref, {
      approvedTrades: [category.name], mainTrade: category.name,
      categories: [...new Set([category.name, ...spelled])], lastTradeApplication: application.id,
    });
    tx.create(application, {
      workerId: ref.id, categoryId: category.id, trade: category.name, status: 'approved', decision: 'approved',
      evidence: {}, checks: [], exception: PAST_APPROVAL, reason: '', assessor: '',
      submittedAt: now(), decidedAt: now(), decidedBy: operator, lastAudit: audit.id, history: [],
    });
    tx.create(audit, {
      action: 'trade_migrated', actorId: operator, workerId: ref.id, trade: category.name,
      target: `tradeApplications/${application.id}`, reason: PAST_APPROVAL, createdAt: now(),
    });
  };
}

/** Averages count visible reviews only. */
async function workerRating(tx, ref, doc) {
  const reviews = await tx.get(ref.firestore.collection('reviews').where('workerId', '==', ref.id));
  const ratings = reviews.docs.filter((r) => r.get('hidden') !== true).map((r) => r.get('rating'))
    .filter((r) => Number.isInteger(r) && r >= 1 && r <= 5);
  const ratingSum = ratings.reduce((a, b) => a + b, 0);
  const next = {
    ratingSum, reviewCount: ratings.length,
    ratingAvg: ratings.length ? Math.round((ratingSum / ratings.length) * 10) / 10 : 0,
  };
  const w = doc.data();
  if (Object.entries(next).every(([k, v]) => (w[k] ?? 0) === v)) return null;
  return () => tx.update(ref, next);
}

/** Each completed booking counts once towards the completed jobs. */
async function completedJob(tx, ref, doc) {
  const b = doc.data();
  if (b.status !== 'completed' || b.jobCounted === true || !b.workerId) return null;
  const worker = ref.firestore.doc(`workers/${b.workerId}`);
  if (!(await tx.get(worker)).exists) return null;
  return () => {
    tx.update(worker, { completedJobs: FieldValue.increment(1), lastCountedBooking: ref.id });
    tx.update(ref, { jobCounted: true });
  };
}

const STEPS = [
  ['requests', 'addressesMadePrivate', requestPlace],
  ['requests', 'requestStatusesCorrected', requestStatus],
  ['workers', 'basePointsAndListsMadePrivate', workerPrivate],
  ['workers', 'mainTradesApproved', workerTrades],
  ['workers', 'ratingsRecalculated', workerRating],
  ['bookings', 'completedJobsCounted', completedJob],
];

/** Runs every step, one transaction for each document. Returns counts. */
export async function migrate(db, { operator, apply = false } = {}) {
  if (apply && !operator) throw new Error('Name who runs this with --operator <admin uid>.');
  const categories = new Map();
  for await (const c of all(db, 'categories', ['name'])) {
    categories.set(`${c.get('name')}`.trim().toLowerCase(), { id: c.id, name: c.get('name') });
  }
  const unmatched = [];
  const counts = {};
  for (const [collection, label, step] of STEPS) {
    counts[label] = 0;
    for await (const { ref } of all(db, collection, ['status'])) {
      const changed = await db.runTransaction(async (tx) => {
        const doc = await tx.get(ref);
        const write = doc.exists ? await step(tx, ref, doc, { categories, operator, unmatched }) : null;
        if (write && apply) write();
        return Boolean(write);
      });
      if (changed) counts[label]++;
    }
  }
  return { ...counts, tradesToReviewByHand: [...new Set(unmatched)] };
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const apply = args.apply === true;
  console.log(JSON.stringify(await migrate(openProject(args), { operator: args.operator, apply }), null, 2));
  console.log(apply ? 'Done.' : 'Dry run: nothing changed. Add --apply --operator <admin uid> to write.');
}
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  main().catch((e) => { console.error(e.message); process.exitCode = 1; });
}
