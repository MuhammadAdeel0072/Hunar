# Phase 13 — Release & Pilot Readiness

Branch `fix/hunar-lib-test-stabilization`, remote `5eac8d4` (Phase 12). Preparation only: no launch, publish, deploy, rules publication, App Check enforcement, real payments, or external account changes. Firebase Spark; Safepay Sandbox only.

## Phase coverage

| Phase | Status | Evidence / gap |
|---|---|---|
| 1 Firebase foundation | PASS | `hunar-near-me-2026` Spark, Android/iOS/Web apps, indexes enabled |
| 2 Auth/email verification | PASS | Email-only; Admin e-mail/password + custom claims (owner decision 2026-12-15); claims assignment owner-local |
| 3 Profiles/onboarding | PASS | Manual vetting; CNIC deferred (Spark) |
| 4 Discovery/location | PASS | Exact-location field visibility residual |
| 5 Requests/bidding | PASS | Atomic one-winner; photos deferred |
| 6 Booking/scheduling/chat | PASS | 12h dispute window |
| 7 Wallet/commission | BLOCKED (live) | Logic + bank workflow done; Safepay crediting needs trusted backend running + webhook |
| 8 Completion/disputes/reviews | PASS | Financial dispute consequences owner decision pending |
| 9 Admin/support | PASS | Dashboard custom-claim gated |
| 10 Notifications | PASS (in-app/receiving) | Push sending deferred; APNs/VAPID manual |
| 11 Security hardening | PASS | Rules prepared, NOT published latest; App Check enforcement OFF |
| 12 QA | PASS | 370/1 flaky golden; device/UAT not executed |

## Readiness classification

- Android: **BLOCKED** — app ID `pk.hunarnearme.hunar_near_me`, version `5.1.11+17`, compileSdk 36, Firebase/FCM channel/permissions present; release signing is **debug** (`android/app/build.gradle.kts`), no release build/device verification performed.
- iOS: **BLOCKED / NOT VERIFIED** — bundle `com.adeel.hunar`, deployment target 15.0, plist present; no Podfile, no APNs entitlement, no macOS/Xcode build.
- Firebase: **PASS config / BLOCKED live rules** — Spark, Email/Password only, indexes enabled; latest `firestore.rules` (1106 lines) not published by owner; App Check providers configured, enforcement OFF.
- Backend: **NOT VERIFIED live** — `backend-demo/` NestJS sandbox-only; deps absent in VM, Jest previously 3/3; local+tunnel demo only.
- Safepay Sandbox: **BLOCKED live** — merchant Hunar TEST MODE, keys present; webhook still localhost/no events; no end-to-end verified credit.
- Security: **PASS code / BLOCKED operations** — deny-default rules, claim-only admin, fail-closed Safepay; residual Spark risks in KNOWN_LIMITATIONS.

## Final testing (this phase)

- Flutter full suite: sole failure `chat_v514` golden pixel diff (known flaky environment rendering, passed earlier phases); no functional failure. Baseline Phase 12: 370 passed / 1 failed.
- `flutter analyze`: 0 errors, 0 warnings, 5,882 info lints.
- Backend tests/build: NOT executed (deps absent in VM; previously Jest 3/3 + build pass).
- Android/iOS builds, device, live Firebase E2E: NOT executed.

## GO / NO-GO

**NO-GO for pilot launch today.** Implementation is complete for Spark pilot scope, but launch blockers remain: publish latest rules, admin claims assignment/password, release signing + Android build/device test, iOS APNs/build (if iOS pilot), App Check registration/enforcement decision, Safepay sandbox end-to-end (if wallet funding in pilot), live Chrome/device UAT.

**GO for owner review** and for completing the checklist in PILOT_LAUNCH_CHECKLIST.md. Pilot launch requires explicit owner approval after blockers close.
