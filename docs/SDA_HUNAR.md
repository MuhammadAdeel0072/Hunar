# Software Design Architecture (SDA)

# Hunar — Physical Services Marketplace (Flutter Mobile Application)

| Item | Detail |
|---|---|
| Project | Hunar Flutter Mobile Application |
| Document version | 1.2.1 (proposed fast-track Phase 0 documentation reconciliation; minor document-control revision of committed v1.2) |
| Date | 2026-12-14 |
| Status | **v1.2 committed on `docs/spark-pilot-architecture` @ `dc6b98a`. This v1.2.1 fast-track Phase 0 completion revision is proposed for the sole approved target branch `fix/hunar-lib-test-stabilization` (strict owner branch rule, 2026-12-14), awaiting owner approval to commit. Implementation has NOT started; Phase 1 not begun.** |
| Based on | SRS v1.1, `docs/SRS_HUNAR_CURRENT.md` (owner-approved Spark pilot requirements baseline, 2026-12-14; proposed for repository inclusion) |
| Repository inspected | https://github.com/tcintern-007/Hunar |
| Branch / commit inspected | `main` / `8285507eee0851783b66fa7431050f1379023694` |
| Document | `docs/SDA_HUNAR.md` |
| Prepared for | Project Owner (Anti) |

> This SDA explains how the current Flutter application is structured and how it should be structured to satisfy SRS v1.1. It does not change requirements. Where the current code conflicts with SRS v1.1, SRS v1.1 prevails and the difference is labelled **[Partial]** or **[Proposed]** with the related gap reference.
>
> The existing Firebase project/configuration belongs to the existing implementation and is **not** the permanent configuration. The approved pilot uses an owner-managed Firebase Spark project only (OD-12 resolved); Blaze, paid services and external backends/accounts discussed in historical v1.1 text below are prohibited for the pilot and are not an approved path. No project identifiers, API keys, credentials, or account ownership are specified in this document.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.0 | 2026-12-14 | First SDA based on SRS v1.1 and static inspection of `main` @ `8285507`; Draft for Owner Review. |
| 1.2.1 | 2026-12-14 | Proposed fast-track Phase 0 documentation reconciliation (minor, document-control/status wording only): records v1.2 as committed @ `dc6b98a` on `docs/spark-pilot-architecture`, OD-15 platform choice resolved (preserve Android + iOS support; build verification separate, iOS requires macOS later), and implementation not started / Phase 1 not begun. Architecture unchanged. Target branch for this revision: `fix/hunar-lib-test-stabilization` only. Awaiting owner approval to commit. |
| 1.2 | 2026-12-14 | Owner-approved Option A Firebase Spark Pilot Architecture. Supersedes all Blaze, paid-service and external-backend recommendations in v1.1, which are retained below only as prohibited/historical context. Committed on `docs/spark-pilot-architecture` @ `dc6b98a`. Implementation has NOT started; Phase 1 not begun. |
| 1.1 | 2026-12-14 | Added complete technology/service inventory, service decision table, four additional diagrams (Flutter↔backend, maps/location, notifications/email, deployment), provider pricing from official sources, and final recommendations/decisions (§17–§19). No requirement intent changed. |

## Approved Spark pilot architecture (v1.2 — supersedes conflicting v1.1 recommendations)

> **Owner decision, 2026-12-14:** Option A — Firebase Spark Pilot Architecture is officially approved. Approved: Flutter; Firebase Authentication; Cloud Firestore; FCM receiving only where supported; Firebase Spark free plan ONLY; Security Rules; App Check where available; Hosting static; Firebase-only backend/cloud. Prohibited: Blaze, billing activation, Supabase, Appwrite, AWS, separate Node.js/NestJS hosting, any alternative backend/cloud provider, paid infrastructure/subscriptions. Where v1.1 text below recommends Blaze, paid services, Cloud Functions/Storage deployment, SMTP, maps providers, or an external backend, that text is **prohibited/historical only** and must not be implemented. Unavailable functionality is not implemented or production-ready. **Committed @ `dc6b98a`; this v1.2.1 reconciliation is proposed awaiting owner approval to commit. Fast-track Phase 0 completion does not block on Spark-deferred or later-phase work. Implementation has NOT started; Phase 1 not begun.**

### Supported Spark services

| Service | Spark position | Pilot use |
|---|---|---|
| Authentication | Email/password, verification/reset links available; phone auth not a Spark path; Identity Platform/MFA 3,000 DAU ceiling, Flutter TOTP Requires Verification | Email-link verification only; custom code/SMTP retired |
| Cloud Firestore | 1 GiB, 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day, 10 GiB egress/month | Marketplace data, text chat, bookings, disputes, in-app notifications |
| Security Rules | 10 access calls/operation, 20/transaction-batch | Only deployed enforcement layer: roles, eligibility, state machines, deterministic IDs, `request.time`, atomic pairing via `getAfter()` |
| FCM | Receiving/token only | Automated push sending DEFERRED — SPARK LIMITATION |
| App Check, Hosting, Remote Config, Crashlytics, Analytics, Performance | Available within quotas; Hosting static only; Remote Config non-secrets only | Abuse reduction, static email action handler, flags, monitoring |
| Cloud Functions, Storage, Scheduler, backups/PITR/export | Unavailable under Spark (Blaze required) | Deferred; no trusted execution, private files, jobs, or managed recovery |

Official sources are listed in §19 and the pilot scope document; quota exhaustion is an availability cliff.

### Current vs proposed pilot architecture

Current implementation is a Firebase-backed advanced prototype with partial/demo paths, custom email-code flow, prototype screens, and missing wallet/CNIC/dispute/push integrity (see §1.4, §15). Proposed pilot architecture: Flutter clients (untrusted) → Firebase Authentication + App Check → Cloud Firestore guarded by Security Rules and role/eligibility documents → atomic transactions/batches for requests, bids, counteroffers, bookings, text chat, completion/disputes, reviews and templated in-app notifications; FCM receiving only; Hosting static email action handler; manual admin vetting/dispute decisions as explicit manual-oracle trust. No deployed trusted backend exists; Rules cannot verify external truth, hold secrets, receive webhooks, send push/email, or run scheduled jobs.

### Pilot workflows and security boundaries

- **Auth/admin:** Firebase Auth verification links; Rules require `email_verified`; no client-asserted verification. Admin role documents checked by Rules, first admin bootstrapped via Firebase Console, no client-writable admin roles. MFA/TOTP REQUIRES FURTHER OWNER APPROVAL after Flutter support verification.
- **Bidding/booking/disputes:** eligibility-gated bids, counteroffer consent, atomic single-winner award, enumerated booking transitions, professional completion and 12-hour dispute checked against server `request.time`, lazy expiry, one review per completed booking. No client timers for security deadlines.
- **Text-only:** profiles, requests, chat, support and disputes are text-only in pilot; private media DEFERRED — SPARK LIMITATION.
- **Notifications:** in-app templated notifications IN PILOT SCOPE; FCM receiving only, automated sending deferred.
- **Maps/tracking:** Firebase provides no maps/tiles/routing; OSM exception REQUIRES FURTHER OWNER APPROVAL. Live-tracking history/automation DEFERRED — SPARK LIMITATION.
- **Money:** no client-trusted wallet balances, fake payment confirmations, or embedded service-account credentials. Wallet/Safepay/commission DEFERRED — SPARK LIMITATION; real-money acceptance gate WAIVED FOR PILOT — OWNER APPROVED.
- **Residual risks:** admin compromise/dishonesty, Console/Admin SDK Rules bypass, broad Rules `allow`, Rules access-call limits, Sybil/collusion, GPS spoofing, quota denial-of-service, no backups/PITR/reconciliation/authoritative audit/scheduler/push sender, stale deadline statuses.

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

Future restoration of any exclusion requires new explicit owner approval of trusted backend/private storage/billing/provider/maps/money/retention arrangements and document revision; no provider is selected here. Full requirement dispositions: `docs/HUNAR_SPARK_PILOT_SCOPE.md` (100 IN PILOT SCOPE, 30 DEFERRED — SPARK LIMITATION, 11 WAIVED FOR PILOT — OWNER APPROVED, 6 REQUIRES FURTHER OWNER APPROVAL; 147 FRs preserved).


## Contents

1. [Introduction](#1-introduction)
2. [System architecture and style](#2-system-architecture-and-style)
3. [Flutter application architecture](#3-flutter-application-architecture)
4. [Frontend modules and feature organisation](#4-frontend-modules-and-feature-organisation)
5. [Backend and Firebase architecture](#5-backend-and-firebase-architecture)
6. [Authentication and email verification](#6-authentication-and-email-verification)
7. [Roles and authorisation](#7-roles-and-authorisation)
8. [Database design](#8-database-design)
9. [Workflows and domain architecture](#9-workflows-and-domain-architecture)
10. [Maps and location architecture](#10-maps-and-location-architecture)
11. [Security architecture](#11-security-architecture)
12. [Error handling, notifications, and integrations](#12-error-handling-notifications-and-integrations)
13. [Deployment and environment configuration](#13-deployment-and-environment-configuration)
14. [Testing architecture](#14-testing-architecture)
15. [Architecture gaps and evolution plan](#15-architecture-gaps-and-evolution-plan)
16. [Traceability](#16-traceability)
17. [Technology and service inventory](#17-technology-and-service-inventory)
18. [Final recommendations and decisions](#18-final-recommendations-and-decisions)
19. [References](#19-references)

---

## 1. Introduction

### 1.1 Purpose

Define the technical structure of Hunar so that implementation, review, testing, and release decisions can be traced to SRS v1.1. The document separates:

- **[Existing]** — implemented and found in the inspected repository by static evidence.
- **[Partial]** — partly implemented, incorrectly implemented, demo-only, or implemented without required server-side enforcement.
- **[Proposed]** — required by SRS v1.1 but not implemented, or an internal refactoring needed to implement it safely.

A screen, button, dependency, or document claim alone is not treated as implemented functionality. Runtime and deployed-backend behaviour that could not be verified statically is marked **Requires Verification**. In particular, `flutter analyze`, tests, build, and the live Firebase deployment were not verified for the audit/SRS baseline.

### 1.2 Scope and constraints

- Physical, real-world services only, in administrator-managed categories (BR-001).
- Customer, Professional, and Administrator roles; guest access is public information only (OD-19).
- Email verification only. Phone/SMS verification is not part of the target architecture (BR-002).
- Customers pay professionals directly. Hunar does not collect, hold, or escrow service payments (BR-014).
- Professional wallet funding is only Safepay card payment or administrator-verified bank transfer (BR-017). Withdrawals remain unresolved (OD-01) and are not designed as an offered feature.
- Existing UI/UX, screens, navigation, colours, and visual identity are preserved. Proposed refactoring is internal: layers, services, transactions, rules, and removal/isolation of demo and prototype code.
- Android and iOS support are both preserved (OD-15 platform choice resolved 2026-12-14; no platform choice remains). iOS is scaffold-grade in the repository today, so iOS configuration/signing/testing and build verification are separate later-phase work (iOS builds require macOS); that does not drop iOS support and does not block Phase 0 (NFR-COMP-001).
- OD-12 is resolved as the approved Firebase Spark Pilot Architecture and the OD-15 platform choice is resolved (preserve Android + iOS; store/signing/minimum-OS details remain later-phase items). Other open decisions remain open at their phase gates. Design points blocked by them are identified and must not be silently resolved during implementation.

### 1.3 Architectural drivers

| Driver | SRS source | Architectural consequence |
|---|---|---|
| Trust-critical integrity | §2 preamble, BR-003, BR-006, BR-013, BR-022, BR-025 | Eligibility, single winner, booking transitions, wallet/commission, review eligibility, and admin authority are enforced server-side; client checks are UX only. |
| Money correctness | FR-WALLET, FR-SAFEPAY, FR-COMM, NFR-REL-001 | Append-only ledger, integer minor units, idempotency keys, atomic reserve/deduct/release, exactly-once credit. |
| Privacy | NFR-PRI-001–007, BR-004, BR-023 | Public/private data separation; CNIC and exact location never in public documents; participant-only chat/media. |
| Honest failure | BR-024, NFR-REL-002, NFR-USE-002 | No silent demo substitution; every write is confirmed, failed with retry, or explicitly pending reconciliation. |
| Time correctness | BR-008, BR-009, BR-021, NFR-DATA-005 | Server time governs bid expiry, extension, completion, and the 12-hour dispute window; scheduled jobs are idempotent. |
| Owner-operated production | EI-03, EI-04, OD-11, OD-12, OD-15 | Environment separation and owner-managed accounts/configuration; no production dependence on the existing implementation's backend. |
| Reuse without rebuild | ASM-09, GAP-26 | Keep working Flutter journeys and UI; consolidate prototype/legacy trees and extract services incrementally. |

### 1.4 Current-state summary

The real application is `lib/main.dart` + `lib/core/` + `lib/features/` (about 51 Dart files) within 228 Dart files under `lib/`; 177 files are generated prototype screens under `lib/screens/`. It is a Firebase-backed customer/professional/admin marketplace using Riverpod and go_router, with substantial chat, maps/discovery, requests/offers/bookings, and an in-app admin flavour. It is an advanced prototype/pre-production system, not production-ready: wallet/commission/Safepay, CNIC document flow, disputes, push delivery, live tracking, support-ticket creation, server-side integrity, CI, and release signing are missing or partial (SRS §9.1).

---

## 2. System architecture and style

### 2.1 Context

```mermaid
flowchart LR
    Customer[Customer app]
    Professional[Professional app]
    Admin[Administrator app flavour]
    App[Hunar Flutter application]
    Backend[Owner-managed backend<br/>identity, database, storage,<br/>server logic, jobs]
    Email[Email delivery]
    Maps[Maps, geocoding, routing]
    Push[Push notification service]
    Safepay[Safepay hosted checkout<br/>wallet top-ups only]
    Bank[Owner bank account<br/>manual transfer verification]

    Customer --> App
    Professional --> App
    Admin --> App
    App --> Backend
    Backend --> Email
    App --> Maps
    Backend --> Push
    Push --> App
    App --> Safepay
    Safepay -->|signed webhook| Backend
    Professional -->|bank transfer| Bank
    Admin -->|verify against records| Backend
    Customer -.->|pays service price directly| Professional
```

The dotted customer-to-professional payment is outside Hunar custody. Hunar records only declarations and the separate professional commission obligation.

### 2.2 High-level components

```mermaid
flowchart TB
    subgraph Client[Flutter client - existing UI preserved]
        UI[Feature screens and shared widgets]
        State[Riverpod providers and local UI state]
        Services[Feature services and repositories]
        Local[Local preferences and draft state]
        UI --> State
        State --> Services
        Services --> Local
    end

    subgraph Server[Server-side trust boundary - owner-managed]
        Identity[Identity and email verification]
        API[Authenticated callable/API operations]
        DB[(Transactional database)]
        Files[(Private file storage)]
        Jobs[Scheduled jobs and event handlers]
        Notify[Notification dispatcher]
        Audit[Append-only audit and ledger]
        API --> DB
        API --> Files
        API --> Audit
        Jobs --> DB
        Jobs --> Notify
        Identity --> DB
    end

    subgraph External[External services]
        EmailSvc[Email provider]
        MapSvc[Maps and routing provider]
        PushSvc[Push provider]
        PaySvc[Safepay]
    end

    Services --> Identity
    Services --> API
    Services -->|read models permitted by rules| DB
    Services --> MapSvc
    Identity --> EmailSvc
    Notify --> PushSvc
    Notify --> EmailSvc
    PaySvc -->|signed webhook| API
```


### 2.2.1 Flutter application to backend/cloud communication

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter app (Riverpod + go_router)
    participant Auth as Firebase Auth (owner project)
    participant Fn as Cloud Functions 2nd gen / server operations
    participant DB as Firestore + Storage (rules enforced)
    participant Ext as External services (email, maps, FCM, Safepay)

    User->>App: Action in existing UI
    App->>Auth: Sign in / refresh ID token (email-verified state checked)
    Auth-->>App: ID token with role/module claims
    App->>Fn: Callable operation + idempotency key (trust-critical writes)
    Fn->>Fn: Verify auth, role, eligibility, state, input
    Fn->>DB: Transaction (state + ledger/audit) 
    DB-->>Fn: Committed result
    Fn->>Ext: Notify / email / payment initiation where required
    Fn-->>App: Typed success or typed failure (never demo data)
    App->>DB: Bounded read streams for permitted read models only
    DB-->>App: Rules-checked snapshots
```

Direct client reads are limited to rules-permitted read models. Trust-critical writes go through server operations (§5.3); the client never supplies authoritative price, eligibility, balance, rating, or status outcomes.

### 2.3 Architectural style

| Aspect | Current state | Target architecture for SRS v1.1 |
|---|---|---|
| Client | [Partial] Feature folders, but most features are large files combining UI, Firestore access, and business rules. Only auth has a repository seam. | [Proposed] Feature-based layered client: presentation → application/state → domain rules → data services. Screens do not write trust-critical records directly. |
| Backend | [Partial] Firebase Auth/Firestore/Storage/Functions plus a separate email-code service; several admin actions fall back to direct client writes. | [Proposed] Server-authoritative operations for every trust-critical transition, whether implemented with Firebase Functions or an equivalent owner-selected backend. Direct client writes are limited to low-risk own-profile data and are still rules-validated. |
| Data | [Partial] Firestore collections with mostly untyped `Map<String, dynamic>` in Dart; public worker documents contain all fields. | [Proposed] Typed models, public/private document separation, transactional state transitions, append-only ledger/audit, deterministic unique keys where uniqueness is required. |
| State | [Partial] Riverpod stream/state providers mixed with a `ChangeNotifier` demo store and `setState`. | [Proposed] Riverpod as the single app-state mechanism; `setState` only for ephemeral widget state; demo store removed from production builds or isolated behind a non-production flavour. |
| Navigation | [Existing] go_router, 35 base routes, 25 admin routes behind `ADMIN_BUILD`, gallery behind `SHOW_GALLERY`. | [Partial] Preserve routes/UI; strengthen typed arguments and server-backed role/eligibility guards. Admin/gallery code must remain excluded from public release builds. |
| Legacy stacks | [Partial] Orphaned NestJS/PostgreSQL `backend/`, Next.js `admin/`, older `flutter_app/`, compiled `web-app/`, prototype `lib/screens/`. | [Proposed] Archive/remove from the product tree under an approved cleanup; do not ship or depend on them. This is repository hygiene, not a UI redesign. |

Firebase is the current implementation technology, not a mandated vendor. The target design is expressed as capabilities — identity, transactional data, private storage, server logic, scheduled jobs, notifications — so the owner can select and manage the production backend (OD-12). If Firebase is retained under owner ownership, Firestore transactions, security rules, Cloud Functions, and Storage rules implement the same boundaries.

### 2.4 Key architecture decisions

| ID | Decision | Status | SRS trace |
|---|---|---|---|
| AD-01 | Trust-critical transitions execute as authenticated server operations with transaction/idempotency checks. | [Proposed] | §2, NFR-REL-001, GAP-01, GAP-02 |
| AD-02 | Public professional discovery data is separated from private profile, exact location, documents, and wallet data. | [Proposed] | NFR-PRI-001–003, GAP-11 |
| AD-03 | Wallet balance is derived from and reconciled to an append-only ledger; corrections are new entries. | [Proposed] | FR-WALLET-002, NFR-DATA-001 |
| AD-04 | One booking and one commission record per request; deterministic identifiers/unique constraints prevent duplicates. | [Proposed] | BR-006, FR-BID-008, FR-REV-006 |
| AD-05 | Chat is per bid, then continues for the winning booking; media access is participant-checked server-side. | [Partial] | FR-CHAT-001, FR-CHAT-006, GAP-21 |
| AD-06 | Demo data is never a fallback for a failed live operation and is excluded from production. | [Proposed] | BR-024, GAP-10, GAP-26 |
| AD-07 | Admin authority requires server-verified second factor and module permission for sensitive actions; no direct-write bypass. | [Proposed] | FR-ADMIN-001, GAP-01 |
| AD-08 | Email verification state is authoritative server-side; clients cannot write verification, approval, role, rating, or balance fields. | [Proposed] | FR-AUTH-003, GAP-03 |
| AD-09 | Existing UI, theme, and navigation are retained; refactoring moves logic behind services without visual redesign. | [Existing] constraint | SRS §1, ASM-09 |

---

## 3. Flutter application architecture

### 3.1 Current structure and evidence

| Area | Evidence | Status |
|---|---|---|
| Entry point | `lib/main.dart` only; preloads demo store, wraps `ProviderScope`, initialises Firebase; app still opens if Firebase fails. | [Partial] |
| Core | `lib/core/` — config, build flags, branding, data providers, demo store, location, models, router, theme, UI kit, widgets. | [Existing] |
| Features | `lib/features/` — admin (8 files), auth (10), chat (2), home (2), journey (1), location (1), profile (3), request (1), worker (1). | [Existing] |
| Prototype screens | `lib/screens/scr_001…176`, registry, catalogue, gallery, second UI kit. | [Partial] design reference only; exclude from production |
| Dependencies | Riverpod, go_router, Firebase core/auth/firestore/storage/messaging/functions, geolocator/geocoding, flutter_map/latlong2, image/file pickers, record/audioplayers, shared_preferences, http, url_launcher. No code generation, local database, or integration-test package. | [Existing] |
| Models | Typed `LocationPoint`, `Worker`, `RequestDraft`, `SignupData` in `lib/core/models/models.dart`; most other documents are untyped maps. Chat/journey pure logic exists in `chat_models.dart` / `journey_logic.dart`. | [Partial] |
| Repositories/services | Auth repository with profile-store seam; email verification/OTP, phone auth, profile sync, place suggestions, branding, notifications helpers. No repository layer for requests, bookings, chat, worker, or admin. | [Partial] |
| Theme | Single light Material 3 theme, 11 colour tokens, shared widgets, phone-first responsive layout, goldens at 360×740. No dark theme or breakpoint system found. | [Existing] preserve |
| Flavours | `ADMIN_BUILD` and `SHOW_GALLERY` dart-defines; Android `public`/`admin` product flavours sharing one application ID. | [Partial] |

### 3.2 Target layers and dependency rules

```text
lib/
  main.dart                  composition root, environment selection
  core/
    config/                  environment, build flags, feature flags
    router/                  route table and guards (existing routes preserved)
    theme/ widgets/          existing visual identity and shared UI
    errors/                  typed failure taxonomy and user-message mapping
    utils/                   formatting, validation, time/money helpers
  features/<feature>/
    presentation/            existing screens/widgets, Riverpod consumers
    application/             controllers/providers, use-case orchestration
    domain/                  typed entities, state enums, pure business rules
    data/                    repositories, DTO mapping, backend calls
  services/                  cross-feature clients: identity, storage, maps,
                             notifications, payments initiation
```

Dependency rules:

1. Presentation depends on application/domain, never directly on Firestore/Storage/payment SDKs for trust-critical writes. [Proposed]
2. Domain code is pure Dart where practical and unit-testable without Firebase, following the existing `journey_logic.dart` and `chat_models.dart` pattern. [Partial]
3. Data services translate backend documents to typed domain models; untyped maps do not leak into screens. [Proposed]
4. Server operations own state transitions. The client sends intent (for example `selectWinner`, `acceptBooking`, `markCompleted`) with an idempotency key; it does not supply authoritative price, eligibility, balance, rating, or status outcomes. [Proposed]
5. Read streams are bounded and paginated. Existing unbounded or capped client-side aggregation is replaced for admin/reporting and growable lists. [Proposed] (NFR-PERF-003, FR-REPORT-006)

### 3.3 State management

- [Existing] Riverpod manual providers: auth state, selected location/request draft/category, connection status, workers stream, categories, profile, admin claims, branding.
- [Partial] Demo `ChangeNotifier` singleton persisted in `shared_preferences`, plus local `setState`.
- [Proposed] Riverpod remains the standard. Introduce feature controllers for request/bid/booking/chat/wallet/admin queues with explicit `loading / data / empty / error` states. Mutable global `StateProvider`s are limited to draft/UI selection. Demo state is removed from production or compiled only into a clearly labelled non-production build. Session, role, approval, and suspension are rechecked server-side on restore and on protected operations (FR-AUTH-008).

### 3.4 Navigation and routing

- [Existing] go_router with welcome/auth, customer, worker, chat, booking, profile, help, and notification routes; admin routes only in admin builds; gallery only when enabled. A pure redirect function guards signed-out protected routes and hides admin/gallery in public builds.
- [Partial] Route arguments use path/query parameters and untyped `state.extra` casts; admin role gating is inside screens; the app always starts at Welcome and suspended users are not consistently gated.
- [Proposed] Keep the route structure and screens. Use typed route arguments or fetch-by-ID for deep links; add session-aware start routing, email-verified/approved/suspended guards, and notification deep-link authorisation checks. Router guards are UX only; server authorisation remains authoritative.

### 3.5 Error, loading, and offline behaviour

Every data screen has loading, empty, error, and retry states (NFR-USE-002). [Partial] The current three-state real/empty/demo presentation and connection banner are retained visually, but demo content must not replace failed live data.

Target error taxonomy: validation, unauthenticated, unverified, forbidden/ineligible, conflict/state-changed, insufficient balance, provider unavailable, network/offline, and unexpected. Each maps to a plain-language message and next action without internal codes. Writes carry idempotency keys; unsent input is preserved where practical and marked unsent; reconnect reconciliation must not duplicate bids, messages, bookings, or credits (NFR-REL-002, NFR-REL-006).

---

## 4. Frontend modules and feature organisation

Status below summarises SRS §2 module tallies; detail remains in the SRS.

| Module | Responsibility and key current evidence | Status |
|---|---|---|
| Auth/account | Registration, email verification, login/session, reset; `lib/features/auth/`, auth repository. Phone paths and forgeable flags are non-conforming. | [Partial] 4 fully / 5 partial / 1 not |
| Customer | Profile, addresses, favourites, browse/search, professional profile, history; home/profile/journey screens. | [Partial] 5 fully / 3 partial |
| Professional | Profile, skills, services/prices, portfolio, availability, eligible requests, jobs, earnings; worker screens. | [Partial] 1 fully / 7 partial |
| Verification/approval | Profile submission and admin review exist; CNIC upload/private document flow absent. | [Partial] 5 partial / 2 not |
| Categories | Admin-managed categories partly wired; hardcoded/non-physical categories remain. | [Partial] 4 partial / 1 not / 1 verify |
| Service requests | Create/publish/edit/cancel/list; attachments and server expiry missing/broken. | [Partial] 6 partial / 1 not / 1 broken |
| Bidding/counteroffers | Bid, compare, counter, select; consent, atomicity, presets/extension missing. | [Partial] 7 partial / 3 not |
| Bookings | Detail/progress/cancel partly wired; awaiting-acceptance and reserve absent; history broken. | [Partial] 5 partial / 2 not / 1 broken |
| Chat | Per-conversation text/media/typing/block/report substantially present; media privacy and demo substitution broken. | [Partial] 2 fully / 4 partial / 1 broken |
| Maps/tracking | Location picker, OSM map discovery, radius filtering; live tracking UI-only, stop/retention absent. | [Partial] 2 fully / 4 partial / 1 UI-only / 1 not |
| Wallet | No wallet, ledger, or bank-transfer top-up module. | [Proposed] 7 not implemented |
| Safepay | No hosted checkout, webhook, or reconciliation module. | [Proposed] 6 not implemented |
| Commission | No global rate, reserve, deduction, release, or records. | [Proposed] 7 not implemented |
| Completion/disputes | Mark-complete partly wired; 12h dispute/evidence/admin decision absent. | [Partial] 2 partial / 5 not |
| Reviews | Submit/display/moderate partly wired; eligibility/integrity broken. | [Partial] 3 partial / 1 not / 2 broken |
| Notifications | In-app centre partly wired; push registration/delivery absent, preferences decorative. | [Partial] 4 partial / 1 UI-only / 1 not |
| Admin | In-app admin flavour with queues, claims/modules, TOTP design; fail-open/bypass and missing CNIC/dispute queues. | [Partial] 8 partial / 2 not |
| Reports/analytics | Client-computed, capped analytics; financial reports/export absent. | [Partial] 4 partial / 2 not |
| Support/moderation | Admin queue/report moderation partly present; user ticket creation broken/absent. | [Partial] 2 partial / 2 not / 2 broken |
| Platform configuration | Branding/announcements partly wired; bid presets/commission absent, maintenance write-only. | [Partial] 3 partial / 2 not / 1 broken |

Prototype consolidation [Proposed]: `lib/screens/`, gallery, screen catalogue, and the second UI kit are design reference, not product modules. `flutter_app/`, `android_snippets/`, compiled `web-app/`, and orphaned `backend/`/`admin/` stacks are archived or removed from the product tree under approved cleanup (GAP-26). No screen is redesigned as part of consolidation; any screen promoted from prototype must be wired to the same services and acceptance tests as the real app.

---

## 5. Backend and Firebase architecture

### 5.1 Current backend stacks

| Stack | Evidence | Used by Flutter app | Status |
|---|---|---|---|
| Firebase Auth, Firestore, Storage, Cloud Functions | `firebase.json`, `firestore.rules`, `storage.rules`, `firestore.indexes.json`, `functions/` | Yes, primary | [Partial] |
| Email-code serverless service | `otp-backend/`, called when its URL is configured at build time; verification-link fallback otherwise | Yes | [Partial] security gaps, §6 |
| NestJS/PostgreSQL/PostGIS API | `backend/`, `docker-compose.yml` | No references from `lib/` | [Partial] orphaned legacy; archive/remove |
| Next.js admin | `admin/`, proxies to NestJS backend | No; separate identity system | [Partial] orphaned legacy; archive/remove |
| Compiled Flutter Web | `web-app/` | Build artefact | [Partial] remove from source tree |
| Older Flutter prototype | `flutter_app/` | No | [Partial] legacy duplicate |

There is no `.firebaserc`, no hosting/emulator configuration in `firebase.json`, no `lib/firebase_options.dart`, Android Firebase config is present, and iOS Firebase config is absent. Deployed rules/functions and project ownership are **Requires Verification**. Web Firebase options are hardcoded in source in the inspected tree; target configuration is environment-managed and owner-owned, with secrets server-side only (NFR-MAIN-003). Public client identifiers, where a provider requires them, are restricted by app identity/quota where supported.

### 5.2 Firebase component design

| Component | Existing implementation | Target design |
|---|---|---|
| Identity | [Partial] Firebase Auth email/password and verification link, plus phone sign-in and a custom email-code service. | [Proposed] Owner-managed identity with email/password, authoritative email-verified state, password reset, session revocation, admin second factor. Phone sign-in removed as a verification/auth requirement. |
| Database | [Partial] Firestore collections with detailed rules; client writes many marketplace records directly. | [Proposed] Firestore or equivalent transactional store with public/private separation, server-owned transitions, deterministic IDs, indexes for every production query, and rules as defence-in-depth rather than the only integrity mechanism. |
| File storage | [Partial] Chat media and branding in Storage; profile photos as base64 data in documents; no CNIC/private-evidence path. | [Proposed] Private buckets/paths for CNIC, dispute/support evidence, request attachments, and chat media; public assets separated; type/size/ownership validation and time-limited authorised retrieval. |
| Server logic | [Partial] 17 callable functions + 1 request-created trigger: admin worker/payment actions, admin accounts, TOTP, booking action, announcements, review moderation, request matching/notifications. No scheduled jobs. | [Proposed] Server operations for verification state, approval, request publication/expiry/extension, bid/counteroffer/selection, booking acceptance/progress/completion, wallet/commission, Safepay webhook, disputes, reviews, support, announcements, reports, audit, and notification dispatch. |
| Scheduled jobs | [Proposed] Absent. | Idempotent jobs for bid expiry, dispute-window closing, notification retry, token cleanup, retention/anonymisation, and integrity anomaly checks, with monitoring/alerts (NFR-REL-005, NFR-AUD-002). |
| Direct-write fallback | [Partial] Eight admin actions fall back to direct Firestore writes when Functions are unavailable, bypassing step-up. | [Proposed] Remove trust-critical direct-write fallbacks. If server logic is unavailable, the action fails closed with a clear error. Cost/plan constraints do not justify bypassing authorisation. |

### 5.3 Server operation catalogue

Each operation authenticates the caller, checks role/module/eligibility and current state, validates input, executes in a transaction where multiple records change, writes audit/ledger entries where required, and returns a typed result. Idempotency keys are required for selection, acceptance, completion, wallet credit, dispute creation, and payment callbacks.

| Operation group | Operations | Status |
|---|---|---|
| Account | register profile creation, verify email, resend verification, reset password, change password, delete/deactivate, suspend/reactivate | [Partial] |
| Verification | submit documents, approve/reject professional, suspend/reinstate, issue time-limited document access | [Proposed] document flow; approval [Partial] |
| Marketplace | publish/edit/cancel/extend/expire request, submit/edit/withdraw bid, counteroffer/respond, select winner | [Partial] |
| Booking | accept with reserve, decline, progress, cancel request, mark completed | [Proposed] acceptance/reserve; progress [Partial] |
| Money | create wallet, initiate Safepay top-up, Safepay webhook, submit/verify/reject bank transfer, reserve/deduct/release commission, audited adjustment, reconciliation | [Proposed] |
| Trust/safety | create/respond/decide dispute, submit/moderate review, block/report, support ticket lifecycle | [Partial] |
| Admin/platform | admin accounts/modules, second-factor enrol/verify/reset, categories, bid presets, commission rate, maintenance, announcements, branding/settings, reports/export | [Partial] |
| Notifications | register/refresh/remove device token, dispatch in-app/push/email, announcement fan-out | [Partial] in-app; push [Proposed] |

### 5.4 Environment and ownership boundary

[Proposed] Separate development, staging, and production backends under owner accounts, each with its own identity, database, storage, functions, email domain, maps/push configuration, Safepay environment, and secrets. Production data is never used for development. Migration from the existing implementation's backend, including identity and data migration/cutover, is designed and rehearsed before production reliance (OD-12, GAP-27). No migration or deployment is performed by this document.

---

## 6. Authentication and email verification

### 6.1 Current state

[Partial] The app supports email/password with a verification link, a custom email-code service, and phone sign-in/verification paths. The email-code verification is not bound authoritatively to the identity account, has no adequate server attempt limit in the inspected serverless path, and verification flags can be written by the client. Registration/login/reset phone paths and synthetic phone-account identifiers are non-conforming and must be removed or migrated (GAP-03, GAP-04).

### 6.2 Target flow

```mermaid
sequenceDiagram
    actor User
    participant App as Flutter app
    participant Identity as Identity service
    participant Server as Server logic
    participant Email as Email provider
    participant DB as Database

    User->>App: Register with name, email, password, role
    App->>Identity: Create unverified account
    Identity->>Email: Send single-use verification link/code
    Email-->>User: Verification message
    User->>App: Open link or enter code
    App->>Server: Submit verification token/code
    Server->>Identity: Validate token, expiry, attempts, account binding
    Identity-->>Server: Verified identity
    Server->>DB: Mark email verified authoritatively
    Server-->>App: Verified session and role home
    Note over App,DB: Unverified users cannot publish, bid, chat, or transact
```

Requirements for the design:

- Verification tokens/codes are single-use, time-limited (code validity ≤10 minutes), attempt-limited (≤5 failed attempts per code), and rate-limited per account, email, and network source (NFR-SEC-003). Resend uses cooldown and supersedes earlier unused tokens where supported (FR-AUTH-004).
- Anti-enumeration responses for registration, resend, and password reset. Password reset is single-use, time-limited, policy-checked, and invalidates sessions as specified; it never silently creates an account (FR-AUTH-007).
- Login is blocked for unverified and suspended accounts with a clear resend/support path. Session restore rechecks account status, role, approval, and suspension server-side (FR-AUTH-005, FR-AUTH-008).
- Change password requires re-authentication; account deletion/deactivation follows FR-AUTH-010 and the retention schedule once OD-09 is decided.
- Clients cannot write `emailVerified`, approval, role, suspension, rating aggregate, wallet balance, or commission fields. Those fields are server-owned.
- Existing phone-created accounts require an owner-approved migration to verified email identity before production; phone numbers may remain optional contact data only.

### 6.3 Administrator authentication

[Partial] TOTP enrolment/verification, backup codes, replay protection, attempt limits, and hashed step-up sessions are designed in `functions/`, but the client unlock fails open when functions are unavailable, direct-write fallbacks bypass step-up, and unenrolled admins may pass sensitive callables.

[Proposed] Administrator sign-in requires email/password plus server-enforced second factor before console access. Sensitive actions require a fresh step-up within policy bounds. Missing enrolment, unavailable second-factor service, or failed verification denies access (fail closed). Second-factor secrets are encrypted with owner-managed keys, never stored plaintext, and reset is a privileged audited operation. No default or self-registered administrator exists; first-admin provisioning is a controlled owner process with the setup secret held outside the repository.

---

## 7. Roles and authorisation

### 7.1 Capability matrix

| Capability | Guest | Customer | Professional pending | Professional approved | Administrator |
|---|---:|---:|---:|---:|---:|
| Public information, register/login | Yes | Yes | Yes | Yes | Sign-in only |
| Own profile/settings/support | No | Yes | Yes | Yes | Own admin account |
| Browse approved professionals/categories | Public info only (OD-19) | Yes | No transaction access | Yes | Oversight |
| Publish request, compare/select bids | No | Own only | No | No, except any approved dual-role model | Oversight/intervention |
| View eligible open requests and bid | No | No | No | Matching eligible only | Oversight |
| Chat | No | Per own bid/booking | No | Per own bid/booking | Authorised moderation/dispute only |
| Wallet/commission records | No | No | Own status only if wallet exists | Own only | Wallet module only |
| Verification/category/config/finance/dispute decisions | No | No | No | No | Granted module + step-up only |
| Audit log | No | No | No | No | Authorised admin only |

Whether one account may hold both customer and professional roles is OD-16. Either way, self-dealing is prohibited: a person must not bid on, win, complete, dispute, or review their own request where detectable (BR-028).

### 7.2 Authorisation design

- [Partial] Current admin power uses custom claims for role/modules; Firestore rules also check worker status and document ownership. Module naming is inconsistent in places, and some gates effectively require super-admin.
- [Proposed] The identity token carries only stable role/module claims. Mutable state — email verified, professional approval, suspension, wallet eligibility — is checked server-side from authoritative records on each protected operation, so suspension/approval changes take effect without waiting for token expiry.
- [Proposed] Professional eligibility predicate, evaluated server-side: email verified **and** profile/CNIC approved **and** not suspended **and** category matches **and** availability/coverage rules pass. Pending/rejected/suspended professionals are not discoverable and cannot view request details, bid, or accept bookings.
- [Proposed] Least-privilege admin modules align one-to-one across claims, server operations, rules, and UI: verification, users, professionals, categories, requests/bookings, disputes, reviews/reports, support, wallet/payments, announcements, configuration, reports, audit, admin accounts. UI hiding is never the control.
- [Proposed] Every sensitive decision records actor, target, previous/new state, reason, and server timestamp in a server-written append-only audit log (FR-ADMIN-010, NFR-AUD-001).

---

## 8. Database design

### 8.1 Design principles

- Logical model is vendor-independent and aligns with SRS §6. Collection/table names below use current Firestore names where they exist and proposed names where new.
- Public and private data are separate records. Firestore rules cannot hide individual fields in a readable document, so a public professional document must contain only public fields.
- Money is integer minor units (paisa) or exact decimal; never binary floating point for ledgers. Commission rounding is half-up to the nearest paisa, owner-confirmed (FR-COMM-002).
- Server timestamps govern publication, bid closing, extension, completion, and dispute deadlines.
- State transitions validate actor, current state, and eligibility in a transaction. Corrections are new ledger/audit entries, never silent history edits.
- Deterministic IDs or unique constraints enforce: one active bid per professional/request, one booking per request, one commission record per booking, one review per booking, one active dispute per booking, one wallet per professional, and one credit per payment reference/idempotency key.

### 8.2 Collections and key fields

| Collection / entity | Key fields | Relationships and notes | Status |
|---|---|---|---|
| `users` | email, display name, role(s), emailVerified (server-owned), status/suspension, createdAt | Identity profile; customer/professional profile links | [Partial] flags forgeable |
| `customerProfiles` | userId, photo reference, optional phone, saved addresses (private), notification preferences | One per customer; exact addresses private | [Partial] currently merged in user/profile data |
| `workers` / `professionalProfiles` | userId, approval status, categories, services/prices, experience, coarse area, availability, rating aggregate (server-owned) | Public view separated from private record | [Partial] approved docs world-readable |
| `professionalPrivate` | exact base location, private contact, verification state detail | Owner + authorised admin only | [Proposed] split |
| `professionalDocuments` | professionalId, document type, private file reference, review status/reason, reviewer, timestamps | CNIC front/back, certificates | [Proposed] |
| `categories` | name, physical flag, active, sort order, icon/description, optional guide price | Admin-managed; only physical active transactable | [Partial] |
| `requests` | customerId, categoryId, description, private location, coarse area, schedule, attachment refs, status, publishedAt, closesAt, extensionUsed, winningBidId | Many bids; at most one booking | [Partial] |
| `offers` / `bids` | requestId, professionalId, priceMinor, message, duration, status, counteroffer state | Unique active bid per professional/request | [Partial] duplicates possible |
| `counteroffers` | bidId, proposed price, status, createdBy, respondedAt | Agreed only on professional acceptance | [Partial] embedded state |
| `bookings` | requestId, bidId, customerId, professionalId, agreedChargeMinor, status, acceptedAt, completedAt, disputeDeadline | One per request; links commission/review/dispute | [Partial] client-asserted |
| `chats` / `chatRooms` | requestId, bidId, bookingId, customerId, professionalId, participantIds, status, lastMessageAt, unread counts, block state | Per bid; winner continues to booking | [Existing] with privacy gaps |
| `chats/{id}/messages` | senderId, type, body/media reference, sentAt, read/edit/delete state | Participants only | [Existing] |
| `wallets` | professionalId, currency, availableMinor, reservedMinor, status, version | One per professional; reconciled to ledger | [Proposed] |
| `walletTransactions` | walletId, type, amountMinor, balanceAfter, reference, idempotencyKey, actor, createdAt | Append-only ledger | [Proposed] |
| `commissionRecords` | bookingId, professionalId, rate, baseMinor, amountMinor, state, reserved/deducted/released timestamps | One per booking plus correction entries if approved | [Proposed] |
| `paymentVerifications` | professionalId, method, amountMinor, reference, proof reference, status, verifier, idempotencyKey | Safepay and bank-transfer evidence; links to ledger credit | [Proposed]; current `feePayments` is a different manual fee flow |
| `disputes` | bookingId, customerId, professionalId, reason, evidence refs, status, decision, rationale, decidedBy/at | One active per booking; raised within 12h | [Proposed] |
| `reviews` | bookingId (unique), customerId, professionalId, rating, text, moderation status, response | Bound server-side to booking | [Partial] integrity broken |
| `notifications` | recipientId, type, title/body, deep-link target, readAt, delivery state | Server-created only | [Partial] client-created |
| `deviceTokens` | userId, token, platform, updatedAt, invalidatedAt | Push registration lifecycle | [Proposed] |
| `supportTickets` / messages | requesterId, category, subject, status, priority, assignee; message body/attachments, internal-note flag | Owner + support admin | [Partial] admin read only |
| `reports` | reporterId, target type/id, reason, status, outcome | Reporter identity protected | [Partial] |
| `announcements` | audience, title/body, active window, author, delivery counts | Admin-managed | [Partial] capped fan-out |
| `bidDurationPresets` | label, durationHours, isDefault, active | Default 24h; used at publication | [Proposed] |
| `platformSettings` | commission rate, maintenance mode/message, support/branding settings, version, updatedBy | Changes audited; prospective effect | [Partial] settings/branding exist |
| `auditLog` | actorId, action, target, previous/new state, reason, createdAt | Append-only, server-written | [Partial] forgeable |
| `adminSecrets`, `adminSessions` | second-factor secret reference, step-up expiry/hash | Server-only, no client access | [Partial] encryption conditional |

Current indexes cover workers by status/trade/availability, requests by customer and notified workers, offers by request/status, bookings by party, notifications by recipient, reviews by professional, fee payments, and chats by participant. [Partial] Proposed indexes must be added for every production query, including verification queue, eligible request feed, bid lists, booking history by status, dispute/support queues, wallet ledger, commission reporting, audit search, and announcement delivery. Admin/report queries use server aggregation or cursor pagination without silent caps (FR-REPORT-006).

### 8.3 Entity relationship diagram

```mermaid
erDiagram
    USER ||--o| CUSTOMER_PROFILE : has
    USER ||--o| PROFESSIONAL_PROFILE : has
    PROFESSIONAL_PROFILE ||--o{ PROFESSIONAL_DOCUMENT : submits
    PROFESSIONAL_PROFILE ||--o{ PROFESSIONAL_SKILL : offers
    SERVICE_CATEGORY ||--o{ PROFESSIONAL_SKILL : classifies
    CUSTOMER_PROFILE ||--o{ SERVICE_REQUEST : publishes
    SERVICE_CATEGORY ||--o{ SERVICE_REQUEST : categorises
    BID_DURATION_PRESET ||--o{ SERVICE_REQUEST : times
    SERVICE_REQUEST ||--o{ BID : receives
    PROFESSIONAL_PROFILE ||--o{ BID : submits
    BID ||--o{ COUNTEROFFER : negotiates
    SERVICE_REQUEST ||--o| BOOKING : becomes
    BID ||--o| BOOKING : wins
    BOOKING ||--o| COMMISSION_RECORD : charges
    BOOKING ||--o| REVIEW : reviewed_by
    BOOKING ||--o{ DISPUTE : disputed_in
    BID ||--o| CHAT_ROOM : opens
    CHAT_ROOM ||--o{ CHAT_MESSAGE : contains
    PROFESSIONAL_PROFILE ||--|| WALLET : owns
    WALLET ||--o{ WALLET_TRANSACTION : records
    PAYMENT_VERIFICATION ||--o| WALLET_TRANSACTION : credits
    USER ||--o{ NOTIFICATION : receives
    USER ||--o{ SUPPORT_TICKET : raises
    SUPPORT_TICKET ||--o{ SUPPORT_MESSAGE : contains
    USER ||--o{ REPORT : files
    USER ||--o{ ADMIN_AUDIT_RECORD : performs
```

### 8.4 State models

- Professional: `Draft → PendingReview → Approved | Rejected(reason) → PendingReview`; `Approved ⇄ Suspended`. [Partial]
- Request/booking: `Draft → Open → WinnerSelected | Expired | Cancelled`; `WinnerSelected → AwaitingAcceptance → Confirmed | Declined`; `Confirmed → OnTheWay → InProgress → Completed`; `Confirmed → Cancelled` only through an approved path; `Completed → Disputed → Completed` on admin decision. [Partial]
- Commission: `None → Reserved` on acceptance; `Reserved → Deducted` on completion; `Reserved → Released` only on approved decline/cancellation; `Deducted → Disputed` while a dispute is undecided, remaining deducted. [Proposed]
- Dispute: `WindowOpen → Raised → UnderAdminReview → Decided`, or `WindowOpen → ClosedNoDispute` after 12 hours. [Proposed]

---

## 9. Workflows and domain architecture

### 9.1 Professional verification and approval

[Partial] Profile submission and admin approve/reject exist; CNIC upload and private document review do not.

[Proposed] The professional uploads CNIC front/back and any required documents to private storage through server-issued, owner-bound upload paths. File type/size are validated server-side. Submission snapshots the profile/document version and sets `PendingReview`. An authorised admin with step-up obtains short-lived document access; every view/download is audit-logged. Approval makes the professional discoverable and eligible subject to availability and suspension. Rejection requires a reason, preserves history, and allows correction/resubmission. Documents are never stored in the public professional document.

### 9.2 Service request, bidding, selection, and acceptance

```mermaid
sequenceDiagram
    actor Customer
    participant Server as Server operations
    participant DB as Database
    actor Professional
    participant Wallet as Wallet ledger

    Customer->>Server: Publish request (category, description, location, schedule)
    Server->>DB: Validate physical category; store exact location privately
    Server->>DB: Set closesAt from preset (default 24h); status Open
    Server-->>Professional: Notify eligible professionals (coarse area only)
    Professional->>Server: Submit bid
    Server->>DB: Check approval, category, window, one active bid
    Server-->>Customer: Bid visible; per-bid chat opens
    Customer->>Server: Select one bid as winner
    Server->>DB: Transaction: close request, close losing bids, create one booking AwaitingAcceptance
    Server-->>Professional: Notify winner and losing bidders
    Professional->>Server: Accept booking
    Server->>Wallet: Calculate commission; check available balance
    alt Sufficient balance
        Server->>DB: Transaction: reserve commission and confirm booking
        Server-->>Customer: Booking confirmed; exact address now shared with professional
    else Insufficient balance
        Server-->>Professional: Blocked with shortfall and top-up options; no reserve
    end
```

Design rules:

- [Partial] Requests, offers, counteroffers, and booking creation exist, but expiry is hardcoded/ignored, the customer can accept their own counteroffer, acceptance is non-transactional, and other offers can remain pending.
- [Proposed] Publication records `publishedAt`, preset, and `closesAt` using server time. Countdown starts when the request is visible to eligible professionals. Exactly one customer extension of +24 hours is allowed under FR-BID-010; a second extension is rejected. Scheduled expiry closes the request and pending bids and notifies parties.
- [Proposed] Bid visibility follows BR-007: owning customer, authorised admin, eligible professionals for that request, and each bidder for their own bid. Exact address/contact are absent from request/bid read models before acceptance.
- [Proposed] Counteroffer price becomes agreed only on professional acceptance. Winner selection is one transaction: validate request open, bid pending and unexpired, agreed price; mark winner, close request, close losing bids, create exactly one booking. Concurrent selections produce one success and typed conflicts for the rest.
- [Proposed] Booking acceptance is a separate transaction with commission reserve (§9.5). Decline records actor/time/reason and creates no reserve. Professional decline/timeout and request re-opening remain OD-17; no timeout is invented.
- [Partial] Progress updates exist. [Proposed] Only the assigned professional advances `Confirmed → OnTheWay → InProgress`; the customer cannot force progress or completion. Cancellation requests record actor/time/prior state/outcome; fees and commission release follow OD-02 and approved outcomes only.

### 9.3 Chat architecture

[Existing] Firestore participant threads with messages subcollection, typing/unread/pin/mute/archive/block/report state, reactions, edit/delete windows, and media/voice/document upload are substantially implemented. Deterministic chat identity and pure chat logic are present.

[Partial] Any verified user can create a chat without a bid relationship, block state is not enforced in rules for sending, support admins can read all chats, chat media is readable by any signed-in user who knows the path, and failed sends can fall back to demo content.

[Proposed] Chat rooms are created server-side only from a submitted bid, with customer/professional/request/bid references. The winning room gains the booking reference; losing rooms close to new messages with a system notice. Message and media reads/writes check participation server-side; media uses private paths and time-limited authorised retrieval. Block/report state is enforced on send. Admin access is limited to authorised moderation/dispute purposes and audit-logged. Failed messages remain visibly failed with retry and are never converted to demo messages. Media types, size limits, retention, and admin access follow OD-07 within conservative interim limits.

### 9.4 Wallet funding architecture

```mermaid
sequenceDiagram
    actor Professional
    participant App as Flutter app
    participant Server as Server operations
    participant Safepay as Safepay hosted checkout
    actor Admin
    participant Ledger as Wallet ledger

    alt Safepay card top-up
        Professional->>App: Enter top-up amount
        App->>Server: Initiate top-up with idempotency key
        Server-->>App: Pending payment reference and hosted checkout
        App->>Safepay: Professional pays by card
        Safepay->>Server: Signed webhook
        Server->>Server: Verify signature, amount, currency, reference, replay
        Server->>Ledger: Credit exactly once and append ledger entry
        Server-->>Professional: Updated balance and history
    else Bank transfer
        Professional->>App: Submit amount, reference, proof
        App->>Server: Create pending verification; no balance change
        Admin->>Server: Verify against owner bank records (step-up)
        Server->>Ledger: Credit exactly once, audit decision, notify professional
    end
```

[Proposed] Wallet, Safepay, and bank-transfer top-up are not implemented. The current manual fee-payment flow is a different, non-approved purpose and is not reused as wallet funding. Card data never touches Hunar client/servers beyond the provider-hosted flow. Return URLs are informational; only verified webhooks or admin bank verification credit the wallet. Duplicate webhooks, duplicate bank references, retries, and concurrent admin decisions credit exactly once. Mismatches are held for reconciliation, never auto-credited. Top-up limits, Safepay production/KYC/settlement/refund handling, and bank details are OD-11. Withdrawals are not offered (OD-01).

### 9.5 Commission architecture

[Proposed] Commission is not implemented. Target design:

1. One global rate in platform settings, initially 5%, changed only by authorised admin with step-up, reason, effective time, and audit. Changes apply prospectively to bookings accepted after the effective time (FR-COMM-001, UC-14).
2. Base is the agreed service charge, excluding documented customer-approved materials, travel, and tips (FR-COMM-002; OD-05 for detailed treatment). The server calculates from booking records; client-supplied commission is ignored.
3. On professional acceptance, one transaction checks available balance, moves the amount from available to reserved, creates the commission record and ledger entry, and confirms the booking. Insufficient balance blocks acceptance with shortfall and top-up options; no partial reserve (FR-BOOK-002, FR-COMM-003/004).
4. On immediate completion, reserved commission is deducted exactly once (FR-COMM-005). Duplicate completion events are idempotent.
5. Reserve release occurs only on approved decline/cancellation/dispute outcomes (FR-COMM-006, OD-02, OD-03). During a dispute the amount remains deducted and is marked disputed (FR-DISP-004).
6. Admin reporting reconciles reserved/deducted/released/outstanding totals to the ledger; professionals see only their own records (FR-COMM-007).

Race conditions handled by transaction + idempotency: double acceptance, accept/decline race, duplicate completion, duplicate webhook, concurrent bank-transfer decisions, and commission-rate change during acceptance (rate snapshot is taken in the acceptance transaction).

### 9.6 Completion, disputes, and reviews

```mermaid
sequenceDiagram
    actor Professional
    participant Server as Server operations
    actor Customer
    actor Admin
    participant Ledger as Wallet ledger

    Professional->>Server: Mark service completed
    Server->>Server: Validate assigned professional and booking state
    Server->>Ledger: Deduct reserved commission exactly once
    Server->>Server: Set COMPLETED with server time; dispute deadline +12h; stop tracking
    Server-->>Customer: Notify completion and dispute deadline
    alt Dispute within 12 hours
        Customer->>Server: Raise dispute with reason and evidence
        Server->>Server: Mark commission disputed; amount stays deducted
        Server-->>Professional: Notify and allow response
        Admin->>Server: Review evidence and record reasoned decision
        Server-->>Customer: Notify decision
        Server-->>Professional: Notify decision
    else No dispute
        Server->>Server: Close dispute window after 12 hours
    end
    Customer->>Server: Submit one eligible review
    Server->>Server: Validate completed booking ownership; update aggregate
```

[Partial] Mark-complete and review submission/display/moderation exist, but the customer can force completion, booking/review integrity is client-asserted, duplicate/self reviews are possible, aggregates are not reliably maintained, and the dispute workflow is absent.

[Proposed] Only the assigned professional marks completion. Completion, commission deduction, tracking stop, and dispute-window creation are one idempotent server transition. Customer acknowledgement and any direct-payment declaration are records only and never change completion, commission, or deadline. Disputes require reason/description/evidence within 12 hours, allow professional response, and are decided by authorised admin with rationale. No automatic refund, reversal, penalty, or late-dispute right is created; outcome taxonomy and reversal mechanics remain owner decisions. Reviews use a booking-derived unique key, are bound server-side to the booking's customer/professional, and update aggregates transactionally or by recomputation.

---

## 10. Maps and location architecture

| Capability | Current evidence | Status / target |
|---|---|---|
| Location permission and current position | Geolocator permission/position, manual pin fallback | [Partial] consent purpose and denial handling must be explicit |
| Service-location selection | Map pin, place search, saved addresses, geocoding | [Existing] preserve UI |
| Map discovery | flutter_map with open tiles, professional pins/list, radius filtering | [Partial] exact base location exposure must be removed |
| Distance/radius | Client-side distance filtering; request matching trigger uses radius | [Partial] server eligibility and coverage rules; geography OD-04 |
| Place suggestions | HTTP place search integration | [Partial] owner-managed provider terms/keys and failure handling |
| Live tracking | Single location snapshot message labelled live; no position stream | [Partial] UI-only; target below |
| Route guidance | Map/search components exist; exact-address routing after acceptance not verified | [Partial] |
| Location retention | No tracking session/retention design found | [Proposed] OD-08 |

Target design:

- Discovery uses coarse area or rounded coordinates. Exact customer address is stored privately and disclosed only to the selected professional after booking acceptance and authorised admin (FR-MAP-005). Professional exact base location is never in a public document.
- Location permission is requested for a stated purpose, with manual pin selection when denied. No background tracking occurs outside a consented active-service session.
- Live tracking [Proposed] starts only during an eligible active service with explicit professional consent and a visible indicator. The client streams position updates to a server-checked tracking session; the customer sees map position, last-updated time, and ETA where available. Update cadence targets every 10–30 seconds while moving (NFR-PERF-005), adapting to accuracy, battery, and connectivity. Stale positions lose “live” labelling and show age.
- Tracking stops on arrival/session end, cancellation, completion, consent withdrawal, or approved window expiry. Stop events record zero new positions afterwards. Location history is minimised and retained only for the approved period (OD-08).
- Route guidance [Proposed] is issued only to the selected professional after acceptance, using the exact address through the maps/routing provider. Unauthorised users cannot obtain exact-address directions.
- Offline behaviour: last-known position is labelled with age; queued positions are not presented as current; reconciliation does not fabricate movement.

Maps provider choice is a capability decision, not an SRS mandate. Current open-tile/place-search implementation may continue only under owner-managed terms, quotas, and keys where required.

---


```mermaid
flowchart TD
    Perm{Location permission granted?}
    Perm -->|Yes| GPS[Device GPS position - geolocator]
    Perm -->|No| Pin[Manual map pin selection]
    GPS --> Picker[Service-location picker - existing UI]
    Pin --> Picker
    Picker --> Search[Place search / geocoding provider]
    Search --> Coarse[Coarse area stored for discovery and bidding]
    Picker --> Exact[Exact address stored privately]
    Coarse --> Discovery[Map discovery - coarse pins only]
    Exact -->|Only after booking acceptance| Route[Route guidance for selected professional]
    Accept[Booking confirmed + professional consent] --> Track[Live tracking session - position stream]
    Track --> Customer[Customer map - position, age, ETA]
    Track -->|Arrival, completion, cancel, consent withdrawn| Stop[Tracking stops - no new positions]
```

Current state: map display, pin picker, radius filtering, and place suggestions exist using `flutter_map` with OpenStreetMap/Esri tiles and the public Nominatim service; live tracking is a static snapshot and route guidance is not verified (§17.6).

## 11. Security architecture

### 11.1 Trust boundaries and principles

The mobile client is untrusted. Identity tokens prove who the caller is; server operations and database/storage rules decide what they may read or change. Secrets, signing keys, provider credentials, and second-factor secrets are server-side only. Sensitive admin access fails closed. Every sensitive decision is attributable and audit-logged.

### 11.2 Firestore/database access design

[Partial] Current rules are detailed: deny-by-default catch-all, admin module claims, worker approval checks, participant chat rules, soft deletes, and server-only admin secret/session collections. Known weaknesses include public approved-worker documents with all fields, client-chosen notified workers who can read request details, client-asserted bookings, forgeable verification/audit fields, notification spam, chat creation without bid relationship, and block state not enforced on send.

[Proposed] Per-collection target access:

| Data | Read | Write |
|---|---|---|
| Public categories/branding/help | Public active content only | Authorised admin server operation |
| Public professional profile | Coarse public fields only | Server-maintained from approved profile |
| User/customer/professional private profile | Owner; authorised admin | Owner low-risk fields; server-owned status/role/verification fields |
| CNIC/documents/evidence | Owner; authorised admin with step-up, time-limited | Owner upload; admin decision server-side |
| Requests | Owner; eligible professionals (bidding fields/coarse area); authorised admin | Server operations for publish/edit/cancel/extend/expire |
| Bids/counteroffers | BR-007 viewers only | Server operations |
| Bookings | Parties; authorised admin | Server transitions only |
| Chats/messages/media | Participants; authorised admin for moderation/dispute | Participants within room state/block rules |
| Wallet/ledger/commission/payments | Owning professional; authorised admin | Server operations only; append-only ledger |
| Reviews | Public non-hidden; author/moderation for hidden | Server-validated creation; admin moderation |
| Notifications/device tokens | Recipient only | Server-created; recipient read-state only |
| Support tickets/reports | Owner/reporter; authorised admin | Owner create/reply; admin triage/moderation |
| Settings/presets | Values needed by client, without secrets | Authorised admin server operation |
| Audit/admin secrets/sessions | Authorised admin audit read; secrets/sessions no client access | Server only |

Rules remain defence-in-depth even when server operations are used. Authorisation tests must cover cross-user access, role escalation, unapproved/suspended professionals, admin module/step-up bypass, and direct-write attempts (NFR-SEC-010).

### 11.3 Storage design

[Partial] Current storage rules allow chat media read by any signed-in user who knows the path, signed-in profile/portfolio reads, public branding, and deny everything else. No CNIC/private-evidence path exists.

[Proposed] Separate public assets from private files. CNIC, dispute/support evidence, request attachments, and chat media use owner/participant-bound paths, server-validated type/size, malware scanning where practical, and short-lived authorised retrieval. Unguessable identifiers are not a substitute for authorisation. Profile/portfolio images are public only after approval and only where intended. Upload failure never creates a record claiming success.

### 11.4 Server-side validation checklist

Server operations validate: authenticated identity; email-verified state; role/module; professional approval/suspension; category physical/active; request window and server time; bid ownership and agreed price; single-winner state; booking actor/state; wallet balance and ledger state; Safepay signature/amount/currency/reference; bank-transfer duplicate reference; dispute window; review eligibility/uniqueness; chat participation/block state; file type/size/ownership; maintenance mode; and self-dealing prohibition where detectable.

### 11.5 Abuse, secrets, audit, and release security

- Rate limiting and abuse controls on registration, login, verification, reset, bidding, chat, notifications, support, and payment initiation (NFR-SEC-007). App-attestation/App Check or equivalent is [Proposed] where the selected backend supports it.
- No hardcoded setup-code fallback, fallback database credential, or committed secret. Existing repository hygiene issues in orphaned stacks are removed with those stacks and any exposed credentials are rotated by the owner; values are not reproduced here.
- Audit log is server-written, append-only, searchable by actor/action/target/date, and retained for the owner-approved period. Client-created audit entries are rejected.
- Logs/analytics exclude passwords, codes, tokens, CNIC data, exact addresses, chat content, and payment secrets (NFR-PRI-007).
- Release builds use owner-controlled signing; debug signing is release-blocking (NFR-SEC-008). Dependency vulnerabilities are reviewed at least monthly; exploitable Critical/High findings block release unless owner risk-accepts.
- Retention, deletion/anonymisation, export, and legal review follow OD-09. Design hooks are lifecycle jobs and anonymisation that preserve wallet/commission/booking/dispute/audit accountability without retaining unnecessary personal data.

---

## 12. Error handling, notifications, and integrations

### 12.1 Error handling

[Partial] Honest live/empty/demo states and connection banners exist, but failed request/chat writes can silently become demo data and some failures display as zero/empty.

[Proposed] Typed failures (§3.5) are returned by services and mapped to plain-language UI messages with retry or next action. Money/state operations distinguish confirmed, rejected, conflict, and pending-reconciliation outcomes. A provider timeout after a payment attempt is pending verification, not success or automatic failure. Demo data is labelled, isolated, and never substituted for live data (BR-024).

### 12.2 Notifications architecture

[Partial] In-app Firestore notifications and announcement fan-out exist, but notifications can be client-created to arbitrary recipients, announcement delivery is capped, preferences are decorative, and push is absent despite a messaging dependency and a server function that expects device tokens the app never registers.

[Proposed] Server-side notification dispatcher creates in-app records and sends push/email according to event type and stored preferences. Device tokens are registered, refreshed, invalidated on sign-out, and cleaned when invalid. Events cover bid, counteroffer, selection, booking acceptance/decline/progress/completion, chat, dispute, wallet/commission/insufficient balance, verification, support, and announcements, without leaking sensitive content in push payloads. Deep links authorise the target before opening it. Announcement fan-out is paginated/queued without silent caps and records delivery outcomes. Mandatory notification categories remain subject to SRS open sub-decisions; preferences must govern actual sending.


```mermaid
sequenceDiagram
    participant Event as Server event (bid, booking, chat, dispute, wallet)
    participant Disp as Notification dispatcher (server)
    participant DB as In-app notification records
    participant FCM as Firebase Cloud Messaging
    participant Email as Email provider (SMTP/API)
    actor User

    Event->>Disp: Create notification intent with recipient and deep link
    Disp->>Disp: Check preferences, mandatory category, sensitive-content rules
    Disp->>DB: Write in-app notification (server-created only)
    Disp->>FCM: Push to registered device tokens
    FCM-->>User: Push alert without sensitive payload
    alt Account/transaction email required
        Disp->>Email: Send verification, reset, or approved account email
        Email-->>User: Email from owner domain (SPF/DKIM/DMARC)
    end
    User->>DB: Open notification; deep link authorised before display
    Disp->>Disp: Record delivery outcome; clean invalid tokens
```

Current state: in-app notifications exist; FCM token registration/delivery and preference enforcement do not, and account email is split between Firebase action emails and the custom Brevo-backed code service (§17.3, §17.7).

### 12.3 External integrations

| Integration | Purpose | Status |
|---|---|---|
| Identity/email verification | Registration, verification, reset, account email | [Partial] custom code service and phone paths to replace/migrate |
| Transactional backend/database/storage | Marketplace data, server logic, private files, jobs | [Partial] current Firebase evidence; owner-managed target |
| Email delivery | Verification, reset, important account/transaction email with SPF/DKIM/DMARC | [Partial] |
| Maps/geocoding/routing | Discovery, pin selection, distance, route guidance | [Partial] |
| Push notifications | Bid/booking/chat/dispute/wallet alerts | [Proposed] |
| Safepay | Hosted card checkout and signed webhook for wallet top-ups only | [Proposed] |
| Bank transfer | Manual top-up proof and admin verification against owner records | [Proposed] |
| File storage | CNIC, attachments, chat media, profile/portfolio, evidence | [Partial] |
| Support channels | In-app tickets as primary record; approved help content | [Partial] |

All integrations use timeouts, safe idempotent retry, error mapping, monitoring, and no false success. Webhooks are signature-authenticated and replay-protected. No payment provider other than Safepay is introduced for wallet funding. The complete service-by-service inventory, status, cost, and configuration analysis is in §17; final stack/account/key/cost recommendations are in §18.

---

## 13. Deployment and environment configuration

### 13.1 Current state

| Area | Evidence | Status |
|---|---|---|
| Android build | Public/admin flavours, compile SDK 36, Java/Kotlin 17, min/target SDK not pinned, same application ID for flavours, release signed with debug key | [Partial] not release-ready |
| iOS | Deployment target 15.0, placeholder-style bundle identifier, no Firebase config file, missing usage descriptions, no admin scheme/icons | [Partial] scaffold only |
| Web/desktop | Flutter web scaffold, compiled `web-app/` artefact, stock desktop runners | [Partial] not product release targets |
| Backend config | No pinned deploy target in repo; functions and rules present; deployed state unverified | [Partial] Requires Verification |
| CI/CD | No `.github/` workflows found | [Proposed] |
| Scripts/docs | Windows setup scripts, Firestore seed script, security/testing/build docs | [Partial] manual process |
| Secrets/config | Environment examples exist for backend stacks; web Firebase options hardcoded in source; no owner environment separation evidenced | [Partial] |

### 13.2 Target environments

[Proposed] Development, staging, and production are separate owner-managed environments:

- Separate identity, database, storage, server logic, scheduled jobs, email domain/sender, maps/push configuration, Safepay sandbox/production, bank-verification procedure, and secrets.
- Build-time configuration selects environment and flavour (`public`/`admin`); gallery/demo code is excluded from production. Runtime secrets are never embedded in the client. Public client identifiers are restricted where the provider supports it.
- Database rules, indexes, functions/server operations, storage rules, and scheduled jobs are version-controlled and deployed through reviewed pipelines, not manual console edits.
- Seed/reference data (physical categories, bid presets including 24-hour default, platform settings including initial 5% commission) is applied by idempotent, audited setup per environment.
- Production migration/cutover from the existing backend is rehearsed in staging, including identity migration from phone-created accounts, data validation, rollback plan, and owner approval (OD-12).


```mermaid
flowchart LR
    Dev[Developer] --> GH[GitHub tcintern-007/Hunar]
    GH --> CI[CI - analyse, unit/widget, rules, integration smoke]
    CI -->|Approved release commit| Build[Signed Android/iOS builds - public and admin flavours]
    Build --> Play[Google Play - owner account]
    Build --> Apple[App Store / TestFlight - owner account]
    CI -->|Reviewed deploy| Staging[Staging backend - owner Firebase project]
    CI -->|Owner-approved deploy| Prod[Production backend - owner Firebase project]
    Staging --> StgSvc[Auth, Firestore, Storage, Functions, FCM, email, Safepay sandbox]
    Prod --> ProdSvc[Auth, Firestore, Storage, Functions, FCM, email, Safepay live]
    Prod --> Monitor[Crashlytics, logs, budget and quota alerts]
    Prod --> Backup[Encrypted backups - restore tested]
```

Current state: no CI workflows, release build is debug-signed, iOS is scaffold-grade, and backend deployment state is Requires Verification (§17.8).

### 13.3 Release process

[Proposed] A release candidate is built from a recorded commit, passes §14 gates, is signed with owner-controlled keys, and is distributed through owner store accounts. Admin and public builds have distinct identities/permissions as required by store policy and OD-15. Release notes record SRS/SDA version, backend/rules version, migrations, and known limitations. Rollback covers client release, server operations, rules, and configuration; money/ledger changes are forward-corrected with new entries, never by rewriting history. Backups are encrypted and access-controlled, with restore tests at least quarterly and owner-confirmed RPO/RTO targets (NFR-DATA-003). No deployment is performed by this document.

---

## 14. Testing architecture

### 14.1 Current state

[Partial] Static audit count: 262 Dart test cases across 23 test files and 37 JS cases, including unit/widget/golden tests, pure-logic tests for routing/journey/chat/branding, and backend/TOTP/OTP tests in sibling stacks. There are 32 golden PNGs and 104 committed golden-failure PNGs. There is no `integration_test/` suite, no security-rules test suite, and no CI. Analysis, tests, and build were not run for the baseline, so pass/fail is **Requires Verification**.

### 14.2 Target test layers

| Layer | Coverage | Status |
|---|---|---|
| Static analysis | Dart analysis with project lints; backend lint/type checks; no excluded product code | [Partial] |
| Unit tests | Domain rules: eligibility, bid window/extension, counteroffer consent, commission calculation/rounding, state transitions, chat identity, routing guards, formatting/validation | [Partial] |
| Widget tests | Existing screens preserved; loading/empty/error/retry, role homes, forms, booking/bid/chat/wallet/dispute flows with fake services | [Partial] |
| Golden tests | Approved screens at agreed sizes/font scaling; failure artefacts not committed | [Partial] |
| Backend/rules tests | Authorisation matrix, cross-user access, unapproved/suspended, admin module/step-up, public/private data, storage paths, notification creation | [Proposed] |
| Transaction/concurrency tests | Parallel winner selection, accept/decline race, duplicate completion, duplicate webhook/bank reference, insufficient/exact balance, review uniqueness | [Proposed] |
| Integration tests | Registration/email verification, CNIC approval, request→bid→selection→acceptance→completion→dispute/review, wallet top-up sandbox, bank verification, chat, tracking session, support ticket | [Proposed] |
| Provider sandbox tests | Safepay hosted checkout/webhook signature/replay/mismatch, email delivery, push token lifecycle, maps/routing failure modes | [Proposed] |
| Release verification | Owner-signed build, flavour exclusion of admin/gallery/demo, permission prompts, device matrix, backup-restore drill | [Proposed] |

Test data is synthetic and isolated per environment. Tests must not use production personal data, CNIC documents, bank details, or live payment instruments. CI runs analysis, unit/widget, backend/rules, and integration smoke tests on every main-branch change and records the commit identifier (NFR-MAIN-002). Production acceptance requires no open Critical/High SRS gaps and evidence mapped to SRS §8.

---

## 15. Architecture gaps and evolution plan

### 15.1 Gap-to-architecture mapping

| Priority | SRS gap | Architectural change required | Component |
|---|---|---|---|
| Critical | GAP-01 admin second factor fail-open/bypass | Fail-closed server step-up; remove direct-write fallback; encrypted secrets | Identity, admin operations, rules |
| Critical | GAP-02 booking/review client-asserted integrity | Server-created bookings/reviews, transition validation, unique review key, server aggregates | Booking/review operations, database |
| Critical | GAP-03 email verification forgeable/unlimited | Authoritative server verification, attempt/rate limits, server-owned flags | Identity, account operations |
| Critical | GAP-13 wallet absent | Wallet, append-only ledger, bank-transfer verification, balance gate | Wallet service, database |
| Critical | GAP-14 Safepay absent | Hosted checkout, signed idempotent webhook, reconciliation | Payment integration, server operations |
| Critical | GAP-15 commission absent | Global rate, reserve/deduct/release transactions, records/reporting | Commission service, ledger |
| Critical | GAP-24 debug signing/iOS/CI | Owner signing, platform configuration, CI release gates | Build/release pipeline |
| High | GAP-04 phone/SMS paths | Remove phone auth/verification; migrate accounts to verified email | Identity, auth UI flow |
| High | GAP-05 CNIC flow absent | Private document upload/review/access audit | Storage, verification module |
| High | GAP-06 non-physical/hardcoded categories | Live physical-only admin categories, multi-skill selection, migration | Categories, professional module |
| High | GAP-07 bid timing/presets/extension | Server publication/expiry, presets, countdown, one extension, jobs | Request/bid operations, scheduler |
| High | GAP-08 counteroffer/single winner | Professional consent, atomic selection, losing-bid closure | Bid/booking transaction |
| High | GAP-09 booking history Done | Authoritative booking status mirrored to request/history | Booking read models |
| High | GAP-10 silent demo substitution | Typed failures, retry, demo isolation/exclusion | Client services, error handling |
| High | GAP-11 location/document exposure | Public/private split, coarse discovery, exact-address gate | Database, storage, maps |
| High | GAP-12 live tracking absent | Consented tracking session, stream, stop/retention, routing | Maps/location service |
| High | GAP-16 disputes absent | Immediate completion transition, 12h window, evidence, admin decision, commission hold | Booking/dispute operations |
| High | GAP-17 push absent | Token registry, dispatcher, preferences, deep links | Notification service |
| High | GAP-18 support/maintenance write-only | Ticket lifecycle; server-enforced maintenance mode | Support, platform config |
| High | GAP-21 chat media/moderation | Participant-checked media, block enforcement, moderation | Chat, storage |
| High | GAP-23 presets/commission config absent | Admin configuration with audit and prospective effect | Platform configuration |
| High | GAP-25 tests unrun/no rules tests | CI, rules/integration/concurrency suites, golden hygiene | Testing architecture |
| High | GAP-27 backend ownership/migration | Owner-managed environments, migration/cutover rehearsal | Backend/deployment |
| Medium | GAP-19 session/suspension/password/deletion | Session-aware routing, suspension gate, change password, deletion cascade | Identity/account |
| Medium | GAP-20 filters/attachments/portfolio/hours | Search/read-model improvements, private attachments, portfolio, availability model | Customer/request/professional |
| Medium | GAP-22 audit/analytics/export | Server audit, aggregation/pagination, export | Admin/reporting |
| Medium | GAP-26 prototype/legacy duplication | Archive/remove non-product trees; one product tree | Repository structure |
| Medium | GAP-28 rating aggregates | Server-maintained aggregates and moderation integrity | Review service |

### 15.2 Phased evolution without UI redesign

1. **Trust and safety:** server-authoritative identity/verification, admin step-up, authorisation/rules tests, public/private data split, chat media privacy, remove phone verification and demo substitution.
2. **Money module:** wallet ledger, Safepay sandbox, bank-transfer verification, global commission reserve/deduct/release, reconciliation and concurrency tests.
3. **Core journey correctness:** CNIC approval, physical live categories, bid presets/expiry/extension, counteroffer consent, atomic winner, awaiting-acceptance booking, accurate history, completion/disputes/reviews.
4. **Operations:** push notifications, support tickets, maintenance enforcement, live tracking/routing, reports/audit/export, search/attachments/portfolio improvements.
5. **Release readiness:** owner backend migration, environment separation, CI, owner signing, platform testing, prototype/legacy cleanup, backup-restore and incident readiness.

Each phase keeps existing screens and visual identity, replacing direct writes and demo paths behind the same UI. A phase is complete only with tests and evidence against the related SRS acceptance criteria.

### 15.3 Risks, assumptions, and blocked design points

- OD-01 withdrawals, OD-02 cancellation/no-show, OD-03 dispute commission reversal, OD-05 commission-base extras, and OD-17 decline/timeout block final money/booking policy design.
- OD-04 geography/radius, OD-08 tracking retention, OD-07 chat media retention, and OD-09 data retention block final location/media/lifecycle configuration.
- OD-11 Safepay/bank production setup and OD-12 owner backend/migration block production payment and deployment design.
- OD-10 admin granularity, OD-13 support/dispute operations, OD-14 languages, OD-15 store/signing/minimum OS, OD-16 dual-role model, OD-18 fees, OD-19 guest scope, and OD-20 calling remain owner decisions.
- Existing deployed backend state, data quality, account ownership, and migration feasibility are Requires Verification. No production claim is made from repository evidence alone.

---

## 16. Traceability

| SRS area | SDA section/component | Status summary |
|---|---|---|
| §1 Scope, roles, modules | §1, §4, §7 | [Partial] |
| FR-AUTH-001–010 | §6, §7, §11 | [Partial] |
| FR-CUST-001–008 | §4, §8, §10 | [Partial] |
| FR-PROF-001–008 | §4, §8, §9.1 | [Partial] |
| FR-VERIF-001–007 | §7, §8, §9.1, §11 | [Partial] |
| FR-CAT-001–006 | §4, §8, §9.2 | [Partial] |
| FR-REQ-001–008 | §8, §9.2 | [Partial] |
| FR-BID-001–010 | §8, §9.2 | [Partial] |
| FR-BOOK-001–008 | §8, §9.2, §9.5 | [Partial] |
| FR-CHAT-001–007 | §8, §9.3, §11 | [Partial] |
| FR-MAP-001–008 | §10, §11 | [Partial] |
| FR-WALLET-001–007 | §8, §9.4, §9.5 | [Proposed] |
| FR-SAFEPAY-001–006 | §9.4, §12.3 | [Proposed] |
| FR-COMM-001–007 | §8, §9.5 | [Proposed] |
| FR-DISP-001–007 | §8, §9.6 | [Partial] completion; disputes [Proposed] |
| FR-REV-001–006 | §8, §9.6, §11 | [Partial] |
| FR-NOTIF-001–006 | §12.2 | [Partial] in-app; push [Proposed] |
| FR-ADMIN-001–010 | §6.3, §7, §11 | [Partial] |
| FR-REPORT-001–006 | §8, §11, §15 | [Partial] |
| FR-SUPPORT-001–006 | §4, §8, §12 | [Partial] |
| FR-CONFIG-001–006 | §8, §13, §15 | [Partial] |
| NFR-SEC/PRI | §6, §7, §10, §11 | [Partial] |
| NFR-PERF/REL | §2, §3, §9, §12 | [Partial] |
| NFR-USE/ACC/COMP | §3, §13, §14 | [Partial] |
| NFR-MAIN/DATA/AUD | §3, §5, §8, §13, §14 | [Partial] |
| BR-001–028 | §1.3, §7–§11 | [Partial] |
| EI-01–11 | §5, §10, §12.3 | [Partial] |
| UC-01–14 | §6, §9 | [Partial] |
| §8 Acceptance criteria | §14, §15 | [Proposed] evidence gates |
| GAP-01–28, OD-01–20 | §15 | Mapped; open decisions unresolved |
| EI-01–11 service selection, accounts, keys, costs | §17, §18 | [Partial] decision table; owner approvals listed in §18.8 |
| Provider pricing/policy evidence | §17, §19 | Official sources accessed 2026-12-14; re-verify before signup/billing |

### 16.1 Consistency check

- Email verification only; phone/SMS verification appears only as current non-conforming behaviour to remove.
- Physical services only; digital freelancing is out of scope.
- Customers pay professionals directly; no architecture component collects, holds, or escrows service payments.
- One global commission, initially 5%; no per-category commission.
- Wallet funding only through Safepay card payment or administrator-verified bank transfer; no additional payment provider.
- Immediate completion with a 12-hour dispute window; no automatic 24-hour completion.
- Withdrawals remain unresolved and are not designed as an offered feature.
- Existing Firebase/configuration is current implementation evidence only; production architecture is owner-managed and credential-free in this document.
- Proposed components are labelled [Proposed] and are not claimed as implemented.

---

## 17. Technology and service inventory

This section inventories every technology, platform, API, third-party service, and tool needed to build, test, and operate Hunar under SRS v1.1. It is based on static inspection of `pubspec.yaml`/`pubspec.lock`, `lib/`, `functions/`, `otp-backend/`, `firebase.json`, rules/indexes, Android/iOS configuration, and the audit. A package or code path existing does **not** prove the service is configured or deployed; deployed/runtime state is **Requires Verification** unless stated otherwise. Prices are provider-published figures accessed 2026-12-14 from official sources (§19), in USD unless stated, excluding taxes unless stated, and must be re-verified before signup or billing activation. No prices, credentials, or configuration values are invented; where a figure is not publicly listed it is marked quote/onboarding or Requires Verification.

### 17.1 Service decision table

| Service/Technology | Purpose | Current Status | Required? | Free/Paid | Configuration Needed | Decision |
|---|---|---|---|---|---|---|
| Flutter / Dart SDK | Cross-platform mobile app | Partially implemented | Yes | Free | Pin Flutter/Dart versions; CI toolchain | Retain; pin versions, verify build |
| Riverpod (`flutter_riverpod`) | State management | Partially implemented | Yes | Free | None; remove demo `ChangeNotifier` from production | Retain as single state mechanism |
| go_router | Navigation/routing | Partially implemented | Yes | Free | Typed arguments, session/eligibility guards | Retain; preserve routes/UI |
| Other pub dependencies (intl, flutter_svg, image/file pickers, record/audioplayers, shared_preferences, http, url_launcher, pinput, cupertino_icons) | Localisation, media, storage, links, code entry UI | Partially implemented | Yes, as used | Free | Dependency audit; remove unused | Retain needed packages only |
| Firebase Authentication (email/password) | Registration, login, sessions | Partially implemented | Yes | Free | Owner project; enable email/password; authorised domains | Retain under owner project |
| Email verification (Firebase action link) | Verify customer/professional email | Partially implemented | Yes | Free | Custom domain/sender; templates; server-authoritative verified state | Primary verification path; email only |
| Custom email-code service (`otp-backend/` + Brevo) | 6-digit email code verification | Partially implemented | No | Free/Paid | `BREVO_API_KEY`, sender, `OTP_SIGNING_SECRET`, `OTP_BACKEND_URL`; attempt limits | Consolidate into server logic or harden; do not keep two verification authorities |
| Google Sign-In / Continue with Google | Optional social login | Not implemented | No | Free | OAuth clients, Android SHA-1, iOS URL scheme, `google_sign_in` plugin | **Requires owner decision** — not approved in SRS v1.1; do not implement without approval |
| Password reset / account security | Reset, change password, session revocation, admin second factor | Partially implemented | Yes | Free | Action-email domain; re-authentication; fail-closed admin TOTP | Complete; admin second factor server-enforced |
| SMTP / transactional email provider (Brevo current; Resend/SES/SendGrid alternatives) | Verification, reset, account/transaction email | Partially implemented | Yes | Free/Paid | Owner domain, SPF/DKIM/DMARC, API key/SMTP credentials server-side | Owner selects vendor (§17.3); Brevo continuity vs Resend simplicity |
| Firebase project (owner-managed) | Backend identity/data/storage/functions/push | Implemented but not configured | Yes | Free/Paid | Own dev/staging/prod projects; register Android/iOS apps; replace config | Create owner projects; friend's project must not remain production |
| Cloud Functions (2nd gen, Node 20, TypeScript) | Server-authoritative operations, triggers, jobs, webhooks | Partially implemented | Yes | Paid | Blaze billing; region; secrets; scheduled jobs | DEFERRED — SPARK LIMITATION; prohibited in pilot (Blaze not approved) |
| Cloud Firestore (Standard edition) | Marketplace database | Partially implemented | Yes | Free/Paid | Owner database, rules, indexes, backups | Retain; public/private split; region decision |
| Firebase Storage | CNIC, chat media, attachments, evidence, images | Partially implemented | Yes | Paid | Blaze; private paths; storage rules; lifecycle | DEFERRED — SPARK LIMITATION; prohibited in pilot (Blaze not approved) |
| Firebase App Check | App attestation / abuse prevention | Not implemented | Yes | Free | Play Integrity (Android), App Attest/DeviceCheck (iOS), enforce per service | Add before production enforcement |
| Firebase Hosting | Optional web pages (privacy, help, admin web if approved) | Not implemented | No | Free/Paid | Custom domain/SSL if used | Only if a web surface is approved; not required for mobile app |
| Environment variables, secrets, configuration management | Per-environment config without committed secrets | Partially implemented | Yes | Free | `.env.example` names only; server secret store; dart-defines for non-secret flags | Formalise; rotate any exposed values |
| Safepay (hosted checkout) | Professional wallet top-ups by debit/credit card only | Not implemented | Yes | Paid | Merchant account/KYC, sandbox + live API/secret/webhook keys, webhook endpoint | Approved provider; fees §17.5; OD-11 |
| Admin-verified bank transfers | Wallet top-ups by bank transfer | Not implemented | Yes | Free | Owner bank account/IBAN procedure, proof upload, admin verification queue | Implement; bank charges/settlement Requires Verification |
| Wallet and commission processing | Ledger, reserve/deduct/release, balance gate | Not implemented | Yes | Free | Server transactions, idempotency, reconciliation reports | Build as server module; no external provider |
| Payment webhooks / server verification | Safepay confirmation, exactly-once credit | Not implemented | Yes | Free | Public HTTPS endpoint, shared secret, signature verification, replay store | Mandatory; redirect return never credits |
| Payout / withdrawal provider | Professional withdrawals | Requires owner decision | No | Paid | Provider, KYC, fees, limits, tax — all undecided | **Undecided (OD-01)**; do not select or promise |
| Map display (`flutter_map` + OpenStreetMap tiles) | Discovery, picker, tracking map | Demo/placeholder only | Yes | Free/Paid | Production tile provider or self-hosting; attribution; cache/User-Agent policy | Public OSM tiles are not a production guarantee (§17.6) |
| Esri World Imagery satellite tiles | Satellite layer | Demo/placeholder only | No | Requires Verification | Confirm Esri terms, account/key, attribution | Do not claim free production use until verified |
| Place search (public Nominatim) | Address suggestions | Demo/placeholder only | Yes | Free/Paid | Commercial geocoder or self-hosted Nominatim; caching/proxy | Public Nominatim forbids client autocomplete; replace for production |
| Geocoding / reverse geocoding | Address ↔ coordinates | Partially implemented | Yes | Free/Paid | Provider key, quotas, storage terms for results | Select with maps decision |
| Device location (`geolocator`, `geocoding`) | GPS position, permission, distance | Partially implemented | Yes | Free | Android/iOS permission strings; consent UX | Retain; manual fallback |
| Live tracking | Consented active-service position stream | Demo/placeholder only | Yes | Free/Paid | Tracking session service, update cadence, retention (OD-08) | Build; static pin is not live tracking |
| Route guidance | Directions to exact address after acceptance | Not implemented | Yes | Free/Paid | Routing provider/API key, quotas | Select with maps decision |
| Google Maps Platform (alternative) | Maps SDK, Places, Geocoding, Routes | Requires owner decision | No | Paid | Google Cloud billing, restricted API keys, quotas/alerts | Alternative A (§17.6); mobile SDK loads no-cost, APIs capped |
| Mapbox (alternative) | Mobile maps, geocoding, directions | Requires owner decision | No | Paid | Access tokens, usage alerts; permanent-geocoding terms | Alternative B (§17.6); preserves tile-based UI approach |
| Firebase Cloud Messaging (FCM) | Push notifications | Implemented but not configured | Yes | Free | Token registration code, APNs key for iOS, notification channels | Complete; dependency declared but unused today |
| In-app notifications | Notification centre, announcements | Partially implemented | Yes | Free | Server-created records, preferences, pagination | Complete with dispatcher |
| Email notifications | Account/transaction email | Partially implemented | Yes | Free/Paid | Same provider/domain as transactional email | Through selected email provider |
| Chat / real-time messaging (Firestore) | Per-bid customer–professional chat | Partially implemented | Yes | Free/Paid | Participant rules, private media, block enforcement | Retain Firestore chat; no separate chat vendor needed |
| Image/document upload and storage | Profile, portfolio, attachments, evidence | Partially implemented | Yes | Paid | Private buckets/paths, type/size validation, scanning where practical | Complete private design |
| CNIC/document verification | Professional identity approval | Not implemented | Yes | Free | Private upload, admin review queue, access audit | Manual admin review; no e-KYC vendor approved |
| Logging, monitoring, error reporting (Crashlytics) | Crash/error visibility, alerts | Not implemented | Yes | Free | Crashlytics SDK, release symbols, alert routing | Add Crashlytics as default |
| Sentry (alternative monitoring) | Errors/tracing beyond crashes | Requires owner decision | No | Free/Paid | DSN, release tracking, data-scrubbing | Optional; only if team needs tracing |
| Backups and restore | Database/storage recovery | Not implemented | Yes | Paid | Scheduled backups/PITR, encrypted storage, restore drills | Configure; RPO/RTO owner-confirmed |
| Security, rate limiting, abuse prevention | Auth/bid/chat/payment abuse controls | Partially implemented | Yes | Free/Paid | App Check, server rate limits, quotas, budget alerts | Complete before launch |
| Android build and release | Signed Play release, flavours | Partially implemented | Yes | Paid | Owner keystore, Play Console, SHA fingerprints | Fix debug signing; same application ID issue reviewed |
| iOS build and release | Signed App Store/TestFlight release | Partially implemented | Yes, if iOS launch approved | Paid | Apple Developer Program, bundle ID, APNs, Firebase iOS config, usage strings | Scaffold only today; OD-15 |
| CI/CD and GitHub | Analyse/test/build/deploy pipelines | Not implemented | Yes | Free/Paid | GitHub Actions workflows, protected branches, deploy credentials | Add; public-repo standard runners no-cost |
| Domain and DNS | Email domain, privacy/help pages, webhook/support identity | Not implemented | Yes | Paid | Registrar, DNS, SPF/DKIM/DMARC, custom email domain | Register owner domain; price Requires Verification |
| App-store accounts | Play Console, App Store Connect | Not implemented | Yes | Paid | Owner identity/organisation verification, payment method | Create under owner; fees §17.8 |
| Signing keys and certificates | Android keystore, Apple certificates/profiles, APNs key | Partially implemented | Yes | Free | Secure backup, rotation, CI secret storage | Owner-controlled; never committed |
| Vercel hosting (`otp-backend/`) | Current email-code serverless endpoints | Implemented but not configured | No | Free/Paid | Project, env vars, domain; commercial-use eligibility | Prefer consolidation into Cloud Functions; verify before production use |
| Legacy NestJS/PostgreSQL backend (`backend/`) | Orphaned API | Partially implemented | No | Paid | None | Archive/remove; not used by Flutter app |
| Legacy Next.js admin (`admin/`) + compiled `web-app/` | Orphaned admin/web artefacts | Partially implemented | No | Paid | None | Archive/remove; in-app admin is product surface |

Status tally: Already implemented and configured 0 (no service's deployed configuration could be verified statically, and production ownership is not yet the owner's); Implemented but not configured 3; Partially implemented 25; Demo/placeholder only 4; Not implemented 14; Requires owner decision 4. Total 50 rows.

### 17.2 Client technology

Flutter/Dart, Riverpod, and go_router are retained: they are already the app's structure, are free/open-source, and preserve UI/UX. The production work is internal — pin SDK versions, remove demo state from production, type route arguments, and move trust-critical writes behind services (§3). Supporting packages (media pickers, audio, SVG, preferences, HTTP) need only dependency hygiene: audit versions, remove unused packages, and review monthly for exploitable vulnerabilities (NFR-SEC-008). No new client framework, state library, or navigation redesign is recommended.

### 17.3 Authentication, Google Sign-In, and email

**Why needed.** Email-verified identity is the gate for publishing, bidding, chatting, and transacting (FR-AUTH-003). Firebase Authentication email/password with built-in verification/reset action emails is a no-cost product on both Spark and Blaze; no separate per-email charge for action emails is listed, and custom `From`/action-link domains are supported via DNS TXT/CNAME records [R1][R2][R9][R10]. If the project uses Identity Platform features, MAU pricing applies above 50,000 MAU (Tier 1 email/social: $0.0055/MAU/month at 50k–100k, declining thereafter); exactly when plain Firebase Auth becomes MAU-billable and any action-email sending quota are **Requires Verification** before budgeting [R3]. Built-in templates have limited customisation; full branding/localisation control requires generating action links server-side and sending through an owner email provider [R9].

**Current state.** Three overlapping paths exist: Firebase verification link, a custom email-code service (`otp-backend/`, Brevo API sender, Vercel-shaped deployment, `BREVO_API_KEY`/`BREVO_SENDER_EMAIL`/`BREVO_SENDER_NAME`/`OTP_SIGNING_SECRET` names in `.env.example`), and non-conforming phone sign-in. Verification authority is split and forgeable (GAP-03/GAP-04). Target: one authoritative server-side verified state (§6), phone paths removed, and either Firebase action emails or one transactional provider — not two competing verification systems.

**Email provider options** (official pricing accessed 2026-12-14):

| Option | Free tier | Entry paid | Configuration | Assessment |
|---|---|---|---|---|
| Firebase built-in action emails | No-cost product; no per-email SKU listed | Identity Platform MAU above 50k if applicable | Custom domain DNS; console templates | Simplest for verification/reset only; limited templates; quota Requires Verification |
| Brevo (current code) | 300 emails/day, transactional API/SMTP included, no card | Starter from $9/month from 5,000 emails/month, excl. taxes | Domain authentication (SPF/DKIM/DMARC), API key server-side | Continuity with existing code; generous daily free cap; branding/support limits on free plan |
| Resend | 3,000 emails/month, 100/day cap, 3 domains | Pro $20/month for 50,000, overage $0.90/1,000 | DKIM/SPF DNS records; DMARC recommended | Developer-friendly; daily cap makes free tier pilot-only |
| Amazon SES | No SES-specific free tier for new customers from 2026-07-21; possible AWS credits | Essentials $0.16/1,000 (first 10M/month); à-la-carte rate Requires Verification | AWS account, verified domain/Easy DKIM, sandbox exit/production access request per region | Cheapest at volume; most operational complexity |
| Twilio SendGrid | 60-day trial, 100 emails/day; permanent free plan retired | Essentials from $19.95/month | Domain authentication, account vetting | Mature, but no permanent free tier; not recommended as first choice |

Sources: Brevo [R11], Resend [R12][R13], SES [R14][R15], SendGrid [R16][R17]. Recommendation in §18.1. Whichever provider is chosen: owner domain, SPF/DKIM/DMARC before launch, API key/SMTP credentials server-side only, bounce/complaint handling, delivery monitoring, and rate limits on verification/reset sending.

**Google Sign-In.** Not implemented and **not approved in SRS v1.1** (social login was audited as not implemented; no SRS requirement approves it). It is therefore **Requires owner decision**, not a committed feature. If the owner later approves it: it is a social sign-in method under Firebase Auth (no-cost product; Identity Platform Tier 1 MAU pricing if applicable), needs the `google_sign_in` plugin, Google provider enabled, Android SHA-1 fingerprints registered (debug, release, Play), refreshed `google-services.json`, and on iOS the `REVERSED_CLIENT_ID` URL scheme from `GoogleService-Info.plist` [R4][R5]. Account linking with existing email/password accounts, duplicate-account handling, and whether Google-verified email satisfies FR-AUTH-003 would need SRS amendment before implementation. No billing activation is needed for Google Sign-In itself.

### 17.4 Backend and cloud

[Prohibited/historical v1.1 — superseded by v1.2 Spark pilot] **Firebase plan reality.** Spark is no-cost with no payment method; Blaze is pay-as-you-go with a linked Cloud Billing account and includes the same no-cost quotas. Cloud Functions and Cloud Storage for Firebase **require Blaze**; FCM, App Check, Crashlytics, and most Authentication options are no-cost on either plan; Hosting is available on Spark with quotas [R1][R2][R6]. Because SRS v1.1 requires server-authoritative operations, private document storage, scheduled jobs, and webhooks, production on Firebase means an owner Blaze project with budget alerts and quota monitoring. Budget alerts notify; they do not by themselves stop spend, so alerts plus App Check, rate limits, and rules are the cost-control design.

**Unit prices beyond free quota** (official, accessed 2026-12-14; region-dependent): Firestore Standard — 1 GiB stored, 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day, 10 GiB/month egress free; then reads $0.03/100,000, writes $0.09/100,000, deletes $0.01/100,000 (us-central1) [R7]. Cloud Functions — 2M invocations/month free, then $0.40/million, plus compute/network/build meters [R1]; the code uses 2nd-gen functions (`firebase-functions/v2`), which run on Cloud Run pricing (180,000 vCPU-seconds, 360,000 GiB-seconds, 2M requests free monthly) — confirm generation accounting at deploy time [R8]. Storage — Blaze required; default-bucket no-cost quotas apply only in selected US regions, otherwise Cloud Storage rates (about $0.020/GB-month single-region Standard plus operations/egress) [R1][R6]. Hosting — 10 GB storage and 360 MB/day transfer free, then $0.026/GB stored and $0.15/GB transferred [R1]. App Check — no-cost subject to attestation quotas (Play Integrity standard tier 10,000 calls/day; reCAPTCHA Enterprise where used has its own assessment pricing) [R1]. FCM and Crashlytics (mobile) — no-cost [R1].

**Illustrative arithmetic only** (not a quote): Firestore at 100,000 reads/day and 40,000 writes/day for 30 days exceeds free quota by 1.5M reads and 600,000 writes, costing about 1.5 × $0.30 + 0.6 × $0.90 = **$0.99/month** at us-central1 unit prices, before storage/egress. Early Hunar volumes are therefore likely to sit inside or near free quotas; the real cost drivers are chat/media storage and egress, unbounded reads, announcement fan-out, and abuse without App Check/rate limits.

**Ownership and environments.** The existing Android Firebase config is present, iOS config is absent, there is no `lib/firebase_options.dart` or `.firebaserc`, and web options are hardcoded in `lib/main.dart`. None of this may become production configuration. Target: owner-created development, staging, and production Firebase projects (or an owner-selected equivalent backend, OD-12), each with registered Android/iOS apps, replaced config files, Auth email/password enabled, Firestore/Storage rules and indexes deployed from version control, Functions deployed with secrets in server-side secret management, App Check registered, FCM/APNs configured, billing alerts set, and backups configured. Migration/cutover from the friend's project — including identity migration for phone-created accounts — is rehearsed in staging before production reliance (GAP-27). No migration is performed by this document.

**Alternative cloud.** A self-managed API/database (for example the orphaned NestJS/PostgreSQL stack) is not recommended: it is unused by the Flutter app, would require hosting, database operations, backups, and a second identity system, and adds cost and operational burden without SRS benefit. If Firebase is rejected by the owner, the capability design in §5–§11 still applies to an equivalent owner-selected backend; that selection is OD-12 and needs its own costing.

### 17.5 Payments, wallet, and commission

**Safepay is the only approved card provider** for professional wallet top-ups (BR-017). Customers pay professionals directly for services; Hunar never collects or holds service payments, and wallet funding must never be presented as service payment. Safepay hosted checkout flow: server creates payment tracker/session and authentication token, redirects the professional to Safepay-hosted checkout, and credits only on verified webhook — the browser/app return is informational [R18]. Webhooks are signed (`X-SFPY-SIGNATURE`, HMAC-SHA512 with the endpoint shared secret) and must be verified over the raw payload with replay/idempotency checks [R19]. Sandbox and production are separate accounts/keys; sandbox signup is free and test transactions have no financial impact [R20].

**Fees and onboarding.** Safepay publicly lists standard pricing: domestic cards **2.9% + Rs 30 per successful charge**, international cards **3.2% + Rs 30**, wallets 1.5%, Raast 1%, no setup/monthly fee on the standard plan, disputes Rs 3,000 per dispute; card rates are exclusive of tax [R21][R22]. Only card top-ups are approved for Hunar; wallet/Raast acceptance would need owner approval and SRS change. Illustrative fee arithmetic: a Rs 1,000 domestic-card top-up costs Rs 29 + Rs 30 = **Rs 59** before tax; Rs 5,000 costs Rs 145 + Rs 30 = **Rs 175** before tax. Whether the wallet is credited gross (Hunar absorbs the fee as expense) or net (professional bears it) is an owner decision that must be recorded before implementation; the ledger must record gross, fee, tax, and net separately either way. Production onboarding requires KYC by business type — for sole proprietors/freelancers: CNIC front/back, bank account maintenance certificate (≤3 months old), and FBR NTN certificate; companies/partnerships have additional SECP/deed/director requirements [R23]. Settlement credits the linked bank account net of Safepay charges; the exact standard settlement timeline is **Requires Verification** in the merchant agreement [R24]. Card-scheme coverage beyond Visa/Mastercard tokenization is Requires Verification [R21].

**Bank transfers** are the second approved funding path: professional transfers to the owner bank account, submits amount/reference/proof, and an authorised admin verifies against bank records before exactly-once credit (§9.4). Bank account charges, transfer limits, and proof-retention rules are owner/bank inputs, Requires Verification. **Wallet/commission processing** is Hunar server logic on the ledger (§8–§9): no external provider, but it depends on Blaze Functions/Firestore transactions and reconciliation reporting. **Payouts/withdrawals remain undecided (OD-01)** — no provider is selected, and Safepay Instant Payout pricing must not be treated as an approved withdrawal feature.

### 17.6 Maps and location

**Current state.** Map display uses `flutter_map` with OpenStreetMap raster tiles and an Esri World Imagery satellite layer; place suggestions call the public Nominatim service; device position uses `geolocator`; live tracking is a static snapshot; route guidance is not verified. This is demo-grade for production for policy reasons, not just features:

- Public OSM tile servers are donation-funded, best-effort with no SLA, require visible attribution, a distinct User-Agent, and ≥7-day caching where headers cannot be read; bulk/offline downloading is prohibited and commercial access may be withdrawn [R25].
- Public Nominatim allows an absolute maximum of 1 request/second per application across all users, requires identification/attribution, and **strictly forbids client-side autocomplete** — the current place-suggestions use must be replaced or self-hosted for production [R26].
- Esri World Imagery commercial Flutter-app terms, limits, and key/subscription requirements are **Requires Verification**; do not claim free production use [§19].

**Production options.**

| Option | What changes | Cost shape (official, accessed 2026-12-14) | Trade-off |
|---|---|---|---|
| A. Google Maps Platform | Replace tile layer with Maps SDK; Places/Geocoding/Routes APIs; restricted keys | Maps SDK for Android/iOS unlimited no-cost without map ID; Essentials SKUs 10,000 free events/month each, then e.g. Geocoding/Routes Essentials $5.00/1,000, Autocomplete $2.83/1,000; billing account required for caps [R27][R28] | Best Pakistan place data/routing likely; billing account and key governance required; illustrative 20,000 geocoding + 20,000 routes/month = about $50 + $50 above free caps |
| B. Mapbox | Keep tile-based UI approach with Mapbox SDK/tiles; geocoding/directions APIs | Mobile SDK 25,000 MAU free, then $4.00/1,000 MAU; temporary geocoding 100,000 free then $0.75/1,000; directions 100,000 free then $2.00/1,000; permanent geocoding has no free tier ($5.00/1,000) [R29] | Generous free tiers; stored-address geocoding is billable from first request; Pakistan data quality must be tested |
| C. OSM data via commercial tile host or self-hosting | Keep `flutter_map`; owner tile/geocoding endpoints | Provider quote or server/hosting cost — Requires Verification | Most control; most operational work; attribution still required |

Recommendation and decision gate are in §18.1/§18.8. Whichever provider is chosen: separate restricted API keys per platform (Android package + SHA-1, iOS bundle ID, server IP), API restrictions to only needed APIs, quota/budget alerts, caching within provider terms, coarse discovery locations, exact address only after acceptance, and consent-based live tracking with stop/retention rules (§10, OD-04, OD-08). A Maps Demo Key is prototyping only, never production [R28].

### 17.7 Notifications, chat, and media

FCM is no-cost and is the push transport; the gap is implementation, not licensing: `firebase_messaging` is declared and a server function expects tokens, but the app never registers them. Production requires token registration/refresh/invalidation, Android notification channels and `POST_NOTIFICATIONS` handling, iOS APNs key/capabilities, preference enforcement, deep-link authorisation, and invalid-token cleanup (§12.2). In-app notifications remain the durable record; push payloads carry no sensitive content. Email notifications use the §17.3 provider and owner domain. Chat stays on Firestore participant threads with private media; no separate real-time/chat vendor is needed or approved. Image/document upload uses Firebase Storage private paths with server-validated type/size; CNIC verification is manual admin review of privately stored documents — no automated e-KYC provider is approved or required by SRS v1.1, and introducing one would need owner approval, cost/privacy review, and SRS change.

### 17.8 Operations, release, and tooling

- **Monitoring/logging:** Firebase Crashlytics (mobile) is no-cost and is the default recommendation; add structured server logs, quota/budget alerts, and webhook/job failure alerts without logging secrets, CNIC data, exact addresses, or chat content. Sentry is optional: free Developer plan is 1 user/5,000 errors, Team is $29/month [R30] — only adopt if tracing/team workflow justifies it.
- **Backups:** Firestore backups/PITR/restore have no free usage and require billing [R7]; configure scheduled encrypted backups and quarterly restore tests against owner-confirmed RPO/RTO (NFR-DATA-003). Storage lifecycle/versioning for private documents follows OD-09 retention.
- **CI/CD:** No `.github/workflows` exist. Standard GitHub-hosted runners are free for public repositories; private repositories draw on included monthly compute (GitHub Free $12/month equivalent) with macOS/iOS runners consuming faster [R31]. CI must run analysis, unit/widget, rules, and integration smoke tests (§14); deploy credentials are CI secrets, never committed.
- **Stores/signing:** Google Play Console is a US$25 one-time registration; Apple Developer Program is US$99 per membership year — US$124 first year for both, then US$99/year, excluding taxes/local variation [R32][R33]. Android release is currently debug-signed (release-blocking); iOS lacks Firebase config, usage descriptions, and signing setup. Owner keystore/certificates/APNs key are backed up securely and never committed; Play/App Store accounts are owner identity/organisation accounts (OD-15).
- **Domain/DNS:** An owner domain is required for email authentication (SPF/DKIM/DMARC), Firebase custom action-email domain, privacy/terms/support pages, and professional sender identity. Registrar price is Requires Verification at purchase; DNS itself is configuration, not a service to build.
- **Vercel/legacy hosting:** `otp-backend/vercel.json` shows a Vercel-shaped deployment, but deployed state and Hobby-plan commercial-use eligibility are Requires Verification [R34]. Preferred target is consolidation into Cloud Functions so identity, verification, and audit share one server boundary. Legacy NestJS/Next.js/compiled-web trees are archived/removed, not operated.

---

## 18. Final recommendations and decisions

### 18.1 Recommended technology stack

1. **Client:** Flutter/Dart (pinned), Riverpod, go_router, existing UI/theme/navigation preserved; demo/prototype code excluded from production.
[Prohibited/historical v1.1 — superseded by v1.2 Spark pilot] 2. **Backend:** Owner-managed Firebase — Auth (email/password), Firestore Standard, Storage, Cloud Functions 2nd gen, FCM, App Check, Crashlytics — on **Blaze for staging/production** because Functions and Storage require it, with budget/quota alerts. Alternative equivalent backend only if the owner rejects Firebase under OD-12, with fresh costing; do not revive the orphaned NestJS stack by default.
3. **Email:** Firebase built-in action emails with owner custom domain for verification/reset at launch, **or** one transactional provider for all account email. Between providers: **Brevo** for continuity with existing code and 300 free emails/day, **Resend** for developer experience with a 100/day free cap, **SES** for lowest unit cost at volume with the most setup. Owner selects one; do not run two verification authorities. SendGrid is not recommended first because its permanent free plan was retired.
4. **Google Sign-In:** Defer. Not in SRS v1.1; implement only after owner approval and SRS amendment, including account-linking rules.
5. **Payments:** Safepay hosted checkout for professional wallet card top-ups only, plus admin-verified bank transfers. No other gateway. Withdrawals undecided.
6. **Maps:** Owner decision between Google Maps Platform (recommended if Pakistan place/routing quality and billing governance are acceptable; mobile map loads no-cost, APIs capped) and Mapbox/commercial OSM tiles (recommended if preserving the tile-based UI and avoiding Google billing is preferred, after Pakistan data-quality testing). Public OSM tiles + public Nominatim autocomplete must not launch as the production service.
7. **Notifications/monitoring:** FCM + in-app records + email for account events; Crashlytics + server logs/alerts by default, Sentry only by owner choice.
8. **Delivery:** GitHub Actions CI, owner Play/App Store accounts, owner signing, separate dev/staging/production backends.

### 18.2 Accounts to create (owner-owned)

1. Owner Google account/organisation for Firebase/Google Cloud (dev, staging, production projects; billing account for Blaze/Maps if selected).
2. Safepay sandbox and production merchant accounts (KYC by business type) plus owner bank account for settlement and manual-transfer verification.
3. Transactional email provider account (Brevo/Resend/SES/SendGrid as selected) and owner domain/DNS registrar account.
4. Maps provider account if Google Maps or Mapbox is selected (billing account for Google Maps pay-as-you-go caps).
5. Google Play Console developer account (US$25 one-time) and Apple Developer Program membership (US$99/year) if iOS launch is approved.
6. GitHub account/organisation owning `tcintern-007/Hunar` production access (existing repository; confirm owner control and app installation scope).
7. Optional: Sentry account only if selected; Vercel account only if the email-code service is temporarily retained.

No account is created and no billing is activated by this document.

### 18.3 Services to configure

1. Own Firebase projects per environment: register Android/iOS apps, replace `google-services.json` / add `GoogleService-Info.plist` / generate environment config, remove hardcoded web options and friend-project dependence.
2. Firebase Auth email/password, verification/reset templates, custom action-email domain, authorised domains; remove phone sign-in/verification.
3. Firestore database (region decision), security rules, indexes, public/private data split, scheduled backups/PITR, budget/quota alerts.
4. Storage buckets/paths and rules for CNIC, evidence, attachments, chat media, profile/portfolio; lifecycle/retention per OD-09.
5. Cloud Functions 2nd gen server operations, scheduled jobs, webhook endpoints, secret management, App Check enforcement, FCM + APNs, Crashlytics.
6. Email domain SPF/DKIM/DMARC and selected provider sender/API/SMTP configuration with bounce/complaint handling.
7. Maps provider keys/SDKs or tile/geocoding/routing endpoints with restrictions, quotas, attribution, and caching within terms.
8. Safepay sandbox then production: hosted checkout, webhook endpoint/shared secret, reconciliation procedure, bank-transfer verification procedure.
9. CI/CD workflows, protected branches, release signing, store listings/privacy declarations, support/privacy/terms pages on owner domain.

### 18.4 API keys and secrets needed (names/placeholders only)

| Name / placeholder | Type | Stored where | Notes |
|---|---|---|---|
| `google-services.json`, `GoogleService-Info.plist`, Firebase web config per environment | Client configuration | App bundle / build config | Not secrets, but owner-project only; restrict where supported |
| `GOOGLE_MAPS_ANDROID_API_KEY`, `GOOGLE_MAPS_IOS_API_KEY`, `GOOGLE_MAPS_SERVER_API_KEY` (if Google Maps selected) | Client/server keys | App config / server secret store | Separate keys; app + API restrictions; quotas/alerts |
| `MAPBOX_PUBLIC_TOKEN`, `MAPBOX_SECRET_TOKEN` (if Mapbox selected) | Client/server tokens | App config / server secret store | Scope tokens; secret token never in app |
| `SAFEPAY_API_KEY`, `SAFEPAY_SECRET_KEY`, `SAFEPAY_WEBHOOK_SECRET` (sandbox and live separately) | Server secrets | Server secret store only | Never in Flutter app or repository |
| `BREVO_API_KEY` / `RESEND_API_KEY` / SES access credentials / SendGrid API key (one provider) | Server secret | Server secret store only | Sender domain authenticated |
| `OTP_SIGNING_SECRET` (only if email-code service retained) | Server secret | Server secret store only | Prefer consolidation into server logic |
| `TOTP_ENC_KEY`, `OWNER_SETUP_CODE_SHA256` | Server secrets | Server secret store only | Admin second factor / first-admin provisioning |
| APNs Auth Key (`.p8`), Key ID, Team ID | Server/store credential | Firebase console / secure vault | Required for iOS push |
| Google OAuth client IDs (only if Google Sign-In approved) | Client configuration | Firebase/OAuth consoles, app config | Per-platform; Android SHA-1, iOS URL scheme |
| Android keystore + `key.properties` passwords | Signing secret | Secure vault / CI secrets | Never committed; backed up |
| Apple certificates/profiles, App Store Connect API key | Signing/store credential | Secure vault / CI secrets | Owner team only |
| Play Console service-account JSON (CI upload, if used) | Store credential | CI secrets only | Least-privilege Play permissions |
| `OTP_BACKEND_URL`, `ADMIN_BUILD`, `SHOW_GALLERY`, environment/flavour flags | Non-secret build config | Dart-defines / CI variables | Gallery/demo excluded from production |

Rotate any credential that was ever committed or shared; values are never reproduced in documentation.

### 18.5 Expected paid services and recurring costs

Provider-published figures accessed 2026-12-14 (§19); re-verify before signup. Taxes, currency conversion, and usage above free quotas are additional.

| Cost item | Expected shape |
|---|---|
| Firebase Blaze (Functions, Firestore, Storage, Hosting, backups) | $0 usage charge while inside free quotas, but billing account/payment method required; then unit prices in §17.4. Budget alerts mandatory. |
| Firebase Auth / FCM / App Check / Crashlytics | No-cost products; Identity Platform MAU pricing only if applicable above 50,000 MAU — Requires Verification of trigger. |
| Email provider | Brevo free 300/day, paid from $9/month; Resend free 3,000/month (100/day), Pro $20/month; SES Essentials $0.16/1,000; SendGrid trial then from $19.95/month. Firebase action emails have no listed per-email charge. |
| Safepay | No standard setup/monthly fee; domestic cards 2.9% + Rs 30 per successful top-up excl. tax; dispute Rs 3,000. Fee bearer (gross vs net credit) is an owner decision. |
| Maps | Google: mobile SDK loads no-cost, Essentials APIs 10,000 free/month each then per-1,000 rates (§17.6). Mapbox: 25,000 mobile MAU free, then $4.00/1,000 MAU; permanent geocoding billable from first request. OSM commercial hosting is quote/server cost. |
| Stores | Play US$25 one-time; Apple US$99/year. First year both: US$124 before taxes/local variation. |
| Domain/DNS | Registrar-dependent — Requires Verification at purchase; annual renewal. |
| CI/CD | Public-repo standard GitHub Actions runners no-cost; private-repo included compute then billed, macOS faster. |
| Monitoring | Crashlytics no-cost; Sentry free 1-user tier or Team $29/month if selected. |
| Bank transfers / payouts | Bank charges and any future payout fees Requires Verification; withdrawals undecided. |

Cost controls required before launch: Blaze budget alerts at multiple thresholds, Maps/email quota alerts, App Check + rate limits, bounded queries/pagination, media size limits, and monthly cost review against ledger/notification volumes.

### 18.6 Services that can remain demo-only during development

1. Public OSM tiles and public Nominatim for internal development/low-volume testing only, within their policies and with attribution.
2. Safepay sandbox, Firebase Spark/emulator or staging Blaze with test data, email-provider free tiers, and Maps Demo Key/prototype limits for evaluation only.
3. Demo store, prototype screens/gallery, compiled web artefact, and legacy stacks for reference only — excluded from production builds.
4. Vercel Hobby email-code hosting for pilot testing only, subject to commercial-use eligibility verification.
5. Sentry free tier and GitHub public-repo CI during development.

Demo-only services must be labelled in the app/build and must never substitute for failed live operations (BR-024).

### 18.7 Services that must be production-ready before launch

1. Owner Firebase/backend environments with Auth email verification, Firestore/Storage rules, server operations, scheduled jobs, App Check, backups, and budget alerts.
2. Transactional email on owner domain with SPF/DKIM/DMARC and monitored delivery.
3. Production maps/geocoding/routing under provider terms that permit commercial use, with restricted keys/quotas.
4. FCM push with token lifecycle and preference enforcement; in-app notifications as durable record.
5. Safepay production merchant account/KYC, live keys, verified webhooks, reconciliation, and bank-transfer verification procedure — or wallet funding disabled until ready.
6. Wallet/commission ledger, dispute workflow, CNIC private-document flow, and server-side integrity for bookings/reviews.
7. Owner signing, store accounts/listings/privacy declarations, CI release gates, Crashlytics/logging/alerts, support process, and restore drill.

### 18.8 Decisions requiring owner approval before implementation

1. **Google Sign-In:** approve or defer; if approved, amend SRS for account linking and verified-email equivalence.
2. **Email vendor and domain:** Firebase built-in only vs Brevo/Resend/SES/SendGrid; sender domain and template ownership.
3. **Maps vendor and billing:** Google Maps vs Mapbox vs commercial/self-hosted OSM; accept billing account, quotas, and Pakistan data-quality test results.
[Prohibited/historical v1.1 — superseded by v1.2 Spark pilot] 4. **Firebase/backend ownership:** retain Firebase under owner Blaze projects vs equivalent backend (OD-12); region, migration/cutover, and budget thresholds.
5. **Safepay production:** merchant/KYC completion, fee bearer (gross vs net wallet credit), settlement confirmation, refunds/chargebacks (OD-11).
6. **Withdrawals/payouts:** provider and policy remain undecided (OD-01); no implementation or promise until approved.
7. **Money policies:** cancellation/no-show, dispute commission reversal, commission-base extras, pricing/tax/invoicing (OD-02, OD-03, OD-05, OD-06).
8. **Operations:** geography/radius, tracking retention, chat media retention, data retention/deletion, support hours/SLA (OD-04, OD-07–OD-09, OD-13).
9. **Release:** Android + iOS support preserved (OD-15 platform choice resolved); store accounts, signing ownership, minimum OS, admin/public build identity remain later-phase details (OD-15).
10. **Optional services:** Sentry, Firebase Hosting/web surface, Vercel retention, automated e-KYC, voice/video calling (OD-20) — none approved by default.

---

## 19. References

Official provider documentation/pricing accessed 2026-12-14. Prices and policies change; re-verify before signup, billing activation, or launch.

- [R1] Firebase Pricing — https://firebase.google.com/pricing
- [R2] Firebase pricing plans — https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- [R3] Identity Platform pricing — https://cloud.google.com/identity-platform/pricing
- [R4] Google Sign-In with Firebase (Android) — https://firebase.google.com/docs/auth/android/google-signin
- [R5] Federated authentication (Flutter) — https://firebase.google.com/docs/auth/flutter/federated-auth
- [R6] Cloud Storage for Firebase (Flutter start; Blaze requirement) — https://firebase.google.com/docs/storage/flutter/start
- [R7] Firestore pricing — https://firebase.google.com/docs/firestore/pricing
- [R8] Cloud Run pricing — https://cloud.google.com/run/pricing
- [R9] Email action links — https://firebase.google.com/docs/auth/admin/email-action-links
- [R10] Custom email domain — https://firebase.google.com/docs/auth/email-custom-domain
- [R11] Brevo pricing plans — https://help.brevo.com/hc/en-us/articles/208589409-About-Brevo-s-pricing-plans
- [R12] Resend pricing — https://resend.com/pricing
- [R13] Resend add a domain — https://resend.com/docs/add-a-domain
- [R14] Amazon SES pricing — https://aws.amazon.com/ses/pricing/
- [R15] Amazon SES production access — https://docs.aws.amazon.com/ses/latest/dg/request-production-access.html?icmpid=docs_ses_console
- [R16] Twilio SendGrid Email API pricing — https://www.twilio.com/en-us/products/email-api/pricing
- [R17] SendGrid free plan retirement — https://www.twilio.com/en-us/changelog/sendgrid-free-plan
- [R18] Safepay Express Checkout — https://safepay-docs.netlify.app/build-your-integration/express-checkout/
- [R19] Safepay webhook signature verification — https://safepay-docs.netlify.app/developers/webhooks/verify-hmac-signatures/
- [R20] Safepay account setup / sandbox — https://safepay-docs.netlify.app/setup-safepay/create-account/overview/
- [R21] Safepay pricing — https://getsafepay.pk/pricing
- [R22] Safepay fee breakdown — https://safepay.helpscoutdocs.com/article/131-safepay-fee-breakdown
- [R23] Safepay onboarding documents — https://safepay.helpscoutdocs.com/article/152-list-of-documents-you-need-to-provide-safepay
- [R24] Safepay linked bank account / settlement — https://safepay.helpscoutdocs.com/article/83-what-bank-account-to-link-to-safepay
- [R25] OpenStreetMap tile usage policy — https://operations.osmfoundation.org/policies/tiles/
- [R26] Nominatim usage policy — https://operations.osmfoundation.org/policies/nominatim/
- [R27] Google Maps Platform pricing list — https://developers.google.com/maps/billing-and-pricing/pricing
- [R28] Google Maps Platform pricing overview — https://developers.google.com/maps/billing-and-pricing/overview
- [R29] Mapbox pricing — https://www.mapbox.com/pricing
- [R30] Sentry pricing — https://sentry.io/pricing/
- [R31] GitHub Actions billing — https://docs.github.com/en/billing/concepts/product-billing/github-actions
- [R32] Apple Developer Program — https://developer.apple.com/programs/
- [R33] Google Play Console registration — https://support.google.com/googleplay/android-developer/answer/6112435?hl=en
- [R34] Vercel pricing — https://vercel.com/pricing

Esri World Imagery commercial terms, Safepay standard settlement timeline, Firebase Auth MAU-billing trigger/action-email quotas, SES à-la-carte outbound rate, domain registrar pricing, and bank charges are **Requires Verification** as noted in §17.

