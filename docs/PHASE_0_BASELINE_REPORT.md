# Hunar Implementation Phase 0 — Baseline Verification and Decision Gates Report

| Item | Detail |
|---|---|
| Phase | 0 — Baseline Verification and Decision Gates |
| Date | 2026-12-14 |
| Status | **Proposed for repository inclusion, awaiting owner approval to commit (fast-track Phase 0 completion reconciliation, 2026-12-14). Implementation has NOT started; Phase 1 not begun.** |
| Repository | https://github.com/tcintern-007/Hunar |
| `main` | `8285507eee0851783b66fa7431050f1379023694` (untouched throughout) |
| Approved target branch | `fix/hunar-lib-test-stabilization` @ `6e209c1` (sole branch for all Phase 0 fixes/stabilization per strict owner rule 2026-12-14; contains Spark docs `dc6b98a` + test fixes `bcbc331`/`6e209c1`; `main` untouched @ `8285507`) |
| SRS | v1.1, `docs/SRS_HUNAR_CURRENT.md` — owner-approved Spark pilot requirements baseline (147 FRs preserved); proposed for repository inclusion |
| SDA | v1.2 committed @ `dc6b98a`; proposed v1.2.1 fast-track reconciliation |
| Plan | v1.1 committed @ `dc6b98a`, 14 phases; proposed v1.1.1 fast-track reconciliation |
| Pilot scope | v1.0 committed @ `dc6b98a` (100 IN PILOT / 30 DEFERRED / 11 WAIVED / 6 REQUIRES APPROVAL; 11 exclusions); proposed v1.0.1 reconciliation |
| Verification environment | Linux VM, Flutter 3.50.1 / Dart 3.14.0, Node v24.22.1; disposable clone `/tmp/hunar-phase0-verify` |

> **Read-only phase.** No application code, SRS, SDA, or plan was edited. Nothing was committed, pushed, or branched. No external accounts, billing, deployment, migrations, or Firebase changes. Test/build execution happened only in a disposable clone of `main`. No secret values, project IDs, or API keys appear in this report — presence and names only.

> **Fast-track reconciliation note — 2026-12-14 (Spark pilot).** Owner Anti approved the **Option A Firebase Spark Pilot Architecture**: Flutter, Firebase Authentication, Cloud Firestore, FCM receiving only, Security Rules, App Check where available, and Hosting static content — Firebase-only, Spark free plan only. Blaze, billing activation, Supabase, Appwrite, AWS, separate Node.js/NestJS hosting, any alternative backend/cloud, and paid infrastructure/subscriptions are **prohibited**. The 11 pilot exclusions (CNIC upload/review, Safepay automation, production wallet/commission, real-money acceptance gate, FCM sending, SMTP custom email, private media, tracking history/automation, scheduled jobs, backups/PITR/reconciliation, payouts/withdrawals) and the 147-FR dispositions (100 IN PILOT SCOPE / 30 DEFERRED — SPARK LIMITATION / 11 WAIVED FOR PILOT — OWNER APPROVED / 6 REQUIRES FURTHER OWNER APPROVAL) are recorded in `docs/HUNAR_SPARK_PILOT_SCOPE.md`. SRS requirements are preserved, not deleted. **OD-15 platform choice is resolved: Android and iOS support are both preserved** (no platform choice remains; build verification is separate later work and iOS builds require macOS). Settled decisions are not reopened, and Spark-deferred or later-phase work does not block fast-track Phase 0 completion. This report is proposed for repository inclusion awaiting owner approval to commit; implementation has NOT started and Phase 1 has not begun.
>
> **Historical note (superseded).** An earlier 2026-12-14 revision recorded OD-12 as Firebase-native including Cloud Functions and Firebase Storage, with Blaze implications (§5.1) and a trusted Cloud Functions security model (§6.1). That framing is **superseded/prohibited for the pilot** by the Spark decision above and is retained below only as labelled historical context. Executed test/build evidence (§2–§4, §6 findings) is unchanged and remains accurate as recorded.

## Executive summary

**Recommendation: fast-track Phase 0 completion is proposed — GO for Phase 0 exit once the owner approves committing this reconciled documentation set (§10). Phase 1 itself has not begun and still needs its own owner go-ahead.**

What is now proven, rather than assumed:

- Repository baseline is exact and stable: `main` @ `8285507`, SDA and plan branches verified live, `main` untouched.
- The app **analyses with 0 errors** (1 warning, 5,862 infos) after dependency resolution in the disposable clone.
- The Dart test suite **does not pass**: **234 passed, 37 failed** (30 golden pixel diffs, 7 assertion/tap failures). Email-OTP backend tests pass 26/26, Cloud Functions TOTP tests pass 10/10 against committed compiled output, and the legacy backend contract check passes.
- **Android debug build is BLOCKED** in this environment (no Android SDK/Java) and **iOS build is BLOCKED** (Linux host; iOS tree is an unconfigured template). Nobody may claim the app builds until an Android build is executed in a proper toolchain.
- The product is a genuinely wired Firebase marketplace core (auth, discovery, requests, offers, bookings, chat, admin) with critical trust gaps: admin TOTP fail-open, client-asserted booking/review integrity, forgeable verification flags, email-OTP without server attempt limits, exact-address exposure before acceptance, debug-signed release builds, and no wallet/commission/Safepay/CNIC/FCM implementation.
- **OD-12 is resolved (2026-12-14): Option A Firebase Spark Pilot approved** — Flutter, Firebase Authentication, Cloud Firestore, FCM receiving only, Security Rules, App Check where available, Hosting static; Spark only, no Blaze/billing/alternative or paid backend, building on the existing Flutter app with a future owner Spark setup independent of the friend's credentials. Cloud Functions/Storage deployment, Safepay/wallet/commission automation, CNIC/private media, FCM sending, SMTP, tracking history/automation, scheduled jobs, backups/PITR/reconciliation and payouts are deferred/waived pilot exclusions, not Phase 0 blockers. Earlier Blaze/Cloud Functions framing (§5.1, §6.1) is historical/superseded.
- Fast-track Phase 0 criteria (§10) no longer block on Spark-deferred features, Blaze/billing, email/Safepay/bank/maps/store lead times, or Android/iOS build verification — those are deferred or later-phase work. OD-15 platform choice is resolved (preserve Android + iOS). What remains for Phase 0 exit is owner approval to commit the reconciled documentation set (including SRS v1.1 and this report); the 37 test failures and unproven Android/iOS builds are recorded baseline facts carried into later phases, not hidden and not Phase 0 blockers under the fast-track criteria.

Original Phase 0 acceptance tally under the pre-Spark criteria: **10 PASS / 4 FAIL / 8 BLOCKED** of 22 criteria (§9, retained as the historical record). Under the fast-track Spark pilot criteria (§9.4, §10), the account/billing/external-lead-time and deferred-feature items behind most FAIL/BLOCKED marks are no longer Phase 0 blockers.

---

## 1. Repository baseline and verified commit hashes

Verified live with `git ls-remote --heads https://github.com/tcintern-007/Hunar.git` on 2026-12-14:

| Branch | HEAD | Content vs `main` |
|---|---|---|
| `main` | `8285507eee0851783b66fa7431050f1379023694` | Baseline application commit ("Enhance customer home discovery UI") |
| `docs/sda-hunar` | `b88364ffbba641f6f2029fa18bec213f7e0dbff2` | Only added `docs/SDA_HUNAR.md` |
| `docs/implementation-phase-plan` | `7f0e3d1b6b89f86d7c3d9866eb896792537f6aed` | SDA branch + only added `docs/HUNAR_IMPLEMENTATION_PHASE_PLAN.md` |
| `docs/spark-pilot-architecture` | `dc6b98a` | SDA v1.2 + plan v1.1 + pilot scope v1.0 (Spark pilot architecture approved) |

- No other branches exist. `main` remained at `8285507` before, during, and after Phase 0 verification.
- VM clone (`repo-8285507`, on `main`): exactly three untracked files — `docs/SRS_HUNAR_CURRENT.md`, `docs/SDA_HUNAR.md`, `docs/HUNAR_IMPLEMENTATION_PHASE_PLAN.md`. No tracked file modified.
- Disposable verification clone (`/tmp/hunar-phase0-verify`): fresh clone of `main` @ `8285507`, clean at clone time. Changes there are listed in §4 and were discarded with the copy; the original clone/repo was not touched by execution.
- **Documentation status (reconciled):** SDA v1.2, plan v1.1 and pilot scope v1.0 are committed on `docs/spark-pilot-architecture` @ `dc6b98a`. SRS v1.1 (owner-approved baseline) and this baseline report are proposed for repository inclusion on `fix/hunar-lib-test-stabilization` only in the fast-track reconciliation commit, awaiting owner approval; until that commit lands they are not yet on GitHub. Test status update: the 37 baseline failures below were subsequently fixed and pushed to `fix/hunar-lib-test-stabilization` (`bcbc331` Dart fixes + `6e209c1` goldens; suite 271 passed / 0 failed); baseline counts in this report are the historical pre-fix evidence.
- **Windows tree unverifiable:** Anti's `D:\Hunar` cannot be accessed from this VM. It is labelled **unverifiable**, not matching or divergent. Anti should run and report:

```powershell
cd D:\Hunar
git branch --show-current
git rev-parse HEAD
git status --porcelain
git remote -v
flutter --version
```

### Recommended implementation branch strategy (recommendation — nothing created)

1. Resolve the SRS first, with owner approval: push only `docs/SRS_HUNAR_CURRENT.md` (option A: new `docs/srs-hunar-v1.1` branch from `main`, then merge docs to `main` in dependency order SRS → SDA → plan via reviewed PRs; option B: one commit on top of `docs/implementation-phase-plan` and merge the stack as one PR). Option A gives the cleanest history.
2. Implementation branches short-lived, one per phase, PR into `main`: `phase-1/owner-cloud-ci`, `phase-2/identity-email-admin-security`, …, `phase-13/release-launch`. Phase 1 base = `main` after the docs stack is merged, exact SHA recorded in the PR. Avoid a long-lived integration branch.
3. Protect `main` (owner enables in GitHub settings): PR required, ≥1 approving review, dismiss stale approvals, conversation resolution, block force-push/deletion, required status checks once Phase 1 CI exists, no direct pushes except a recorded emergency process.
4. PR rules: description lists SRS FR IDs + GAP IDs closed, OD gates touched, tests run with counts and commit SHA, staging evidence; money/security PRs get independent review; visible UI change needs prior owner approval; phase exit = merged PR + evidence, not branch existence.
5. SRS/SDA amendments land as `docs/…` PRs before the phase that implements them — decision recorded first, code second.

---

## 2. Flutter project health

### 2.1 Structure and entry points

| Item | Evidence |
|---|---|
| Root app | `pubspec.yaml` name `hunar_near_me`, version `5.1.11+17`; entry `lib/main.dart` → Firebase bootstrap → `MaterialApp.router` (`lib/core/router/app_router.dart`) |
| `lib/` total | 228 Dart files / 51,236 LOC |
| `lib/features/` (live) | 29 files / 20,693 LOC — admin 8, auth 10, chat 2, home 2, journey 1, location 1, profile 3, request 1, worker 1 |
| `lib/core/` | 21 files / 4,977 LOC |
| `lib/screens/` (prototype) | 177 files / 25,434 LOC generated design screens behind `--dart-define=SHOW_GALLERY=true`; ~50% of `lib/` |
| Flavours | Android `public`/`admin` (same applicationId, label differs) + `--dart-define=ADMIN_BUILD=true`; `OTP_BACKEND_URL` dart-define |
| Firebase init | Native config on mobile; hardcoded web `FirebaseOptions` literal in `lib/main.dart` (values withheld); no `lib/firebase_options.dart`; init failure is non-fatal (app opens degraded/demo) |
| Platforms | `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/` template trees all present |
| Assets | 47 files under `assets/` |

### 2.2 SDK and dependencies

- `pubspec.yaml` declares Dart `>=3.4.0 <4.0.0` and **no Flutter constraint**, but `pubspec.lock` (168 packages) actually requires **Dart ≥3.9.0, Flutter ≥3.35.6** — the declared floor understates reality and must be corrected in Phase 0/1.
- VM toolchain actually found: **Flutter 3.50.1 stable, Dart 3.14.0** (`~/workspace/tools/flutter`, not on PATH), Node v24.22.1 / npm 10.9.4, **no Java, no Android SDK**.
- Key locked versions: flutter_riverpod 2.6.1, go_router 14.8.1, firebase_core 3.15.2, firebase_auth 5.7.0, cloud_firestore 5.6.12, firebase_storage 12.4.10, firebase_messaging 15.2.10, cloud_functions 5.6.2, geolocator 14.0.2, flutter_map 7.0.2.
- **Unused dependencies (zero imports in `lib/`):** `firebase_messaging` (push declared, never wired client-side), `intl`, `cupertino_icons`, `flutter_localizations` (locale hardcoded English).
- No `google_sign_in`, `google_maps_flutter`, Crashlytics/Analytics, App Check, or local-notifications package exists.
- Dependency resolution in the disposable clone changed 10 dependencies and modified `pubspec.lock` plus generated plugin registrants there — the committed lockfile is stale relative to Flutter 3.50.1. 98 packages have newer versions incompatible with current constraints.

### 2.3 Android configuration

| Item | State |
|---|---|
| applicationId / namespace | `pk.hunarnearme.hunar_near_me`, both flavours identical |
| compileSdk | 36 hardcoded; min/target delegated to Flutter defaults (numeric values depend on toolchain) |
| Signing | **Release signed with debug keys** (`android/app/build.gradle.kts:69-72`, TODO present); no keystore/`key.properties` in repo (correctly gitignored) |
| `google-services.json` | Present, 1 client, **0 OAuth clients** (consistent with no Google Sign-In); values withheld |
| Maps key | Absent from manifest/gradle; placeholder only in `android_snippets/` |
| Manifest | Internet, fine/coarse location, POST_NOTIFICATIONS, RECORD_AUDIO, CAMERA; no FCM service/channel, no deep links, no background location |
| Toolchain | AGP 9.1.0, Kotlin 2.4.0, Gradle 9.3.1, JVM 17 |
| Duplicate MainActivity | Kotlin activity matching namespace **and** orphan Java template activity in a different package — compile impact unverified until a build runs |

### 2.4 iOS configuration

Bundle ID is the template default `com.example.hunarnearme` (does not match Android), deployment target iOS 15.0, **no `GoogleService-Info.plist`, no Podfile, no entitlements, no development team, no usage-description keys**. The iOS tree is an unconfigured template — consistent with Android-first, not iOS-ready. Launch platform scope is OD-15.

### 2.5 Environment/build setup and obsolete modules

- `.env.example` files exist for `admin/`, `backend/`, `functions/`, `otp-backend/` (names only). No root `.env.example`; root config is dart-defines plus hardcoded web Firebase options.
- `firebase.json` covers Firestore rules/indexes, Storage rules, Functions. No hosting/emulators sections. **No `.firebaserc`** — deploy target project is unverifiable from the repo.
- `firestore.rules` ~43 KB, `storage.rules` ~5 KB, `firestore.indexes.json` ~1.8 KB.
- `docker-compose.yml` is local PostGIS for the legacy backend only and contains a hardcoded dev database password literal (value withheld) — rotation/relocation review required.
- No `.github/` workflows at all; only Windows `.bat`/`.ps1` helper scripts, one targeting the stale `flutter_app/` path.
- Obsolete/duplicate trees: `lib/screens/` prototype (25,434 LOC), `flutter_app/` superseded duplicate app (same package name/applicationId, debug-signed), `web-app/` 74 files / 32 MB committed web build output, `admin/` Next.js parallel admin, `backend/` orphaned NestJS/Postgres API with no references from the Flutter app, `android_snippets/` stale snippets, `functions/lib/` committed compiled output (drift risk), `test/failures/` 104 committed golden-failure PNGs. `otp-backend/` and `functions/` are live-used. `.gitignore` correctly excludes secrets/signing but not `test/failures/`, `web-app/`, or `functions/lib/`.

---

## 3. Existing feature implementation status

Static re-verification at `8285507`. Live Firebase deployment state is **Requires Verification** throughout — code presence does not prove deployed rules/functions/configuration.

| Area | Status | Evidence summary |
|---|---|---|
| Register / login / logout / session | Partially | Real Firebase Auth email+password **and phone-SMS-OTP** with synthetic-email linking (`lib/features/auth/auth_repository.dart`, `phone_auth.dart`). Router gate checks signed-in only, not verified/status. Phone verification as a full alternative **deviates from SRS email-only**. Dual customer+worker roles possible. |
| Email verification + resend | Partially / Broken (code path) | Firebase link flow real with resend/cooldown. Custom 6-digit code via external OTP backend is the primary UI path, backend URL empty by default, and code verification **does not set Firebase `emailVerified`** — email-only registrants can still fail rules `contactVerified()` and profile creation. |
| Password reset / change | Partially / Not Implemented | Reset real (Firebase email; also SMS-OTP route). Signed-in change-password UI: none. |
| Google Sign-In | Not Implemented | No package, provider, or credential flow anywhere. Consistent with SRS — not an approved requirement; owner decision gate only. |
| Roles / admin auth + TOTP | Partially (fail-open) | Custom claims + private admin build; TOTP enroll/verify/backup/step-up real in Functions — but fails open three ways (§6, finding 1). |
| Customer profile | Partially | Real profile/addresses/favourites/prefs; photos base64 in Firestore. Account deletion leaves orphan Firestore data (delete denied by rules, error swallowed). |
| Discovery / search | Partially | Live approved-worker query (limit 200, client-side filter/rank), map/text/category search, Firestore categories with bundled fallback. Demo workers interleaved on zero/error. No server search/pagination. |
| Professional profile / categories / availability | Partially | Real edit/submit/availability. Single main trade from **bundled list**, not admin categories; services/prices free-text; no working hours/portfolio in wired app. Earnings are a client-side sum, no payout. |
| CNIC verification / admin approval | Not Implemented / Partially | **No CNIC upload, field, or review anywhere**; `verifiedId` pinned false, never set true. Approval/rejection real but gate is verified email **or phone**, no CNIC. |
| Service requests | Partially | Real create with location/GeoPoint/price/schedule/notified workers (cap 50). Expiry is 15 minutes, not SRS 24h+extension, and **never enforced**. Create failure silently becomes a demo request. |
| Bidding | Partially | Real offers and customer decline. No one-offer-per-worker, expiry, eligibility checks in rules; duplicates allowed; worker decline is local hiding. |
| Counteroffers | Broken | Customer counters, worker has no accept/reject/re-counter flow, customer can accept own counter price unilaterally; rules permit it. |
| Bookings lifecycle | Partially | Real states booked→on_the_way→in_progress→done_by_worker→completed/cancelled. Accept is a non-transactional client batch; customer can shortcut booked→completed; no per-transition timestamps/reschedule/no-show. |
| Chat / media | Partially | Extensive real chat (text/image/video/document/voice/location, reactions, typing, block/report) with Storage media. Calls UI Only with honest "cannot connect" state. Errors substitute demo thread, including re-sending a failed real message into demo. |
| Maps / location selection | Partially | flutter_map + CARTO/OSM tiles, pin picker, GPS, reverse geocode, place suggestions. Exact worker base GeoPoint sits on the publicly readable worker document. |
| Live tracking | UI Only / Broken | One-shot `live_location` chat message only. No position stream, consent start/stop, arrival stop, retention, or booking tie-in. |
| Wallet / commission / Safepay | Not Implemented | No wallet, balance, ledger, commission, Safepay code/dependency/webhook anywhere in app/Functions/OTP backend. |
| Bank transfer | Partially (fee only) | Manual registration-fee proof (EasyPaisa/JazzCash/Bank reference + admin verify). Not a wallet top-up; client-read amount; no proof image. Non-approved channels must not be reused as wallet funding. |
| Completion / disputes | Partially / Not Implemented | Worker marks done, customer confirms (or shortcuts). No 12h dispute window, dispute creation/state, or admin dispute module. |
| Reviews | Partially | Real create/list/moderate, but rating aggregate fields are never updated (display stays 0) and integrity is weak (§6). |
| Notifications / FCM / email / in-app | Partially / Broken / Partially | In-app notifications real. **FCM broken**: dependency + server send code exist, zero client token registration, so push never arrives. Email = Firebase Auth mail + Brevo OTP transactional; no general notification email. |
| Support tickets | Broken | Admin queue exists; **no user-side ticket creation** — tickets can never arrive. Help screen is call/WhatsApp links. |
| Admin console | Partially | Broad real modules via callable-or-direct-Firestore with demo fallback on error. No dispute/wallet/commission/CNIC/export modules. Analytics is client aggregation over ≤500 docs. |
| Reports | Partially | Chat report + admin queue/resolve real. No booking/profile report, evidence upload, or export. |
| Platform settings / maintenance | Broken / Partially | Fee settings/branding real. Maintenance flag is written by admin but **read by nothing** in the user app. Force-update: Not Implemented. |

### Firebase wiring summary

- **Auth:** email/password, phone SMS OTP, synthetic-email linking, admin email/password, custom claims. No Google provider, no FCM token registration.
- **Firestore collections referenced:** `users`, `workers`, `categories`, `requests`, `offers` (top-level), `bookings`, `reviews`, `chats`+messages, `feePayments`, `notifications`, `reports`, `supportTickets` (admin read only), `announcements`, `auditLog`, `settings`, `appConfig/branding`; Functions-only `adminSecrets`, `adminSessions`, `platform`. Rules-only dead areas include `content`, `locations`, top-level `popularAreas`, nested `requests/{id}/offers`.
- **Storage:** chat media and branding logo wired; `profiles/**` and `portfolio/**` rules exist with zero call sites. Profile photos are base64 in Firestore.
- **Cloud Functions:** 15 callables + `onRequestCreated` trigger exported; client calls them only from admin, and 8 admin actions have direct-Firestore fallbacks, so Functions are optional for core admin operations. No scheduled/expiry/wallet/commission functions. Deployment state Requires Verification.
- **Email-code service:** `otp-backend/` Vercel handlers with stateless HMAC token + Brevo send; the attempt-limited stateful variant is only in the non-deployed local server.
- **Orphaned:** NestJS `backend/`, Next.js `admin/`, duplicate `flutter_app/`, committed `web-app/` build, generated `lib/screens/` prototype behind dev gallery flag.

---

## 4. Actual test and build results

Execution environment: Linux VM, Flutter 3.50.1 / Dart 3.14.0, Node v24.22.1, npm 10.9.4, **no Java, no Android SDK, no Chrome, Linux desktop toolchain incomplete**. Disposable clone `/tmp/hunar-phase0-verify` of `main` @ `8285507`, clean at clone time. No production Firebase or real credentials were contacted; OTP tests use fake fetch/localhost only.

| # | Command (disposable copy) | Result | Detail |
|---|---|---|---|
| 1 | `flutter analyze --no-pub` (before dependency resolution) | **FAIL, exit 1** | 14,854 issues — expected: packages unresolved in a fresh clone. Recorded to prove `--no-pub` alone is not a baseline. |
| 2 | `flutter pub get` | **PASS, exit 0** (62s) | Changed 10 dependencies; modified `pubspec.lock` + macOS/Windows generated plugin registrants **in the disposable copy only**. 98 packages have newer incompatible versions. |
| 3 | `flutter analyze --no-pub` (after `pub get`) | **FAIL, exit 1** (14.6s) | **5,863 issues: 0 errors, 1 warning, 5,862 infos.** Warning: `unawaited_return_in_try_block` at `lib/features/admin/admin_auth_screens.dart:53`. Infos dominated by `prefer_const_literals_to_create_immutables` (4,809), `prefer_const_constructors` (806), `deprecated_member_use` (231, incl. `material.dart` deprecation on Flutter 3.50). Analyzer scope excludes `flutter_app/`, `backend/`, `admin/`, `functions/`. |
| 4 | `flutter test --no-pub` | **FAIL, exit 1** (111s) | **234 passed, 37 failed, 0 skipped reported.** 30 failures are golden pixel diffs (0.00%–16.96% diff); 7 are assertion/tap failures, incl. stale version constants (expected `5.1.10`, actual `5.1.11`, ×2), demo/live home presentation expectations (×4), and an admin approvals tap failure. Golden failures also modified/created `test/failures/` PNGs in the disposable copy. |
| 5 | Integration tests | **BLOCKED — none exist** | No `integration_test/` directory, no integration/patrol dependency, no device/emulator available. |
| 6 | `flutter build apk --debug --no-pub` | **BLOCKED, exit 1** | "No Android SDK found." No Java/Android SDK in this VM. **Android buildability is unproven**, including duplicate MainActivity impact and debug-signing behaviour. |
| 7 | iOS build | **BLOCKED** | Linux host cannot build iOS; iOS tree also lacks Firebase config, Podfile, entitlements, team, and usage strings. Static config check only (§2.4). |
| 8 | `npm test` in `otp-backend/` | **PASS, exit 0** | **26/26 passed**, 0 failed/skipped. Zero-dependency; Brevo fetch mocked, localhost only. Note: tests prove the stateless Vercel path behaviour, including its missing server attempt limit (§6). |
| 9 | `node --test test/totp.test.js` in `functions/` | **PASS, exit 0** | **10/10 passed** against **committed compiled `functions/lib/` output**. `tsc` build from `src/` was not run (dependencies not installed), so src/lib drift is unverified. |
| 10 | `node tests/check-contracts.cjs` in `backend/` | **PASS, exit 0** | Trivial structure/route contract check for the orphaned NestJS backend; runtime integration needs PostgreSQL + dependencies and was not run. |
| 11 | Firestore/Storage rules tests | **BLOCKED — none exist** | No rules-unit-testing setup despite ~43 KB of Firestore rules. |
| 12 | `flutter doctor -v` | Issues in 4 categories | Flutter OK; Android toolchain ✗, Chrome ✗, Linux toolchain ✗; network resources available. |

Static test inventory: root `test/` 23 files / ~262 static cases (271 executed incl. generated cases), 32 golden PNGs, 104 committed failure PNGs; `functions/test` ~10 cases; `otp-backend/test` 26 cases; `backend` contract check; no admin tests; iOS template test stub; **no CI workflows**.

**Baseline conclusion:** the code compiles at analyzer level with zero errors on Flutter 3.50.1, but the test suite is red (37 failures) and no Android/iOS build has been proven. Any Phase 1 estimate that assumes a green suite or a working build would be unverified.

---

## 5. Firebase and external services readiness

> **Historical/superseded framing:** this section was written before the Spark pilot decision. Read every Blaze, paid-service, external-vendor (email/maps/Safepay/bank/store) and Cloud Functions/Storage item below as **prohibited or deferred for the pilot**, not as an approved path or a Phase 0 blocker. The approved pilot path is Firebase Spark only (Auth, Firestore, FCM receiving, Rules, App Check, Hosting static). Factual configuration evidence remains as recorded.

Live deployed state, account ownership, and billing are **Requires Verification** — none can be established from the repository. No secret values are shown.

| Service | Current configuration evidence | Missing requirements | Owner account / billing needed | Blocks phase |
|---|---|---|---|---|
| Firebase (current, friend's project) | `android/app/google-services.json` present; hardcoded web options in `lib/main.dart`; `firebase.json`, rules, indexes present; no `.firebaserc`, no iOS plist | **Not the approved future setup** (OD-12 Option A, 2026-12-14): no production reliance; deployed rules/functions parity unverified; App Check/Crashlytics remain recommendations, not approved core | None — do not build on friend's credentials | Reference only |
| Firebase (future owner projects — OD-12 APPROVED Option A) | Architecture approved 2026-12-14: Flutter + Firebase Authentication + Cloud Firestore + Cloud Functions + Firebase Storage + FCM. Nothing owner-owned exists in repo yet: no per-environment config, flavours share one applicationId | Owner dev/staging/production projects, per-environment client config, Blaze billing approval + budget/quota alerts, region decision, migration/cutover plan — **none authorized/started yet** (§5.1) | Owner Google/Firebase account + Blaze billing approval | 1 |
| Email provider + domain | Brevo email-code service exists (`otp-backend/`); Firebase Auth mail for verify/reset; env names `BREVO_API_KEY`, `BREVO_SENDER_EMAIL`, `BREVO_SENDER_NAME`, `OTP_SIGNING_SECRET` | Whose Brevo account/domain; verified sender + SPF/DKIM/DMARC; provider decision; delivery monitoring; server attempt limiting | Owner email-provider account + domain/DNS; free tier or paid | 1–2, 10 |
| Google Sign-In | Not implemented; 0 OAuth clients | Owner approval + SRS amendment first; then OAuth clients/SHA fingerprints, account linking design | Owner Google/Firebase project; no direct fee | 2 gate only |
| Safepay + KYC | Zero code/dependency/webhook evidence | Merchant onboarding/KYC, sandbox + live keys, webhook secret + public HTTPS endpoint, fee-bearer decision, settlement account | Owner Safepay merchant account; per-transaction fees | 7 (start lead time Phase 0/1) |
| Bank-transfer verification | Legacy manual fee traces only (JazzCash/Easypaisa/bank reference + admin verify) | Owner bank account, proof upload + admin procedure, reference uniqueness, retention | Owner bank account; possible charges | 7 |
| Maps provider + billing | Free/public stack: flutter_map, OSM/CARTO/Esri tiles, Nominatim geocoding; no Google Maps SDK or key | Production provider decision (Google/Mapbox/commercial-or-self-hosted OSM), restricted keys, quotas, routing; public tiles/Nominatim are dev-only | Owner maps account + billing likely | 4 (reuse 8) |
| FCM / notifications | Server send code exists; client token registration missing; POST_NOTIFICATIONS declared | Token lifecycle, channels, deep links, preferences; APNs if iOS approved | Owner Firebase (FCM no-cost); Apple Developer for APNs | 10 |
| Cloud Functions / backend hosting | `functions/` deployable shape — **selected/retained** under OD-12 Option A as the trusted server layer (§6.1); `otp-backend/` Vercel serverless (outside core, §5.2); `web-app/` committed build; orphaned NestJS/Next.js (obsolete, §5.2) | Owner-project deployment, secret store (names only), Safepay webhook hosting, staging environments; otp-backend disposition tied to email design | Owner Firebase Blaze; paid usage | 1, 3, 7, 13 |
| Android signing + Play | Debug-key release signing; no keystore in repo | Upload keystore + Play App Signing, custody, Play Console, listing/data-safety | Owner Play Console (one-time fee) | 12–13 (start early) |
| iOS signing + App Store | Template bundle ID, automatic signing, no team/config | Everything, only if iOS in launch scope (OD-15) | Owner Apple Developer (annual fee) | 12–13 if iOS approved |
| Domain / DNS | No domain evidence in repo | Registered domain, SPF/DKIM/DMARC, webhook/hosting subdomains, TLS | Owner registrar + DNS | 1–2, 7, 13 |
| CI / GitHub | Repo on GitHub; no workflows; Windows helper scripts only | CI for analyze/test/build, branch protection, secrets management, release pipeline | Owner GitHub account; Actions minutes | 1, 12–13 |
| Monitoring / backups | None: no Crashlytics, Analytics, Sentry, App Check, logging, backup config | Crash/error reporting, budget/quota alerts, Firestore backup/PITR + restore drill, runbooks | Owner Firebase/monitoring accounts; possible paid tiers | 1 foundation, 13 launch |

Cross-cutting: phone-auth code remains despite the email-only rule (Phase 2 removal); hardcoded web Firebase config and the committed dev database password literal need rotation/relocation review (values not reproduced); WebRTC call UI exists without a TURN provider, unbudgeted unless calling is approved (OD-20).

### 5.1 [Historical — superseded] Firebase services and Blaze implications (pre-Spark OD-12 framing)

> **Superseded:** Cloud Functions, Firebase Storage deployment, Blaze billing and external email/maps/Safepay services below are **not approved** for the Spark pilot. Retained only to show what was considered and rejected/deferred; do not implement from this subsection.

Approved core (2026-12-14): Flutter, Firebase Authentication, Cloud Firestore, Cloud Functions, Firebase Storage, FCM. **No project creation or billing is authorized yet** — the table states what Phase 1 will need once the owner approves account/billing setup. Plan facts are the standard Firebase Spark/Blaze split; exact quotas/prices must be re-verified against current Firebase pricing at setup time, not assumed from this report.

| Service | Purpose in Hunar | Spark vs Blaze | Billing / quota alerts | Owner action | Phase |
|---|---|---|---|---|---|
| Firebase Authentication | Email verification, login, custom claims (roles/admin), account disable | Available on Spark (free tier, subject to quotas); some advanced features are paid | Monitor MAU/quota; alert before limits | Create under owner Google account; email-only policy (phone auth removed Phase 2) | 1–2 |
| Cloud Firestore | Primary database: users, requests, offers, bookings, chat, wallet ledger, audit | Spark free quota; **Blaze required for production scale/backups/PITR-type features** | Budget alerts + usage alerts (reads/writes/storage); quota exhaustion = outage, alert early | Owner projects per environment; **region is an owner decision** (latency/data-residency, effectively fixed at creation) | 1, all |
| Cloud Functions | Trusted server layer: Safepay checkout/webhook, wallet/commission, booking integrity, disputes, scheduled expiry (§6.1) | **Blaze required** (outbound networking/Safepay calls and production deployment are not a Spark capability) | Budget alerts mandatory before deploy; per-function invocation/error alerts | Approve Blaze billing; secret store for Safepay/webhook/TOTP secrets (names only in docs) | 1 foundation, 5–8 money/integrity |
| Firebase Storage | CNIC/private documents, chat media, deliverables — private, time-limited authorized access | **Blaze required** for production use under current Firebase terms (verify at setup) | Storage/egress budget alerts; lifecycle/retention rules | Owner buckets per environment; rules deny-by-default | 1 foundation, 3/6 use |
| FCM | Push notifications (token lifecycle currently missing client-side, §3/§6) | No-cost messaging on both plans (subject to Firebase terms) | Monitor delivery/quota; APNs needed if iOS approved (OD-15) | Owner Firebase project; Apple Developer only if iOS in scope | 10 |
| App Check / Crashlytics / Analytics / Hosting | Abuse attestation, crash reporting, metrics, possible web/admin hosting | Mixed tiers | — | **Recommendations/decisions only — not approved core expansion**; each needs owner approval (App Check adoption noted in §6.1 as "where adopted") | Decide Phase 1–2 / 11–13 |
| Email vendor, Maps provider, Safepay | Verification/transactional email; maps/geocoding; wallet top-ups | External vendors, not Firebase plan items | Vendor quotas/fees per §5 | Separate owner decisions/accounts (email + domain gate Phase 1–2; maps Phase 4; Safepay Phase 7, lead time now) | 1–2 / 4 / 7 |

Environment and independence rules under the approval:

- **Dev / staging / production are separate Anti-owned Firebase projects** (or an owner-approved equivalent separation), created under Anti's own Google account — **independent of the friend's credentials**; the friend's project/config is never reused for production.
- New per-environment client configuration replaces the current `google-services.json`/hardcoded web options; any secret that ever lived in the friend's setup or this repo is rotated, not carried over (names/locations in §6).
- **Region selection is an owner decision** made before project creation (Firestore/Storage/Functions locality), recorded in the Phase 1 evidence.
- **Data migration/cutover from the friend's project is a separate, later decision** — not authorized by OD-12 and not assumed; default assumption is fresh owner environments with seeded/test data until the owner rules otherwise.
- Blaze approval, budget amount, and alert thresholds are owner actions gating Phase 1 (§10); this report authorizes none of them.

### 5.2 Obsolete / outside-architecture inventory (static inspection, 2026-12-14)

Consequence of the approved Spark pilot: anything that is not Flutter + Firebase Auth/Firestore/FCM-receiving/Rules/App Check/Hosting-static is obsolete, experimental, deferred, or outside the approved pilot core (this includes deploying `functions/` or Firebase Storage, which require Blaze). **Nothing is deleted now** — removal/retention is a Phase 1 boundary decision with owner agreement (P0-T05), executed in reviewed PRs, never as a side effect of this report. Evidence is static path/package inspection only; nothing was executed.

| Component / path | What it is | Status | Evidence | Disposition + phase | Delete now |
|---|---|---|---|---|---|
| `backend/` | NestJS API (`hunar-near-me-api`) with TypeORM + PostgreSQL/PostGIS, JWT auth, throttling | **Obsolete** (alternative backend rejected by OD-12) | `backend/package.json` (`@nestjs/*`, `typeorm`, `pg`); `backend/src/{module,entities,auth,admin,market,seed}.ts`; no references from Flutter app (§2.5); contract check only (§4) | Archive/remove after owner boundary agreement; rotate/remove its dev database password literal (§6). Phase 1 | **No** |
| `docker-compose.yml`, `scripts/start-backend.bat`, `scripts/start-db.bat`, `scripts/setup-env.ps1` (DB parts) | Local PostGIS + legacy backend launchers | **Obsolete** with `backend/` | `postgis/postgis` image, `POSTGRES_*` env names (values withheld); scripts target the NestJS/Postgres stack | Remove/retire with `backend/`; password literal rotation regardless. Phase 1 | **No** |
| Prisma references | — | **None found** | Static grep: no Prisma schema/dependency/reference in the tracked tree (excluding committed `web-app/` build output) | Nothing to dispose; do not introduce | **No** (nothing exists) |
| TypeORM / PostgreSQL / PostGIS references | ORM + relational DB layer of `backend/` only | **Obsolete** | `backend/package.json`, `backend/src/module.ts` (`TypeOrmModule`, postgres), `backend/src/seed.ts` (PostGIS extension), `docker-compose.yml`, roadmap/setup docs | Retire with `backend/`; docs updated when boundary agreed. Phase 1 | **No** |
| Redis references | Mentioned only as a future shared store for OTP attempts | **Not implemented; outside architecture** | Comments only: `otp-backend/README.md`, `otp-backend/lib/otp-store.js`; no Redis dependency/config anywhere | No adoption; OTP attempt-limiting must be solved inside the approved stack/email design (Phase 2) | **No** (nothing exists) |
| `admin/` | Next.js parallel admin (`hunar-near-me-admin`) proxying to the NestJS backend | **Obsolete** (admin is the Flutter admin build under the Spark pilot; no Functions deployment) | `admin/package.json` (Next 15/React 19); `admin/app/api/backend/[...path]/route.ts` + `admin/app/api/session/route.ts` proxy to `BACKEND_INTERNAL_URL` (NestJS); no admin tests | Archive/remove after owner boundary agreement; no feature porting assumed. Phase 1 | **No** |
| `otp-backend/` | Vercel serverless email-OTP service (Brevo send, stateless HMAC token) + local server | **Outside approved core — disposition tied to email design** | `otp-backend/{api,lib,local-server.js,vercel.json}`; app reads `OTP_BACKEND_URL` dart-define (`lib/features/auth/email_otp_service.dart`), empty by default; tests 26/26 confirm no server attempt limit (§6 finding 6) | Owner email-vendor/domain decision (Phase 1–2) decides: replace with Firebase Auth email verification (+ vendor) and retire, or re-platform the code service onto Cloud Functions with attempt limits/single-use. Until then it is not production-trusted | **No** |
| `web-app/` | Committed Flutter web build output (74 files, ~32 MB) + Vercel config | **Obsolete build artifact** | `web-app/{main.dart.js,canvaskit/,flutter_bootstrap.js,vercel.json}`; source is root `web/` + `lib/` | Remove from repo + gitignore once owner agrees; rebuild from source if web ever approved (Hosting is a separate decision, §5.1). Phase 1 | **No** |
| `flutter_app/` | Superseded duplicate Flutter app (same package name/applicationId, debug-signed, 18 Dart files) | **Obsolete duplicate** | `flutter_app/{pubspec.yaml,lib/,android/,web/}`; excluded from analyzer scope (§4); one helper script still targets it | Archive/remove after confirming no unique assets/screens needed. Phase 1 | **No** |
| `android_snippets/` | Stale Android manifest/MainActivity snippets incl. Maps-key placeholder | **Experimental / stale** | `android_snippets/{AndroidManifest_additions.xml,MainActivity.kt}`; not referenced by `android/` build | Review against real manifest, then remove; Maps key handling follows maps-vendor decision (Phase 4). Phase 1 | **No** |
| `functions/` (`src/`) | Cloud Functions TypeScript source: admin TOTP/claims, request trigger | **Deferred — not deployable under Spark** (historical §6.1 model superseded); retain in repo only, do not deploy | `functions/src/{index,totp,setupCode}.ts`; `firebase-admin`/`firebase-functions` deps; TOTP tests 10/10 | No pilot deployment; any future use needs a new owner decision approving a trusted backend/billing change | **No — retain** |
| `functions/lib/` | Committed compiled JS output of `functions/src/` | **Retain-repurpose: build artifact, drift risk** | `functions/lib/{index,totp,setupCode}.js`; tests ran against committed output, `tsc` from source unverified (§4) | Phase 1: build from source in CI, verify src/lib parity, then gitignore `lib/`; until then treat as untrusted mirror | **No** |
| `lib/screens/` prototype, `test/failures/` PNGs | Generated design screens behind gallery flag (~50% of `lib/`); 104 committed golden-failure images | **Experimental / artifact** (inside Flutter, outside production surface) | §2.1/§2.5; gallery dart-define gate | Boundary decision Phase 1 (exclude from production builds; gitignore failure PNGs); golden triage per §10 | **No** |

---

## 6. Security-critical findings

Severity-ranked, re-verified statically at `8285507`. These must be closed in their assigned phases and re-verified in Phase 11 before any production release.

| # | Severity | Finding | Evidence |
|---|---|---|---|
| 1 | Critical | **Admin TOTP fail-open, three ways:** server step-up succeeds if admin not enrolled (incl. role/account/reset operations); client unlocks password-only when TOTP functions are unavailable; direct-Firestore admin writes bypass TOTP entirely and the client falls back to them on `unavailable`. Some admin operations have no step-up even in Functions. TOTP secret stored plaintext if encryption-key env unset. | `functions/src/index.ts:94-97,197-199,439-457,487,612,670`; `lib/features/admin/admin_auth_screens.dart:200-210`; `lib/features/admin/admin_core.dart:251-268,561-568,748-761`; `firestore.rules:190-233` |
| 2 | High | **Booking integrity client-asserted:** create checks only request ownership — not offer, worker, price, status, uniqueness. Either participant can move to any listed status from any state. Non-transactional accept allows double-accept race. | `firestore.rules:401-415`; `lib/features/journey/journey_screens.dart:537-556` |
| 3 | High | **Review integrity:** no worker-match, one-per-booking, or text limits; with finding 2, fabricated completed bookings enable unlimited fake reviews. Rating aggregate never recomputed. | `firestore.rules:437-446` |
| 4 | High | **Forgeable verification flags:** user document rules never constrain `emailVerified`/`emailOtpVerified`/`phoneVerified` etc.; app and worker gate trust document flags. Genuine code verification conversely does not satisfy token-based `contactVerified()`. | `firestore.rules:81-119`; `lib/features/auth/email_otp_service.dart:265-280` |
| 5 | High | **Counteroffer self-accept + offer tampering:** customer accepts own counter price; worker can rewrite offer fields while pending; offer creation lacks eligibility/expiry/uniqueness checks. | `firestore.rules:372-393`; `journey_screens.dart:532-566,709-728` |
| 6 | High | **Email OTP without server attempt limit:** deployed Vercel verify is stateless, no attempt counter or single-use until expiry; unauthenticated send returns the challenge token; rate limits are per-warm-instance best-effort. Attempt-limited store exists only in the non-deployed local server. OTP backend tests pass 26/26 and thereby confirm this behaviour. | `otp-backend/lib/vercel-handlers.js:260-320`; `otp-backend/lib/otp-token.js:53-97` |
| 7 | High | **Exact-address privacy:** request exact address + GeoPoint readable by up to 50 notified workers before any bid/acceptance; customer can hand-pick notified uids, granting read. | `lib/features/request/request_screens.dart:62-79`; `firestore.rules:294-316` |
| 8 | High | **Release builds debug-signed.** No production signing identity or custody. | `android/app/build.gradle.kts:69-72` |
| 9 | Medium | **Worker document public exposure:** approved worker doc world-readable whole, incl. exact base GeoPoint, photo data, offer/decline lists, fee state; arbitrary extra fields become public on approval. | `firestore.rules:137-161` |
| 10 | Medium | **Demo substitution on error:** Firestore errors swap real lists/threads/bookings/admin queues for labelled demo data with working local actions; failed real chat send re-sent into demo; failed request becomes demo request; admin demo grants super-admin-shaped UI. | `lib/core/demo/demo_store.dart:8-21`; journey/chat/worker/admin error paths |
| 11 | Medium | **Chat ACL gaps:** any verified user can create a chat with any uid; support admins read all chats; participants can rewrite shared metadata and forge reactions/read state; Storage media readable by any signed-in user who knows the path; block is client-enforced only. | `firestore.rules:475-639`; `storage.rules:11-21,65-71` |
| 12 | Medium | **FCM absence + notification spam:** push silently never arrives; any verified user can notify any other user with arbitrary title/body within type whitelist, no relationship/rate check. | `pubspec.yaml` messaging dep, zero client imports; `firestore.rules:670-685` |
| 13 | Medium | **Suspension not enforced in rules:** direct-path suspend flips document status only; suspended users keep writing unless Auth account is disabled. | `lib/features/admin/admin_core.dart:387-423`; no status check in rules write paths |
| 14 | Medium | **Admin module aliasing:** bookings↔requests, approvals↔workers, customers↔users, support↔announcements, dashboard↔analytics treated as interchangeable in rules and client, silently widening sub-admin scope. | `firestore.rules:35-54` |
| 15 | Medium | **Tracked configuration/secrets posture (type/location only):** public Firebase client config in `lib/main.dart` and `android/app/google-services.json` identifies the friend's project and must be replaced under owner control; owner setup code stored only as SHA-256 hash; `.env.example` files contain placeholders only; legacy dev-default database password literal type in `backend/src/module.ts`, `docker-compose.yml`, `backend/.env.example`; hardcoded support phone/WhatsApp in `lib/core/app_config.dart`. No private keys, live payment keys, or bearer tokens matched the tracked-tree pattern scan. | As cited |

**Rules posture in one line:** chat/message and admin-transition whitelists are comparatively strong; users/workers/requests/offers/bookings/reviews/notifications allow arbitrary extra fields and miss the integrity checks above; `settings` is readable by any signed-in user; audit entries are forgeable by any admin; `adminSecrets`/`adminSessions`/`platform` are client-denied; catch-all deny exists. Storage reads are broader than participant-only.

**Credential-rotation list (names/locations only, P0-T07):** friend's Firebase client configuration (`lib/main.dart`, `android/app/google-services.json`) — replace under owner project, do not reuse; legacy dev database password literal (`docker-compose.yml`, `backend/src/module.ts`, `backend/.env.example`) — rotate/remove; Brevo API key + OTP signing secret (owner account verification required); TOTP encryption key env (`functions/` `TOTP_ENC_KEY` name) — confirm set in deployed environment; hardcoded support contact values (`lib/core/app_config.dart`) — move to platform settings. Git-history secret scan beyond the tracked tree requires owner-approved scope and was not performed.

### 6.1 [Historical — superseded] Trusted Cloud Functions security model (pre-Spark framing)

> **Superseded for the pilot:** there is no deployed trusted backend under Spark, so no Cloud Functions, webhook, scheduled-job or server-written-ledger mechanism below is available or approved. The pilot security boundary is Firestore Security Rules + Auth + App Check with the residual risks stated in the SDA/pilot scope; money/CNIC/private-media automation is deferred rather than implemented insecurely on the client. Retained as historical design context for a future restoration decision only.

Design summary for the approved architecture — the standard every money/integrity phase (5–8) and the Phase 11 re-verification must meet. It closes the §6 findings by construction rather than by client discipline. No cancellation, reversal, fee-bearer, materials/tax, or payout rule is invented here; those remain OD-01/02/03/05/06/11 owner decisions, and the mechanisms below must implement whatever the owner rules, recording actor/time/state so policy can layer later.

**Trust boundary**

- **Clients never write** wallet balances, ledger entries, commission amounts/states, booking status transitions that carry money/integrity consequences, dispute states/outcomes, verification flags, or admin roles. Firestore/Storage rules **deny** client writes to those collections/fields outright (field-level whitelists elsewhere); the only writer is Cloud Functions via the Admin SDK, which bypasses rules and therefore must re-validate everything server-side.
- Every callable/HTTP function verifies the **Firebase Auth ID token**, resolves role/claims and account status (suspended/disabled) server-side, and checks resource ownership/eligibility from Firestore — never from client-supplied amounts, statuses, or flags. **App Check** enforcement is applied where adopted (owner decision, §5.1) as attestation in addition to, never instead of, auth/authorization.
- Admin money/dispute operations require admin claim + step-up (TOTP) with **fail-closed** behaviour — the §6 finding-1 fail-open paths and direct-Firestore admin fallbacks are removed; if Functions are unavailable, the operation is unavailable.
- Secrets live only in the Functions secret store / environment (names only in docs/code): e.g. Safepay API/secret/webhook-secret names, TOTP encryption key name, email vendor key name. No secret values in repo, client config, or logs.

**Safepay top-ups (professional wallet funding only)**

- Checkout/session creation is **server-side** (Function creates the Safepay session for an authenticated professional and a server-validated amount); the client receives only the redirect/session handle.
- The **webhook is the source of truth**, never the client return/redirect: verify the Safepay **webhook signature** with the webhook secret, validate amount/currency/reference against the server-created top-up record, and process **idempotently / exactly-once** — a processed-event record keyed by the provider event/transaction ID, written in the same Firestore transaction as the ledger credit, so duplicate/replayed webhooks are no-ops.
- **Reconciliation**: scheduled/manual comparison of Safepay settlement records vs ledger credits; mismatches go to an admin exception queue, never auto-adjusted by client action. Refund/chargeback handling follows OD-11 policy when ruled; until then, exceptions are admin-handled and audit-logged.

**Wallet, commission, ledger**

- **Append-only ledger**: every money movement is an immutable ledger entry (type, amount, currency, booking/top-up reference, actor, timestamp, idempotency key). Balances are **derived** from the ledger (cached balance updated only inside the same transaction as the entry; recomputable from entries for audit). Entries are never edited or deleted — corrections are compensating entries.
- **Reserve on acceptance, deduct on completion, insufficient balance blocks acceptance** (owner-approved rule): acceptance runs in a **Firestore transaction** that checks available balance (balance − active reservations), writes the reservation, and performs the booking acceptance atomically; completion deducts in a transaction with the status change; release/expiry paths likewise transactional. Concurrent accepts cannot over-reserve or double-spend.
- Commission base/rate come from **server-side platform settings** (admin-configurable, initial 5% professional-only) applied to the agreed service charge; extras treatment follows OD-05 when ruled — the client never supplies the commission figure.

**Booking integrity and disputes**

- **Atomic single winner**: bid acceptance is one Firestore transaction that re-reads request/offer/eligibility state, marks exactly one offer accepted, closes the request to further acceptance, and creates the booking — concurrent accepts yield one winner, the rest fail cleanly. Offer/booking fields (worker, price, parties) are copied server-side from stored documents, not trusted from the client (§6 findings 2/5).
- **Completion is server-transitioned**: professional marks complete → Function validates state/actor → `COMPLETED` immediately with server timestamp → **12h dispute window** computed from that timestamp; commission deduction happens in the same transaction and **stays deducted during admin dispute review** (owner rule). Late reopen only by Admin per SRS fraud/safety policy.
- **Dispute transitions are admin-only** through Functions (open within window by the customer via a validated callable; review/outcome by Admin with step-up); clients cannot write dispute state/outcome or trigger commission reversal. Any reversal/compensation after a dispute follows **OD-03 owner policy** when ruled, implemented as a compensating ledger entry — never by editing history.
- **Audit log in the same transaction**: every money, status, dispute, and admin action writes its audit entry atomically with the change it records (actor, action, before/after references, timestamp); audit entries are client-denied for write and admin-read only (§6 rules posture fixed).

**Defense in depth and operations**

- **Rules are defense-in-depth, not the only control**: deny-by-default, participant-only reads for private data (exact address/contact only to the selected professional after acceptance), public/private document split for professional profiles, field whitelists and type/range checks on the few client-writable documents, suspension enforced in rules and Functions alike.
- **Scheduled Functions** handle time-based integrity: bid/request expiry (24h + one 24h extension), dispute-window closure, reservation release on ruled expiry paths, reconciliation sweeps, and retention jobs per OD-09 — server clock only, never client timers.
- **Testing is part of the model**: Firestore/Storage **rules unit tests** (emulator), **Functions tests** (auth/role/ownership, idempotent webhook replay, concurrent-accept and insufficient-balance transactions), and emulator-based integration tests are required evidence for money/integrity PRs — none exist today (§4), so building this harness is Phase 1/2 foundation work, before Phase 7 money code.

---

## 7. Owner decision register — 20 decisions (final: OD-12 Spark pilot approved; OD-15 platform resolved)

Decision text and interim rules are from SRS v1.1 §9.2; needed-by phases from the plan. Options and recommendations are technical recommendations only — **no business decision has been made on the owner's behalf.** Exceptions: **OD-12, approved by owner Anti on 2026-12-14 as the Firebase Spark Pilot Architecture**, and the **OD-15 platform choice, resolved 2026-12-14 (preserve Android + iOS support)**. Remaining decisions stay open at their phase gates exactly as recorded; none of the Spark-deferred items blocks fast-track Phase 0 completion.

| ID | Decision required | Options | Technical recommendation | Blocks Phase 1? | Approval required by |
|---|---|---|---|---|---|
| OD-01 | Withdrawals/payouts: provider, eligibility, fees, minimum, timeline, tax. Interim: not offered/promised | Defer; Safepay payouts; bank payouts; third-party provider | Defer entirely; wallet is top-up-only until ledger exists | No | Separate future approval |
| OD-02 | Cancellation, no-show, late arrival, rescheduling, fees, commission release. Interim: no invented fees, admin process only | Free until acceptance then admin-handled; time-tiered fee; no-show fee/strikes; reschedule-once-free | Free-until-acceptance for launch, record actor/time/state so fees can layer later | No — blocks Phase 5–6 exit; start now | Phase 5–6 |
| OD-03 | Commission reversal/compensation after disputes. Interim: stays deducted until admin decision | Full reversal; partial by outcome taxonomy; goodwill credit; fraud-only reversal | Partial reversal via outcome taxonomy, as compensating ledger entry, never editing history | No — blocks Phase 7–8 | Phase 7–8 |
| OD-04 | Coverage geography, discovery radius, out-of-area rules. Interim: claim only configured/tested areas | Single-city fixed radius; multi-city per-category radius; nationwide ranked; waitlist | Single-city launch, radius as server config | No — blocks Phase 3–4; start now | Phase 3–4 |
| OD-05 | Materials/travel/tips/extras in commission base. Interim: agreed service charge | Service charge only; total incl. extras; extras excluded if documented/approved | Documented/approved extras excluded, defaulting to service charge only | No — blocks Phase 7 | Phase 7 |
| OD-06 | Pricing guidance, taxes, invoicing/receipts, post-acceptance price changes. Interim: no tax/invoice promise | Records only; platform invoices incl. tax; professional invoices; mutual in-app amendment only | Records only + mutual amendment; platform tax invoicing needs legal advice | No — blocks Phase 7 | Phase 7 |
| OD-07 | Chat media types, size limits, retention, admin access. Interim: conservative, service/dispute/safety only | Images+PDF small cap; images/video/voice; text only; auto-delete after dispute window | Images+PDF with cap + auto-delete; admin access audit-logged | No — blocks Phase 6 | Phase 6 |
| OD-08 | Tracking precision, interval, history retention, offline behaviour. Interim: consent-based, minimise retention | Live only no history; history for dispute window; coarse positions; high-frequency precise | Dispute-window history, coarse display, stale/offline labelling | No — blocks Phase 8 | Phase 8 (direction earlier) |
| OD-09 | Retention, deletion/anonymisation, export, legal review. Interim: minimise, keep accountability records | Short retention + anonymise; long retention; per-data-class schedule | Per-class schedule preserving money/dispute/audit accountability | No — direction Phase 3, blocks 11–12 | Direction Phase 3–4; final 11–12 |
| OD-10 | Admin role granularity, approval limits, separation of duties. Interim: least privilege, step-up, audit | Single super-admin; module-scoped roles; module roles + two-admin money approval | Module-scoped roles now, two-admin approval for wallet adjustments | No — blocks Phase 2 and 9 | Phase 2 |
| OD-11 | Safepay production/KYC, webhooks, settlement, refunds/chargebacks, bank details. Interim: sandbox/test only | Sandbox through Phase 7 with KYC in parallel; production-first; bank-only launch | Sandbox build + KYC in parallel; start applications Phase 0/1; decide fee bearer | No for build — start now or Phase 7 stalls | Phase 7 exit; start Phase 0 |
| OD-12 | **APPROVED 2026-12-14 by owner Anti — Option A Firebase Spark Pilot Architecture:** Flutter, Firebase Authentication, Cloud Firestore, FCM receiving only, Security Rules, App Check where available, Hosting static; Spark free plan ONLY. Blaze, billing, Supabase, Appwrite, AWS, separate Node/NestJS hosting, alternative backends and paid services prohibited. 11 exclusions and 147-FR dispositions in pilot scope; SRS requirements preserved. Future owner Spark setup independent of the friend's credentials | ~~Blaze Firebase; equivalent alternative; revive orphaned NestJS/Postgres~~ — decided: Spark pilot only | Implement pilot scope only; deferred features restored only by future explicit owner decision | **No — resolved** | Done 2026-12-14 |
| OD-13 | Support hours, response targets, escalation, dispute deadlines. Interim: publish only staffed commitments | Business-hours SLAs; extended hours; async-only; severity tiers | Whichever is actually staffable; unstaffed SLAs are worse than none | No — blocks Phase 8–9 | Phase 8–9 |
| OD-14 | Languages/localisation incl. Urdu; accessibility target. Interim: English only until tested | English launch; English+Urdu launch; English then Urdu fast-follow | English launch, Urdu fast-follow, i18n-ready strings from Phase 2, baseline accessibility | No — blocks Phase 12 | Phase 12 |
| OD-15 | **Platform choice RESOLVED 2026-12-14: preserve Android + iOS support** (existing Flutter app; no platform dropped, no platform choice remains). Store accounts, signing keys, minimum OS and release channels remain later-phase details. Interim: no store release without owner signing/accounts | ~~Android-only; Android+iOS; Android then iOS fast-follow~~ — decided: preserve Android + iOS | Keep both platform trees supported; Android/iOS build verification is separate later work (iOS requires macOS) | **No — platform resolved; does not block Phase 0** | Platform done 2026-12-14; store/signing Phase 12–13 |
| OD-16 | Dual customer/professional role vs separate accounts; self-dealing detection. Interim: enforce eligibility + self-dealing prohibition | Separate accounts; one account dual role; one account + professional capability after CNIC approval | One account + capability flag is technically cleanest, but it is a product decision with profile-model consequences | No — blocks Phase 2–3 | Phase 2–3 |
| OD-17 | Professional decline/timeout after selection; request re-opening. Interim: no invented timeout | Re-open to remaining bidders; customer picks next bid; timeout auto-decline; admin-mediated | Customer picks next bid + owner-set timeout value | No — blocks Phase 5–6 | Phase 5–6 |
| OD-18 | Professional registration/listing fees. Interim: no fee approved; existing fee flow not a requirement | No fee; one-time fee; recurring fee | Confirm no fee explicitly before Phase 3; existing manual fee flow is non-approved | No — blocks Phase 3 | Phase 3 |
| OD-19 | Guest browsing scope. Interim: public information only | Public info only; browse approved professionals coarse; login wall | Browse approved professionals only if public/private split is proven; otherwise public info | No — blocks Phase 2–4 | Phase 2–4 |
| OD-20 | Voice/video calling. Interim: out of scope this version | Out of scope; masked phone relay; in-app VoIP; prototype screens only | Out of scope; chat covers the SRS need | No | Separate future approval |

Additional gates at their phases: **Google Sign-In approve/defer** before Phase 2 (deferral is the SRS-consistent default); maps/tiles exception before Phase 4 maps work. Email-vendor/SMTP, maps billing, Safepay/bank and store lead times are **not pilot gates** — they belong only to deferred-feature restoration decisions.

---

## 8. Phase 0 blockers (fast-track Spark pilot criteria)

Under the fast-track criteria, Spark-deferred features and later-phase work are **not** Phase 0 blockers. The only remaining Phase 0 exit item is owner approval to commit the reconciled documentation set (§10). Everything below is recorded honestly and carried into its assigned later phase.

### Documentation / baseline
- SDA v1.2, plan v1.1 and pilot scope v1.0 are committed @ `dc6b98a` on `docs/spark-pilot-architecture`; `main` untouched @ `8285507`. SRS v1.1 (approved baseline) and this report are proposed for inclusion on `fix/hunar-lib-test-stabilization` only in the reconciliation commit — that owner approval is the Phase 0 exit gate.
- Windows `D:\Hunar` state remains unverifiable from the VM (commands in §1); this does not block Phase 0 documentation completion.
- Plan estimate range 166–245 person-days remains a pre-implementation planning range to re-baseline in later phases; it is not a Phase 0 blocker.

### Test / build (recorded baseline facts, later-phase work)
- Executed evidence stands: analyze **0 errors / 1 warning / 5,862 infos**; Dart tests **234 passed / 37 failed** (30 golden pixel, 7 assertion/tap); email-OTP backend **26/26**; Cloud Functions TOTP **10/10** against committed compiled output; backend contract check pass (§4).
- Android debug build BLOCKED in the Linux VM (no Android SDK/Java) and iOS build BLOCKED (Linux host; iOS requires macOS, plus unconfigured iOS tree). Build verification is separate later work for both preserved platforms; it does not block fast-track Phase 0 and no build success is claimed.
- No integration tests, no Firestore Rules tests, no CI yet — Phase 1/11/12 foundation work. Functions `tsc` parity is moot for the pilot (no Functions deployment under Spark).

### Owner decisions
- **OD-12 resolved:** Firebase Spark Pilot approved 2026-12-14. **OD-15 platform choice resolved:** preserve Android + iOS support. Neither is reopened.
- Remaining OD items gate their assigned later phases per §7 only; deferred-feature policies (Safepay OD-11, payouts OD-01, commission mechanics OD-03/05) are restoration decisions, not Phase 0/Phase 1 pilot blockers.

### Accounts / billing / lead time (not pilot blockers)
- No Blaze, billing activation, email-vendor/SMTP, Safepay/bank, maps-billing, domain or store lead-time work is required or approved for the pilot. Owner Spark project creation belongs to Phase 1 and needs its own owner go-ahead; the friend's Firebase configuration must not become the pilot configuration.
- Deployed Firebase state/ownership remains unverified without owner access; no deployed claim is made.

### Security (carried into pilot phases, not waived)
- Critical admin TOTP fail-open and High integrity/privacy findings (§6) must be closed within pilot scope in their assigned phases (Rules/Auth/App Check boundaries per SDA/pilot scope) and re-verified in Phase 11; deferred money/CNIC/media automation must not be replaced with insecure client-side workarounds.
- Friend's Firebase configuration, hardcoded web options, legacy dev password literal and hardcoded support contacts require replacement/rotation planning in Phase 1.
- Prototype/demo/legacy boundaries are inventoried (§5.2); removal/archival is later reviewed work, nothing deleted in Phase 0.

---

## 9. Phase 0 acceptance criteria — PASS / FAIL / BLOCKED

> **Historical tally:** §9.1–§9.3 record the original pre-Spark assessment unchanged. §9.4 gives the fast-track reassessment; deferred/later-phase items are not Phase 0 blockers there.

Plan acceptance text: *"Baseline report records exact commands, versions, commit, pass/fail counts, build result, deployed-state evidence or explicit unknowns, re-baselined estimates, approved scope/platforms, and started external applications. No estimate after this phase relies on an unverified claim that the app builds or tests pass."*

### 9.1 Plan acceptance criteria decomposed

| # | Criterion | Mark | Evidence |
|---|---|---|---|
| A1 | Exact commands recorded | **PASS** | §4 command table with exit codes/durations |
| A2 | Versions recorded | **PASS** | Flutter 3.50.1, Dart 3.14.0, Node v24.22.1; no Java/Android SDK |
| A3 | Exact baseline commit/branches recorded | **PASS** | §1 live `ls-remote` hashes |
| A4 | Pass/fail counts recorded | **PASS** | Analyze 0 errors/1 warning/5,862 infos; Dart tests 234/37; OTP 26/26; TOTP 10/10; contract check pass |
| A5 | Build result recorded | **BLOCKED** | Android build blocked (no SDK/Java); iOS blocked (Linux + unconfigured tree). Failure mode recorded, buildability unproven |
| A6 | Deployed-state evidence or explicit unknowns | **PASS** | Explicit unknowns throughout §3/§5; no deployed claim made |
| A7 | Re-baselined estimates | **FAIL** | Plan estimate stands unrevised; honest re-baseline needs Android build result + owner lead-time inputs |
| A8 | Approved scope/platforms | **BLOCKED** | Backend architecture now approved (OD-12 Option A, 2026-12-14), but SRS/SDA/plan still await owner approval as baseline; OD-15 platform scope undecided; SRS unpushed — mark unchanged |
| A9 | Started external applications | **FAIL** | OD-12 approval authorizes no project/billing; still no evidence Safepay/bank/domain/store/owner-Firebase applications have started |
| A10 | No estimate relies on unverified build/test claim | **PASS** | This report explicitly marks suite red and builds unproven |

### 9.2 Phase 0 tasks P0-T01…T07

| Task | Mark | Evidence |
|---|---|---|
| P0-T01 Record commit/branches/versions/environment | **PASS** | §1, §2, §4 |
| P0-T02 Dependency resolution, analyze, Dart tests, functions/OTP/backend tests, debug Android build | **BLOCKED** | All executed except Android build (no SDK/Java) and Functions `tsc` build (deps not installed); results in §4 |
| P0-T03 Verify deployed Firebase rules/functions/plan/ownership/staging | **BLOCKED** | No owner/deployed access; explicit Requires Verification labels instead |
| P0-T04 Confirm SRS/SDA baseline, platforms, decision gates; start lead-time work | **BLOCKED** | OD-12 gate cleared 2026-12-14; SRS/SDA baseline approval, OD-15 platform scope, account/billing actions, and lead-time starts still awaited — mark unchanged |
| P0-T05 Inventory prototype/demo/legacy; agree boundaries | **BLOCKED** | Inventory complete (§2.5, now §5.2 with dispositions); boundary agreement/removal is owner's, nothing deleted |
| P0-T06 Backlog from FR/GAP IDs, re-baseline, branch/PR rules, evidence template | **FAIL** | Branch/PR rules recommended (§1); backlog/evidence template and re-baseline not yet created |
| P0-T07 Credential scan by type/location; rotation plan | **BLOCKED** | Tracked-tree scan complete (§6); history scope needs owner approval, rotation is owner action |

### 9.3 Expected deliverables

| Deliverable | Mark | Evidence |
|---|---|---|
| Baseline verification report | **PASS** | This document |
| Re-baselined backlog and estimates | **FAIL** | See A7/P0-T06 |
| Decision/account lead-time tracker | **PASS** | §5 readiness table + §7 decision register with needed-by phases |
| Prototype/legacy boundary decision | **BLOCKED** | Inventory + dispositions done (§5.2); agreement/removal is owner's |
| Credential-rotation list by name only | **PASS** | §6 rotation list |

**Historical tally: 10 PASS / 4 FAIL / 8 BLOCKED of 22 criteria** under the pre-Spark criteria. That tally is preserved as evidence; it is superseded for the Phase 0 exit decision by §9.4/§10.

---

### 9.4 Fast-track reassessment (Spark pilot criteria)

| Criterion | Fast-track position |
|---|---|
| Baseline commit/branches, commands, versions, pass/fail counts recorded | **Met** — §1, §4 (analyze 0/1/5,862; tests 234/37; OTP 26/26; TOTP 10/10) |
| Architecture and scope settled | **Met** — OD-12 Spark pilot approved; 147 dispositions (100/30/11/6) and 11 exclusions committed @ `dc6b98a`; SRS requirements preserved |
| Platform scope settled | **Met** — OD-15 resolved: preserve Android + iOS; build verification separate later work (iOS needs macOS) |
| Deferred features / Blaze / paid or external services | **Not Phase 0 blockers** — explicitly deferred/waived/prohibited for the pilot; restoration needs future owner decision |
| Android/iOS build proof, green test suite, CI/rules tests | **Later-phase work** — recorded as unproven/red/absent in §4; carried into Phases 1/11/12, not hidden |
| External applications (Safepay/bank/domain/stores/email/maps billing) | **Not required for pilot** — no lead-time blocker under Spark |
| Reconciled documentation in repository | **Pending owner approval to commit** — SRS v1.1 + this report proposed for inclusion; SDA/plan/pilot-scope status reconciliations proposed as v1.2.1/v1.1.1/v1.0.1 |

---

## 10. Final GO / NO-GO recommendation (fast-track)

### Recommendation: **GO for fast-track Phase 0 exit, conditional only on owner approval to commit the reconciled documentation set. Phase 1 not begun.**

The baseline is proven as far as Phase 0 requires: exact commits recorded, existing Flutter app preserved on Android + iOS, analyze/test evidence executed and reported without embellishment (0 errors / 1 warning / 5,862 infos; 234 passed / 37 failed; OTP 26/26; TOTP 10/10; Android/iOS builds blocked in the VM and not claimed), Spark pilot architecture and exclusions approved and committed @ `dc6b98a`, and SRS requirements preserved with explicit dispositions. Blocking Phase 0 further on CNIC/Safepay/wallet/FCM-sending/SMTP/private-media/tracking-history/scheduled-jobs/backups/payouts, Blaze/billing, external lead times, or build verification would contradict the owner's fast-track Spark decision; those items are deferred or later-phase work with restoration conditions recorded.

### Minimum conditions to convert to GO (Phase 0 exit)

1. **Owner approves committing the reconciled documentation set** on `fix/hunar-lib-test-stabilization` only (strict owner branch rule; `docs/spark-pilot-architecture` is historical provenance for `dc6b98a`, not a current workflow branch): SRS v1.1 (approved baseline, requirements unchanged), SDA v1.2.1, plan v1.1.1, pilot scope v1.0.1 (status wording only; architecture/phases/147 dispositions/11 exclusions unchanged), and this baseline report. `main` remains untouched.
2. **No settled decision is reopened** in that commit: OD-12 Spark pilot and OD-15 preserve-Android+iOS stand; no Blaze/billing/alternative-backend/paid path is introduced.

### Explicitly not required for Phase 0 GO

- Any Spark-deferred feature, external/paid account or lead-time application, owner Spark project creation (Phase 1 work, separate go-ahead), Android/iOS build proof, a green test suite, CI/rules-test harness, prototype/legacy deletion, deployed-state verification, or store/signing setup. Each remains recorded above with its assigned later phase or restoration condition.

**Implementation has NOT started and Phase 1 has not begun.** Phase 1 starts only on a separate explicit owner instruction after Phase 0 exit.
