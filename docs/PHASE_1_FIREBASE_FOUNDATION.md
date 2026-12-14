# Hunar — Phase 1: Firebase Foundation & Architecture

Branch: `fix/hunar-lib-test-stabilization` (starting commit `71e49ca`).
Status: **Project created 2026-12-14** — Hunar (`hunar-near-me-2026`, Spark, asia-south1 Firestore, Email/Password only, Android registered). iOS registered com.adeel.hunar with GoogleService-Info.plist integrated; App Check enforcement OFF. Rules/index deployment and local verification remain. Changes uncommitted pending owner review; no billing enabled.

## Already implemented and reused

- FlutterFire packages: `firebase_core`, `firebase_auth`,
  `cloud_firestore`, `firebase_messaging` (receiving-capable; sending
  deferred), plus legacy `firebase_storage`/`cloud_functions` references
  in existing code (not used by the new Spark project design).
- `Firebase.initializeApp()` in `lib/main.dart` with safe failure handling:
  the app still opens if Firebase cannot start.
- Extensive `firestore.rules` (role claims, ownership, field whitelists,
  deny-by-default catch-all) and `firestore.indexes.json`.
- Existing models/repositories/services under `lib/features/**` and
  `lib/core/**`; UI/UX untouched.

## Newly implemented in Phase 1

- `firebase_app_check` dependency and `lib/core/app_check_bootstrap.dart`:
  best-effort activation after Firebase init; debug providers in debug
  builds, Play Integrity (Android) / App Attest (iOS) in release; web
  skipped until owner provides a reCAPTCHA site key. **Enforcement is
  not enabled** — it is a Console setting to enable only after the owner
  Spark project, debug tokens, and attestation are verified.
- `firebase.json` reduced to Firestore rules/indexes + Auth/Firestore
  emulators. Storage and Functions deploy targets removed so nothing
  Blaze-requiring can be deployed accidentally from this config; legacy
  `functions/` and `storage.rules` files are preserved untouched.
- `docs/FIRESTORE_SCHEMA.md`: existing collections mapped to pilot areas;
  deferred wallet/transaction/dispute collections documented.
- `firestore.rules`: explicit deny for deferred `wallets`,
  `walletTransactions`, `transactions`, `disputes` collections.

## Owner action required (exact)

The committed Android `google-services.json` and hardcoded web options
belong to the existing/friend's project (`hunar-near-me`) and must not
become the permanent configuration. iOS has no `GoogleService-Info.plist`
and bundle ID is still `com.example.hunarnearme`. To finish Phase 1:

1. Approve creating your own Firebase project on the **Spark (free) plan
   only** — do not enable Blaze or link billing.
2. Register Android app `pk.hunarnearme.hunar_near_me` and iOS app with
   the final bundle ID you approve; download `google-services.json` /
   `GoogleService-Info.plist` and provide them for placement (never paste
   secrets in chat; these config files are placed as files).
3. Enable Email/Password sign-in only. Do not enable Phone Auth.
4. Create Cloud Firestore (production mode), then deploy only
   `firestore.rules` + `firestore.indexes.json` from this branch.
5. Register App Check debug tokens for development devices; keep
   enforcement OFF until verified in the Console metrics.

No credentials were invented and no existing configuration was overwritten.

## Spark compatibility

Auth (email/password + verification links), Firestore, Security Rules,
App Check, Hosting static, and FCM receiving are Spark-compatible.
Deferred/unavailable: Cloud Functions deployment, new-project Storage,
FCM sending automation, SMTP custom email, scheduled jobs, backups/PITR,
production wallet/commission, payouts. Existing Storage/Functions code
paths must not be relied on for the new project; media features stay
deferred rather than introducing a paid dependency.

## Verification

Dependency resolution, formatting, analysis, tests, and Rules emulator
tests require the Flutter/Firebase toolchain; results are recorded in the
Phase 1 completion report in chat. Golden files were not regenerated.
