// Firestore rules emulator tests (see README). Run in CI by ci.yml.
import { readFileSync } from 'node:fs';
import { test, before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, getDoc, setDoc, updateDoc, runTransaction, serverTimestamp, Timestamp,
} from 'firebase/firestore';
import { audited } from './helpers.mjs';

const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');
let env;

const verified = (uid) => env.authenticatedContext(uid, {
  email: `${uid}@example.com`, email_verified: true,
}).firestore();

async function seed(fn) {
  await env.withSecurityRulesDisabled(async (ctx) => fn(ctx.firestore()));
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-hunar',
    firestore: { rules, host: '127.0.0.1', port: 8080 },
  });
});
after(async () => { await env.cleanup(); });
beforeEach(async () => { await env.clearFirestore(); });

async function seedCompletedBooking() {
  await seed(async (db) => {
    await setDoc(doc(db, 'workers/w1'), {
      status: 'approved', ratingAvg: 0, reviewCount: 0, ratingSum: 0,
    });
    await setDoc(doc(db, 'bookings/b1'), {
      customerId: 'c1', workerId: 'w1', status: 'completed',
      reviewed: false, agreedPrice: 1000,
    });
    await setDoc(doc(db, 'users/c1'), { name: 'Customer', status: 'active' });
  });
}

function reviewTx(db, { rating = 5, sumDelta = rating, countDelta = 1 } = {}) {
  return runTransaction(db, async (tx) => {
    tx.set(doc(db, 'reviews/review_b1'), {
      bookingId: 'b1', workerId: 'w1', customerId: 'c1',
      customerName: 'Customer', rating, text: 'great',
      hidden: false, createdAt: serverTimestamp(),
    });
    tx.update(doc(db, 'bookings/b1'), { reviewed: true });
    tx.update(doc(db, 'workers/w1'), {
      ratingAvg: rating, reviewCount: countDelta, ratingSum: sumDelta,
      lastReviewId: 'review_b1', lastReviewBookingId: 'b1',
    });
  });
}

test('rating aggregate: exact transaction succeeds', async () => {
  await seedCompletedBooking();
  await assertSucceeds(reviewTx(verified('c1')));
});

test('rating aggregate: inflated sum fails', async () => {
  await seedCompletedBooking();
  await assertFails(reviewTx(verified('c1'), { rating: 5, sumDelta: 50 }));
});

test('rating aggregate: duplicate review fails', async () => {
  await seedCompletedBooking();
  await assertSucceeds(reviewTx(verified('c1')));
  await assertFails(reviewTx(verified('c1')));
});

test('worker cannot edit own rating fields', async () => {
  await seedCompletedBooking();
  await assertFails(updateDoc(doc(verified('w1'), 'workers/w1'), {
    ratingAvg: 5, reviewCount: 99,
  }));
});

test('reviewed flag: worker cannot flip, customer needs review doc', async () => {
  await seedCompletedBooking();
  await assertFails(updateDoc(doc(verified('w1'), 'bookings/b1'),
    { reviewed: true }));
  await assertFails(updateDoc(doc(verified('c1'), 'bookings/b1'),
    { reviewed: true }));
});

test('request extension: exact +24h once', async () => {
  const expires = Timestamp.fromMillis(Date.now() + 2 * 3600e3);
  await seed(async (db) => {
    await setDoc(doc(db, 'requests/r1'), {
      customerId: 'c1', status: 'open', extensionUsed: false,
      expiresAt: expires,
    });
  });
  const db = verified('c1');
  const extended = Timestamp.fromMillis(expires.toMillis() + 24 * 3600e3);
  await assertSucceeds(updateDoc(doc(db, 'requests/r1'),
    { expiresAt: extended, extensionUsed: true }));
  // second extension fails
  await assertFails(updateDoc(doc(db, 'requests/r1'), {
    expiresAt: Timestamp.fromMillis(extended.toMillis() + 24 * 3600e3),
    extensionUsed: true,
  }));
});

test('request extension: non-+24h expiry fails', async () => {
  const expires = Timestamp.fromMillis(Date.now() + 2 * 3600e3);
  await seed(async (db) => {
    await setDoc(doc(db, 'requests/r2'), {
      customerId: 'c1', status: 'open', extensionUsed: false,
      expiresAt: expires,
    });
  });
  await assertFails(updateDoc(doc(verified('c1'), 'requests/r2'), {
    expiresAt: Timestamp.fromMillis(expires.toMillis() + 48 * 3600e3),
    extensionUsed: true,
  }));
});

function messageShape(senderId, clientId) {
  return {
    senderId, type: 'text', text: 'hello', reactions: {},
    starredBy: [], deletedFor: [], deletedForEveryone: false,
    deliveredTo: [], readBy: [], forwarded: false,
    clientId, createdAt: serverTimestamp(),
  };
}

async function seedChat() {
  await seed(async (db) => {
    await setDoc(doc(db, 'chats/c1_w1'), {
      participants: ['c1', 'w1'], participantIds: ['c1', 'w1'],
      customerId: 'c1', workerId: 'w1', blockedBy: [],
      lastMessage: '', lastSenderId: '',
      unreadCounts: { c1: 0, w1: 0 }, typing: {},
      pinnedBy: [], mutedBy: [], archivedBy: [],
    });
  });
}

test('chat: deterministic msg id succeeds, mismatch fails', async () => {
  await seedChat();
  const db = verified('c1');
  await assertSucceeds(setDoc(
    doc(db, 'chats/c1_w1/messages/msg_c1_123'), messageShape('c1', '123')));
  await assertFails(setDoc(
    doc(db, 'chats/c1_w1/messages/msg_c1_999'), messageShape('c1', '123')));
});

test('chat: non-participant cannot send', async () => {
  await seedChat();
  await assertFails(setDoc(
    doc(verified('x1'), 'chats/c1_w1/messages/msg_x1_1'),
    messageShape('x1', '1')));
});

// ---- Registration fee paid from the wallet ----
// Same writes as payRegistrationFeeThroughWallet() in
// lib/core/data/registration_fee_payment.dart: wallet, ledger and
// worker move together or not at all. No settings/fees document is
// seeded unless a test needs one, so the fee is the Rs. 500 default.
const FEE = 50000;

async function seedFeeWorker(availablePaisa,
  { fees = { registrationFeeEnabled: true, registrationFee: FEE / 100 } } = {}) {
  await seed(async (db) => {
    await setDoc(doc(db, 'users/w1'), { name: 'Worker', status: 'active' });
    await setDoc(doc(db, 'workers/w1'), {
      status: 'approved', feeRequired: true, feeStatus: 'unpaid',
    });
    await setDoc(doc(db, 'wallets/w1'), {
      workerId: 'w1', availablePaisa, reservedPaisa: 0, currency: 'PKR',
    });
    if (fees) await setDoc(doc(db, 'settings/fees'), fees);
  });
}

function payFee(db, balanceBefore, amount) {
  return runTransaction(db, async (tx) => {
    tx.set(doc(db, 'wallets/w1'), {
      workerId: 'w1', availablePaisa: balanceBefore - amount,
      reservedPaisa: 0, currency: 'PKR', lastOp: 'registration_fee',
      lastOpRef: 'registration_fee', updatedAt: serverTimestamp(),
    });
    tx.set(doc(db, 'walletTransactions/regfee_w1'), {
      workerId: 'w1', type: 'registration_fee', amountPaisa: amount,
      currency: 'PKR', status: 'completed', reference: 'registration_fee',
      actorId: 'w1', createdAt: serverTimestamp(),
    });
    tx.update(doc(db, 'workers/w1'), {
      feeStatus: 'verified', feeVerifiedRef: 'wallet',
      feePaidAt: serverTimestamp(), updatedAt: serverTimestamp(),
    });
  });
}

async function feeState() {
  let out;
  await seed(async (db) => {
    out = {
      balance: (await getDoc(doc(db, 'wallets/w1'))).data().availablePaisa,
      feeStatus: (await getDoc(doc(db, 'workers/w1'))).data().feeStatus,
      charged: (await getDoc(doc(db, 'walletTransactions/regfee_w1'))).exists(),
    };
  });
  return out;
}

test('registration fee: a balance equal to the fee is accepted', async () => {
  await seedFeeWorker(FEE);
  await assertSucceeds(payFee(verified('w1'), FEE, FEE));
  assert.deepEqual(await feeState(),
    { balance: 0, feeStatus: 'verified', charged: true });
});

test('registration fee: a balance one paisa short is refused', async () => {
  await seedFeeWorker(FEE - 1);
  await assertFails(payFee(verified('w1'), FEE - 1, FEE));
  assert.deepEqual(await feeState(),
    { balance: FEE - 1, feeStatus: 'unpaid', charged: false });
});

test('registration fee: an amount below the fee is refused', async () => {
  await seedFeeWorker(FEE);
  await assertFails(payFee(verified('w1'), FEE, FEE - 1));
  assert.deepEqual(await feeState(),
    { balance: FEE, feeStatus: 'unpaid', charged: false });
});

test('registration fee: the amount follows settings/fees', async () => {
  await seedFeeWorker(75000,
    { fees: { registrationFeeEnabled: true, registrationFee: 750 } });
  await assertFails(payFee(verified('w1'), 75000, FEE));
  await assertSucceeds(payFee(verified('w1'), 75000, 75000));
});

test('registration fee: nothing can be paid while it is off or not set', async () => {
  for (const fees of [
    null, { registrationFee: 500 },
    { registrationFeeEnabled: false, registrationFee: 500 },
    { registrationFeeEnabled: 'true', registrationFee: 500 },
    { registrationFeeEnabled: true },
    { registrationFeeEnabled: true, registrationFee: '500' },
    { registrationFeeEnabled: true, registrationFee: 0 },
  ]) {
    await env.clearFirestore();
    await seedFeeWorker(FEE * 2, { fees });
    await assertFails(payFee(verified('w1'), FEE * 2, FEE));
    await assertFails(setDoc(doc(verified('w1'), 'feePayments/p1'), {
      workerId: 'w1', status: 'pending', amount: 500,
    }));
    assert.deepEqual(await feeState(),
      { balance: FEE * 2, feeStatus: 'unpaid', charged: false }, JSON.stringify(fees));
  }
});

test('registration fee: a fee payment can be sent while it is on', async () => {
  await seedFeeWorker(0);
  await assertSucceeds(setDoc(doc(verified('w1'), 'feePayments/p1'), {
    workerId: 'w1', status: 'pending', amount: 500,
  }));
});

test('registration fee: the switch must be true or false', async () => {
  const db = env.authenticatedContext('a1', {
    adminRole: 'superAdmin', firebase: { sign_in_second_factor: 'totp' },
  }).firestore();
  const save = (registrationFeeEnabled) => audited(db, 'settings/fees',
    { registrationFeeEnabled, registrationFee: 500 },
    { action: 'fee_settings_change', create: true });
  await assertSucceeds(save(true));
  await assertSucceeds(save(false));
  await assertFails(save('yes'));
  await assertFails(setDoc(doc(verified('w1'), 'settings/fees'),
    { registrationFeeEnabled: true, registrationFee: 1 }));
});
