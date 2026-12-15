# Hunar — Implementation Phase Plan

## Physical Services Marketplace (Flutter Mobile Application)

| Item | Detail |
|---|---|
| Project | Hunar Flutter Mobile Application |
| Document version | 1.1.1 (proposed fast-track Phase 0 documentation reconciliation; minor document-control revision of committed v1.1) |
| Date | 2026-12-14 |
| Status | **v1.1 committed on `docs/spark-pilot-architecture` @ `dc6b98a`. This v1.1.1 fast-track Phase 0 completion revision is proposed for the sole approved target branch `fix/hunar-lib-test-stabilization` (strict owner branch rule, 2026-12-14), awaiting owner approval to commit. Implementation has NOT started; Phase 1 not begun.** |
| Functional source of truth | SRS v1.1, `docs/SRS_HUNAR_CURRENT.md` |
| Architecture source of truth | SDA v1.2 Spark pilot revision (proposed v1.2.1 reconciliation), `docs/SDA_HUNAR.md`; pilot scope `docs/HUNAR_SPARK_PILOT_SCOPE.md` |
| Repository | https://github.com/tcintern-007/Hunar |
| Baseline inspected | `main` @ `8285507eee0851783b66fa7431050f1379023694` |
| Approved target branch / commit | `fix/hunar-lib-test-stabilization` @ `6e209c1` (contains Spark docs `dc6b98a` + Dart test fixes `bcbc331` + golden updates `6e209c1`); historical provenance: SDA v1.2, plan v1.1, pilot scope v1.0 first committed on `docs/spark-pilot-architecture` @ `dc6b98a` |
| Document | `docs/HUNAR_IMPLEMENTATION_PHASE_PLAN.md` |
| Prepared for | Project Owner (Anti) |

> This plan implements only requirements approved in SRS v1.1, using the approved Spark pilot architecture in SDA v1.2 (proposed v1.2.1 reconciliation); historical v1.0 text below is superseded where it conflicts with the Spark pilot revision. It does not add features or business rules. Physical services only; email verification only with no phone/SMS verification; existing UI/UX, screens, navigation, colours, and visual identity are preserved. The discarded MERN/Next.js Hunar project is not used. The existing Firebase configuration belongs to another setup and must not become the permanent production configuration.

> **Baseline honesty:** at the inspected commit, 147 functional requirements are 14 Fully Implemented, 76 Partially Implemented, 2 UI Only, 46 Not Implemented, 8 Broken, and 1 Requires Runtime Verification. Phase 0 baseline execution is recorded in `docs/PHASE_0_BASELINE_REPORT.md` (analyze 0 errors / 1 warning / 5,862 infos; tests 234 passed / 37 failed; Android/iOS builds blocked in the Linux VM and remaining separate verification work). Estimates remain planning ranges, not firm commitments. Demo/placeholder integrations are never assumed production-ready.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.1.1 | 2026-12-14 | Proposed fast-track Phase 0 documentation reconciliation (minor, document-control/status wording only): records v1.1 as committed @ `dc6b98a` on `docs/spark-pilot-architecture`, OD-15 platform choice resolved (preserve Android + iOS support; build verification separate, iOS requires macOS later), and implementation not started / Phase 1 not begun. Phases, order and traceability unchanged. Target branch: `fix/hunar-lib-test-stabilization` only. Awaiting owner approval to commit. |
| 1.1 | 2026-12-14 | Owner-approved Option A Firebase Spark Pilot Architecture. Original 14 phases, order and traceability preserved; scope revised with pilot disposition labels. Committed on `docs/spark-pilot-architecture` @ `dc6b98a`. Implementation has NOT started; Phase 1 not begun. |
| 1.0 | 2026-12-14 | First sequential implementation phase plan based on SRS v1.1, SDA v1.1, the read-only audit, and static repository inspection. Draft for Owner Review. |

## Approved Spark pilot revision (v1.1 — supersedes conflicting v1.0 scope)

> **Owner decision, 2026-12-14:** Option A — Firebase Spark Pilot Architecture officially approved. Firebase-only, Spark free plan ONLY; Blaze, billing, Supabase, Appwrite, AWS, separate Node/NestJS hosting, alternative backends and paid infrastructure are prohibited. Original 14 phases, titles, order and traceability are preserved; no SRS requirement is silently removed. Every affected requirement/task is labelled `IN PILOT SCOPE`, `DEFERRED — SPARK LIMITATION`, `WAIVED FOR PILOT — OWNER APPROVED`, or `REQUIRES FURTHER OWNER APPROVAL`. Full 147-FR matrix: `docs/HUNAR_SPARK_PILOT_SCOPE.md` (100 / 30 / 11 / 6). **Committed @ `dc6b98a`; this v1.1.1 reconciliation is proposed awaiting owner approval to commit. Fast-track Phase 0 completion does not block on Spark-deferred or later-phase work. Implementation has NOT started. Phase 1 not begun.**

### Pilot phase scope

| Phase | Pilot disposition summary |
|---:|---|
| 0 | IN PILOT SCOPE: baseline/decision gates. OD-12 resolved as Spark pilot; OD-15 platform choice resolved (preserve Android + iOS). Fast-track exit: owner approval to commit the reconciled documentation set; Spark-deferred/later-phase work does not block Phase 0. |
| 1 | IN PILOT SCOPE: owner Spark project/environments within free plan, no billing activation, CI/Rules emulator foundations. Blaze/paid setup prohibited. |
| 2 | IN PILOT SCOPE: Auth email verification links, roles, role documents. Admin TOTP REQUIRES FURTHER OWNER APPROVAL. SMTP/custom code DEFERRED — SPARK LIMITATION. |
| 3 | IN PILOT SCOPE: text profiles, categories, manual vetting flag. CNIC upload/review DEFERRED — SPARK LIMITATION. |
| 4 | IN PILOT SCOPE: text/coarse discovery and search. Maps/tiles/routing REQUIRES FURTHER OWNER APPROVAL. |
| 5 | IN PILOT SCOPE: text requests, bidding, counteroffers, atomic winner, lazy expiry. Request media and scheduled expiry DEFERRED — SPARK LIMITATION. |
| 6 | IN PILOT SCOPE: booking state transitions without funded-wallet gate (WAIVED FOR PILOT — OWNER APPROVED), text chat. Chat media DEFERRED — SPARK LIMITATION. |
| 7 | DEFERRED — SPARK LIMITATION: wallet funding, Safepay, commission processing, bank-transfer crediting. No real-money gate (WAIVED FOR PILOT — OWNER APPROVED). Tasks preserved for restoration only. |
| 8 | IN PILOT SCOPE: completion, 12-hour text dispute, reviews. Live tracking/evidence media DEFERRED — SPARK LIMITATION; commission freeze WAIVED FOR PILOT — OWNER APPROVED. |
| 9 | IN PILOT SCOPE: basic admin/moderation/support, bounded reports. CNIC queue, financial reports/export DEFERRED — SPARK LIMITATION; admin role management REQUIRES FURTHER OWNER APPROVAL. |
| 10 | IN PILOT SCOPE: in-app notifications and Auth email links. Automated FCM push sending and SMTP DEFERRED — SPARK LIMITATION. |
| 11 | IN PILOT SCOPE: Firestore Rules, App Check, privacy/abuse hardening, residual-risk verification. No false server-verification claims. |
| 12 | IN PILOT SCOPE: unit, widget, Firestore Rules emulator, integration/E2E pilot tests and UAT against pilot scope. |
| 13 | IN PILOT SCOPE: pilot release readiness only, not SRS production. Backups/PITR, payouts/withdrawals unavailable; store/signing decisions REQUIRES FURTHER OWNER APPROVAL. |

### Explicit pilot exclusions

1. CNIC image upload and in-app document storage/review deferred.
2. Safepay automated wallet top-ups deferred.
3. Production wallet funding and commission processing deferred.
4. Real-money wallet acceptance restrictions deferred.
5. Automated FCM push sending deferred.
6. SMTP-based custom transactional email deferred; use Firebase Auth email links.
7. Private user media uploads deferred.
8. Live-tracking history and automated tracking workflows deferred.
9. Scheduled background jobs and automated expiry/reminders deferred.
10. Managed backups/PITR and automated financial reconciliation unavailable under Spark.
11. Payouts and withdrawals remain unavailable and unapproved.

### Pilot effort, critical path and milestones

Pilot effort is re-estimated at **110–165 person-days** under the §1.3 team assumptions, down from 166–245 for full SRS scope because Phase 7 money work and CNIC/media/push/tracking/scheduler/backup work are deferred; Rules complexity, text-core integrity and Rules testing remain. This range must be re-baselined after Phase 0 owner review. Pilot critical path: **0 → 1 → 2 → 3 → 5 → 6 → 8 → 11 → 12 → 13**; Phases 4, 9, 10 partially parallel; Phase 7 deferred work is off the pilot critical path but preserved for restoration. Milestones M0–M13 remain, with M7 redefined as deferred-money gate, M10 as in-app notifications, and M13 as pilot release readiness, not SRS production launch.

### Pilot readiness and remaining decisions

§8 is relabelled pilot-readiness; deferred production items remain visible there and in the pilot scope document. OD-12 is resolved (Spark pilot). Remaining owner decisions: approval of these proposed changes; pilot cohort/geography/categories/quota behaviour; maps exception; admin provisioning/TOTP; manual vetting; cancellation/decline, dispute, retention, support, platform and dual-role policies at their gates; store/signing. Restoration of deferred features requires new explicit owner approval; no provider is selected.


## Contents

1. [How to use this plan](#1-how-to-use-this-plan)
2. [Phase overview](#2-phase-overview)
3. [Dependencies, critical path, and milestones](#3-dependencies-critical-path-and-milestones)
4. [Owner approvals, accounts, credentials, and billing](#4-owner-approvals-accounts-credentials-and-billing)
5. [Detailed phases](#5-detailed-phases)
6. [Traceability](#6-traceability)
7. [Risk register](#7-risk-register)
8. [Production-readiness checklist](#8-production-readiness-checklist)
9. [Owner decisions needed before implementation](#9-owner-decisions-needed-before-implementation)

---

## 1. How to use this plan

### 1.1 Phase gate rules

1. A phase may start only when its predecessor exit gate has passed and every owner decision, account, credential, or paid-billing approval marked as needed for that phase has been recorded.
2. Security-critical work is not deferred to the end. Identity integrity, administrator second factor, public/private data separation, booking/review integrity, CNIC/location/chat privacy, wallet exactly-once processing, and release signing are scheduled in the earliest phase that can complete them, then re-verified in Phase 11 and Phase 12. No production release is permitted with an open Critical or High SRS gap.
3. Each phase is delivered through reviewed branches and pull requests. Direct changes to `main` follow only the owner's approved repository process; documentation branches do not authorise code changes. Every phase records the SRS requirements, gaps, tests, and evidence it closes.
4. Existing screens are wired to corrected services behind the same UI. Internal refactoring is permitted; visual redesign is not. Any unavoidable visible change, new screen, or navigation change requires explicit owner approval before implementation.
5. Demo data and prototype screens must be labelled and isolated during development and excluded from production builds. A failed live operation must never silently become demo success.
6. Open decisions OD-01 to OD-20 remain open until the owner decides them. Implementers must not invent policies for withdrawals, cancellation fees, dispute commission reversal, geography, retention, support SLAs, or similar items. Where a phase depends on a decision, the task is a decision gate, not an assumed implementation.
7. Google Sign-In is not approved in SRS v1.1. It appears only as a conditional decision gate in Phase 2 and must not be implemented without owner approval and an SRS amendment covering account linking and verified-email equivalence.
8. Professional withdrawals/payouts are not implemented or promised in any phase. The payout provider and policy remain undecided (OD-01).

### 1.2 Definition of done for every phase

A phase is done only when all of the following are evidenced:

- [ ] Tasks in the phase are implemented or explicitly deferred by recorded owner decision, with affected SRS requirement IDs updated.
- [ ] Server-side authorisation and state-transition tests pass for the phase's trust-critical operations; client-only checks are not accepted as controls.
- [ ] Unit, widget, backend/rules, integration, and provider-sandbox tests required by the phase pass in CI for the recorded commit.
- [ ] Loading, empty, error, retry, offline, and permission-denied states behave honestly on the preserved UI.
- [ ] No demo/placeholder path is reachable as live functionality in the production flavour.
- [ ] Documentation, environment-variable names, runbooks, and traceability are updated without recording secret values.
- [ ] Acceptance criteria for the phase are demonstrated in staging on owner-managed configuration, not on the friend's backend.
- [ ] Remaining risks, defects, and owner decisions are listed; no Critical/High item is silently carried forward.

### 1.3 Effort assumptions

Estimates are ranges, not promises or dates.

- **Team assumption:** two developers who can work across Flutter and TypeScript/server logic, plus part-time QA (about 0.5 FTE) and owner review time. With one developer, elapsed time roughly doubles for sequential work and the critical path becomes the constraint.
- **Unit:** person-days include implementation, code review, phase testing, and documentation. They exclude owner decision time, provider KYC/account-approval lead time, app-store review time, and procurement delays, which are shown as blockers.
- **Baseline uncertainty:** estimates must be re-baselined after Phase 0, because analysis/tests/build and deployed Firebase state are unverified. If Phase 0 finds the app does not compile, tests fail broadly, or data migration is larger than expected, later estimates change.
- **Platform assumption (OD-15 resolved):** Android and iOS support are both preserved; there is no platform choice to make. iOS configuration, signing, TestFlight, store release and build verification are separate later-phase work (Phase 13; iOS builds require macOS) and do not block Phase 0.
- **Total estimated effort:** **166–245 person-days**. Indicative elapsed duration is **18–28 weeks** with the assumed team and timely owner decisions/accounts, or roughly **34–50 weeks** for a single developer. These are planning ranges to re-baseline after Phase 0, not delivery commitments.

---

## 2. Phase overview

| Phase | Title | Objective summary | Depends on | Effort (person-days) | Milestone |
|---:|---|---|---|---:|---|
| 0 | Baseline Verification, Decision Gates, and Repository Hygiene | Prove what actually builds/tests/runs; freeze scope; remove production ambiguity | — | 5–8 | M0 Baseline proven |
| 1 | Owner Cloud, Environments, and CI Foundations | Owner-managed dev/staging/production foundations with safe configuration and CI | 0 | 8–13 | M1 Owner environments ready |
| 2 | Identity, Email Verification, Roles, and Administrator Security | Authoritative email-only identity and fail-closed admin access | 1 | 12–18 | M2 Trusted identity |
| 3 | Data and Server-Authority Foundations, Categories, Profiles, and CNIC Verification | Public/private data model, physical categories, approved professional supply | 2 | 14–20 | M3 Verified marketplace supply |
| 4 | Customer Discovery, Search, Profiles, and Maps Foundation | Honest discovery over approved professionals with privacy-safe location | 3 | 10–15 | M4 Discovery ready |
| 5 | Service Requests, Bidding, and Counteroffers | Server-timed requests and consent-based, single-winner bidding | 3, 4 | 14–20 | M5 Bidding ready |
| 6 | Booking Lifecycle and Chat | Awaiting-acceptance bookings, progress, history, private per-bid chat | 5 | 12–18 | M6 Booking and chat ready |
| 7 | Wallet, Commission Ledger, Safepay, and Bank Transfers | Exactly-once wallet funding and commission reserve/deduct/release | 3, 6 | 18–26 | M7 Money module ready |
| 8 | Completion, Disputes, Reviews, and Live Tracking | Immediate completion, 12-hour disputes, integral reviews, consented tracking | 6, 7 | 14–20 | M8 Service outcome ready |
| 9 | Administrator Console, Support, Moderation, Reports, and Settings | Complete least-privilege operations without bypasses or silent caps | 2, 3, 7, 8 | 14–20 | M9 Operations ready |
| 10 | Notifications, Email, FCM, and In-App Communication Completion | Server-created in-app, push, and account email with preferences/deep links | 2, 5, 6, 8 | 8–12 | M10 Notifications ready |
| 11 | Security Hardening, Privacy, Rules, and Abuse Prevention | Close remaining trust, privacy, abuse, and release-security gaps | 2–10 | 12–18 | M11 Security gate passed |
| 12 | Full QA, End-to-End, Performance, Accessibility, and UAT | Prove the complete product against SRS acceptance criteria | 11 | 15–22 | M12 Release candidate accepted |
| 13 | Release Engineering, Deployment, Monitoring, and Production Launch | Owner-signed release, monitored launch, rollback and incident readiness | 12 | 10–15 | M13 Production launch |

Phases 4, 9, and 10 contain work that can overlap neighbouring phases once their entry gates are met, but their exit gates remain sequential for release purposes. Security tasks inside Phases 2, 3, 5, 6, 7, and 8 are not optional preliminaries to Phase 11; Phase 11 is the final hardening and independent verification pass.

---

## 3. Dependencies, critical path, and milestones

### 3.1 Dependency diagram

```mermaid
flowchart LR
    P0[Phase 0<br/>Baseline] --> P1[Phase 1<br/>Owner cloud + CI]
    P1 --> P2[Phase 2<br/>Identity + admin security]
    P2 --> P3[Phase 3<br/>Data, categories, CNIC]
    P3 --> P4[Phase 4<br/>Discovery + maps]
    P3 --> P5[Phase 5<br/>Requests + bidding]
    P4 --> P5
    P5 --> P6[Phase 6<br/>Booking + chat]
    P3 --> P7[Phase 7<br/>Wallet + commission]
    P6 --> P7
    P6 --> P8[Phase 8<br/>Completion, disputes, tracking]
    P7 --> P8
    P2 --> P9[Phase 9<br/>Admin + support + reports]
    P7 --> P9
    P8 --> P9
    P5 --> P10[Phase 10<br/>Notifications]
    P6 --> P10
    P8 --> P10
    P9 --> P11[Phase 11<br/>Security hardening]
    P10 --> P11
    P11 --> P12[Phase 12<br/>Full QA + UAT]
    P12 --> P13[Phase 13<br/>Release + launch]
```

### 3.2 Critical path

**Critical path:** Phase 0 → Phase 1 → Phase 2 → Phase 3 → Phase 5 → Phase 6 → Phase 7 → Phase 8 → Phase 11 → Phase 12 → Phase 13.

Rationale: owner environments must exist before identity can be made authoritative; identity and eligibility gate every transaction; categories/CNIC approval create eligible supply; bidding creates the booking; booking acceptance depends on wallet/commission reserve; completion/disputes depend on commission deduction; final security verification, full QA, and signed release cannot complete until those trust and money paths exist. Phase 4 discovery can overlap late Phase 3/early Phase 5, and Phases 9–10 can overlap after their domain dependencies exist, but neither shortens the money/trust critical path unless staffed separately.

External lead times can become the real critical path: Safepay production KYC, bank-account setup, email-domain authentication, maps billing approval, Apple/Google store verification, and owner decisions OD-02, OD-03, OD-04, OD-11, OD-12, and OD-15. Those applications/decisions should start in Phase 0/1 even though implementation lands later.

### 3.3 Milestones and completion criteria

| Milestone | Phase | Completion criteria |
|---|---:|---|
| M0 Baseline proven | 0 | Recorded commit analysed/tested/built or failures itemised; SRS/SDA scope and decision gates confirmed; prototype/legacy/production boundaries agreed. |
| M1 Owner environments ready | 1 | Owner dev/staging backends, configuration/secrets handling, seed data, and CI gates operate without friend-project dependence. |
| M2 Trusted identity | 2 | Email verification is authoritative and attempt-limited; phone verification removed; suspended/unverified users gated; admin second factor fails closed. |
| M3 Verified marketplace supply | 3 | Only physical admin categories transact; CNIC documents private; only approved professionals are discoverable/eligible. |
| M4 Discovery ready | 4 | Search/map/list show only approved professionals with coarse location; production maps path selected and configured for staging. |
| M5 Bidding ready | 5 | Server-timed 24h bidding, one extension, counteroffer consent, atomic single winner, losing bids closed. |
| M6 Booking and chat ready | 6 | Awaiting-acceptance lifecycle, progress/history accuracy, participant-only per-bid chat/media, no demo substitution. |
| M7 Money module ready | 7 | Wallet ledger reconciles; Safepay sandbox and bank-transfer credits exactly once; commission reserve/deduct/release and insufficient-balance block proven. |
| M8 Service outcome ready | 8 | Immediate completion, 12-hour dispute with commission held, integral one-per-booking reviews, consented live tracking with stop controls. |
| M9 Operations ready | 9 | Admin modules, support lifecycle, moderation, reports/export, maintenance, and audit operate without bypasses or silent caps. |
| M10 Notifications ready | 10 | In-app, push, and account email deliver per preferences with authorised deep links and token lifecycle. |
| M11 Security gate passed | 11 | Authorisation/rules/storage/abuse tests pass; no open Critical/High security or privacy gap; release signing owner-controlled. |
| M12 Release candidate accepted | 12 | SRS §8 acceptance evidence complete in staging; UAT signed off; performance/accessibility/device gates passed. |
| M13 Production launch | 13 | Owner-signed production release deployed with monitoring, backups/restore evidence, rollback, support, and incident process live. |

---

## 4. Owner approvals, accounts, credentials, and billing

> **Historical/superseded where it conflicts with the Spark pilot revision above:** Blaze/billing, email-vendor, maps-billing, Safepay/bank/store lead-time and platform-choice rows in this section (and pre-Spark phase-task wording such as P0-T04) are **not approved pilot paths and do not block Phase 0/Phase 1 pilot work**. OD-12 is resolved as Spark-only and OD-15 platform choice is resolved (preserve Android + iOS). Rows are retained for traceability/restoration context only.

“Needed by” means the phase cannot exit without it. Costs are summarised from SDA §17–§18 official-source research accessed 2026-12-14 and must be re-verified before signup or billing activation. No account creation, credential entry, or billing activation is performed by this plan.

| Decision / service | Owner action required | Needed by | Paid / billing flag | Blocks |
|---|---|---:|---|---|
| Confirm SRS v1.1 + SDA v1.1 as implementation baseline; confirm Android-first or Android+iOS launch scope | Approve documents and launch platforms (OD-15) | Phase 0 | No | Scope, estimates, release work |
| Backend selection and migration approach | Retain Firebase under owner projects or select equivalent backend; approve migration/cutover approach (OD-12) | Phase 1 | **Paid billing likely** | Environments, identity, data migration |
| Owner Google/Firebase accounts and Blaze billing | Create owner dev/staging/production projects; link billing for staging/production; set budget/quota alerts | Phase 1 | **Paid billing** (usage-based; free quotas apply) | Functions, Storage, backups, production backend |
| Email vendor and domain | Select Firebase action emails or one provider (Brevo/Resend/SES/SendGrid per SDA); register domain; approve SPF/DKIM/DMARC setup | Phase 1–2 | Free tier or **paid** | Verification/reset/account email |
| Google Sign-In | Approve or defer; if approved, amend SRS for account linking/verified-email equivalence | Phase 2 gate | No direct provider fee; possible identity MAU pricing | Optional auth task only; never blocks email auth |
| Admin role granularity and first-admin provisioning | Approve modules, separation of duties, first-admin process (OD-10) | Phase 2 | No | Admin security design |
| Dual-role account model and self-dealing detection | Decide separate accounts vs dual role (OD-16) | Phase 2–3 | No | Identity/profile model |
| Coverage geography and discovery radius | Approve launch areas/radius/out-of-area behaviour (OD-04) | Phase 3–4 | No | Eligibility, discovery, request matching |
| Maps vendor and billing | Select Google Maps, Mapbox, or commercial/self-hosted OSM; approve billing/keys/quotas | Phase 4 | **Paid billing likely** | Production maps/geocoding/routing |
| Cancellation/no-show/rescheduling and commission release | Approve policy and any fees (OD-02); decline/timeout and re-opening (OD-17) | Phase 5–6 | No | Booking lifecycle completion |
| Safepay merchant account, KYC, sandbox/live keys, webhook secret | Complete onboarding; provide credentials through secure store; confirm settlement | Phase 7 (start Phase 0/1) | **Paid per transaction** | Card wallet top-ups |
| Safepay fee bearer | Decide gross vs net wallet credit; ledger records gross/fee/tax/net either way | Phase 7 | **Paid fees** | Wallet credit calculation |
| Owner bank account and transfer-verification procedure | Provide account/procedure through controlled channel; approve proof/retention handling | Phase 7 | Bank charges possible | Bank-transfer top-ups |
| Commission-base extras and pricing/tax/invoicing | Decide materials/travel/tips treatment (OD-05) and tax/invoice duties (OD-06) | Phase 7 | Possible tax/accounting cost | Commission calculation correctness |
| Dispute outcome taxonomy and commission reversal | Approve outcomes, evidence/response deadlines, reversal mechanics (OD-03, OD-13) | Phase 8 | No | Dispute closure and money movement |
| Tracking precision/retention and chat-media retention | Approve cadence, retention, admin access (OD-07, OD-08) | Phase 6–8 | Storage cost possible | Tracking/chat lifecycle |
| Support hours, SLAs, escalation | Approve staffed commitments before publishing them (OD-13) | Phase 9 | Staffing cost | Support operations |
| Data retention, deletion, export, legal review | Approve schedule and privacy/terms content (OD-09) | Phase 11–12 | Legal cost possible | Production privacy compliance |
| Store accounts, signing keys, minimum OS | Create Play/Apple accounts, approve signing custody and OS range (OD-15) | Phase 12–13 (start early) | **Paid**: Play one-time, Apple annual | Signed release |
| Optional Sentry, Hosting/web surface, e-KYC, calling | Approve separately or leave out (OD-20) | Relevant phase | Free/paid | Optional scope only |
| Withdrawals/payout provider and policy | **Undecided (OD-01)** — separate approval required | Not in this plan | Unknown | Not implemented or promised |

Credentials are supplied only through owner-controlled secret stores/CI secrets, never in chat, documents, or the repository. Client configuration files must come from owner projects; server secrets (payment, email, signing, second-factor encryption) never ship in the Flutter app.

---

## 5. Detailed phases

### Phase 0 — Baseline Verification, Decision Gates, and Repository Hygiene

> **Pilot disposition:** IN PILOT SCOPE: baseline/decision gates. OD-12 resolved as Spark pilot. Exit still requires owner review.

- **Objective:** Prove what the inspected application actually does when analysed, tested, and built; confirm scope and external lead-time work; and establish a safe implementation baseline without changing product behaviour.
- **Features and tasks:**
  - [ ] P0-T01 Record the exact baseline commit, branch state, Flutter/Dart/Node versions, and environment used for verification.
  - [ ] P0-T02 Run dependency resolution, `flutter analyze`, existing Dart tests, functions/OTP/backend tests that belong to the product path, and debug Android build in an approved environment; record pass/fail counts and failure causes without fixing code in this phase.
  - [ ] P0-T03 Verify, with owner access where required, deployed Firebase rules/functions/plan/ownership and whether staging data exists; label anything unproven as Requires Verification.
  - [ ] P0-T04 Confirm SRS v1.1 and SDA v1.1 as the implementation baseline, launch platforms, and the decision-gate list in Section 4; start Safepay, bank, domain, store, and backend account lead-time work.
  - [ ] P0-T05 Inventory prototype, demo, and legacy trees; agree archive/remove/exclude boundaries so production builds cannot ship them accidentally.
  - [ ] P0-T06 Create the implementation backlog from SRS FR IDs and GAP IDs, estimate re-baseline, branch/PR/review rules, and phase evidence template.
  - [ ] P0-T07 Scan the repository and history scope approved by the owner for exposed credentials by type/location only; plan rotation for anything ever committed or shared. Never reproduce secret values.
- **Modules/files likely affected:** No product code changes intended. Evidence references: `pubspec.yaml`, `lib/main.dart`, `lib/core/`, `lib/features/`, `lib/screens/` (prototype), `functions/`, `otp-backend/`, `backend/`, `admin/`, `web-app/`, `flutter_app/`, `test/`, `firebase.json`, `firestore.rules`, `firestore.indexes.json`, `storage.rules`, `android/app/build.gradle.kts`, `ios/Runner/`. New: implementation backlog/evidence records in the owner's chosen tracker (not a product file).
- **Technologies/APIs/accounts/external services:** Flutter/Dart SDK, Node/TypeScript tooling, GitHub; owner decisions on backend, email, maps, Safepay, bank, stores. No billing activation in this phase without explicit owner approval.
- **Dependencies:** None. Owner availability for document/scope approval and any deployed-backend access.
- **Database/backend changes:** None. Read-only verification of rules, indexes, functions, collections, and deployed state where authorised.
- **Security requirements:** No secret values in reports; no production data copied to development; credential-rotation list by name/location only; confirm debug signing and prototype/demo exclusion as release blockers.
- **Testing requirements:** Baseline analysis, existing unit/widget/golden tests, functions/OTP tests, debug build; record golden failures and missing rules/integration coverage. Test execution requires an approved environment because the audit baseline was static only.
- **Acceptance criteria:** Baseline report records exact commands, versions, commit, pass/fail counts, build result, deployed-state evidence or explicit unknowns, re-baselined estimates, approved scope/platforms, and started external applications. No estimate after this phase relies on an unverified claim that the app builds or tests pass.
- **Expected deliverables:** Baseline verification report; re-baselined backlog and estimates; decision/account lead-time tracker; prototype/legacy boundary decision; credential-rotation list by name only.
- **Estimated effort:** 5–8 person-days, excluding owner/provider lead time.
- **Risks and blockers:** App may not compile or tests may fail broadly; deployed backend may differ from repository; account/KYC/store lead times may exceed development time; scope may change if iOS or Google Sign-In is approved.
- **Traceability:** All SRS modules for baseline; GAP-24, GAP-25, GAP-26, GAP-27; NFR-MAIN-002, NFR-SEC-008/009/010; OD-11, OD-12, OD-15 decision starts.

### Phase 1 — Owner Cloud, Environments, and CI Foundations

> **Pilot disposition:** IN PILOT SCOPE: owner Spark project/environments within free plan, no billing activation, CI/Rules emulator foundations. Blaze/paid setup prohibited.

- **Objective:** Establish owner-managed development, staging, and production foundations so no later phase depends on the friend's Firebase project, hardcoded configuration, or manual deployment.
- **Features and tasks:**
  - [ ] P1-T01 Create owner development and staging backend projects; design production project creation and billing alerts. Register Android app per environment/flavour; register iOS app only if iOS scope is approved.
  - [ ] P1-T02 Replace environment configuration with owner-project client config and build-time environment selection; remove hardcoded web options and friend-project dependence from the product path.
  - [ ] P1-T03 Establish server secret management, environment-variable naming, `.env.example` names only, and credential-rotation procedure.
  - [ ] P1-T04 Version-control and deploy Firestore rules/indexes, Storage rules, functions/server operations, and scheduled-job definitions to staging through a reviewed pipeline.
  - [ ] P1-T05 Add CI for analysis, unit/widget tests, backend/rules tests, and integration smoke tests with recorded commit identifiers.
  - [ ] P1-T06 Create idempotent seed/reference setup for physical categories, bid-duration presets including 24-hour default, and platform settings including initial 5% commission, per environment.
  - [ ] P1-T07 Configure logging, crash/error reporting foundation, budget/quota alerts, backup configuration design, and staging data rules using synthetic data only.
  - [ ] P1-T08 Rehearse environment promotion and rollback for rules/functions/configuration in staging.
- **Modules/files likely affected:** `lib/main.dart`, `lib/core/app_config.dart`, `lib/core/build_flags.dart`, `pubspec.yaml`, `firebase.json`, `firestore.rules`, `firestore.indexes.json`, `storage.rules`, `functions/package.json`, `functions/src/index.ts`, `android/app/build.gradle.kts`, `android/app/google-services.json` (owner replacement), `ios/Runner/` if iOS approved; new `.github/workflows/` (new), `lib/firebase_options.dart` or equivalent environment config (new), `.firebaserc` or equivalent deploy-target config (new).
- **Technologies/APIs/accounts/external services:** Owner Google/Firebase or approved equivalent backend, Blaze billing for staging/production if Firebase retained, GitHub Actions, Crashlytics or owner-selected monitoring, domain/DNS groundwork. **Owner approval and paid billing required** for Blaze and any paid monitoring.
- **Dependencies:** Phase 0 exit gate; OD-12 backend decision; owner account creation and billing approval.
- **Database/backend changes:** New owner databases/storage/functions per environment; rules/indexes deployed from version control; seed/reference data; no production data migration yet.
- **Security requirements:** Separate environments and credentials; least-privilege deploy identities; secrets server-side/CI only; budget alerts are not spend caps, so quota/App Check/rate-limit design starts here; no production personal data in dev/staging.
- **Testing requirements:** CI smoke test proves app starts against staging config; rules/index deployment verification; config-selection tests; secret-scan gate; rollback rehearsal evidence.
- **Acceptance criteria:** A clean checkout builds in CI and runs against owner staging; rules/functions deploy repeatably from recorded commits; no product path references the friend's project; budget/quota alerts test-fire; seed data is idempotent.
- **Expected deliverables:** Owner dev/staging environments; environment/configuration guide by variable name; CI pipelines; deployment/rollback runbook; seed setup; monitoring/alert foundation.
- **Estimated effort:** 8–13 person-days, excluding account/billing approval lead time.
- **Risks and blockers:** Billing/KYC delays; region choice affects cost/latency and is hard to change; configuration mistakes can point builds at the wrong environment; iOS scope expands setup.
- **Traceability:** EI-03, EI-04, EI-10 foundation; GAP-24, GAP-25, GAP-27; NFR-MAIN-002/003, NFR-DATA-003; OD-12, OD-15.

### Phase 2 — Identity, Email Verification, Roles, and Administrator Security

> **Pilot disposition:** IN PILOT SCOPE: Auth email verification links, roles, role documents. Admin TOTP REQUIRES FURTHER OWNER APPROVAL. SMTP/custom code DEFERRED — SPARK LIMITATION.

- **Objective:** Make identity authoritative and email-only, remove phone/SMS verification, and ensure administrator access fails closed with server-enforced second factor.
- **Features and tasks:**
  - [ ] P2-T01 Implement one authoritative registration/login/logout/password-reset/session flow for customers and professionals with server-owned email-verified, role, approval, and suspension state.
  - [ ] P2-T02 Implement single-use, time-limited, attempt-limited, rate-limited email verification and resend with anti-enumeration responses; consolidate the custom email-code service into server logic or harden it so there are not two verification authorities.
  - [ ] P2-T03 Remove phone-number/SMS registration, login, reset, and verification gates; retain phone only as optional contact data where the SRS permits it. Plan migration for any phone-created accounts to verified email identity.
  - [ ] P2-T04 Implement session restore with server status recheck, suspended-account gate, role-boundary routing, change password with re-authentication, and account deletion/deactivation foundations.
  - [ ] P2-T05 Implement administrator email/password sign-in plus server-enforced second factor, step-up for sensitive actions, least-privilege modules, first-admin provisioning, disable/reset procedures, and removal of every direct-write fallback that bypasses step-up.
  - [ ] P2-T06 **Conditional only:** if the owner approves Google Sign-In and the SRS is amended, implement account linking, duplicate-account handling, and verified-email equivalence. Otherwise record deferral and do not build it.
  - [ ] P2-T07 Wire existing auth screens to corrected services without redesigning them; honest loading/error/resend states.
- **Modules/files likely affected:** `lib/features/auth/auth_repository.dart`, `auth_screens.dart`, `email_verification.dart`, `verify_email_screen.dart`, `email_otp_service.dart`, `phone_auth.dart` (remove), `add_mobile_screen.dart` (remove/repurpose only with owner-approved UI change), `complete_profile_screen.dart`, `profile_sync.dart`; `lib/core/router/app_router.dart`, `lib/core/data/providers.dart`; `lib/features/admin/admin_auth_screens.dart`, `admin_core.dart`; `functions/src/index.ts`, `functions/src/totp.ts`, `functions/src/setupCode.ts`; `otp-backend/api/`, `otp-backend/lib/` (consolidate/retire); `firestore.rules`.
- **Technologies/APIs/accounts/external services:** Owner identity provider, selected email provider/domain with SPF/DKIM/DMARC, server secret store for second-factor encryption. **Owner approval required** for email vendor/domain and any Google Sign-In scope.
- **Dependencies:** Phase 1 environments/CI; email vendor/domain decision; OD-10 admin granularity; OD-16 dual-role decision for profile model.
- **Database/backend changes:** Server-owned user identity/status fields; verification/reset token or code records with expiry/attempts; admin claims/modules, second-factor secret/session records server-only; audit entries for admin security events.
- **Security requirements:** Clients cannot write verified/role/approval/suspension fields; verification code validity and attempt limits per SRS NFR-SEC-003; anti-enumeration; rate limits per account/email/source; admin access denies when second factor is unavailable or unenrolled; secrets encrypted server-side.
- **Testing requirements:** Unit/widget auth flows; backend tests for token expiry/reuse/attempt limits, unverified/suspended gates, cross-role denial, admin step-up fail-closed, direct-write bypass attempts; email delivery tests in staging.
- **Acceptance criteria:** Fresh customer/professional accounts cannot transact until email-verified; forged client verification flags fail; phone/SMS is never required; password reset/change and session restore behave per SRS; administrator password alone grants no console or sensitive-action access.
- **Expected deliverables:** Authoritative identity service; migrated auth UI wiring; admin security implementation; email templates/domain configuration; auth security test suite; account-migration procedure for phone-created accounts.
- **Estimated effort:** 12–18 person-days. Approved Google Sign-In, if added, is additional effort estimated after SRS amendment.
- **Risks and blockers:** Existing account migration complexity; email deliverability/domain authentication; admin lockout if provisioning/recovery is weak; dual-role decision changes profile model.
- **Traceability:** FR-AUTH-001–010, FR-ADMIN-001, FR-ADMIN-009, FR-CONFIG-006; GAP-01, GAP-03, GAP-04, GAP-19; UC-01, UC-02; OD-10, OD-16.

### Phase 3 — Data and Server-Authority Foundations, Categories, Profiles, and CNIC Verification

> **Pilot disposition:** IN PILOT SCOPE: text profiles, categories, manual vetting flag. CNIC upload/review DEFERRED — SPARK LIMITATION.

- **Objective:** Create the trustworthy marketplace foundation: public/private data separation, server-owned transitions, physical-only live categories, complete profiles, and private CNIC review before professional eligibility.
- **Features and tasks:**
  - [ ] P3-T01 Implement typed domain models and data services for users, customer/professional profiles, categories, documents, and platform settings; stop leaking untyped maps into screens for these modules.
  - [ ] P3-T02 Split public professional discovery data from private profile, exact base location, documents, and wallet data; migrate read models so public documents contain only public fields.
  - [ ] P3-T03 Implement administrator-managed physical categories with create/edit/deactivate/reorder, icons/descriptions/optional guide prices, and removal/deactivation of non-physical categories through a documented migration.
  - [ ] P3-T04 Complete customer profile, saved addresses, favourites, professional profile, multi-category selection from the live list, services/prices, experience/biography/portfolio, availability and working hours.
  - [ ] P3-T05 Implement private CNIC front/back and required-document upload, replacement, submission snapshot, pending state, administrator review queue, approve/reject with reason, resubmission, suspend/reinstate, and time-limited audited document access.
  - [ ] P3-T06 Enforce the professional eligibility predicate server-side: email verified, CNIC/profile approved, not suspended, category match, availability/coverage rules.
  - [ ] P3-T07 Replace trust-critical direct client writes in these modules with authenticated server operations and rules defence-in-depth; add indexes for verification, category, profile, and eligibility queries.
- **Modules/files likely affected:** `lib/core/models/models.dart`, `lib/core/data/categories.dart`, `lib/core/data/providers.dart`, `lib/features/profile/profile_screen.dart`, `profile_extras.dart`, `local_profile.dart`, `lib/features/worker/worker_screens.dart`, `lib/features/admin/admin_people.dart`, `admin_screens.dart`, `admin_core.dart`; `functions/src/index.ts` and new server modules (new); `firestore.rules`, `firestore.indexes.json`, `storage.rules`; new feature data/domain files under `lib/features/profile/`, `lib/features/worker/`, `lib/features/admin/` (new).
- **Technologies/APIs/accounts/external services:** Owner database/storage/functions, private file storage with lifecycle rules, image/file validation. No automated e-KYC vendor is approved; CNIC review is manual administrator review.
- **Dependencies:** Phase 2 identity/admin security; OD-04 geography for coverage fields; OD-09 retention direction for document lifecycle; OD-16 account model.
- **Database/backend changes:** Public/private profile records, professional documents, live categories, platform settings, verification state/history, eligibility read models, indexes, storage paths/rules for CNIC/portfolio/profile media.
- **Security requirements:** CNIC/evidence private with short-lived authorised access and audit; exact base location never public; approval/suspension/category state server-owned; upload type/size/ownership validation; suspended/unapproved professionals immediately ineligible including existing sessions.
- **Testing requirements:** Rules tests for public/private separation and document access; eligibility matrix tests; category lifecycle tests; upload validation tests; widget tests for profile/verification states on preserved UI.
- **Acceptance criteria:** Non-physical categories cannot be selected or transacted; pending/rejected/suspended professionals are undiscoverable and cannot bid; approved professionals become eligible only in selected physical categories; CNIC documents are inaccessible to customers, other professionals, and unpermitted administrators.
- **Expected deliverables:** Typed profile/category/verification modules; private document flow; admin verification queue; eligibility service; data migration for categories/profiles; rules/index updates.
- **Estimated effort:** 14–20 person-days.
- **Risks and blockers:** Existing data quality and category migration; document retention/legal requirements; administrator review capacity; profile model changes if dual-role is approved late.
- **Traceability:** FR-CUST-001–003, FR-PROF-001–005, FR-VERIF-001–007, FR-CAT-001–006, FR-ADMIN-003–005; GAP-05, GAP-06, GAP-11, GAP-20, GAP-26; UC-02, UC-03; OD-04, OD-09, OD-16.

### Phase 4 — Customer Discovery, Search, Profiles, and Maps Foundation

> **Pilot disposition:** IN PILOT SCOPE: text/coarse discovery and search. Maps/tiles/routing REQUIRES FURTHER OWNER APPROVAL.

- **Objective:** Provide honest, privacy-safe discovery of approved professionals and production-suitable maps/location foundations without redesigning the existing discovery UI.
- **Features and tasks:**
  - [ ] P4-T01 Complete browse/search/filter/sort by live physical category, keyword, distance, availability, rating, and indicative price over approved professionals only.
  - [ ] P4-T02 Complete public professional profile display with services, prices, experience, portfolio, ratings, coarse area, and availability; exclude documents, exact base location, private contacts, and wallet data.
  - [ ] P4-T03 Implement production maps/geocoding/routing integration selected by the owner, replacing public-tile/public-autocomplete demo dependence; configure restricted keys, quotas, attribution, caching within provider terms, and failure states.
  - [ ] P4-T04 Complete service-location selection by pin, place search, current location, and saved address with explicit permission purpose and manual fallback.
  - [ ] P4-T05 Implement distance/radius filtering and coverage checks server-side where eligibility depends on them; coarse discovery coordinates only.
  - [ ] P4-T06 Add bounded/paginated discovery queries and indexes; empty, error, offline, and permission-denied states must be distinct and honest.
- **Modules/files likely affected:** `lib/features/home/home_screens.dart`, `map_search_screen.dart`, `lib/features/location/location_picker.dart`, `lib/core/location/place_suggestions.dart`, `suggestion_dropdown.dart`, `lib/core/data/providers.dart`, `categories.dart`, `lib/core/models/models.dart`; `pubspec.yaml` for selected maps SDK if changed; `android/app/src/main/AndroidManifest.xml`, `ios/Runner/Info.plist` if iOS approved; `firestore.indexes.json`; new maps/location service files (new).
- **Technologies/APIs/accounts/external services:** Owner-selected maps/geocoding/routing provider, device location, owner database indexes. **Owner approval and paid billing likely** for Google Maps or Mapbox/commercial OSM; public OSM tiles/Nominatim remain development-only within policy.
- **Dependencies:** Phase 3 eligible supply and public/private split; OD-04 geography/radius; maps vendor/billing decision.
- **Database/backend changes:** Coarse-location discovery read models, category/availability/rating indexes, coverage fields; no exact-address exposure in discovery records.
- **Security requirements:** Exact customer address and professional base location private; API keys restricted by platform/API with quotas/alerts; location permission purpose and denial fallback; provider terms and attribution honoured.
- **Testing requirements:** Search/filter correctness, eligibility exclusion, radius boundary, permission denial, geocoding failure, map provider sandbox/device tests, pagination/performance checks on preserved UI.
- **Acceptance criteria:** Customers find only approved, matching professionals; filters narrow correctly; pins show coarse location only; location selection confirms the final pin without fabricating addresses; production maps service operates under owner account/terms in staging.
- **Expected deliverables:** Discovery/search/profile completion; production maps integration; location-selection hardening; discovery indexes/read models; provider key/quota configuration guide by name.
- **Estimated effort:** 10–15 person-days, excluding provider account/billing lead time.
- **Risks and blockers:** Pakistan place/routing data quality differs by provider; billing/key misconfiguration can create cost or outages; geography decision changes matching rules.
- **Traceability:** FR-CUST-004–006, FR-MAP-001–005; GAP-06, GAP-11, GAP-20; EI-06; OD-04.

### Phase 5 — Service Requests, Bidding, and Counteroffers

> **Pilot disposition:** IN PILOT SCOPE: text requests, bidding, counteroffers, atomic winner, lazy expiry. Request media and scheduled expiry DEFERRED — SPARK LIMITATION.

- **Objective:** Implement server-timed physical-service requests and consent-based bidding that produces exactly one winner without exposing private customer details.
- **Features and tasks:**
  - [ ] P5-T01 Complete request creation with physical category, description, private exact location, coarse area, schedule, and private photo/document attachments.
  - [ ] P5-T02 Implement publish/edit/cancel-before-winner with server validation, eligible-professional visibility, and honest failure/retry with no demo substitution.
  - [ ] P5-T03 Implement administrator bid-duration presets, 24-hour default from publication/visibility, visible countdown, exactly one +24-hour extension, and scheduled server expiry.
  - [ ] P5-T04 Implement eligible request feed, one active bid per professional/request, bid edit/withdraw before close, bid visibility rules, customer comparison and price sorting.
  - [ ] P5-T05 Implement counteroffers that become agreed only on explicit professional acceptance; professional may reject or revise under SRS rules.
  - [ ] P5-T06 Implement atomic winner selection: close request, close losing bids with reasons, create exactly one booking awaiting professional acceptance, notify winner and losers.
  - [ ] P5-T07 Add idempotency, concurrency control, server-time checks, and indexes for request feed, bids, expiry jobs, and customer/professional lists.
- **Modules/files likely affected:** `lib/features/request/request_screens.dart`, `lib/features/journey/journey_screens.dart`, `lib/features/worker/worker_screens.dart`, `lib/core/data/journey_logic.dart`, `providers.dart`, `categories.dart`, `lib/core/models/models.dart`; `functions/src/index.ts` and new request/bid server modules (new); `firestore.rules`, `firestore.indexes.json`, `storage.rules` for request attachments; new request/bid data/domain files (new).
- **Technologies/APIs/accounts/external services:** Owner database/functions/scheduled jobs/private storage; notification hooks completed in Phase 10. No new external provider.
- **Dependencies:** Phase 3 eligibility/categories; Phase 4 location foundation; OD-04 coverage; OD-17 decline/timeout direction for post-selection handling; bid-preset bounds confirmed by owner/admin policy.
- **Database/backend changes:** Requests with private/coarse location split, attachments, publication/closing/extension fields; bids/counteroffers with unique active-bid constraint; bid-duration presets; expiry jobs; booking creation record awaiting acceptance.
- **Security requirements:** Only eligible professionals see open-request details; exact address/contact hidden before acceptance; bid visibility per BR-007; customer cannot accept own counteroffer; server time governs window; self-dealing blocked where detectable.
- **Testing requirements:** Unit state-transition tests; rules tests for request/bid visibility; concurrency tests for parallel winner selection and duplicate bids; expiry/extension clock tests; attachment privacy tests; widget tests on preserved request/bid UI.
- **Acceptance criteria:** Expired requests close and reject bids/selection; second extension is rejected; unaccepted counteroffer price can never become booking price; parallel selections create exactly one winner and one booking; losing bids do not remain pending.
- **Expected deliverables:** Request/bidding server operations; preset/countdown/extension implementation; attachment flow; atomic selection transaction; request/bid indexes and jobs.
- **Estimated effort:** 14–20 person-days.
- **Risks and blockers:** Coverage/eligibility rules may change matching; attachment retention and file limits need OD-07/OD-09 direction; notification completeness depends on Phase 10, so interim in-app records must still be correct.
- **Traceability:** FR-REQ-001–008, FR-BID-001–010, FR-CONFIG-001; GAP-07, GAP-08, GAP-10, GAP-20, GAP-23; UC-04, UC-05, UC-06; OD-04, OD-17.

### Phase 6 — Booking Lifecycle and Chat

> **Pilot disposition:** IN PILOT SCOPE: booking state transitions without funded-wallet gate (WAIVED FOR PILOT — OWNER APPROVED), text chat. Chat media DEFERRED — SPARK LIMITATION.

- **Objective:** Complete the confirmed-booking journey and private per-bid communication, with authoritative status history and no demo substitution.
- **Features and tasks:**
  - [ ] P6-T01 Implement booking awaiting acceptance, professional decline recording, confirmed booking detail, progress transitions, cancellation-request recording, and accurate customer/professional history including Done. Acceptance itself is completed with the wallet reserve in Phase 7; until then the acceptance gate must not bypass commission rules in production.
  - [ ] P6-T02 Mirror request and booking status from one authoritative booking state so open/offers/active/done groupings cannot contradict server state.
  - [ ] P6-T03 Implement server-created per-bid chat rooms, winner continuation into booking, losing-room closure to new messages, ordered text/media, delivery/read/typing indicators where supported.
  - [ ] P6-T04 Enforce participant-only chat/media access, block/report behaviour, authorised admin moderation access, private media retrieval, upload validation, and retention hooks.
  - [ ] P6-T05 Remove silent demo fallback from request/chat writes; failed messages/writes remain visibly failed with retry and idempotent resend.
  - [ ] P6-T06 Implement booking journey tracking display from server status and timestamps; live location streaming itself is completed in Phase 8.
- **Modules/files likely affected:** `lib/features/request/request_screens.dart`, `lib/features/journey/journey_screens.dart`, `lib/features/worker/worker_screens.dart`, `lib/features/chat/chat_screens.dart`, `chat_models.dart`, `lib/core/data/journey_logic.dart`, `notifications.dart`, `lib/core/demo/demo_store.dart` (isolate/remove from production path); `functions/src/index.ts` and new booking/chat server modules (new); `firestore.rules`, `firestore.indexes.json`, `storage.rules`.
- **Technologies/APIs/accounts/external services:** Owner database/functions/private storage; Firestore real-time chat retained per SDA; no separate chat vendor. Push delivery completed in Phase 10.
- **Dependencies:** Phase 5 winner selection; OD-02 cancellation policy and OD-17 decline/timeout for final lifecycle outcomes; OD-07 chat media/retention for limits.
- **Database/backend changes:** Bookings with authoritative status/timestamps, cancellation/decline records, chat rooms/messages with participant and block state, private media paths, unread/read state, indexes for histories and chat lists.
- **Security requirements:** Only assigned professional advances progress; customer cannot force progress/completion; exact address only after acceptance; chat/media participant-only; blocked party cannot send; admin chat access authorised and audit-logged.
- **Testing requirements:** Booking state-machine unit tests; rules tests for booking/chat/media access; concurrency tests for accept/decline and duplicate sends; offline/retry tests; widget tests for history groupings and chat failure states.
- **Acceptance criteria:** Completed/cancelled/declined bookings appear in correct history groups for both parties; non-participants cannot read chat/media or booking details; forced write failures deliver nothing and retry delivers once; no demo content appears as a real request, booking, or message.
- **Expected deliverables:** Booking lifecycle service; accurate history read models; private per-bid chat; media privacy enforcement; demo-substitution removal.
- **Estimated effort:** 12–18 person-days.
- **Risks and blockers:** Cancellation/decline policy decisions affect terminal states and commission release; media retention/scanning choices affect storage design; large existing chat/request files increase regression risk.
- **Traceability:** FR-BOOK-001, FR-BOOK-003–008, FR-CHAT-001–007, FR-CUST-007, FR-PROF-006–007; GAP-02, GAP-09, GAP-10, GAP-21; UC-06, UC-07, UC-10; OD-02, OD-07, OD-17.

### Phase 7 — Wallet, Commission Ledger, Safepay, and Bank Transfers

> **Pilot disposition:** DEFERRED — SPARK LIMITATION: wallet funding, Safepay, commission processing, bank-transfer crediting. No real-money gate (WAIVED FOR PILOT — OWNER APPROVED). Tasks preserved for restoration only.

- **Objective:** Build the professional money module: auditable wallet ledger, Safepay card top-ups, admin-verified bank transfers, and global commission reserve/deduction/release with exactly-once processing.
- **Features and tasks:**
  - [ ] P7-T01 Create one commission-only wallet per approved professional with available/reserved balances derived from and reconciled to an append-only ledger in integer minor units.
  - [ ] P7-T02 Implement global commission configuration, initially 5%, administrator-changeable prospectively with step-up, reason, effective time, and audit; no per-category rates.
  - [ ] P7-T03 Implement booking acceptance transaction: calculate commission from agreed service charge excluding documented approved extras, check available balance, reserve exactly once, confirm booking; insufficient balance blocks with shortfall and top-up options.
  - [ ] P7-T04 Implement Safepay sandbox integration first: server-initiated pending top-up, hosted checkout, signed webhook verification over raw payload, amount/currency/reference checks, replay protection, exactly-once credit, failure/cancel/expiry states, reconciliation view.
  - [ ] P7-T05 Implement bank-transfer top-up submission with private proof, duplicate-reference detection, administrator verify/reject with reason, exactly-once credit, and professional notification.
  - [ ] P7-T06 Implement commission deduction on completion, release only on approved decline/cancellation/dispute outcomes, commission records/reporting, administrator wallet inspection and audited adjustments.
  - [ ] P7-T07 Record Safepay gross amount, fee, tax, and net credit separately according to the owner's fee-bearer decision; never present wallet funding as customer service payment and never hold service payments.
  - [ ] P7-T08 Complete professional wallet UI wiring within existing design identity; any new wallet screens or navigation require owner approval because no wallet module exists today.
- **Modules/files likely affected:** New `lib/features/wallet/` (new), `lib/features/worker/worker_screens.dart`, `lib/features/journey/journey_screens.dart`, `lib/features/admin/admin_ops.dart`, `admin_ops2.dart`, `admin_core.dart`, `lib/core/router/app_router.dart`, `lib/core/models/models.dart`; `functions/src/index.ts` and new wallet/payment/commission server modules (new); `firestore.rules`, `firestore.indexes.json`, `storage.rules` for bank proof; `pubspec.yaml` only if an approved client component is required — hosted checkout must not expose card data to Hunar.
- **Technologies/APIs/accounts/external services:** Safepay sandbox then production merchant account/KYC, hosted checkout and signed webhooks; owner bank account and verification procedure; owner functions/database/secret store. **Owner approval, credentials, and paid transaction fees required.** No other payment gateway. Payout provider remains undecided and out of scope.
- **Dependencies:** Phase 3 professional identity; Phase 6 booking awaiting acceptance; OD-11 Safepay/bank production setup; fee-bearer decision; OD-05 commission-base extras; OD-06 tax/invoicing direction.
- **Database/backend changes:** Wallets, append-only wallet transactions, commission records, payment verification records, platform commission setting, idempotency/replay records, reconciliation read models and indexes.
- **Security requirements:** Card data never touches Hunar client/servers beyond Safepay-hosted flow; return URL never credits; webhook signature/amount/currency/reference verified; duplicate webhook/reference/admin action credits once; balances and commission server-owned; admin money actions step-up and audit-logged; secrets server-side only.
- **Testing requirements:** Ledger unit tests including rounding and exact/insufficient balance; transaction/concurrency tests for double acceptance, duplicate webhook, duplicate bank reference, concurrent admin decisions; Safepay sandbox end-to-end tests for success/failure/cancel/replay/mismatch; reconciliation tests; rules tests for wallet privacy.
- **Acceptance criteria:** PKR 10,000 agreed charge at 5% reserves PKR 500.00; one paisa short blocks acceptance unchanged; exact balance succeeds; ten webhook replays credit once; bank verification credits once and rejection credits zero; admin and professional figures reconcile to the ledger; no flow presents Hunar as holding service payment.
- **Expected deliverables:** Wallet/ledger service; Safepay sandbox integration and production-readiness checklist; bank-transfer verification workflow; commission lifecycle; reconciliation/admin views; money-module test suite.
- **Estimated effort:** 18–26 person-days, excluding Safepay KYC, bank setup, and production approval lead time.
- **Risks and blockers:** Safepay onboarding/settlement/fee-bearer decisions; tax/invoice obligations; chargebacks/refund handling for top-ups; money defects are release-blocking and need independent review.
- **Traceability:** FR-WALLET-001–007, FR-SAFEPAY-001–006, FR-COMM-001–007, FR-BOOK-002, FR-CONFIG-002; GAP-13, GAP-14, GAP-15, GAP-23; UC-08, UC-09, UC-10, UC-14; OD-01 excluded, OD-05, OD-06, OD-11.

### Phase 8 — Completion, Disputes, Reviews, and Live Tracking

> **Pilot disposition:** IN PILOT SCOPE: completion, 12-hour text dispute, reviews. Live tracking/evidence media DEFERRED — SPARK LIMITATION; commission freeze WAIVED FOR PILOT — OWNER APPROVED.

- **Objective:** Complete the service outcome: immediate completion with commission deduction, 12-hour evidence-based disputes, integral reviews, and consent-based live tracking with route guidance.
- **Features and tasks:**
  - [ ] P8-T01 Implement assigned-professional mark-complete as one idempotent server transition: COMPLETED immediately, server timestamp, commission deducted once, tracking stopped, dispute deadline created, customer notified. No automatic completion.
  - [ ] P8-T02 Implement customer acknowledgement and optional direct-payment declaration as records only, never affecting completion, commission, or deadline.
  - [ ] P8-T03 Implement dispute creation within 12 hours with reason/description/private evidence, professional response, administrator review/decision with rationale, notifications, and commission remaining deducted until decision.
  - [ ] P8-T04 Implement review eligibility, one review per completed booking bound server-side to customer/professional, aggregate maintenance, professional response if approved, and moderation.
  - [ ] P8-T05 Implement consent-based live tracking during eligible active service: start/stop controls, visible indicator, position stream, last-updated age, ETA where available, stale labelling, offline behaviour, retention enforcement.
  - [ ] P8-T06 Implement route guidance to exact address only for the selected professional after acceptance, using the Phase 4 maps provider.
  - [ ] P8-T07 Add anomaly checks for duplicate deduction, ineligible reviews, multiple winners, negative balances, and commission records without bookings.
- **Modules/files likely affected:** `lib/features/journey/journey_screens.dart`, `lib/features/worker/worker_screens.dart`, `lib/features/request/request_screens.dart`, `lib/features/chat/chat_screens.dart`, `lib/features/home/map_search_screen.dart`, `lib/features/location/location_picker.dart`, `lib/core/location/place_suggestions.dart`, `lib/features/admin/admin_ops.dart`, `admin_ops2.dart`; `functions/src/index.ts` and new completion/dispute/review/tracking server modules (new); `firestore.rules`, `firestore.indexes.json`, `storage.rules` for dispute evidence.
- **Technologies/APIs/accounts/external services:** Owner database/functions/private storage/scheduled jobs; selected maps/routing provider; device location. **Paid maps usage may apply** under Phase 4 decision.
- **Dependencies:** Phase 6 booking/chat; Phase 7 commission deduction; OD-03 dispute reversal, OD-08 tracking retention, OD-13 dispute operational deadlines; review sub-decisions recorded in SRS.
- **Database/backend changes:** Completion/dispute timestamps and evidence records, dispute state/decision, review unique booking key and aggregates, tracking sessions/positions with retention lifecycle, anomaly records/alerts.
- **Security requirements:** Only assigned professional completes; dispute evidence private to parties/authorised admin; commission cannot auto-reverse; reviews cannot be fabricated or self-submitted; live location only with consent during eligible service and never public.
- **Testing requirements:** Clock-boundary tests at dispute deadline, duplicate completion/deduction tests, review eligibility/uniqueness tests, tracking start/stop/consent-withdrawal tests, stale/offline location tests, device GPS tests, rules tests for evidence/location access.
- **Acceptance criteria:** Completion is immediate and deducts once; dispute at +11:59 is accepted and +12:01 refused; commission stays deducted during review; exactly one eligible review per booking affects the aggregate; tracking updates while active and records zero new positions after every stop trigger.
- **Expected deliverables:** Completion/dispute workflow; integral review service; live-tracking session service; route guidance; anomaly checks.
- **Estimated effort:** 14–20 person-days.
- **Risks and blockers:** Dispute outcome/reversal policy and operational staffing; GPS accuracy/battery/background-location platform rules; evidence retention and privacy; maps routing cost/quality.
- **Traceability:** FR-DISP-001–007, FR-REV-001–006, FR-MAP-006–008, FR-BOOK-005–006; GAP-02, GAP-12, GAP-16, GAP-28; UC-11, UC-12, UC-13; OD-03, OD-08, OD-13.

### Phase 9 — Administrator Console, Support, Moderation, Reports, and Settings

> **Pilot disposition:** IN PILOT SCOPE: basic admin/moderation/support, bounded reports. CNIC queue, financial reports/export DEFERRED — SPARK LIMITATION; admin role management REQUIRES FURTHER OWNER APPROVAL.

- **Objective:** Complete least-privilege platform operations so every administrator control in the SRS actually enforces its effect, is attributable, and remains accurate beyond small data caps.
- **Features and tasks:**
  - [ ] P9-T01 Complete administrator dashboard queues and module permissions for verification, users, professionals, categories, requests/bookings, disputes, wallet/payments, reviews/reports, support, announcements, configuration, reports, audit, and admin accounts.
  - [ ] P9-T02 Complete customer/professional management, suspension/reactivation, request/booking oversight and authorised interventions with reason, notification, and audit.
  - [ ] P9-T03 Implement user support-ticket creation, view/reply, administrator triage/respond/escalate/close, internal notes hidden from users, and help/FAQ content management.
  - [ ] P9-T04 Complete report/moderation workflows for users, chat, and reviews; block/suspend/hide actions enforced server-side.
  - [ ] P9-T05 Implement server-aggregated operational, booking, financial, and growth reports with cursor pagination and tabular export; remove silent caps and client-computed totals.
  - [ ] P9-T06 Complete platform configuration: bid presets, global commission, maintenance-mode enforcement, announcements, branding/settings, security/session/step-up policy within safe bounds.
  - [ ] P9-T07 Implement server-written immutable audit log search and export; client-created audit entries are rejected.
- **Modules/files likely affected:** `lib/features/admin/admin_auth_screens.dart`, `admin_core.dart`, `admin_screens.dart`, `admin_people.dart`, `admin_ops.dart`, `admin_ops2.dart`, `admin_branding.dart`, `admin_demo.dart` (exclude from production), `lib/core/build_flags.dart`, `lib/features/profile/profile_screen.dart`, `profile_extras.dart`; `functions/src/index.ts`, `functions/src/totp.ts` and new admin/support/report server modules (new); `firestore.rules`, `firestore.indexes.json`, `storage.rules` for support evidence.
- **Technologies/APIs/accounts/external services:** Owner database/functions/storage; export file generation server-side; notification dispatcher completed in Phase 10. No new external provider.
- **Dependencies:** Phase 2 admin security; Phase 3 verification/categories; Phase 7 money records; Phase 8 disputes/reviews; OD-10 admin granularity, OD-13 support operations.
- **Database/backend changes:** Support tickets/messages, reports/moderation outcomes, announcement delivery records, platform settings versions, audit records, report aggregation/read models and indexes.
- **Security requirements:** Module permission plus fresh step-up for sensitive actions; no direct-write bypass; internal notes and reporter identity protected; exports minimise personal data and are audit-logged; maintenance mode server-enforced for non-admin writes.
- **Testing requirements:** Admin authorisation matrix tests; queue/count accuracy at 501 and 5,000 records; export reconciliation; support lifecycle tests; maintenance-mode write-rejection tests; audit immutability tests.
- **Acceptance criteria:** Every queue count equals underlying records; ungranted modules cannot be used through UI or direct API; users can create and reply to tickets; maintenance mode rejects defined non-admin writes; report totals reconcile and exports match filters beyond 500 rows.
- **Expected deliverables:** Complete admin console wiring; support/moderation lifecycle; accurate reports/export; enforced platform settings; immutable audit search.
- **Estimated effort:** 14–20 person-days.
- **Risks and blockers:** Administrator staffing/SLA decisions; report definitions must not invent financial policy; admin build identity and store policy; large admin files increase regression risk.
- **Traceability:** FR-ADMIN-001–010, FR-REPORT-001–006, FR-SUPPORT-001–006, FR-CONFIG-001–006; GAP-01, GAP-18, GAP-21, GAP-22, GAP-23; OD-10, OD-13.

### Phase 10 — Notifications, Email, FCM, and In-App Communication Completion

> **Pilot disposition:** IN PILOT SCOPE: in-app notifications and Auth email links. Automated FCM push sending and SMTP DEFERRED — SPARK LIMITATION.

- **Objective:** Deliver every approved event notification through server-created in-app records, push, and account email, respecting preferences and privacy.
- **Features and tasks:**
  - [ ] P10-T01 Implement server-side notification dispatcher for bid, counteroffer, selection, booking, chat, completion, dispute, wallet/commission, verification, support, and announcement events.
  - [ ] P10-T02 Implement FCM device-token registration, refresh, sign-out invalidation, invalid-token cleanup, Android channels/permission handling, and iOS APNs configuration if iOS is approved.
  - [ ] P10-T03 Complete in-app notification centre with pagination, read state, unread badge, mark-one/mark-all, and authorised deep links.
  - [ ] P10-T04 Enforce notification preferences server-side by category/channel; mandatory categories only as approved in the SRS/open decisions.
  - [ ] P10-T05 Complete transactional email for verification, reset, and approved account/transaction events on the owner domain with delivery/bounce monitoring.
  - [ ] P10-T06 Implement announcement fan-out without silent caps, with delivery outcome records and preference handling.
  - [ ] P10-T07 Ensure push payloads contain no sensitive content and deep links authorise the target before display.
- **Modules/files likely affected:** `lib/core/data/notifications.dart`, `lib/main.dart`, `lib/features/profile/profile_extras.dart`, `lib/features/journey/journey_screens.dart`, `lib/features/chat/chat_screens.dart`, `lib/features/admin/admin_ops.dart`; `functions/src/index.ts` and new notification/email server modules (new); `firestore.rules`, `firestore.indexes.json`; `android/app/src/main/AndroidManifest.xml`; `ios/Runner/Info.plist` and APNs configuration if iOS approved; `pubspec.yaml` messaging dependency already present.
- **Technologies/APIs/accounts/external services:** FCM, APNs for iOS, selected email provider/domain from Phase 2, owner functions/database. **Owner accounts/credentials required** for email domain and APNs; FCM itself is no-cost per SDA.
- **Dependencies:** Phase 2 identity/email; domain events from Phases 5, 6, 8, 9; OD-13 operational notification expectations; iOS decision for APNs.
- **Database/backend changes:** Server-created notifications, device tokens, preferences, announcement delivery records, email delivery/bounce records where provider supports them, indexes for recipient/read state.
- **Security requirements:** Users cannot create notifications to arbitrary recipients or read others' notifications; tokens bound to account/device and invalidated on sign-out; deep-link authorisation; no CNIC, exact address, chat content, or payment secrets in push/email payloads beyond approved templates.
- **Testing requirements:** Event-recipient matrix tests; preference enforcement tests; token lifecycle tests; background/terminated push device tests; deep-link authorisation tests; announcement fan-out above 500 recipients; email delivery/bounce tests in staging.
- **Acceptance criteria:** Each event reaches exactly the correct recipients in-app and by push where permitted; disabling a category stops its pushes; sign-out stops account pushes to that device; unread badge equals actual unread count; announcements reach the full audience with reconciled delivery counts.
- **Expected deliverables:** Notification dispatcher; FCM/APNs integration; preference enforcement; email event templates; announcement fan-out; notification test matrix.
- **Estimated effort:** 8–12 person-days.
- **Risks and blockers:** Push permission opt-in rates; iOS APNs/store configuration; email deliverability; mandatory-category policy must not be invented.
- **Traceability:** FR-NOTIF-001–006, FR-CUST-008, FR-CONFIG-004; GAP-17; EI-09, EI-10; OD-13.

### Phase 11 — Security Hardening, Privacy, Rules, and Abuse Prevention

> **Pilot disposition:** IN PILOT SCOPE: Firestore Rules, App Check, privacy/abuse hardening, residual-risk verification. No false server-verification claims.

- **Objective:** Independently harden and verify the complete trust boundary before full QA and release, closing every remaining Critical/High security and privacy gap.
- **Features and tasks:**
  - [ ] P11-T01 Complete Firestore/database and Storage rules for every collection/path in SDA §11, with public/private separation and server-only fields.
  - [ ] P11-T02 Enable app attestation/App Check or equivalent where supported, rate limiting, abuse controls, quota/budget alerts, and anomaly detection for duplicate credits, negative balances, multiple winners, and ineligible reviews.
  - [ ] P11-T03 Harden upload validation, malware scanning where practical, private-media retrieval, document/evidence retention lifecycle, account deletion/anonymisation, and data export hooks per approved schedule.
  - [ ] P11-T04 Remove or isolate demo/prototype/legacy code from production builds; remove hardcoded configuration and rotate any ever-committed/shared credentials by name.
  - [ ] P11-T05 Dependency vulnerability review, secret scanning, logging redaction, audit-log protection, administrator session/step-up policy verification, and incident-response runbook.
  - [ ] P11-T06 Independent authorisation testing: cross-user access, role escalation, unapproved/suspended professionals, admin module/step-up bypass, direct-write attempts, forged verification/booking/review/wallet records.
  - [ ] P11-T07 Verify owner release signing custody, build-flavour exclusion of admin/gallery/demo code, and privacy declarations for permissions and data use.
- **Modules/files likely affected:** `firestore.rules`, `storage.rules`, `firestore.indexes.json`, `functions/src/`, `otp-backend/` (retire/consolidate), `lib/core/demo/demo_store.dart`, `lib/features/admin/admin_demo.dart`, `lib/screens/` (exclude/archive), `backend/`, `admin/`, `web-app/`, `flutter_app/` (archive/remove under approved cleanup), `pubspec.yaml`, `android/app/build.gradle.kts`, `ios/Runner/`, new `.github/workflows/` security jobs (new).
- **Technologies/APIs/accounts/external services:** App Check/attestation, secret scanning, dependency review, Crashlytics/logging/alerts, owner signing keys. **Owner approval required** for cleanup deletion/archive and credential rotation windows.
- **Dependencies:** Phases 2–10 functionality complete enough to test the real trust boundary; OD-09 retention/legal; OD-15 signing/store decisions.
- **Database/backend changes:** Final rules/indexes, lifecycle/retention jobs, anomaly records/alerts, audit protection, configuration hardening; no new product features.
- **Security requirements:** This phase is the security gate: fail-closed admin access, server-owned trust fields, private CNIC/location/chat media, exactly-once money movement, rate limits, redacted logs, owner signing, and no debug-signed or demo-containing production build.
- **Testing requirements:** Full rules/storage test suites, abuse/rate-limit tests, upload attacks, dependency/secret scans, privacy access matrix, backup/restore drill, incident tabletop exercise.
- **Acceptance criteria:** No open Critical/High security or privacy gap; authorisation suite passes; production flavour contains no prototype/gallery/demo/admin code beyond the approved admin build; secrets are absent from repository and client; restore drill meets owner-confirmed objectives or the gap is explicitly launch-blocking.
- **Expected deliverables:** Hardened rules/configuration; abuse controls; cleanup completion; security test evidence; incident/rotation runbooks; release-signing verification.
- **Estimated effort:** 12–18 person-days, plus independent review time if commissioned.
- **Risks and blockers:** Cleanup may expose hidden dependencies on prototype/legacy code; retention/legal decisions may require data-model changes; attestation can block legitimate devices if enforced without staged rollout.
- **Traceability:** NFR-SEC-001–010, NFR-PRI-001–007, NFR-DATA-001–005, NFR-AUD-001–002; GAP-01–03, GAP-11, GAP-21, GAP-24–27; OD-09, OD-15.

### Phase 12 — Full QA, End-to-End, Performance, Accessibility, and UAT

> **Pilot disposition:** IN PILOT SCOPE: unit, widget, Firestore Rules emulator, integration/E2E pilot tests and UAT against pilot scope.

- **Objective:** Prove the complete application against SRS acceptance criteria in staging, on real devices, with owner user-acceptance testing.
- **Features and tasks:**
  - [ ] P12-T01 Execute analysis, unit, widget, golden, backend/rules, transaction/concurrency, integration, provider-sandbox, and end-to-end suites in CI for the release candidate commit.
  - [ ] P12-T02 Test complete journeys: registration/email verification, CNIC approval, request→bid→selection→acceptance→chat→tracking→completion→dispute/review, wallet top-ups, commission, support, admin operations.
  - [ ] P12-T03 Performance and load testing for discovery, request feed, chat, notifications, admin reports, and money operations; bounded queries and pagination verified.
  - [ ] P12-T04 Accessibility testing for font scaling, touch targets, contrast, labels, and status not conveyed by colour alone, without redesigning screens.
  - [ ] P12-T05 Device/platform matrix testing for approved Android range and iOS if approved, including permissions, GPS, push, background behaviour, offline/reconnect, and low-end devices.
  - [ ] P12-T06 Data-readiness verification: category/settings seed, administrator provisioning, migration rehearsal, backup/restore, rollback, and production data-quality checks.
  - [ ] P12-T07 Owner UAT against SRS §8 with defect triage; Medium defects require owner-approved workaround/deferral, Critical/High defects block release.
- **Modules/files likely affected:** `test/`, new `integration_test/` (new), `functions/test/`, `otp-backend/test/` if retained, `firestore.rules` test fixtures (new), `.github/workflows/` (new), `lib/` defect fixes only, `android/` and `ios/` release configuration. No UI redesign.
- **Technologies/APIs/accounts/external services:** CI runners, staging backend, Safepay sandbox, email/maps/push staging configuration, physical Android devices and iOS devices/TestFlight if approved.
- **Dependencies:** Phase 11 security gate; staging accounts/configuration; UAT participants and test data; launch-affecting open decisions decided or features disabled/not promised.
- **Database/backend changes:** Test data and migration rehearsal only; production data changes require separate owner-approved cutover in Phase 13.
- **Security requirements:** Synthetic test data only; no production CNIC, bank, chat, or payment data in tests; sandbox payment instruments only; defect fixes re-run authorisation/money regression suites.
- **Testing requirements:** This phase is the full testing gate. Record commands, commit, environment, pass/fail/skip counts, device matrix, performance percentiles, accessibility results, and UAT sign-off. Golden failures must be reviewed, not committed as failures.
- **Acceptance criteria:** SRS §8 checklist is evidenced item by item; no open Critical/High defects; performance/accessibility/device targets pass or have owner-approved deferrals that do not contradict SRS; release candidate is reproducible from a recorded commit.
- **Expected deliverables:** QA evidence pack; UAT sign-off or defect list; performance/accessibility/device reports; migration/restore rehearsal evidence; release-candidate build.
- **Estimated effort:** 15–22 person-days, excluding owner UAT calendar time and store review.
- **Risks and blockers:** Previously unrun tests may reveal broad failures; provider sandbox behaviour may differ from production; device/GPS/push issues may require platform-specific fixes; UAT may surface policy decisions that were left open.
- **Traceability:** SRS §8 all groups; NFR-PERF, NFR-REL, NFR-USE, NFR-ACC, NFR-COMP, NFR-MAIN; GAP-25; all FR groups.

### Phase 13 — Release Engineering, Deployment, Monitoring, and Production Launch

> **Pilot disposition:** IN PILOT SCOPE: pilot release readiness only, not SRS production. Backups/PITR, payouts/withdrawals unavailable; store/signing decisions REQUIRES FURTHER OWNER APPROVAL.

- **Objective:** Launch the owner-signed production release on owner-managed infrastructure with monitoring, support, rollback, and incident readiness.
- **Features and tasks:**
  - [ ] P13-T01 Finalise production backend, email domain, maps, push, Safepay live account, bank-verification procedure, backups, budget/quota alerts, and administrator provisioning.
  - [ ] P13-T02 Build owner-signed public and admin flavours with distinct identities/permissions as required; exclude gallery/demo/prototype code; complete store listings, privacy declarations, screenshots, and release notes.
  - [ ] P13-T03 Execute production data migration/cutover rehearsed in Phase 12, including identity migration, category/settings seed, data validation, and rollback decision points.
  - [ ] P13-T04 Deploy server operations, rules, indexes, scheduled jobs, and configuration through reviewed pipelines; verify webhooks, email, push, maps, and monitoring with controlled production smoke tests.
  - [ ] P13-T05 Publish privacy/terms/support pages, support process, incident contacts, status/maintenance procedure, and administrator operating runbooks.
  - [ ] P13-T06 Controlled launch: staged rollout where store policy permits, live monitoring of errors, money reconciliation, notification delivery, provider quotas/costs, and support queues.
  - [ ] P13-T07 Post-launch hypercare, defect triage, cost review, backup/restore verification, and SRS/SDA/plan revision for deferred decisions.
- **Modules/files likely affected:** `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, `ios/Runner/` if iOS approved, `pubspec.yaml` version, `.github/workflows/` (new), `firebase.json`, `firestore.rules`, `firestore.indexes.json`, `storage.rules`, `functions/src/`, store/privacy/support content in owner systems. No feature code changes except launch-blocking defect fixes through the same gates.
- **Technologies/APIs/accounts/external services:** Owner production backend/billing, Safepay live merchant account, owner bank account, email domain/provider, maps provider, FCM/APNs, Play Console and Apple Developer if iOS approved, signing keys, monitoring/alerts. **Paid accounts/billing and owner launch approval required.**
- **Dependencies:** Phase 12 release-candidate acceptance; OD-11, OD-12, OD-15 production decisions; store review; legal/privacy content; support staffing.
- **Database/backend changes:** Production deployment and approved migration/cutover only; money/ledger corrections after launch are forward entries, never history rewrites.
- **Security requirements:** Owner signing keys backed up and never committed; production secrets in server/CI stores; admin provisioning controlled; production smoke tests must not create fake bookings, reviews, credits, or customer records presented as real.
- **Testing requirements:** Production smoke tests for auth/email, discovery, request/bid, booking acceptance with controlled test accounts, Safepay live verification procedure approved by owner, push/email/maps, admin step-up, backup/restore, rollback rehearsal.
- **Acceptance criteria:** Production release is owner-signed and store-approved where applicable; monitoring/alerts, backups, support, incident, and rollback processes are live; money reconciliation balances; no Critical/High gap or defect is open; launch-affecting open decisions are decided or their features are disabled and not promised.
- **Expected deliverables:** Production release; deployment/cutover record; monitoring and incident runbooks; support/privacy/terms publication; launch report; hypercare backlog.
- **Estimated effort:** 10–15 person-days, excluding store review, provider KYC, and owner launch-approval lead time.
- **Risks and blockers:** Store rejection, Safepay/bank production delays, migration/data-quality issues, provider quota/cost spikes, support volume, and late policy decisions.
- **Traceability:** SRS §8 quality/release; GAP-24, GAP-27; NFR-SEC-008, NFR-COMP-001, NFR-DATA-003; OD-11, OD-12, OD-15.

---

## 6. Traceability

### 6.1 SRS functional requirement groups by phase

Every SRS functional requirement group is assigned to a primary implementation phase. Cross-cutting security, notification, admin, and testing work is also verified in Phases 9–12.

| SRS module | Requirement IDs | Primary phase | Also verified in |
|---|---|---:|---|
| Authentication and Account Management | FR-AUTH-001–010 | 2 | 11, 12 |
| Customer Module | FR-CUST-001–008 | 3–4 | 6, 12 |
| Professional Module | FR-PROF-001–008 | 3 | 5, 6, 12 |
| Professional Verification and Approval | FR-VERIF-001–007 | 3 | 9, 11, 12 |
| Service Categories | FR-CAT-001–006 | 3 | 4, 9, 12 |
| Service Requests | FR-REQ-001–008 | 5 | 6, 12 |
| Bidding and Counteroffers | FR-BID-001–010 | 5 | 6, 12 |
| Booking Management | FR-BOOK-001–008 | 6, with acceptance reserve in 7 | 8, 12 |
| Chat and Communication | FR-CHAT-001–007 | 6 | 10, 11, 12 |
| Maps, Location and Live Tracking | FR-MAP-001–008 | 4 for discovery/selection; 8 for live tracking/routing | 11, 12 |
| Wallet and Transactions | FR-WALLET-001–007 | 7 | 9, 11, 12 |
| Safepay Integration | FR-SAFEPAY-001–006 | 7 | 11, 12, 13 |
| Commission Management | FR-COMM-001–007 | 7 | 8, 9, 12 |
| Service Completion and Disputes | FR-DISP-001–007 | 8 | 9, 12 |
| Reviews and Ratings | FR-REV-001–006 | 8 | 9, 11, 12 |
| Notifications | FR-NOTIF-001–006 | 10, with event hooks in 5, 6, 8, 9 | 12 |
| Administrator Dashboard | FR-ADMIN-001–010 | 2 for sign-in/security; 9 for console completion | 3, 7, 8, 11, 12 |
| Reports and Analytics | FR-REPORT-001–006 | 9 | 12 |
| Support and Moderation | FR-SUPPORT-001–006 | 9, with chat reporting in 6 | 12 |
| Platform Configuration | FR-CONFIG-001–006 | 5 for bid presets, 7 for commission, 9 for remaining settings | 11, 12 |

Non-functional requirements are assigned as follows: NFR-SEC and NFR-PRI in Phases 2, 3, 6, 7, 8, and 11; NFR-PERF and NFR-REL in Phases 4–8 and 12; NFR-USE, NFR-ACC, and NFR-COMP in Phases 4, 12, and 13; NFR-MAIN in Phases 0, 1, 11, and 12; NFR-DATA and NFR-AUD in Phases 3, 7, 9, 11, and 13. Business rules BR-001–028, external integrations EI-01–11, and use cases UC-01–14 are traced through the phase tasks and acceptance criteria above.

### 6.2 SRS gaps by phase

| Severity | Gaps | Primary phase |
|---|---|---:|
| Critical | GAP-01 admin second factor | 2, verified 11 |
| Critical | GAP-02 booking/review integrity | 6 and 8, verified 11 |
| Critical | GAP-03 email verification integrity | 2 |
| Critical | GAP-13 wallet absent | 7 |
| Critical | GAP-14 Safepay absent | 7 |
| Critical | GAP-15 commission absent | 7 |
| Critical | GAP-24 debug signing/iOS/CI | 1 for CI, 11–13 for signing/platforms |
| High | GAP-04 phone/SMS paths | 2 |
| High | GAP-05 CNIC flow absent | 3 |
| High | GAP-06 non-physical/hardcoded categories | 3 |
| High | GAP-07 bid timing/presets/extension | 5 |
| High | GAP-08 counteroffer/single winner | 5 |
| High | GAP-09 booking history Done | 6 |
| High | GAP-10 silent demo substitution | 5–6, verified 11 |
| High | GAP-11 location/document exposure | 3–4, verified 11 |
| High | GAP-12 live tracking absent | 8 |
| High | GAP-16 disputes absent | 8 |
| High | GAP-17 push absent | 10 |
| High | GAP-18 support/maintenance write-only | 9 |
| High | GAP-21 chat media/moderation | 6, verified 11 |
| High | GAP-23 presets/commission config absent | 5 and 7, completed 9 |
| High | GAP-25 tests unrun/no rules tests | 0 baseline, 1 CI, 12 full QA |
| High | GAP-27 backend ownership/migration | 1, completed 13 |
| Medium | GAP-19 session/suspension/password/deletion | 2 |
| Medium | GAP-20 filters/attachments/portfolio/hours | 3–5 |
| Medium | GAP-22 audit/analytics/export | 9 |
| Medium | GAP-26 prototype/legacy duplication | 0 boundary, 11 cleanup |
| Medium | GAP-28 rating aggregates | 8 |

### 6.3 Open decisions by phase gate

| Open decision | Needed by | Interim rule in this plan |
|---|---:|---|
| OD-01 Withdrawals/payouts | Separate future approval | Not implemented or promised in any phase |
| OD-02 Cancellation/no-show/rescheduling/fees | Phase 5–6 | Record requests/outcomes; no invented fees |
| OD-03 Commission reversal after disputes | Phase 7–8 | Stays deducted until admin decision; reversal mechanics gated |
| OD-04 Geography/radius | Phase 3–4 | Claim only configured/tested areas |
| OD-05 Commission-base extras | Phase 7 | Agreed service charge base until defined |
| OD-06 Pricing/tax/invoicing | Phase 7 | No tax/invoice promise beyond records produced |
| OD-07 Chat media limits/retention | Phase 6 | Conservative limits; retain for service/dispute/safety only |
| OD-08 Tracking precision/retention | Phase 8 | Consent-based active-service tracking; minimise retention |
| OD-09 Retention/deletion/legal | Phase 11–12 | Minimise collection; preserve accountability records |
| OD-10 Admin role granularity | Phase 2 and 9 | Least privilege, step-up, audit |
| OD-11 Safepay production/KYC/bank | Phase 7, start Phase 0 | Sandbox/test only until owner accounts ready |
| OD-12 Owner backend/migration | Phase 1 | No production reliance on friend's configuration |
| OD-13 Support/dispute operations | Phase 8–9 | Publish only staffed commitments |
| OD-14 Languages/accessibility target | Phase 12 | English only until localisation tested |
| OD-15 Store/signing/minimum OS | Phase 12–13, start early | No store release without owner signing/accounts |
| OD-16 Dual-role account model | Phase 2–3 | Enforce eligibility and self-dealing prohibition either way |
| OD-17 Decline/timeout/re-opening | Phase 5–6 | No invented timeout; owner/admin process |
| OD-18 Registration/listing fees | Phase 3 | No fee approved; existing fee flow is not a requirement |
| OD-19 Guest browsing scope | Phase 2–4 | Public information only |
| OD-20 Voice/video calling | Separate future approval | Out of scope; prototype call screens are not requirements |

Sub-decisions cited inside SRS requirement rows (for example dispute outcome taxonomy, review deadline/response/moderation deletion, and mandatory notification categories) must be recorded with the related OD item before the affected phase exits.

---

## 7. Risk register

| Risk | Impact | Mitigation in this plan |
|---|---|---|
| Baseline does not compile or tests fail broadly | Estimates and phase order become unreliable | Phase 0 proves baseline and re-baselines before implementation commitment |
| Owner accounts, KYC, billing, or store verification take longer than development | Money, email, maps, or release phases stall | Start applications in Phase 0/1; sandbox/staging work proceeds without activating production billing |
| Existing data/account migration is larger than expected | Identity, category, booking, and review history may not migrate cleanly | Phase 1/3 migration design, staging rehearsal in Phase 12, cutover/rollback in Phase 13 |
| Money defects: duplicate credit, wrong reserve/deduction, fee/tax error | Financial loss and trust failure | Ledger design, idempotency, concurrency tests, reconciliation, independent review, sandbox-to-live gates |
| Privacy breach through CNIC, exact location, chat media, or audit data | Legal, safety, and reputational harm | Public/private split in Phase 3, participant-only media in Phase 6, Phase 11 authorisation suite |
| Administrator bypass or lockout | Platform compromise or operations halt | Fail-closed second factor, least-privilege modules, controlled provisioning/recovery, audit |
| Maps/email/push provider cost or policy failure | Launch delay or unexpected recurring cost | Provider decision gates, restricted keys, quotas/alerts, staging deliverability and data-quality tests |
| GPS, background location, and push behaviour differ by device/OS | Tracking/notification acceptance fails late | Device matrix from Phase 8, full device QA in Phase 12, honest stale/offline states |
| Prototype/legacy code is mistaken for product functionality | Demo behaviour ships or scope expands silently | Phase 0 boundary, production-flavour exclusion, Phase 11 cleanup verification |
| Open policy decisions are invented during implementation | Requirements drift and rework | Decision gates per phase; unresolved items disabled/not promised rather than assumed |
| Single-developer capacity | Elapsed time roughly doubles; review/QA bottleneck | Effort ranges state team assumption; critical path and parallelisable phases identified |
| Store rejection or signing problems | Launch delay | Owner accounts/signing started early; release candidate and privacy declarations in Phase 12 |

---

## 8. Pilot-readiness checklist (deferred production items preserved)

Production launch requires every applicable item below to be evidenced. An unchecked launch-affecting item blocks launch unless the owner records a deferral that does not contradict SRS v1.1 and the affected feature is disabled and not promised.

### Product and requirements
- [ ] SRS v1.1 acceptance criteria evidenced item by item for the release commit.
- [ ] No open Critical or High SRS gap or defect.
- [ ] Physical services only; non-physical categories cannot be selected, searched as services, or bid upon.
- [ ] Email verification only; no phone/SMS verification required anywhere.
- [ ] Existing UI/UX preserved; prototype/gallery/demo screens excluded from production.
- [ ] Launch-affecting open decisions decided and incorporated, or features disabled and not promised. Withdrawals remain not offered unless separately approved.

### Identity, verification, and administration
- [ ] Email verification, password reset/change, session restore, suspension, and deletion/deactivation verified server-side.
- [ ] Professionals cannot bid/win before CNIC/profile administrator approval; rejection/resubmission works.
- [ ] CNIC/documents private, time-limited authorised access only, audit-logged, retention enforced.
- [ ] Administrator second factor fails closed; module permissions and step-up enforced server-side; no direct-write bypass.
- [ ] Audit log is server-written, immutable to clients, searchable, and retained per approved schedule.

### Marketplace, booking, chat, and maps
- [ ] Discovery/search/map expose only approved professionals and coarse location.
- [ ] Requests, attachments, bid presets, 24-hour default, one extension, expiry, counteroffer consent, and atomic single winner verified under concurrency.
- [ ] Booking lifecycle, progress, history including Done, cancellation recording, and exact-address disclosure verified.
- [ ] Per-bid chat/media participant-only; block/report/moderation enforced; failed writes never become demo data.
- [ ] Production maps/geocoding/routing under owner account and provider terms; live tracking consent, indicator, stop controls, stale labelling, and retention verified on devices.

### Wallet, commission, and disputes
- [ ] Wallet funding only by Safepay card and administrator-verified bank transfer; no other gateway or fee channel presented as funding.
- [ ] Safepay production KYC, live keys, signed webhooks, replay protection, reconciliation, and fee-bearer accounting verified.
- [ ] Bank-transfer verification credits exactly once; duplicate references blocked; proof private.
- [ ] One global commission, initially 5%, prospective changes audited; reserve on acceptance, deduction on completion, release only on approved outcomes.
- [ ] Insufficient balance blocks acceptance; balances and reports reconcile to the append-only ledger.
- [ ] Customers pay professionals directly; no flow presents Hunar as collecting, holding, or escrowing service payment.
- [ ] Immediate completion, 12-hour dispute window, evidence/response/admin decision, and commission held deducted verified.
- [ ] Reviews are once per eligible completed booking, bound to the correct professional, with server-maintained aggregates and moderation.

### Notifications, support, and operations
- [ ] In-app, push, and account email deliver per preferences with authorised deep links and token lifecycle.
- [ ] Users create/view/reply to support tickets; administrators triage/respond/close; internal notes hidden.
- [ ] Maintenance mode actually restricts defined non-admin actions.
- [ ] Reports, counts, analytics, and exports accurate beyond 500 records without silent caps.
- [ ] Support hours, escalation, dispute operations, privacy/terms, and incident contacts published only as staffed/approved.

### Security, quality, and release
- [ ] Authorisation/rules/storage/abuse test suites pass, including cross-user, unapproved, suspended, and administrator-bypass attempts.
- [ ] Analysis, unit/widget, backend/rules, integration, provider-sandbox, performance, accessibility, and device tests pass in CI for the release commit.
- [ ] Owner-managed production backend, email domain, maps, push, Safepay, bank, store, and signing accounts configured; no friend-project dependence.
- [ ] Release builds owner-signed; no debug signing, server secrets, demo data, or prototype screens in production.
- [ ] Backups encrypted and restore-tested; rollback rehearsed; monitoring, budget/quota alerts, logging redaction, and incident process live.
- [ ] Store listings, privacy declarations, permissions, screenshots, and release notes approved; staged rollout and hypercare staffing ready.

---

## 9. Owner decisions needed before implementation

The following decisions are needed before the phases noted. They are the same gates listed in Section 4 and Section 6.3, summarised for owner action:

1. **Before Phase 0 exits (fast-track):** owner approves committing the reconciled documentation set (SRS v1.1 approved baseline, SDA, this plan, pilot scope, Phase 0 baseline report). OD-12 (Spark pilot) and OD-15 platform choice (preserve Android + iOS) are already resolved and are not reopened; Spark-deferred features, external/paid-service lead times and Android/iOS build verification are later-phase work and do not block Phase 0. Historical pre-Spark wording in §4/§9 items below is superseded by the approved Spark pilot revision at the top of this document where it conflicts (no Blaze, billing, or alternative/paid backend is an approved path).
2. **Before Phase 1:** owner approval to begin Phase 1 on the approved Spark pilot architecture (Firebase Auth/Firestore/FCM receiving/Rules/App Check/Hosting static, Spark only). No Blaze/billing, SMTP vendor, Safepay, bank, maps-billing or store lead-time work is required or approved for the pilot; those belong to deferred/later-phase restoration decisions only.
3. **Before Phase 2:** administrator role granularity and first-admin process (OD-10); dual-role vs separate accounts (OD-16); Google Sign-In approve/defer decision. Deferral is the SRS-consistent default.
4. **Before Phase 3–4:** coverage geography/radius (OD-04); maps vendor and billing approval; document retention direction (OD-09); confirm no registration/listing fee is approved (OD-18) and guest scope (OD-19).
5. **Before Phase 5–6:** cancellation/no-show/rescheduling policy (OD-02); professional decline/timeout and request re-opening (OD-17); chat media limits/retention (OD-07).
6. **Before Phase 7:** Safepay production/KYC, settlement, refunds/chargebacks, bank details (OD-11); Safepay fee bearer; commission-base extras (OD-05); pricing/tax/invoicing (OD-06). Withdrawals remain undecided (OD-01) and are not implemented.
7. **Before Phase 8–9:** dispute outcome taxonomy and commission reversal (OD-03); tracking retention (OD-08); support hours/SLAs/escalation (OD-13).
8. **Before Phase 11–13:** retention/deletion/legal schedule (OD-09); languages/accessibility target (OD-14); store accounts, signing custody, minimum OS, release channels (OD-15); optional Sentry/Hosting/e-KYC/calling approvals (OD-20).

No implementation phase should silently resolve these decisions. Where a decision is deferred, the plan keeps the feature disabled, unpromised, or limited to the interim rule recorded in the SRS.
