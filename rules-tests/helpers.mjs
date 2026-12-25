// Shared helpers for the Firestore rules emulator tests. Each test file
// uses its own demo- project, so files can run side by side and none can
// reach a live project.
import { readFileSync } from 'node:fs';
import { before, after, beforeEach } from 'node:test';
import {
  initializeTestEnvironment, assertSucceeds, assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, runTransaction, serverTimestamp, Timestamp, GeoPoint,
  writeBatch,
} from 'firebase/firestore';

export { assertSucceeds, assertFails };

const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');

export const superAdmin = { adminRole: 'superAdmin' };
export const paymentsAdmin = { adminRole: 'paymentsReviewer', adminModules: ['payments'] };
export const bookingsAdmin = { adminRole: 'operations', adminModules: ['bookings'] };
export const approvalsAdmin = { adminRole: 'verifier', adminModules: ['approvals'] };
export const supportAdmin = { adminRole: 'support', adminModules: ['support'] };

let auditNumber = 0;
/**
 * The audit entry of one administrator action. `write` changes the target
 * document and must store the given ID as its lastAudit.
 */
export function auditIn(tx, db, { target, action, actor = 'a1', id = `audit_${++auditNumber}`, ...rest }) {
  tx.set(doc(db, `auditLog/${id}`), {
    action, actorId: actor, target, createdAt: serverTimestamp(), ...rest,
  });
  return id;
}
/** Changes one document together with its audit entry. */
export function audited(db, target, change, { action, create = false, ...audit }) {
  const batch = writeBatch(db);
  const lastAudit = auditIn(batch, db, { target, action, ...audit });
  if (create) batch.set(doc(db, target), { ...change, lastAudit });
  else batch.update(doc(db, target), { ...change, lastAudit });
  return batch.commit();
}

/** Starts one isolated environment for the calling test file. */
export function useRules(name) {
  let env;
  before(async () => {
    env = await initializeTestEnvironment({
      projectId: `demo-hunar-${name}`,
      firestore: { rules, host: '127.0.0.1', port: 8080 },
    });
  });
  beforeEach(async () => { await env.clearFirestore(); });
  after(async () => { await env.cleanup(); });

  /**
   * A signed-in user with a verified e-mail, plus any admin claims. An
   * administrator signed in with a second factor unless the claims say otherwise.
   */
  const as = (uid, claims = {}) => env.authenticatedContext(uid, {
    email: `${uid}@example.com`, email_verified: true,
    ...(claims.adminRole ? { firebase: { sign_in_provider: 'password', sign_in_second_factor: 'totp' } } : {}),
    ...claims,
  }).firestore();
  const anonymous = () => env.unauthenticatedContext().firestore();
  const unverified = (uid) => env.authenticatedContext(uid, {
    email: `${uid}@example.com`, email_verified: false,
  }).firestore();
  const seed = (fn) => env.withSecurityRulesDisabled((ctx) => fn(ctx.firestore()));
  /** Writes {path: data} without rules. */
  const put = (docs) => seed(async (db) => {
    for (const [path, data] of Object.entries(docs)) await setDoc(doc(db, path), data);
  });
  /** Reads one document without rules; undefined when it does not exist. */
  const read = async (path) => {
    let data;
    await seed(async (db) => { data = (await getDoc(doc(db, path))).data(); });
    return data;
  };
  const clear = () => env.clearFirestore();
  return { as, anonymous, unverified, seed, put, read, clear };
}

export const hoursFromNow = (h) => Timestamp.fromMillis(Date.now() + h * 3600e3);

/** Commission in paisa, rounded half up (docs/R0_IMPLEMENTATION_PLAN.md, section 3). */
export const commissionPaisa = (pricePkr, bps) => Math.floor((pricePkr * bps + 50) / 100);

export function wallet(uid, availablePaisa, reservedPaisa = 0) {
  return { workerId: uid, availablePaisa, reservedPaisa, currency: 'PKR' };
}

/** A booking of c1 with w1, as the app stores it. */
export function booking({
  status = 'awaiting_acceptance', price = 1000, bps = 500,
  commissionState = status === 'awaiting_acceptance' ? 'pending' : 'reserved',
  ...rest
} = {}) {
  return {
    requestId: 'r1', customerId: 'c1', workerId: 'w1', workerName: 'Worker',
    category: 'Electrician', agreedPrice: price, offerId: 'r1_w1',
    scheduledAt: null, status, commissionPaisa: commissionPaisa(price, bps),
    commissionBps: bps, commissionState, createdAt: Timestamp.now(), ...rest,
  };
}

function ledger(b, type, amountPaisa, actorId, id) {
  return {
    workerId: b.workerId, type, amountPaisa, currency: 'PKR',
    status: 'completed', reference: id, bookingId: id,
    ...(type === 'earnings_record' ? {}
      : { commissionBps: b.commissionBps, agreedPricePkr: b.agreedPrice }),
    actorId, createdAt: serverTimestamp(),
  };
}

function walletWrite(uid, w, op, ref) {
  return {
    workerId: uid, availablePaisa: w.availablePaisa,
    reservedPaisa: w.reservedPaisa, currency: 'PKR',
    lastOp: op, lastOpRef: ref, updatedAt: serverTimestamp(),
  };
}

/** The request of booking(), in the state that matches it. */
export function request({ status = 'awaiting_professional', ...rest } = {}) {
  return {
    customerId: 'c1', category: 'Electrician', subService: 'Fan',
    description: 'The fan does not turn', proposedPrice: 1000, status,
    notifiedWorkerIds: ['w1', 'w2'], notifiedCount: 2, offerCount: 2,
    expiresAt: hoursFromNow(24), createdAt: Timestamp.now(),
    ...(status === 'open' ? {} : { bookingId: 'booking_r1', attempt: 1, assignedWorkerId: 'w1' }),
    ...rest,
  };
}
/** Where the job is. Only `area` may be on the request itself. */
export const exactPlace = {
  geo: new GeoPoint(33.70153, 73.04387), address: 'House 5, Street 2, G-9/1',
  landmark: 'Blue gate', areaLabel: 'G-9',
};
export const area = { location: { areaLabel: 'G-9' }, geo: new GeoPoint(33.70, 73.04) };

/** A request as the app publishes it. */
export const newRequest = (rest = {}) => ({
  customerId: 'c1', category: 'Electrician', subService: 'Fan',
  description: 'The fan does not turn', proposedPrice: 1000, status: 'open',
  notifiedWorkerIds: ['w1'], notifiedCount: 1, offerCount: 0,
  timing: 'asap', scheduledAt: null, scheduledUntil: null,
  expiresAt: hoursFromNow(24), createdAt: serverTimestamp(), ...area, ...rest,
});
/** Publishes a request and its private address in one write. */
export function postRequest(db, request = newRequest(), place = exactPlace, id = 'r1') {
  const batch = writeBatch(db);
  batch.set(doc(db, `requests/${id}`), request);
  if (place) batch.set(doc(db, `requests/${id}/private/location`), place);
  return batch.commit();
}
/** The request status that goes with a booking status. */
export const requestStatusFor = (status) => ({
  awaiting_acceptance: 'awaiting_professional', completed: 'completed', disputed: 'disputed',
  declined: 'action_needed', cancelled: 'action_needed',
}[status] ?? 'booked');
const follow = (tx, db, b, status, rest = {}) => tx.update(doc(db, `requests/${b.requestId}`),
  { status, statusUpdatedAt: serverTimestamp(), ...rest });

/** The professional accepts, as the app does. */
export function acceptBooking(db, { id = 'booking_r1', b, w, actor = 'w1' }) {
  const c = b.commissionPaisa;
  return runTransaction(db, async (tx) => {
    tx.set(doc(db, `wallets/${b.workerId}`), walletWrite(b.workerId,
      { availablePaisa: w.availablePaisa - c, reservedPaisa: w.reservedPaisa + c },
      'commission_reserve', id), { merge: true });
    tx.set(doc(db, `walletTransactions/${id}_commission_reserve`),
      ledger(b, 'commission_reserve', c, actor, id));
    tx.update(doc(db, `bookings/${id}`), {
      status: 'booked', statusUpdatedAt: serverTimestamp(),
      acceptedAt: serverTimestamp(), commissionPaisa: c,
      commissionBps: b.commissionBps, commissionState: 'reserved',
    });
    follow(tx, db, b, 'booked');
  });
}

/** The professional completes, as _setStatus('completed') does. */
export function completeBooking(db, { id = 'booking_r1', b, w, actor = 'w1' }) {
  const c = b.commissionPaisa;
  return runTransaction(db, async (tx) => {
    tx.set(doc(db, `wallets/${b.workerId}`), walletWrite(b.workerId,
      { availablePaisa: w.availablePaisa, reservedPaisa: w.reservedPaisa - c },
      'commission_deduction', id), { merge: true });
    tx.set(doc(db, `walletTransactions/${id}_commission_deduction`),
      ledger(b, 'commission_deduction', c, actor, id));
    tx.set(doc(db, `walletTransactions/${id}_earnings_record`),
      ledger(b, 'earnings_record', b.agreedPrice * 100, actor, id));
    tx.update(doc(db, `bookings/${id}`), {
      status: 'completed', statusUpdatedAt: serverTimestamp(),
      completedAt: serverTimestamp(), commissionState: 'deducted',
    });
    follow(tx, db, b, 'completed');
  });
}

/** Either party cancels after acceptance: the reserve is released. */
export function cancelBooking(db, { id = 'booking_r1', b, w, actor }) {
  const c = b.commissionPaisa;
  return runTransaction(db, async (tx) => {
    tx.set(doc(db, `wallets/${b.workerId}`), walletWrite(b.workerId,
      { availablePaisa: w.availablePaisa + c, reservedPaisa: w.reservedPaisa - c },
      'commission_release', id), { merge: true });
    tx.set(doc(db, `walletTransactions/${id}_commission_release`),
      ledger(b, 'commission_release', c, actor, id));
    tx.update(doc(db, `bookings/${id}`), {
      status: 'cancelled', statusUpdatedAt: serverTimestamp(),
      cancelledAt: serverTimestamp(), commissionState: 'released',
      cancelReason: 'Plans changed', previousStatus: b.status,
      cancelledBy: actor === b.customerId ? 'customer' : 'professional',
    });
    follow(tx, db, b, 'action_needed', {
      round: 2, ...(actor === b.workerId ? { declinedWorkerIds: [actor] } : {}),
    });
    tx.update(doc(db, `offers/${b.offerId}`), { status: 'cancelled' });
  });
}

/** Direct admin cancel or force-complete, as adminDirectAction writes it. */
export function adminBooking(db, { id = 'booking_r1', b, w, actor, action }) {
  const cancel = action === 'cancel';
  const reserved = b.commissionState === 'reserved';
  const c = b.commissionPaisa;
  const op = cancel ? 'commission_release' : 'commission_deduction';
  return runTransaction(db, async (tx) => {
    if (reserved) {
      tx.set(doc(db, `wallets/${b.workerId}`), walletWrite(b.workerId,
        { availablePaisa: w.availablePaisa + (cancel ? c : 0),
          reservedPaisa: w.reservedPaisa - c }, op, id), { merge: true });
      tx.set(doc(db, `walletTransactions/${id}_${op}`), ledger(b, op, c, actor, id));
      if (!cancel) {
        tx.set(doc(db, `walletTransactions/${id}_earnings_record`),
          ledger(b, 'earnings_record', b.agreedPrice * 100, actor, id));
      }
    }
    tx.update(doc(db, `bookings/${id}`), {
      status: cancel ? 'cancelled' : 'completed',
      statusUpdatedAt: serverTimestamp(),
      adminAction: action, adminReason: 'Checked by phone', adminActorId: actor,
      ...(reserved ? { commissionState: cancel ? 'released' : 'deducted' } : {}),
      ...(cancel ? { cancelledAt: serverTimestamp() }
        : { completedAt: serverTimestamp(), forcedComplete: true }),
    });
    follow(tx, db, b, cancel ? 'action_needed' : 'completed',
      cancel && reserved ? { round: 2 } : {});
    if (cancel) tx.update(doc(db, `offers/${b.offerId}`), { status: reserved ? 'cancelled' : 'pending' });
    tx.set(doc(db, `auditLog/booking_admin_${cancel ? 'cancel' : 'complete'}_${id}`), {
      action: `adminBookingAction_${action}`, actorId: actor,
      workerId: b.workerId, amountPaisa: reserved ? c : 0, reference: id,
      createdAt: serverTimestamp(),
    });
  });
}
export const forceComplete = (db, args) =>
  adminBooking(db, { ...args, action: 'forceComplete' });

/** A pending bank transfer of w1. */
export function topUp(amountPaisa, rest = {}) {
  return {
    workerId: 'w1', method: 'bank_transfer', amountPaisa, currency: 'PKR',
    reference: 'TRX-1', senderName: 'Worker', status: 'pending',
    createdAt: Timestamp.now(), ...rest,
  };
}

/** Admin approval of a top-up. markFee adds the old false fee update. */
export function approveTopUp(db, { id = 'w1_trx-1', req, w, actor, markFee = false }) {
  return runTransaction(db, async (tx) => {
    tx.update(doc(db, `walletFundingRequests/${id}`), {
      status: 'approved', reviewerId: actor, reviewedAt: serverTimestamp(),
    });
    tx.set(doc(db, `wallets/${req.workerId}`), walletWrite(req.workerId,
      { availablePaisa: w.availablePaisa + req.amountPaisa,
        reservedPaisa: w.reservedPaisa }, 'bank_topup', id), { merge: true });
    tx.set(doc(db, `walletTransactions/${id}_credit`), {
      workerId: req.workerId, type: 'bank_topup', amountPaisa: req.amountPaisa,
      currency: 'PKR', status: 'completed', reference: req.reference,
      fundingRequestId: id, actorId: actor, createdAt: serverTimestamp(),
    });
    if (markFee) {
      tx.update(doc(db, `workers/${req.workerId}`), {
        feeStatus: 'verified', feeVerifiedRef: id, updatedAt: serverTimestamp(),
      });
    }
    tx.set(doc(db, `auditLog/wallet_topup_${id}`), {
      action: 'wallet_topup_approve', actorId: actor, workerId: req.workerId,
      amountPaisa: req.amountPaisa, reference: id, createdAt: serverTimestamp(),
    });
  });
}

export function rejectTopUp(db, { id = 'w1_trx-1', req, actor, reason = 'Not received' }) {
  return runTransaction(db, async (tx) => {
    tx.update(doc(db, `walletFundingRequests/${id}`), {
      status: 'rejected', reviewerId: actor, reviewedAt: serverTimestamp(), reason,
    });
    tx.set(doc(db, `auditLog/wallet_topup_reject_${id}`), {
      action: 'wallet_topup_reject', actorId: actor, workerId: req.workerId,
      amountPaisa: req.amountPaisa, reference: id, createdAt: serverTimestamp(),
    });
  });
}
