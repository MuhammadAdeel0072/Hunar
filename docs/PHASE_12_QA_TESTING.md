# Phase 12 — QA & Testing

Branch `fix/hunar-lib-test-stabilization`, remote base `a98ffa2`. QA/defect phase only; no new features, UI redesign, deployment, rules publication, golden regeneration, or APK/iOS builds (owner deferred platform builds until after all phases).

## Acceptance coverage (SRS §8 / plan P12-T01..T07)
- P12-T01 suites: Flutter unit/widget/golden + phase logic suites executed (below). CI absent (`.github/workflows` missing) — NOT executed in CI. Rules emulator unavailable — source guards only. Backend Jest not run (deps absent in VM; previously 3/3).
- P12-T02 journeys: covered at logic/widget level by Phase 2–11 tests + new cross-module chain test (`test/phase12_qa_test.dart`: request→bid→winner→booking→commission→dispute/review IDs, 12h window, Safepay fail-closed). Live Firebase/Chrome/device E2E NOT executed in VM; CNIC/tracking deferred per Spark pilot.
- P12-T03 performance: inspected — 39 `snapshots()` streams, 31 bounded with `limit()`; notifications paginated; discovery bounded stream. No load test executed; unbounded admin/count queries are aggregate counts. No genuine defect fixed; no new caching/architecture.
- P12-T04 accessibility: not executed on device; no redesign. Owner UAT item.
- P12-T05 device matrix: NOT executed (no device/emulator/macOS; builds owner-deferred).
- P12-T06 data readiness: seed/admin provisioning documented earlier; migration/backup rehearsal NOT executed (Spark, no PITR).
- P12-T07 owner UAT: pending owner.

## Results (VM, Flutter 3.50.1)
- Full suite: **370 passed, 1 failed**. Sole failure `chat_v514` demo chat thread golden pixel diff — known flaky environment rendering (passed in Phase 6/7/8/9 runs), classified golden/environment, not functional. Not regenerated.
- Analyze: **0 errors, 0 warnings**, 5,882 info lints.
- Phase 12 focused: 3/3.

## Android verification (inspection only, no build/device claim)
compileSdk 36, applicationId `pk.hunarnearme.hunar_near_me`, google-services plugin + `google-services.json` present, permissions INTERNET/FINE+COARSE location/POST_NOTIFICATIONS/RECORD_AUDIO/CAMERA, FCM default channel `hunar_default`. **Release signing still debug** (`signingConfig = debug`) — Phase 13 owner signing required. No compilation/device verification claimed.

## iOS verification (inspection only)
`GoogleService-Info.plist` present, bundle `com.adeel.hunar`. No `ios/Podfile` in repo, no APNs entitlement — FCM iOS push not configured. No macOS/Xcode in VM: build/device NOT executed.

## Security / backend / Safepay
Phase 11 guards re-run in suite; secret scan clean (only doc mention). Backend-demo deps absent, Jest/build not rerun; Safepay sandbox live webhook NOT verified (needs owner local `.env` + tunnel + dashboard endpoint update). No real payments.

## Defects fixed
None required — no genuine functional defect found. Added QA chain/config tests only.

## Blockers / limitations
CI, rules emulator, device/UAT, iOS APNs/Podfile, release signing, App Check enforcement, rules publication, Safepay live sandbox, admin claims assignment/password — owner/manual items documented in Phase 11/7 docs.
