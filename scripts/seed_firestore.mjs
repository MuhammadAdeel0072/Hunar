#!/usr/bin/env node
// Hunar Near Me - Firestore reference-data seed (v5.1.8).
//
// Seeds ONLY reference/config data the app expects. It never creates
// workers, users, reviews, requests or bookings - real people create
// those by registering in the app.
//
// Documents seeded (deterministic IDs, safe to re-run):
//   categories/{slug}      11 service categories (name, active,
//                          pricingMode, sortOrder, icon, baseFee)
//   settings/popularAreas  {areas: [{name, lat, lng, sortOrder}]}
//   settings/fees          {registrationFee, easypaisaNumber,
//                          jazzcashNumber, merchantAccount}
//   settings/system        {defaultRadiusKm, requestExpiryMinutes,
//                          otpMaxAttempts, otpCooldownSeconds,
//                          maintenanceMode, minAppVersion}
//   settings/support       {supportPhoneDisplay, supportPhoneIntl,
//                          supportWhatsAppUrl}
//   appConfig/branding     {logoUrl: '', updatedAt, updatedBy}
//
// Safety: by default a document that already exists is left untouched
// (create-if-missing), so re-running never resets the live logo, the
// merchant payment numbers, or an admin's category edits. --force
// overwrites only categories, settings/popularAreas and
// settings/system; branding, fees and support are always
// create-if-missing.
//
// Auth: uses the Firebase CLI login already on this machine
// (~/.config/configstore/firebase-tools.json, or $XDG_CONFIG_HOME).
// No service-account key is needed. Run `firebase login` first; if
// the stored access token has expired, run any firebase command
// (for example `firebase projects:list`) to refresh it, then re-run.
//
// Usage:
//   node scripts/seed_firestore.mjs --dry-run   # print payloads only
//   node scripts/seed_firestore.mjs             # seed missing docs
//   node scripts/seed_firestore.mjs --force     # refresh reference docs
//   node scripts/seed_firestore.mjs --project hunar-near-me-2026

import { readFileSync, existsSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const args = process.argv.slice(2);
const dryRun = args.includes('--dry-run');
const force = args.includes('--force');
const projectArg = args.indexOf('--project');
const project =
  (projectArg >= 0 && args[projectArg + 1]) ||
  process.env.FIREBASE_PROJECT ||
  'hunar-near-me-2026'; // the real Spark project; the old
  // 'hunar-near-me' default seeded the wrong project

if (args.includes('--help') || args.includes('-h')) {
  console.log(
    'Usage: node scripts/seed_firestore.mjs [--dry-run] [--force] [--project <id>]',
  );
  process.exit(0);
}

// ---------------------------------------------------------------- data
// Category names, order and icon assets match lib/core/data/categories.dart
// (the bundled fallback list). 'More' is a UI tile, not a trade, so it is
// not seeded. pricingMode follows the admin demo rows (AC Repair and
// Cleaning are fixed-price, the rest negotiable). baseFee is the typical
// starting fee in PKR shown for that trade; workers set their own fee.
// riskLevel (proposed, OD-24) decides which checks a professional needs.
// Tutor is not offered: work with children needs checks we do not have.
const categories = [
  ['electrician', 'Electrician', 'assets/images/cat_electrician.png', 'negotiable', 500, 'high'],
  ['plumber', 'Plumber', 'assets/images/cat_plumber.png', 'negotiable', 600, 'medium'],
  ['ac-repair', 'AC Repair', 'assets/images/cat_acrepair.png', 'fixed', 1000, 'high'],
  ['mechanic', 'Mechanic', 'assets/images/cat_mechanic.png', 'negotiable', 700, 'medium'],
  ['painter', 'Painter', 'assets/images/cat_painter.png', 'negotiable', 800, 'standard'],
  ['carpenter', 'Carpenter', 'assets/images/cat_carpenter.png', 'negotiable', 650, 'medium'],
  ['cleaning', 'Cleaning', 'assets/images/cat_cleaning.png', 'fixed', 1500, 'standard'],
  ['tailor', 'Tailor', 'assets/images/cat_tailor.png', 'negotiable', 400, 'standard'],
  ['cook', 'Cook', 'assets/images/cat_cook.png', 'negotiable', 2000, 'standard'],
  ['gardener', 'Gardener', 'assets/images/cat_gardener.png', 'negotiable', 600, 'standard'],
];

// Popular-area shortcuts the location UI offers (suggestion dropdown /
// map picker), stored in the exact shape Admin > Locations reads and
// writes: settings/popularAreas = {areas: [{name, lat, lng, sortOrder}]}.
const popularAreas = [
  ['Johar Town, Lahore', 31.4697, 74.2728],
  ['Gulberg, Lahore', 31.5204, 74.3587],
  ['DHA, Lahore', 31.48, 74.4],
  ['F-7, Islamabad', 33.7215, 73.054],
  ['Clifton, Karachi', 24.8138, 67.03],
];

const now = new Date().toISOString();

// forceable: --force may overwrite it. Everything else is always
// create-if-missing so live admin values are never clobbered.
const documents = [
  ...categories.map(([slug, name, icon, pricingMode, baseFee, riskLevel], i) => ({
    path: `categories/${slug}`,
    forceable: true,
    data: {
      name,
      active: true,
      pricingMode,
      riskLevel,
      sortOrder: i + 1,
      icon,
      baseFee,
      createdAt: now,
      updatedAt: now,
    },
  })),
  {
    path: 'settings/popularAreas',
    forceable: true,
    data: {
      areas: popularAreas.map(([name, lat, lng], i) => ({
        name,
        lat,
        lng,
        sortOrder: i + 1,
      })),
      updatedAt: now,
    },
  },
  {
    // Worker registration fee (Admin > Fee settings). Merchant numbers
    // start empty; the owner fills them in the Admin app. The worker
    // fee screen reads registrationFee from this document.
    path: 'settings/fees',
    forceable: false,
    data: {
      // Off during the pilot; Admin > Fee settings switches it on.
      registrationFeeEnabled: false,
      registrationFee: 500,
      easypaisaNumber: '',
      jazzcashNumber: '',
      merchantAccount: '',
      updatedAt: now,
    },
  },
  {
    // Defaults match Admin > System settings fallbacks.
    path: 'settings/system',
    forceable: true,
    data: {
      defaultRadiusKm: 10,
      requestExpiryMinutes: 15,
      otpMaxAttempts: 5,
      otpCooldownSeconds: 60,
      maintenanceMode: false,
      minAppVersion: '5.1.7',
      updatedAt: now,
    },
  },
  {
    // Support contact, matching the number shown in Help / Profile.
    path: 'settings/support',
    forceable: false,
    data: {
      supportPhoneDisplay: '0326 2630381',
      supportPhoneIntl: '+923262630381',
      supportWhatsAppUrl: 'https://wa.me/923262630381',
      updatedAt: now,
    },
  },
  {
    // Empty logoUrl = bundled default logo. Rules allow exactly
    // {logoUrl, updatedAt, updatedBy} on this document.
    path: 'appConfig/branding',
    forceable: false,
    data: { logoUrl: '', updatedAt: now, updatedBy: 'seed' },
  },
];

// ------------------------------------------------- Firestore REST values
function toValue(v) {
  if (v === null) return { nullValue: null };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') {
    return Number.isInteger(v)
      ? { integerValue: String(v) }
      : { doubleValue: v };
  }
  if (typeof v === 'string') {
    // ISO timestamps in createdAt/updatedAt become real timestamps.
    return /^\d{4}-\d{2}-\d{2}T/.test(v)
      ? { timestampValue: v }
      : { stringValue: v };
  }
  if (Array.isArray(v)) {
    return { arrayValue: { values: v.map(toValue) } };
  }
  return {
    mapValue: {
      fields: Object.fromEntries(
        Object.entries(v).map(([k, val]) => [k, toValue(val)]),
      ),
    },
  };
}

const toFields = (data) =>
  Object.fromEntries(Object.entries(data).map(([k, v]) => [k, toValue(v)]));

// ------------------------------------------------------------------ auth
function accessToken() {
  if (process.env.FIREBASE_ACCESS_TOKEN) {
    return process.env.FIREBASE_ACCESS_TOKEN;
  }
  const configHome =
    process.env.XDG_CONFIG_HOME || join(homedir(), '.config');
  const file = join(configHome, 'configstore', 'firebase-tools.json');
  if (!existsSync(file)) {
    throw new Error(
      `Firebase CLI login not found (${file}). Run: firebase login`,
    );
  }
  const config = JSON.parse(readFileSync(file, 'utf8'));
  const tokens = config.tokens || {};
  if (!tokens.access_token) {
    throw new Error('No access token in Firebase CLI config. Run: firebase login');
  }
  if (tokens.expires_at && Date.now() > tokens.expires_at) {
    throw new Error(
      'Firebase CLI access token has expired. Run any firebase command ' +
        '(for example: firebase projects:list) to refresh it, then re-run this script.',
    );
  }
  return tokens.access_token;
}

// ------------------------------------------------------------------ main
const base =
  `https://firestore.googleapis.com/v1/projects/${project}` +
  '/databases/(default)/documents';

async function main() {
  console.log(`Hunar Near Me Firestore seed - project: ${project}`);
  console.log(
    dryRun
      ? 'Mode: DRY RUN (nothing will be written)\n'
      : `Mode: ${force ? 'seed + force-refresh reference docs' : 'seed missing docs only'}\n`,
  );

  if (dryRun) {
    for (const doc of documents) {
      console.log(`PATCH ${base}/${doc.path}`);
      console.log(
        JSON.stringify({ fields: toFields(doc.data) }, null, 2),
      );
      console.log('');
    }
    console.log(
      `Dry run complete: ${documents.length} documents would be checked/seeded. Nothing was written.`,
    );
    return;
  }

  const token = accessToken();
  const headers = {
    Authorization: `Bearer ${token}`,
    'Content-Type': 'application/json',
  };
  let created = 0;
  let updated = 0;
  let skipped = 0;
  const failures = [];

  for (const doc of documents) {
    const url = `${base}/${doc.path}`;
    try {
      const existing = await fetch(url, { headers });
      if (existing.ok && !(force && doc.forceable)) {
        skipped += 1;
        console.log(`  skip    ${doc.path} (already exists)`);
        continue;
      }
      if (!existing.ok && existing.status !== 404) {
        const body = await existing.text();
        throw new Error(`GET failed (${existing.status}): ${body.slice(0, 300)}`);
      }
      const res = await fetch(url, {
        method: 'PATCH',
        headers,
        body: JSON.stringify({ fields: toFields(doc.data) }),
      });
      if (!res.ok) {
        const body = await res.text();
        throw new Error(`PATCH failed (${res.status}): ${body.slice(0, 300)}`);
      }
      if (existing.ok) {
        updated += 1;
        console.log(`  updated ${doc.path}`);
      } else {
        created += 1;
        console.log(`  created ${doc.path}`);
      }
    } catch (err) {
      failures.push(doc.path);
      console.error(`  FAILED  ${doc.path}: ${err.message}`);
    }
  }

  console.log(
    `\nDone: ${created} created, ${updated} updated, ${skipped} skipped, ${failures.length} failed.`,
  );
  if (failures.length > 0) {
    console.error(
      'Some documents failed. Check the messages above (login, project ' +
        'access, Firestore enabled), fix, and re-run - the script is safe to re-run.',
    );
    process.exitCode = 1;
  } else {
    console.log(
      'Reference data is in place. Open the app: categories and popular ' +
        'areas now come from Firestore. No workers/users were created.',
    );
  }
}

main().catch((err) => {
  console.error(`Seed failed: ${err.message}`);
  process.exitCode = 1;
});
