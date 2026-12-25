// Administrator access, audit and review integrity (FR-ADM-001, FR-ADM-029,
// FR-ADM-036, FR-SYS-038, FR-CUS-038, NFR-SEC-004, NFR-SEC-005, AT-24, AT-32).
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  doc, getDoc, setDoc, updateDoc, deleteDoc, writeBatch, serverTimestamp,
  Timestamp, runTransaction,
} from 'firebase/firestore';
import {
  useRules, assertSucceeds, assertFails, superAdmin, approvalsAdmin,
  bookingsAdmin, supportAdmin, auditIn, audited, booking, hoursFromNow,
} from './helpers.mjs';

const { as, put, read } = useRules('admin');
const people = {
  'users/w1': { status: 'active', roles: ['worker'] }, 'users/c1': { status: 'active', roles: ['customer'] },
  'settings/system': { maintenanceMode: false, commissionBps: 500 },
  'categories/plumber': { name: 'Plumber', active: true },
};
const passwordOnly = { firebase: { sign_in_provider: 'password' } };

test('a password alone gives no administrator access (NFR-SEC-004)', async () => {
  await put(people);
  const read1 = (claims) => getDoc(doc(as('a1', claims), 'users/c1'));
  await assertFails(read1({ ...superAdmin, ...passwordOnly }));
  await assertFails(read1({ adminRole: 'support', adminModules: ['customers'], ...passwordOnly }));
  await assertSucceeds(read1(superAdmin));
  // The owner can allow it for one account during the pilot (OD-27).
  await assertSucceeds(read1({ ...superAdmin, ...passwordOnly, adminPasswordOnly: true }));
  await assertFails(read1({ ...superAdmin, ...passwordOnly, adminPasswordOnly: 'yes' }));
});

test('every administrator change needs its own audit entry', async () => {
  await put({
    ...people, 'supportTickets/t1': { userId: 'c1', status: 'open', subject: 'Help me' },
    'reports/p1': { status: 'open' }, 'workers/w1': { status: 'approved', available: true },
  });
  const db = as('a1', superAdmin);
  const changes = [
    ['settings/system', { commissionBps: 600 }, 'system_settings_change'],
    ['settings/fees', { registrationFee: 500, registrationFeeEnabled: false }, 'fee_settings_change', true],
    ['categories/plumber', { active: false }, 'category_toggle'],
    ['appConfig/branding', { appName: 'Hunar', updatedBy: 'a1' }, 'branding_name_change', true],
    ['supportTickets/t1', { status: 'resolved', reply: 'Done', assignedTo: 'a1', updatedAt: serverTimestamp() }, 'support_resolved'],
    ['reports/p1', { status: 'resolved', resolvedBy: 'a1' }, 'report_resolve'],
    ['users/c1', { status: 'suspended', statusReason: 'Abuse' }, 'adminSetUserStatus'],
    ['announcements/n1', {
      segment: 'all', segmentValue: null, title: 'News', body: 'Text', sentBy: 'a1', sentCount: 1, createdAt: serverTimestamp(),
    }, 'announcement_send', true],
  ];
  for (const [path, change, action, create] of changes) {
    await assertFails(create ? setDoc(doc(db, path), change) : updateDoc(doc(db, path), change));
    await assertFails(audited(db, path, change, { action: 'something_else', create, reason: 'Checked' }));
    await assertSucceeds(audited(db, path, change, { action, create, reason: 'Checked' }));
  }
});

test('an earlier audit entry cannot be used again', async () => {
  await put(people);
  const db = as('a1', superAdmin);
  await assertSucceeds(audited(db, 'categories/plumber', { active: false }, { action: 'category_toggle', id: 'once' }));
  await assertFails(updateDoc(doc(db, 'categories/plumber'), { active: true, lastAudit: 'once' }));
});

test('no arbitrary, false or changed audit entry (FR-ADM-036)', async () => {
  await put({ ...people, 'auditLog/old': { action: 'x', actorId: 'a1', createdAt: Timestamp.now() } });
  const db = as('a1', superAdmin);
  const entry = (rest) => ({ action: 'category_toggle', actorId: 'a1', createdAt: serverTimestamp(), ...rest });
  await assertFails(setDoc(doc(db, 'auditLog/n1'), entry({})));
  await assertFails(setDoc(doc(db, 'auditLog/n1'), entry({ target: 'categories/plumber' })));
  await assertFails(setDoc(doc(db, 'auditLog/wallet_topup_t9'), entry({
    action: 'wallet_topup_approve', workerId: 'w1', amountPaisa: 100, reference: 't9',
  })));
  await assertFails(audited(db, 'categories/plumber', { active: false }, { action: 'category_toggle', actor: 'a2' }));
  await assertFails(updateDoc(doc(db, 'auditLog/old'), { action: 'y' }));
  await assertFails(deleteDoc(doc(db, 'auditLog/old')));
  // Opening the Admin app changes nothing, so it has no target.
  const opened = { action: 'admin_mode_open', actorId: 'a1', createdAt: serverTimestamp() };
  await assertSucceeds(setDoc(doc(db, 'auditLog/n2'), opened));
  await assertFails(setDoc(doc(db, 'auditLog/n3'), { ...opened, reason: 'Paid Rs 500' }));
});

test('only a super administrator reads the audit log', async () => {
  await put({ 'auditLog/old': { action: 'x', actorId: 'a1', createdAt: Timestamp.now() } });
  await assertSucceeds(getDoc(doc(as('a1', superAdmin), 'auditLog/old')));
  await assertFails(getDoc(doc(as('a2', approvalsAdmin), 'auditLog/old')));
});

test('an administrator is refused outside the granted modules (AT-32)', async () => {
  await put(people);
  await assertFails(audited(as('a2', bookingsAdmin), 'categories/plumber', { active: false }, { action: 'category_toggle', actor: 'a2' }));
  await assertFails(audited(as('a2', approvalsAdmin), 'settings/system', { commissionBps: 0 }, { action: 'system_settings_change', actor: 'a2' }));
});

test('suspending an account: both documents share one entry', async () => {
  await put({ ...people, 'workers/w1': { status: 'approved', available: true } });
  const suspend = (db, reason) => {
    const batch = writeBatch(db);
    const lastAudit = auditIn(batch, db, { target: 'users/w1', action: 'adminSetUserStatus', ...(reason ? { reason } : {}) });
    batch.update(doc(db, 'users/w1'), { status: 'suspended', statusReason: reason, statusUpdatedAt: serverTimestamp(), lastAudit });
    batch.update(doc(db, 'workers/w1'), { status: 'suspended', available: false, suspendedFrom: 'approved', updatedAt: serverTimestamp(), lastAudit });
    return batch.commit();
  };
  await assertFails(suspend(as('a1', approvalsAdmin), ''));
  await assertSucceeds(suspend(as('a1', approvalsAdmin), 'Reported twice'));
});

// ---- reviews
const review = (rest = {}) => ({
  bookingId: 'b1', workerId: 'w1', customerId: 'c1', customerName: 'Customer',
  rating: 4, text: '', hidden: false, createdAt: Timestamp.now(), ...rest,
});
/** The customer reviews booking b1, as ReviewScreen does. */
const rate = (db, rating = 4) => runTransaction(db, async (tx) => {
  // The app looks for an earlier review first, so the rules must let it.
  await tx.get(doc(db, 'reviews/review_b1'));
  const w = (await tx.get(doc(db, 'workers/w1'))).data();
  const count = (w.reviewCount ?? 0) + 1;
  const sum = (w.ratingSum ?? 0) + rating;
  tx.set(doc(db, 'reviews/review_b1'), review({ rating, createdAt: serverTimestamp() }));
  tx.update(doc(db, 'bookings/b1'), { reviewed: true });
  tx.update(doc(db, 'workers/w1'), {
    reviewCount: count, ratingSum: sum, ratingAvg: Math.round((sum / count) * 10) / 10,
    lastReviewId: 'review_b1', lastReviewBookingId: 'b1',
  });
});
const rated = (sum, count) => ({ status: 'approved', ratingSum: sum, reviewCount: count, ratingAvg: count ? Math.round((sum / count) * 10) / 10 : 0 });

test('a review is accepted once after completion or a closed dispute (AT-24)', async () => {
  const at = (status) => ({ ...people, 'workers/w1': rated(9, 2), 'bookings/b1': booking({ status, commissionState: 'deducted' }) });
  await put(at('completed'));
  await assertSucceeds(rate(as('c1')));
  await assertFails(rate(as('c1')));
  assert.deepEqual([(await read('workers/w1')).ratingAvg, (await read('workers/w1')).reviewCount], [4.3, 3]);
});

test('a disputed booking is reviewed only when the dispute is decided', async () => {
  await put({ ...people, 'workers/w1': rated(9, 2), 'bookings/b1': booking({ status: 'disputed' }), 'disputes/dispute_b1': { status: 'open', customerId: 'c1', workerId: 'w1' } });
  await assertFails(rate(as('c1')));
  await put({ 'disputes/dispute_b1': { status: 'decided', customerId: 'c1', workerId: 'w1' } });
  await assertSucceeds(rate(as('c1')));
  await assertFails(rate(as('c1')));
});

test('no invented review and no part of a star', async () => {
  await put({ ...people, 'workers/w1': rated(9, 2), 'bookings/b1': booking({ status: 'in_progress' }) });
  await assertFails(rate(as('c1')));
  await put({ 'bookings/b1': booking({ status: 'completed' }) });
  await assertFails(rate(as('c1'), 4.5));
  await assertFails(rate(as('w1')));
  await assertFails(rate(as('c2')));
});

/** Staff hide or restore a review, as moderateReview() does. */
const moderate = (db, hidden, { sum, count, reason = 'Abusive words', skipWorker = false, actor = 'a1' }) => {
  const batch = writeBatch(db);
  const lastAudit = auditIn(batch, db, { target: 'reviews/review_b1', action: 'adminModerateReview', actor, ...(reason ? { reason } : {}) });
  batch.update(doc(db, 'reviews/review_b1'), {
    hidden, moderatedBy: actor, moderatedAt: serverTimestamp(), moderationReason: reason, lastAudit,
  });
  if (!skipWorker) {
    batch.update(doc(db, 'workers/w1'), {
      ratingSum: sum, reviewCount: count, ratingAvg: count ? Math.round((sum / count) * 10) / 10 : 0, lastReviewId: 'review_b1',
    });
  }
  return batch.commit();
};

test('hiding a review removes it from the average at once (FR-ADM-029)', async () => {
  await put({ ...people, 'reviews/review_b1': review({ rating: 1 }), 'workers/w1': rated(14, 4) });
  const db = as('a1', supportAdmin);
  await assertFails(moderate(db, true, { sum: 13, count: 3, skipWorker: true }));
  await assertFails(moderate(db, true, { sum: 14, count: 4 }));
  await assertFails(moderate(db, true, { sum: 15, count: 3 }));
  await assertFails(moderate(db, true, { sum: 13, count: 3, reason: ' ' }));
  await assertFails(moderate(as('w1', supportAdmin), true, { sum: 13, count: 3, actor: 'w1' }));
  await assertSucceeds(moderate(db, true, { sum: 13, count: 3 }));
  assert.equal((await read('workers/w1')).ratingAvg, 4.3);
  await assertFails(moderate(db, true, { sum: 12, count: 2 }));
  await assertSucceeds(moderate(db, false, { sum: 14, count: 4, reason: 'Checked again' }));
});

test('hiding the only review leaves no rating', async () => {
  await put({ ...people, 'reviews/review_b1': review({ rating: 2 }), 'workers/w1': rated(2, 1) });
  await assertSucceeds(moderate(as('a1', supportAdmin), true, { sum: 0, count: 0 }));
});

test('a review of a deleted professional can still be hidden', async () => {
  await put({ ...people, 'reviews/review_b1': review({ rating: 2 }) });
  await assertSucceeds(moderate(as('a1', supportAdmin), true, { skipWorker: true }));
});
