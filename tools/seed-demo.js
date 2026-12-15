#!/usr/bin/env node
/**
 * Hunar university-demonstration seed data (owner-local only).
 *
 * Creates clearly-labelled demo records in Firestore so Customer,
 * Professional and Admin screens show realistic data for a teacher demo.
 * This script is NOT part of the Flutter app and contains NO credentials:
 * it uses the owner's local Admin SDK service account, whose path is
 * supplied at runtime and must never be committed.
 *
 * Safety guarantees:
 *  - Deterministic document IDs (demo_* / category slugs): re-running
 *    never duplicates records (idempotent).
 *  - Every seeded document carries `demoSeed: true`.
 *  - A document that already exists WITHOUT the demo marker is never
 *    overwritten (real data is preserved); it is skipped and reported.
 *  - `--cleanup` deletes ONLY the deterministic seeded IDs and only
 *    when they still carry the demo marker.
 *  - No passwords, Auth users, or custom claims are created. Demo
 *    customers/professionals are Firestore profile records for display
 *    in discovery/admin lists; they cannot sign in.
 *  - Firestore rules are not read, changed, or published.
 *
 * Usage (from a folder where firebase-admin is installed, e.g.
 * D:\HunarAdminSetup, with this file copied there):
 *   node seed-demo.js --dry-run
 *   node seed-demo.js --service-account C:\path\service-account.json
 *   node seed-demo.js --cleanup --service-account C:\path\service-account.json
 * Or set GOOGLE_APPLICATION_CREDENTIALS to the service-account path.
 */
'use strict';

const MARKER = { demoSeed: true, demoSeedVersion: 1 };
const HOUR = 3600e3;
const DAY = 24 * HOUR;

// Categories recovered from pre-deletion history
// (lib/core/data/categories.dart fallbackCategories + scripts/
// seed_firestore.mjs). 'Tutor' is excluded (non-physical, SRS FR-CAT-005)
// and 'More' was a UI tile, not a trade. Slug IDs match the existing
// reference seed so categories are never duplicated.
const CATEGORIES = [
  ['electrician', 'Electrician', 'assets/images/cat_electrician.png', 'negotiable', 500],
  ['plumber', 'Plumber', 'assets/images/cat_plumber.png', 'negotiable', 600],
  ['ac-repair', 'AC Repair', 'assets/images/cat_acrepair.png', 'fixed', 1000],
  ['mechanic', 'Mechanic', 'assets/images/cat_mechanic.png', 'negotiable', 700],
  ['painter', 'Painter', 'assets/images/cat_painter.png', 'negotiable', 800],
  ['carpenter', 'Carpenter', 'assets/images/cat_carpenter.png', 'negotiable', 650],
  ['cleaning', 'Cleaning', 'assets/images/cat_cleaning.png', 'fixed', 1500],
  ['tailor', 'Tailor', 'assets/images/cat_tailor.png', 'negotiable', 400],
  ['cook', 'Cook', 'assets/images/cat_cook.png', 'negotiable', 2000],
  ['gardener', 'Gardener', 'assets/images/cat_gardener.png', 'negotiable', 600],
];

const geo = (lat, lng) => ({ __geo: [lat, lng] });
const ts = (d) => ({ __ts: d.toISOString() });

function buildSeedDocuments(now = new Date()) {
  const docs = [];
  const add = (path, data) => docs.push({ path, data: { ...data, ...MARKER } });
  const at = (ms) => ts(new Date(now.getTime() + ms));

  CATEGORIES.forEach(([slug, name, icon, pricingMode, baseFee], i) =>
    add(`categories/${slug}`, {
      name, active: true, pricingMode, sortOrder: i + 1, icon, baseFee,
      createdAt: at(-30 * DAY), updatedAt: at(-30 * DAY),
    }));

  const customers = [
    ['demo_customer_1', 'Demo Customer — Ahmed Raza', 'F-7, Islamabad'],
    ['demo_customer_2', 'Demo Customer — Fatima Khan', 'G-11, Islamabad'],
    ['demo_customer_3', 'Demo Customer — Bilal Hussain', 'Bahria Town, Rawalpindi'],
  ];
  for (const [id, name] of customers)
    add(`users/${id}`, {
      name, mobile: '', emailVerified: true, phoneVerified: false,
      authMethods: ['email'], language: 'en', roles: ['customer'],
      status: 'active', termsVersion: '1.2',
      createdAt: at(-20 * DAY),
    });

  // [id, name, trade, area, lat, lng, fee, rating, reviews, years, status, available, services]
  const workers = [
    ['demo_worker_1', 'Demo Pro — Imran Electrician', 'Electrician', 'F-7, Islamabad', 33.7215, 73.054, 600, 4.8, 23, 8, 'approved', true, ['Wiring repair', 'Fan installation', 'UPS wiring']],
    ['demo_worker_2', 'Demo Pro — Naveed Plumber', 'Plumber', 'G-11, Islamabad', 33.6844, 72.987, 700, 4.7, 18, 6, 'approved', true, ['Leak repair', 'Bathroom fitting']],
    ['demo_worker_3', 'Demo Pro — Shahid AC Technician', 'AC Repair', 'I-8, Islamabad', 33.671, 73.074, 1200, 4.9, 31, 10, 'approved', true, ['AC service', 'Gas refill', 'AC installation']],
    ['demo_worker_4', 'Demo Pro — Tariq Carpenter', 'Carpenter', 'Bahria Town, Rawalpindi', 33.528, 73.104, 800, 4.6, 12, 7, 'approved', false, ['Door repair', 'Wardrobe making']],
    ['demo_worker_5', 'Demo Pro — Ayesha Cleaning', 'Cleaning', 'DHA, Islamabad', 33.52, 73.13, 1500, 4.8, 27, 4, 'approved', true, ['Deep cleaning', 'Sofa cleaning']],
    ['demo_worker_6', 'Demo Pro — Usman Painter', 'Painter', 'F-10, Islamabad', 33.693, 72.99, 900, 0, 0, 5, 'under_review', false, ['Room painting', 'Wall putty']],
  ];
  for (const [id, name, trade, area, lat, lng, fee, rating, reviews, years, status, available, services] of workers) {
    add(`users/${id}`, {
      name, mobile: '', emailVerified: true, phoneVerified: false,
      authMethods: ['email'], language: 'en', roles: ['worker'],
      status: 'active', termsVersion: '1.2', createdAt: at(-25 * DAY),
    });
    add(`workers/${id}`, {
      displayName: name, categories: [trade], mainTrade: trade,
      bio: `Demo professional profile for university demonstration. ${years} years of ${trade} experience in ${area}.`,
      areaLabel: area, base: geo(lat, lng), baseFee: fee, radiusKm: 10,
      experienceYears: years, services, status, available,
      ratingAvg: rating, reviewCount: reviews, verifiedId: status === 'approved',
      feeStatus: 'verified', createdAt: at(-25 * DAY), updatedAt: at(-2 * DAY),
    });
    if (status === 'approved')
      add(`wallets/${id}`, {
        workerId: id, availablePaisa: 250000, reservedPaisa: 0,
        currency: 'PKR', updatedAt: at(-1 * DAY),
      });
  }

  const loc = (lat, lng, area) => ({
    geo: geo(lat, lng), address: `${area} (demo)`, areaLabel: area,
    landmark: '', addressVerified: true, savedAt: at(-1 * DAY),
  });
  const requests = [
    // id, customer, category, sub, desc, lat, lng, area, price, status, notified, ageMs
    ['demo_request_1', 'demo_customer_1', 'Electrician', 'Fan installation', 'Demo: install two ceiling fans and check wiring.', 33.7215, 73.054, 'F-7, Islamabad', 1500, 'open', ['demo_worker_1'], -2 * HOUR],
    ['demo_request_2', 'demo_customer_2', 'Plumber', 'Leak repair', 'Demo: kitchen sink pipe leaking, needs repair today.', 33.6844, 72.987, 'G-11, Islamabad', 1200, 'open', ['demo_worker_2'], -5 * HOUR],
    ['demo_request_3', 'demo_customer_3', 'AC Repair', 'AC service', 'Demo: 1.5 ton split AC general service.', 33.528, 73.104, 'Bahria Town, Rawalpindi', 3500, 'accepted', ['demo_worker_3'], -2 * DAY],
    ['demo_request_4', 'demo_customer_1', 'Cleaning', 'Deep cleaning', 'Demo: full house deep cleaning before guests arrive.', 33.7215, 73.054, 'F-7, Islamabad', 6000, 'completed', ['demo_worker_5'], -6 * DAY],
  ];
  for (const [id, customerId, category, subService, description, lat, lng, area, price, status, notified, age] of requests)
    add(`requests/${id}`, {
      customerId, category, subService, description,
      location: loc(lat, lng, area), geo: geo(lat, lng),
      proposedPrice: price, scheduledAt: at(age + DAY), status,
      notifiedWorkerIds: notified, notifiedCount: notified.length,
      offerCount: 1, bidDurationHours: 24, extensionUsed: false,
      publishedAt: at(age), expiresAt: at(age + 24 * HOUR), createdAt: at(age),
    });

  const offers = [
    ['demo_request_1', 'demo_worker_1', 'Demo Pro — Imran Electrician', 'Electrician', 1400, 'Demo bid: can visit this evening.', 'pending'],
    ['demo_request_2', 'demo_worker_2', 'Demo Pro — Naveed Plumber', 'Plumber', 1100, 'Demo bid: available within one hour.', 'pending'],
    ['demo_request_3', 'demo_worker_3', 'Demo Pro — Shahid AC Technician', 'AC Repair', 3200, 'Demo bid: includes filter wash.', 'accepted'],
    ['demo_request_4', 'demo_worker_5', 'Demo Pro — Ayesha Cleaning', 'Cleaning', 5500, 'Demo bid: team of two, same day.', 'accepted'],
  ];
  for (const [requestId, workerId, workerName, category, price, message, status] of offers)
    add(`offers/${requestId}_${workerId}`, {
      requestId, workerId, workerName, category, price, etaMinutes: 60,
      message, status, createdAt: at(-1 * HOUR),
    });

  const bookings = [
    ['demo_request_3', 'demo_customer_3', 'demo_worker_3', 'Demo Pro — Shahid AC Technician', 'AC Repair', 3200, 'booked', -2 * DAY],
    ['demo_request_4', 'demo_customer_1', 'demo_worker_5', 'Demo Pro — Ayesha Cleaning', 'Cleaning', 5500, 'completed', -6 * DAY],
  ];
  for (const [requestId, customerId, workerId, workerName, category, agreedPrice, status, age] of bookings)
    add(`bookings/booking_${requestId}`, {
      requestId, customerId, workerId, workerName, category, agreedPrice,
      offerId: `${requestId}_${workerId}`, scheduledAt: at(age + DAY),
      status, createdAt: at(age),
      ...(status === 'completed' ? { completedAt: at(age + 2 * DAY) } : {}),
    });

  add('reviews/review_booking_demo_request_4', {
    bookingId: 'booking_demo_request_4', requestId: 'demo_request_4',
    customerId: 'demo_customer_1', workerId: 'demo_worker_5',
    rating: 5, text: 'Demo review: excellent deep cleaning, on time and thorough.',
    hidden: false, createdAt: at(-4 * DAY),
  });

  add('disputes/dispute_booking_demo_request_3', {
    bookingId: 'booking_demo_request_3', requestId: 'demo_request_3',
    customerId: 'demo_customer_3', workerId: 'demo_worker_3',
    reason: 'Demo dispute example for Admin review demonstration.',
    status: 'open', commissionState: 'deducted_frozen', createdAt: at(-12 * HOUR),
  });

  const notifications = [
    ['demo_notif_1', 'demo_customer_1', 'demo_worker_1', 'new_offer', 'New offer received', 'Demo: Imran Electrician sent an offer.', 'demo_request_1'],
    ['demo_notif_2', 'demo_worker_2', 'demo_customer_2', 'new_request', 'New Plumber request near you', 'Demo: kitchen sink leak repair.', 'demo_request_2'],
    ['demo_notif_3', 'demo_customer_3', 'demo_worker_3', 'booking_update', 'Booking confirmed', 'Demo: your AC service booking is confirmed.', 'demo_request_3'],
  ];
  for (const [id, userId, senderId, type, title, body, requestId] of notifications)
    add(`notifications/${id}`, {
      userId, senderId, type, title, body, requestId, read: false,
      createdAt: at(-1 * HOUR),
    });

  add('supportTickets/demo_ticket_1', {
    userId: 'demo_customer_2', category: 'booking', subject: 'Demo: reschedule question',
    description: 'Demo support ticket for Admin demonstration.',
    priority: 'normal', status: 'open', reply: '', assignedTo: '',
    createdAt: at(-8 * HOUR), updatedAt: at(-8 * HOUR),
  });
  add('supportTickets/demo_ticket_1/history/demo_history_1', {
    actorId: 'demo_customer_2', action: 'created',
    note: 'Demo ticket created.', createdAt: at(-8 * HOUR),
  });

  add('walletTransactions/demo_wallet_tx_1', {
    workerId: 'demo_worker_5', type: 'commission_deducted', amountPaisa: 27500,
    currency: 'PKR', status: 'completed', bookingId: 'booking_demo_request_4',
    reference: 'demo-commission-booking_demo_request_4', actorId: 'system',
    createdAt: at(-4 * DAY),
  });
  add('walletFundingRequests/demo_worker_1_demo-bank-1', {
    workerId: 'demo_worker_1', method: 'bank_transfer', amountPaisa: 100000,
    reference: 'demo-bank-1', senderName: 'Demo Pro — Imran Electrician',
    status: 'pending', createdAt: at(-6 * HOUR),
  });

  add('announcements/demo_announcement_1', {
    title: 'Demo announcement', body: 'Welcome to the Hunar university demonstration.',
    audience: 'all', active: true, createdAt: at(-1 * DAY),
  });

  add('chats/demo_chat_1', {
    participants: ['demo_customer_3', 'demo_worker_3'],
    requestId: 'demo_request_3', bookingId: 'booking_demo_request_3',
    lastMessage: 'Demo: I will arrive at the scheduled time.',
    lastMessageAt: at(-3 * HOUR), createdAt: at(-2 * DAY),
  });
  add('chats/demo_chat_1/messages/demo_message_1', {
    senderId: 'demo_worker_3', text: 'Demo: I will arrive at the scheduled time.',
    createdAt: at(-3 * HOUR),
  });

  return docs;
}

function convert(value, admin) {
  if (Array.isArray(value)) return value.map((v) => convert(v, admin));
  if (value && typeof value === 'object') {
    if (value.__geo) return new admin.GeoPoint(value.__geo[0], value.__geo[1]);
    if (value.__ts) return admin.Timestamp.fromDate(new Date(value.__ts));
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, convert(v, admin)]));
  }
  return value;
}

async function run({ cleanup = false, dryRun = false, serviceAccountPath = null } = {}) {
  const docs = buildSeedDocuments();
  if (dryRun) {
    for (const d of docs) console.log(`${cleanup ? 'DELETE' : 'SEED'} ${d.path}`);
    console.log(`${docs.length} demo documents (${cleanup ? 'cleanup' : 'seed'} dry-run).`);
    return { total: docs.length };
  }
  let appMod, fsMod;
  try { appMod = require('firebase-admin/app'); fsMod = require('firebase-admin/firestore'); }
  catch { throw new Error('firebase-admin not found. Run from a folder where it is installed (e.g. D:\\HunarAdminSetup).'); }
  const credential = serviceAccountPath
    ? appMod.cert(require(require('path').resolve(serviceAccountPath)))
    : appMod.applicationDefault();
  const app = appMod.getApps().length ? appMod.getApps()[0] : appMod.initializeApp({ credential });
  const db = fsMod.getFirestore(app);
  const admin = { GeoPoint: fsMod.GeoPoint, Timestamp: fsMod.Timestamp };
  let written = 0, skipped = 0, deleted = 0;
  for (const { path, data } of docs) {
    const ref = db.doc(path);
    const snap = await ref.get();
    if (cleanup) {
      if (snap.exists && snap.data().demoSeed === true) { await ref.delete(); deleted++; }
      else skipped++;
    } else if (snap.exists && snap.data().demoSeed !== true) {
      console.log(`SKIP (real data preserved): ${path}`); skipped++;
    } else {
      await ref.set(convert(data, admin)); written++;
    }
  }
  console.log(cleanup
    ? `Cleanup done: ${deleted} demo docs deleted, ${skipped} skipped.`
    : `Seed done: ${written} demo docs written, ${skipped} skipped.`);
  return { written, skipped, deleted, total: docs.length };
}

if (require.main === module) {
  const args = process.argv.slice(2);
  const saIndex = args.indexOf('--service-account');
  run({
    cleanup: args.includes('--cleanup'),
    dryRun: args.includes('--dry-run'),
    serviceAccountPath: saIndex >= 0 ? args[saIndex + 1] : null,
  }).catch((e) => { console.error(e.message); process.exit(1); });
}

module.exports = { buildSeedDocuments, CATEGORIES, run };
