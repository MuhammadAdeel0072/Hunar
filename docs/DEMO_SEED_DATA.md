# Hunar Demo Seed Data (University Demonstration)

Owner-local Admin SDK seed: `tools/seed-demo.js`. It creates 52 clearly
labelled (`demoSeed: true`, "Demo …" names) Firestore records so the
Customer, Professional and Admin screens show realistic data. It is not
part of the Flutter app, contains no credentials, creates no Auth users,
passwords or custom claims, and does not change or publish rules.

## Recovered categories

From pre-deletion history (`fallbackCategories`): Electrician, Plumber,
AC Repair, Mechanic, Painter, Carpenter, Cleaning, Tailor, Cook,
Gardener (icons/order preserved). Tutor excluded (non-physical,
FR-CAT-005); More was a UI tile.

## Seeded records

- 10 categories (slug IDs matching `scripts/seed_firestore.mjs`)
- 3 demo customers, 6 demo professionals (5 approved, 1 under review)
  with matching `users` profiles, wallets for approved professionals
- 4 requests (2 open, 1 accepted, 1 completed), 4 offers,
  2 bookings (booked, completed), 1 review, 1 open dispute
- 3 notifications, 1 support ticket + history, 1 wallet commission
  transaction, 1 pending bank-transfer funding request,
  1 announcement, 1 chat + message

Demo customers/professionals are display records only and cannot sign
in; use real registered accounts to act as Customer/Professional, and
the seeded records populate discovery, Admin lists and dashboard counts.

## Run (owner Windows machine)

Copy `tools/seed-demo.js` into `D:\HunarAdminSetup` (where
`firebase-admin` and `service-account.json` already live), then:

```powershell
node seed-demo.js --dry-run
node seed-demo.js --service-account .\service-account.json
```

Idempotent: deterministic IDs, re-running creates no duplicates.
Existing documents without the demo marker are skipped, never
overwritten, so real data is preserved.

## Cleanup (demo records only)

```powershell
node seed-demo.js --cleanup --service-account .\service-account.json
```

Deletes only the deterministic seeded IDs that still carry
`demoSeed: true`.

## Verification

`node --test tools/seed-demo.test.js` — 7/7 (unique deterministic IDs,
marker on every doc, category recovery, worker/request/offer/booking
shapes and linkage, no credentials/claims, future bid expiry).
Live seeding is owner-run; published Firestore rules must be current
for all seeded collections to be readable in the app.
