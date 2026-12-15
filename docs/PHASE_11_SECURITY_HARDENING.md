# Phase 11 — Security Hardening & Data Integrity

Branch `fix/hunar-lib-test-stabilization`, remote base `0c74ada` (Phase 10).
Spark only. Rules prepared for owner manual publication; not deployed.
Admin authentication later changed by owner decision 2026-12-15 to e-mail/password + custom claims only (see PHASE_2_AUTHENTICATION.md).

## Audit scope
SRS NFR-SEC-001..010, SDA security sections, Phase 1–10 docs,
`firestore.rules` end-to-end (1,051 lines pre-Phase-11), authz,
App Check bootstrap, validation, abuse prevention, financial integrity,
secret scan, dependency/config review.

## Findings and fixes (genuine gaps closed in rules)
| # | Severity | Finding | Fix |
|---|---|---|---|
| 1 | Medium | `categories`/`locations`/`popularAreas` admin writes unvalidated (unbounded docs) | name/active/sortOrder type+range caps, key-count caps |
| 2 | Medium | `settings` write unvalidated; commission rate unbounded in rules | `commissionBps` 0..5000, key cap, delete denied |
| 3 | Medium | `deviceTokens` owner write any shape/size | keys whitelist, token 10..512, platform cap |
| 4 | Low | Notifications `createdAt` client-forgeable | must equal `request.time` |
| 5 | Low | Reports `type` unvalidated; auditLog unbounded | type/action caps, key caps |
| 6 | Medium | Fee/wallet/funding amounts uncapped; wallet tx type not whitelisted for admin path | amount caps, type whitelist, key caps |
| 7 | Medium | Request description/category/price uncapped | 3000/80 chars, price cap, key cap |
| 8 | Medium | Legacy `requests/{id}/offers` create weaker than top-level offers (no price validation, own-request bid possible) | price validation/cap, customer != bidder |
| 9 | Low | Top-level offer price uncapped | cap + key cap |

Already sound and re-verified: deny-by-default catch-all; server-only
`adminSecrets`/`adminSessions`/`platform`/`transactions`; email-only
`contactVerified()`; admin authority only in custom claims with module
checks; ownership/participant reads; immutable identity/agreed-price;
state-transition whitelists; deterministic IDs (bid/booking/review/
dispute/funding); wallet owner total cannot increase, balances
non-negative, ledger append-only; Safepay cannot reach credit client-side;
chat participant + bid/booking context; dispute 12h server-time window.

## App Check
Bootstrap present (`lib/core/app_check_bootstrap.dart`): Play Integrity
(Android release), App Attest (iOS release), debug providers in debug,
web skipped pending reCAPTCHA site key. Activation best-effort, never
blocks startup. **Enforcement OFF** — Console setting, owner action.

## Secret / dependency / config review
- Secret scan of `lib/`, `backend-demo/src`, Phase docs, rules: no
  private keys, service-account material, or live payment secrets.
  Firebase client config is public client configuration, not a secret.
- No cleartext traffic flag in AndroidManifest; no `http://` endpoints
  in app entry.
- Dependencies: Firebase suite + http; versions pinned by pubspec
  constraints. Monthly vulnerability review remains owner process
  (NFR-SEC-009). Release signing still debug (Phase 13, release-blocking).
- `firebase_storage`/`cloud_functions` packages remain legacy/unused
  under Spark; no deployment targets in `firebase.json` for them.

## Residual Spark risks (honest, not claimed fixed)
1. No trusted server: client transactions + rules cannot verify external
   truth (Safepay webhook, push sending, scheduled expiry).
   Financial production processing requires the approved external
   backend (Phase 7 Option B demo) or Blaze.
2. Rules cannot hide fields: approved worker doc exact `base` location
   and request exact address readable by notified/participant scope;
   public/private split deferred.
3. Audit log is client-written by admins (actor-bound, append-only) —
   not tamper-resistant server audit (NFR-SEC-005 partial).
4. Rate limiting: rules caps + App Check (unenforced) only; no
   per-account/IP server rate limits (NFR-SEC-007 partial). Firebase
   Auth provides its own throttling for login/reset.
5. Suspended users: Firestore status enforced in app/rules paths, but
   Auth sign-in disable needs Admin SDK/backend.
6. Rules not emulator-tested; source-guard tests only.

## Owner manual checklist
1. Publish latest `firestore.rules` in Firebase Console (all phases).
2. Register App Check apps + debug tokens; verify metrics; only then
   enable enforcement per service.
3. Provide reCAPTCHA site key if web App Check required; APNs for iOS FCM.
4. Release signing keys (Phase 13) — never commit.
5. Monthly dependency review; rotate any credential ever shared.

## Verification (2026-12-15)
- Phase 11 + Phase 7/10 focused: 19/19 passed.
- Full Flutter suite: 1 failure, known flaky chat golden
  (`chat_v514` demo thread pixel diff), no functional failure.
- Analyze: 0 errors, 0 warnings, 5,882 info lints.
- Backend Jest: not run in VM (dependencies not installed there);
  previously 3/3 in Phase 7 demo verification. Rules emulator:
  not available/configured; source-guard tests only.
