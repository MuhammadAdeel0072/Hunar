# Hunar

Local skilled-worker marketplace for Pakistan (Islamabad/Rawalpindi
pilot area): customers post a job, approved professionals bid,
one winner is booked, they chat, track, complete, pay the
professional directly, and review. Hunar records payments; it
never holds service money. Commission is a global
admin-configurable rate (initially 5%), reserved from the
professional's wallet on booking acceptance and deducted on
completion.

**Status: Firebase Spark pilot, not production-ready.** See
`docs/KNOWN_LIMITATIONS.md` and `docs/PILOT_LAUNCH_CHECKLIST.md`
before any launch claim.

## Stack and hard constraints

- Flutter app at the repo root (Riverpod, go_router).
  Pinned SDK: **Flutter 3.50.1 / Dart 3.14** (CI enforces this).
- Firebase project **`hunar-near-me-2026`**, **free Spark plan
  only**: no Blaze, no billing, no Cloud Functions deployment,
  no paid services. Anything that needs a trusted server
  (Safepay crediting automation, FCM push sending, scheduled
  jobs, payouts) is deferred or done as a clearly-labelled local
  demo (`backend-demo/`, Safepay Sandbox + tunnel, $0/month).
- Auth is **email/password with email verification only**.
  There is no phone/SMS verification.
- Firestore is the database; `firestore.rules` is the security
  boundary. **The owner publishes rules manually** in the
  Firebase Console; nothing in this repo auto-deploys rules.
- Chat media, profile photos and portfolio images travel as
  capped base64 inside Firestore documents (650 KB raw cap),
  because Storage buckets require Blaze. `storage.rules` is
  kept closed-by-default for a future bucket.
- Maps are free OpenStreetMap/CARTO tiles; no Google Maps key.

## Two builds from one codebase

| Build | Command | Who |
|---|---|---|
| Public (default) | `flutter build apk --release --flavor public --dart-define=ADMIN_BUILD=false` | Everyone: customer + worker, **no admin code** |
| Private Admin | `flutter build apk --release --flavor admin --dart-define=ADMIN_BUILD=true` | Owner only |

`ADMIN_BUILD` defaults to **false** (fail-closed): forgetting
the define produces a public build, never an admin build.
Admin access itself is email/password, a code from an
authenticator app (TOTP) and Firebase custom claims
(`adminRole`/`adminModules`), given only with
`scripts/r1/admin_roles.mjs`; there is no admin
self-registration. Never share the Admin APK. The order of an R1
release is in `scripts/r1/README.md`.

Web (public only): `flutter build web --release
--dart-define=ADMIN_BUILD=false --base-href /Hunar/`
deployed to GitHub Pages by `.github/workflows/pages.yml`.

## Run locally

```powershell
flutter pub get
flutter run --flavor public --dart-define=ADMIN_BUILD=false
# owner admin build:
flutter run --flavor admin --dart-define=ADMIN_BUILD=true
```

Reference data seed (categories/settings, create-if-missing,
safe to re-run; needs `firebase login` first):

```powershell
node scripts/seed_firestore.mjs --dry-run
node scripts/seed_firestore.mjs
```

## CI and release

GitHub Actions (`.github/workflows/`), all pinned to Flutter
3.50.1. Pages and APK builds start only after every `ci.yml`
check passes:

- `ci.yml` — runs on every pull request, and is called by the two
  workflows below. It runs `flutter analyze` (errors and warnings
  fatal; infos reported), `flutter test`, and the Firestore rules
  tests in the emulator.
- `pages.yml` — on push to `main`: checks, then build web with
  `ADMIN_BUILD=true` and deploy GitHub Pages.
- `build-apk.yml` — **manual only** until a release signing key and
  release process exist: checks, then build the public-flavour APK.
  It is published as `hunar.apk` to the GitHub Release tagged
  `latest` only when it is release-signed. Without the signing
  secrets the debug-signed APK is kept for 7 days as a test
  artifact of the run and is not released.

Golden images are generated on Linux with the pinned SDK and must
be visually reviewed; do not blindly `--update-goldens`.

`pubspec.lock` note: the lockfile may drift from `pubspec.yaml`
(it was generated on a newer SDK than some checkouts). CI runs
plain `flutter pub get`, not `--enforce-lockfile`, until the
lockfile is regenerated and committed with Flutter 3.50.1;
then switch CI to `--enforce-lockfile`.

## Android signing

Release signing needs the owner's upload keystore — none is
committed and none must be invented.

- Local: create `android/key.properties` (gitignored) with
  `storeFile`, `storePassword`, `keyAlias`, `keyPassword`
  (`storeFile` is relative to `android/app/`).
- CI: set secrets `ANDROID_KEYSTORE_BASE64`,
  `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`,
  `ANDROID_KEY_PASSWORD`.
- Fail-closed: with `HUNAR_REQUIRE_RELEASE_SIGNING=true` (CI
  sets it when secrets exist) a missing/incomplete keystore
  **fails the build**. Without it, builds fall back to debug
  signing with a loud warning, as the current pilot APK does.
  Debug-signed APKs are pilot-only, not Play Store ready.

## Rules tests

Firestore rules have emulator tests in `rules-tests/` (see its
README). CI runs them on every pull request. They cover only part
of the rules so far.

## Legacy directories (report-only)

`admin/`, `backend/`, `flutter_app/`, `otp-backend/`,
`android_snippets/`, `web-app/` are legacy/orphaned code kept
for reference. They are not built, deployed, or depended on by
the Flutter app, and are not deleted without owner approval.
The legacy NestJS dev database password that was hardcoded in
`docker-compose.yml`/`scripts/setup-env.ps1` has been replaced
with a generated/env value; the old value remains in git
history, so treat it as compromised and rotate any local
Postgres volume that still uses it.

## Docs

SRS/SDA and phase docs live in `docs/` (`SRS_HUNAR_CURRENT.md`,
`SDA_HUNAR.md`, `PHASE_*.md`). The visible app name is only
"Hunar" everywhere.
