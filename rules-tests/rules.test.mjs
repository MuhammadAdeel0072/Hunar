// Firestore rules emulator tests (Stage 6 scaffold - see README;
// not yet run: no Java/firebase-tools in the authoring VM).
import { readFileSync } from 'node:fs';
import { test, before, after, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  doc, setDoc, updateDoc, runTransaction, serverTimestamp, Timestamp,
} from 'firebase/firestore';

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
    projectId: 'hunar-near-me-2026',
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
