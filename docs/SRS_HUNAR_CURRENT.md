# Software Requirements Specification (SRS)

# Hunar — Physical Services Marketplace (Flutter Mobile Application)

| Item | Detail |
|---|---|
| Project | Hunar Flutter Mobile Application |
| Version | 1.1 |
| Date | 2026-12-14 |
| Status | **Approved by owner 2026-12-14 as the requirements baseline for the Firebase Spark Pilot; proposed for repository inclusion on the sole approved target branch `fix/hunar-lib-test-stabilization`, awaiting owner approval to commit. Requirements text, IDs and implementation statuses unchanged.** |
| Repository | https://github.com/tcintern-007/Hunar |
| Branch / commit inspected | `main` / `8285507eee0851783b66fa7431050f1379023694` |
| Document | `docs/SRS_HUNAR_CURRENT.md` |
| Prepared for | Project Owner (Anti) |

> This SRS describes the Hunar product the owner intends to own and operate. The current Flutter application is implementation evidence. Where code differs from an approved owner decision, the owner decision is the requirement and the difference is a gap (Section 9). No previous Hunar web application is used or copied.

> **Spark pilot approval note (2026-12-14).** The owner approved the Option A Firebase Spark Pilot Architecture and the per-requirement pilot dispositions recorded in `docs/HUNAR_SPARK_PILOT_SCOPE.md`. This SRS remains the preserved requirements baseline: pilot deferral or waiver does not delete or rewrite any requirement below, and restoration requires a future explicit owner decision. Platform support for Android and iOS is preserved (OD-15 platform choice resolved; no platform is dropped); build verification is separate later work, and iOS build verification requires macOS.
>
> **Technology note.** The inspected app currently uses Firebase (authentication, database, storage, functions), a custom email-code service, and some demo/fallback paths. That backend project/configuration belongs to the existing implementation/friend and is **not** a permanent requirement. No project IDs, API keys, credentials, or account ownership are included. The owner will select and manage his own backend services; this SRS therefore specifies required capabilities without forcing a vendor.

## Revision history

| Version | Date | Description |
|---|---|---|
| 1.0 | 2026-12-14 | First complete SRS; Draft for Owner Review. |
| 1.1 | 2026-12-14 | Condensed for clarity: compact tables, duplication and lengthy explanation removed. No requirement intent changed. |
| 1.1 (approved) | 2026-12-14 | Owner approved the Firebase Spark Pilot dispositions in `docs/HUNAR_SPARK_PILOT_SCOPE.md` (100 IN PILOT SCOPE / 30 DEFERRED — SPARK LIMITATION / 11 WAIVED FOR PILOT — OWNER APPROVED / 6 REQUIRES FURTHER OWNER APPROVAL). Document-control/status wording only: all 147 functional requirements, their text, IDs and implementation statuses are preserved unchanged; deferred/waived requirements are not deleted. |

## Approval

| Role | Name | Signature | Date |
|---|---|---|---|
| Project Owner | Anti | Approved (Spark pilot dispositions; see revision history) | 2026-12-14 |
| Technical Lead | _To be assigned_ | _Pending_ | _Pending_ |
| Quality Assurance Lead | _To be assigned_ | _Pending_ | _Pending_ |

## Contents

1. [Introduction and scope](#1-introduction-and-scope)
2. [Functional requirements](#2-functional-requirements)
3. [Non-functional requirements](#3-non-functional-requirements)
4. [Business rules](#4-business-rules)
5. [External integrations](#5-external-integrations)
6. [Data requirements](#6-data-requirements)
7. [Use cases](#7-use-cases)
8. [Acceptance criteria](#8-acceptance-criteria)
9. [Existing implementation gaps and open decisions](#9-existing-implementation-gaps-and-open-decisions)

---

## 1. Introduction and scope

### 1.1 Purpose

Define clear, testable requirements for Hunar, a mobile marketplace connecting customers with verified professionals for **physical, real-world services** — for example electricians, plumbers, carpenters, painters, mechanics, AC technicians, and home-repair professionals. It records approved owner decisions, separates existing behaviour from required behaviour, and identifies missing or incomplete work honestly.

### 1.2 Scope

**In scope**

- Customer, Professional, and Administrator roles.
- Physical services only, in administrator-managed categories.
- Email registration, verification, login, logout, password reset, and secure sessions.
- Professional profiles, CNIC/identity-document submission, and administrator approval.
- Service requests, bidding, counteroffers, one winning professional, bid-duration presets, and one extension.
- Bookings, chat after a bid, maps/discovery, and live tracking during an active service.
- Professional wallet funded by Safepay card payments and administrator-verified bank transfers.
- One global administrator-configurable commission, initially 5%.
- Immediate completion, a 12-hour dispute window, and administrator dispute decisions.
- Reviews, notifications, announcements, support, moderation, reports, and platform configuration.

**Out of scope**

- Digital/online freelancing and remote services (e.g. web development, graphic design, video editing, digital marketing, online programming).
- Hunar collecting, holding, or escrowing customer service payments. Customers pay professionals directly.
- Card/wallet gateways other than Safepay for wallet funding.
- Phone-number or SMS verification, in any form, as a verification method.
- Digital deliverables/revisions and digital-service completion rules.
- Professional withdrawals/payouts until a provider and policy are separately approved (Section 9.2).
- Voice/video calling unless separately approved; a prototype call screen is not a requirement.
- Features found only in prototype screens or legacy projects unless separately approved.

### 1.3 Roles

| Role | Who they are | Main goals | Access |
|---|---|---|---|
| Guest | Not signed in | Understand Hunar; register/log in | Public information only |
| Customer | Email-verified service buyer | Find an approved professional, compare bids, book, chat, track, dispute, review | Own profile, requests, bids received, bookings, chats, reviews, notifications, support |
| Professional (pending) | Registered, not yet approved/rejected/suspended | Complete profile/documents; see status and reasons | Own profile/documents/status only; not eligible for transactions |
| Professional (approved) | Email-verified, administrator-approved physical-service provider | Receive eligible requests, bid, manage bookings, maintain wallet | Eligible requests, own bids/bookings/chats/wallet, notifications, support |
| Administrator | Authorised platform operator | Verify professionals, configure platform, oversee bookings/money/disputes, moderate, support, report | Granted modules only; sensitive actions need second factor and audit logging |
| System | Backend services | Enforce rules, transactions, expiry, notifications | Least-privilege service access; secrets never in the mobile client |

Whether one account may hold both customer and professional roles is an open decision (OD-16). In all cases, a user must not bid on, win, complete, dispute, or review their own request.

### 1.4 Main modules

| Module | Covers | FRs |
|---|---|---:|
| Authentication and account | Register, email verification, login/session, reset, suspension, deletion | 10 |
| Customer | Profile, discovery/search, professional profiles, history | 8 |
| Professional | Profile, skills, availability, portfolio, earnings view | 8 |
| Verification and approval | CNIC/documents, admin review, eligibility | 7 |
| Service categories | Physical-only, administrator-managed categories | 6 |
| Service requests | Create, publish, edit/cancel, expiry, attachments | 8 |
| Bidding and counteroffers | Bids, visibility, comparison, counteroffers, single winner | 10 |
| Bookings | Acceptance, progress, history, cancellation states | 8 |
| Chat | Per-bid conversations, media, blocking/reporting | 7 |
| Maps and tracking | Location selection, discovery, live tracking, routes | 8 |
| Wallet | Balance, ledger, top-ups, bank-transfer verification | 7 |
| Safepay | Card wallet funding, webhook, reconciliation | 6 |
| Commission | Global rate, reserve, deduction, records | 7 |
| Completion and disputes | Immediate completion, 12h dispute, admin decision | 7 |
| Reviews | Eligible reviews, ratings, moderation | 6 |
| Notifications | In-app/push, preferences, announcements | 6 |
| Administrator | Users, professionals, oversight, audit log | 10 |
| Reports and analytics | KPIs, bookings, finance, growth, export | 6 |
| Support and moderation | Tickets, reports, blocking/suspension, help | 6 |
| Platform configuration | Bid presets, commission, maintenance, settings | 6 |

### 1.5 Definitions and status meanings

| Term | Meaning |
|---|---|
| Approved professional | Profile and CNIC/identity documents reviewed and approved by an administrator. Only approved professionals are fully eligible. |
| Service request | Customer's published physical-service need: category, description, location, timing. |
| Bid / counteroffer | Professional's priced proposal / customer's alternative price needing professional consent. |
| Winning professional | The single professional selected for a request. |
| Booking | Engagement created after winning-bid selection; confirmed when the professional accepts. |
| Wallet | Professional's Hunar balance for commission obligations. Not a customer payment account. |
| Commission reserve / deduction | Temporary wallet hold on booking acceptance / final charge on completion. |
| CNIC | Computerised National Identity Card, used for professional identity verification. |
| Requires Verification | Evidence is insufficient to confirm behaviour; no claim is made. |

**Implementation status** (inspected commit, static evidence; a screen/button alone is not working functionality):

- **Fully Implemented** — wiring verified statically; deployed behaviour may still need runtime testing.
- **Partially Implemented** — some behaviour exists; required parts are missing or incorrect.
- **UI Only** — screen/control exists without functional integration.
- **Not Implemented** — no implementation found.
- **Broken** — user-facing path cannot achieve its purpose.
- **Requires Runtime Verification** — cannot be confirmed from the repository alone.

Current FR status summary: 14 Fully Implemented, 76 Partially Implemented, 2 UI Only, 46 Not Implemented, 8 Broken, 1 Requires Runtime Verification (147 total).

### 1.6 Conventions and references

- IDs: `FR-<MODULE>-<NNN>`, `NFR-<AREA>-<NNN>`, `BR-<NNN>`, `UC-<NN>`, `GAP-<NN>`, `OD-<NN>`. IDs are unique and not reused for another meaning. Version 1.1 preserves v1.0 IDs; no FRs were merged, so no ID mapping is needed.
- "Shall/must" = mandatory; "should" = strong recommendation; "may" = allowed option.
- Owner decisions (Section 4) override existing code. Unapproved items stay in Section 9.2 and must not be built as if approved.
- Money is in PKR unless a future approved decision states otherwise.
- References: inspected repository/commit above; read-only audit of the same commit (2026-12-14); owner decisions supplied 2026-12-14; existing `docs/` as background only; IEEE 830 / ISO-IEC-IEEE 29148 practice for SRS structure.
- The app is online-first: loading, error, and retry states must be honest. Demo data, if retained, must be labelled and isolated, never silently substituted for a failed live operation.
- Android is the current platform; iOS requires its own configuration, permissions, signing, and store setup before any iOS release. Minimum OS versions and launch languages are open decisions.

---

### 1.7 Existing implementation snapshot

The inspected app is a large, genuinely wired Flutter/Firebase marketplace, but it is an advanced prototype/pre-production system, not production-ready. The core customer/professional journey and much of the admin console are connected; trust enforcement, wallet/commission/Safepay, push notifications, support-ticket creation, live tracking, and release engineering are incomplete (Section 9).

- The real app coexists with many prototype screens and orphaned legacy projects in the repository. They are implementation debt, not product requirements, and must not ship as product functionality.
- Existing phone/SMS verification paths, non-physical categories, manual non-approved fee channels, silent demo substitution, and static-pin location sharing are non-conforming behaviour to remove or replace.
- Tests exist statically (262 Dart cases and 37 JS cases in the audit count) but analysis, tests, and build were not run for the audit, and there are no security-rules/integration tests or CI. Pass/fail is therefore unverified.
- Deployed backend state, ownership, and migration from the existing implementation's backend are unverified. Production must run on owner-managed configuration.
- Traceability is carried in Section 2 itself: each FR row gives status and evidence, and Section 9 maps gaps to requirement IDs. No separate duplicate traceability matrix is included in this concise version.

### 1.8 Assumptions and dependencies

| ID | Assumption / dependency |
|---|---|
| ASM-01 | Customers and professionals have an email address they can access for verification and password reset. |
| ASM-02 | Professionals can provide CNIC/identity documentation and profile information for administrator review. |
| ASM-03 | The owner will obtain and manage backend, email, maps, push, Safepay, bank, app-store, and signing accounts in his own name or organisation. |
| ASM-04 | Safepay will be available for professional wallet card top-ups under the owner's merchant account; production onboarding is an external dependency (OD-11). |
| ASM-05 | Bank-transfer top-ups go to an owner-controlled account published through a controlled channel; account details are not specified in this SRS. |
| ASM-06 | Map, geocoding, and routing data will be available under terms permitting the application's use. |
| ASM-07 | Administrator reviewers are available for professional verification, bank-transfer verification, and disputes within operational targets still to be approved (OD-13). |
| ASM-08 | Service geography/coverage is not yet approved and must be confirmed before launch (OD-04). |
| ASM-09 | The current Flutter application is the implementation baseline; completion reuses its working journeys rather than rebuilding unnecessarily. |
| ASM-10 | Demo data, if retained for training/evaluation, is labelled, isolated from live data, and never substituted for a failed live operation. |

---

## 2. Functional requirements

One row per requirement. **Status** is the inspected-commit status (Section 1.5); **Evidence** names where behaviour was found statically, or "None found". Owner decisions in Section 4 override current code — non-conforming code is a gap in Section 9, not a requirement. Trust-critical rules (eligibility, single winner, wallet/commission, booking transitions, review eligibility, admin authority) must be enforced server-side; client checks are for user experience only.

### Authentication and Account Management

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-AUTH-001 | **Register Customer Account.** Guest creates Customer account with name, unique email, policy-compliant password; unverified until email verification, no phone/SMS required. | Guest | Fully Implemented | Fresh email creates one unverified account, sends verification, duplicate creates none, protected access blocked. | auth_screens.dart, auth_repository.dart |
| FR-AUTH-002 | **Register Professional Account.** Guest creates Professional account/draft profile with name, unique email, password; not discoverable or eligible until CNIC/admin approval, no phone verification. | Guest | Fully Implemented | New Professional is hidden, cannot view/bid, shows pending status; registration needs no phone. | auth_screens.dart, worker_screens.dart |
| FR-AUTH-003 | **Verify Email Address (Link or Code, Server-Validated).** Server validates single-use, time-limited link/code with attempt/rate limits; client flags alone never verify. | Customer/Professional | Partially Implemented | Valid token verifies once; expired/reused/over-limit attempts rejected; client tampering fails server gate. | email_verification.dart, verify_email_screen.dart |
| FR-AUTH-004 | **Resend Email Verification.** Unverified user requests new verification link/code after cooldown, within server rate limits, superseding earlier unused tokens where supported. | Unverified user | Fully Implemented | Resend after cooldown works, earlier attempt refused, response hides account existence. | verify_email_screen.dart, email_verification.dart |
| FR-AUTH-005 | **Log In.** Verified user logs in by email/password to role home; unverified blocked with resend; admin second factor server-enforced, fail-closed; no phone/SMS/social required. | Customer/Professional/Admin | Partially Implemented | Valid verified login reaches role home; invalid/unverified/suspended blocked; admin password alone never suffices. | auth_screens.dart, admin_core.dart |
| FR-AUTH-006 | **Log Out.** Signed-in user ends device session and revokes/invalidates credentials, clearing protected access until fresh login. | Signed-in user | Fully Implemented | After logout protected screens/data inaccessible and protected routes require login. | auth_repository.dart, app_router.dart |
| FR-AUTH-007 | **Reset Forgotten Password.** Reset via single-use, time-limited email link/code, policy-checked, sessions invalidated; no account-existence disclosure, no SMS path, no silent account creation. | Customer/Professional/Admin | Partially Implemented | Valid reset works, old password fails; expired/reused fails; unknown email indistinguishable, creates none. | auth_screens.dart, auth_repository.dart |
| FR-AUTH-008 | **Session Persistence, Restore and Suspended-Account Gate.** Persist/restore valid session to role home across restarts, rechecking status server-side; suspended accounts denied immediately; role boundaries enforced server-side/routing. | Returning user/System | Partially Implemented | Restart restores correct role home; suspension blocks existing session; cross-role routes denied. | main.dart, app_router.dart |
| FR-AUTH-009 | **Change Password While Signed In.** Signed-in user re-authenticates with current password and sets policy-compliant new password; other sessions invalidated or re-login required per documented behaviour. | Signed-in user | Not Implemented | Correct current password allows change, old fails later; wrong current leaves credential unchanged. | profile_extras.dart, auth_repository.dart |
| FR-AUTH-010 | **Account Deletion / Deactivation and Data Handling.** After re-authentication/confirmation, delete/deactivate account, remove/anonymise profile/favourites/addresses/identity documents, retain required records anonymised/restricted; active obligations block/route to support. | Customer/Professional/Admin | Partially Implemented | Deleted user cannot log in or be discovered; personal data gone/anonymised, retained records non-identifying publicly. | profile_extras.dart, profile_screen.dart |

### Customer Module

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-CUST-001 | **View and Edit Customer Profile.** Customer edits display name, photo, optional contact phone; email change, if offered, requires new-address verification; visibility limited to booking need. | Customer | Fully Implemented | Edits persist across restart/re-login; invalid values and editing others rejected. | profile_screen.dart, profile_extras.dart |
| FR-CUST-002 | **Manage Saved Addresses.** Customer creates/views/edits/deletes/selects saved service addresses; exact address disclosed only to selected Professional after booking acceptance. | Customer | Fully Implemented | Address CRUD/reuse works; other Customers/non-selected Professionals cannot see saved addresses. | profile_extras.dart, location_picker.dart |
| FR-CUST-003 | **Manage Favourite Professionals.** Customer adds/views/removes favourite approved Professionals; suspended/unapproved favourites show unavailable and are not bookable. | Customer | Fully Implemented | Add/remove persists across restart/devices; suspended favourite cannot be booked. | profile_extras.dart, journey_screens.dart |
| FR-CUST-004 | **Browse Approved Professionals.** Customer browses only email-verified, identity-verified, admin-approved, non-suspended physical-service Professionals with summary rating/experience/fee/availability; demo entries labelled, never bookable. | Customer | Fully Implemented | Unapproved/suspended never appear; approval adds, suspension removes; empty/error states distinct. | home_screens.dart, providers.dart |
| FR-CUST-005 | **Search and Filter Physical Service Categories and Professionals.** Customer keyword-searches/filters eligible Professionals by live physical category, distance, availability, rating, indicative price, documented sort; never unapproved/digital. | Customer | Partially Implemented | Category search returns only eligible matches; filters narrow results; non-physical yields none bookable. | map_search_screen.dart, home_screens.dart |
| FR-CUST-006 | **View Professional Profile.** Customer views eligible Professional's public categories/services/prices/experience/biography/portfolio/ratings/area/availability; identity documents, exact home address, private contacts never shown. | Customer | Fully Implemented | Fields match stored values; private data absent; suspended profile cannot start booking. | journey_screens.dart, home_screens.dart |
| FR-CUST-007 | **View Booking and Request History (Including Done).** Customer views own requests/bookings grouped open/offers/active/done with category, Professional, time, price, status, permitted actions; status mirrors authoritative state. | Customer | Partially Implemented | Completed/cancelled appear under Done only; open/offers grouped correctly; only own records shown. | request_screens.dart, journey_screens.dart |
| FR-CUST-008 | **Notification Preferences and Account Settings.** Customer manages server-stored notification preferences by type/channel that govern sending, plus access to password change, deletion, support/terms. | Customer | Partially Implemented | Disabled type stops only that type; preferences persist; settings links reach required flows. | profile_extras.dart, notifications.dart |

### Professional Module

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-PROF-001 | **Create Professional Profile.** Professional creates draft profile with name, photo, base/service area, radius across sessions; not discoverable/eligible until approval. | Professional | Fully Implemented | Data persists; unapproved profile absent from browse/search; completion status accurate. | worker_screens.dart, complete_profile_screen.dart |
| FR-PROF-002 | **Select Physical Skills / Categories (Multiple).** Professional selects/updates multiple physical categories from live admin list; at least one required pre-approval; digital/free-text substitutes not allowed. | Professional | Partially Implemented | Two categories save and confer eligibility; new admin category selectable; non-physical not selectable. | worker_screens.dart, categories.dart |
| FR-PROF-003 | **Define Services and Prices.** Professional defines physical services within selected categories with description and indicative price/basis in operating currency; later edits don't alter agreed booking prices. | Professional | Partially Implemented | Services/prices display correctly; invalid price rejected unstored; existing agreed prices unchanged. | worker_screens.dart, journey_screens.dart |
| FR-PROF-004 | **Experience, Biography and Portfolio.** Professional records experience/biography and uploads prior-work portfolio photos/captions within file limits; portfolio public after approval, identity documents remain private. | Professional | Partially Implemented | Edits persist/display; valid photo uploads/displays/deletes; oversized/unsupported rejected clearly. | worker_screens.dart, journey_screens.dart |
| FR-PROF-005 | **Availability and Working Hours.** Approved Professional sets availability and per-day working hours affecting discovery/eligibility/scheduling; unavailable receives no new notifications, existing bookings unaffected. | Professional | Partially Implemented | Unavailable not shown/notified for new requests; hours persist; existing bookings unchanged. | worker_screens.dart |
| FR-PROF-006 | **View Eligible Service Requests.** Approved non-suspended Professional views open matching category/area/availability requests, excluding expired/cancelled/awarded; exact Customer address/contact hidden pre-selection. | Professional | Partially Implemented | Eligible matching requests appear only for eligible Professionals; expired excluded; private details absent. | worker_screens.dart, request_screens.dart |
| FR-PROF-007 | **Manage Bookings and Jobs.** Professional views jobs by upcoming/in-progress/done/cancelled and performs permitted detail/progress/chat actions; transitions server-validated, non-participants rejected. | Professional | Partially Implemented | Groupings match authoritative status; permitted transitions notify Customer; invalid/non-participant rejected. | worker_screens.dart, journey_screens.dart |
| FR-PROF-008 | **Earnings Summary.** Professional views completed-booking earnings total, job count, per-job agreed amounts/dates/periods, distinguishing gross from commission; errors never shown as zero. | Professional | Partially Implemented | Total/count match known completed bookings; load failure shows error, not Rs 0. | worker_screens.dart |

### Professional Verification and Approval

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-VERIF-001 | **Submit CNIC / Identity Documents.** Professional submits CNIC front/back and any admin-required documents within file limits, sees required/submitted state, replaces before review/after rejection. | Professional | Not Implemented | CNIC upload/state/replace works; invalid files rejected; review blocked until complete. | None found |
| FR-VERIF-002 | **Identity Document Privacy and Access Control.** Identity documents stored privately, accessible only to owner and permitted admin with verified second factor via time-limited retrieval; admin access audit-logged, never public. | System/Admin/Professional | Not Implemented | Customers/other Professionals denied any route; authorised admin access logged; public surfaces contain none. | storage.rules, admin_core.dart |
| FR-VERIF-003 | **Submit Profile and Documents for Review.** Complete, email-verified Professional with required documents submits for admin review; documents locked/snapshotted, state pending, remains non-discoverable/ineligible. | Professional | Partially Implemented | Complete application submits once, shows pending; incomplete blocked itemised; pending cannot bid/be discovered. | worker_screens.dart, auth_screens.dart |
| FR-VERIF-004 | **Administrator Review Queue.** Permitted admin with verified second factor views pending applications with identity/categories/completeness/time/state and opens profile/documents; states distinguished. | Administrator | Partially Implemented | New submission appears pending; decided leave pending; unpermitted/unverified admin denied. | admin_screens.dart, admin_people.dart |
| FR-VERIF-005 | **Approve Professional.** Authorised admin approves after reviewing documents/profile, making Professional discoverable/eligible in selected categories subject to availability/suspension; decision audit-logged, Professional notified. | Administrator | Partially Implemented | Approved appears in browse/search and sees requests; before approval cannot; audit records approver/time. | admin_screens.dart, admin_core.dart |
| FR-VERIF-006 | **Reject Professional with Reason and Allow Resubmission.** Authorised admin rejects only with reason shown to Professional; rejected remains ineligible, can correct/replace documents and resubmit with history preserved. | Admin/Professional | Partially Implemented | No reason, no rejection; Professional sees reason; resubmission re-enters pending; never discoverable/biddable. | admin_screens.dart, worker_screens.dart |
| FR-VERIF-007 | **Suspend / Reinstate Professional and Enforce Eligibility.** Authorised admin suspends with reason/reinstates; suspension immediately server-enforced across discovery/requests/bidding/protected functions incl. existing sessions; actions second-factor/audit-logged. | Admin/System | Partially Implemented | Suspended disappears, gets no requests, cannot bid same session; reinstatement restores; audit complete. | admin_screens.dart, admin_people.dart |

### Service Categories

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-CAT-001 | **Administrator Creates Physical Service Category.** Authorised admin creates unique physical category with defined attributes; active category available to Customers/Professionals without app update. | Administrator | Partially Implemented | Created category appears in browse/selection; duplicate rejected; unpermitted/unverified admin denied. | admin_screens.dart, categories.dart |
| FR-CAT-002 | **Administrator Edits, Deactivates and Reorders Categories.** Admin edits/deactivates/reactivates/reorders categories; deactivation stops browse/selection/new requests, preserves history/profiles, informs affected Professionals; order reflected everywhere. | Administrator | Partially Implemented | Edits/order show everywhere; deactivated unusable for new activity; historical bookings readable. | admin_screens.dart, categories.dart |
| FR-CAT-003 | **Customer Browses Service Categories.** Customer browses active physical categories in admin order with display attributes, selecting one for eligible Professionals/request; inactive/non-physical excluded. | Customer | Partially Implemented | New active appears, deactivated disappears; selection shows only eligible category Professionals. | home_screens.dart, categories.dart |
| FR-CAT-004 | **Professional Selects from Live Administrator Categories.** Professional selects from live server-fetched active physical admin categories, not hardcoded trades; creations/deactivations reflected without app update. | Professional | Not Implemented | Admin-created selectable without update; deactivated not selectable; no hardcoded-only restriction. | worker_screens.dart, categories.dart |
| FR-CAT-005 | **Physical-Services-Only Enforcement.** System/admin enforce physical-only scope across creation/browse/search/selection/requests; existing non-physical categories removed/deactivated via documented migration, generating no discovery/bookings. | System/Admin | Partially Implemented | Non-physical absent from browse/selection/requests; creation refused; removed-category Professionals undiscoverable there. | categories.dart, home_screens.dart |
| FR-CAT-006 | **Category Icons, Descriptions and Guide Prices.** Admin configures category icon/image, description, optional indicative guide price/range, displayed consistently; unconfigured guide price shows none, never fabricated/hardcoded. | Admin/Customer/Professional | Requires Runtime Verification | Attribute updates display in browse/selection; no guide price configured means none shown, labelled indicative. | admin_screens.dart, categories.dart |

### Service Requests

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-REQ-001 | **Create Request: Category and Description.** Customer selects admin-managed physical category/sub-service and describes work so eligible Professionals can judge bidding; no hardcoded catalogue/guide presented authoritative. | Customer | Partially Implemented | Publish blocked without category/description; invalid input field-flagged, creates zero server records. | request_screens.dart, categories.dart |
| FR-REQ-002 | **Create Request: Location and Schedule Details.** Customer specifies service location and preferred date/time/window so Professionals assess travel/availability; manual pin works if location permission denied. | Customer | Partially Implemented | Publish blocked with no location/past schedule; coarse area derives from confirmed pin. | request_screens.dart, location_picker.dart |
| FR-REQ-003 | **Request Photos and Attachments.** Customer attaches/previews/removes problem/site photos, documents where supported, under request privacy rules for accurate Professional quotes. | Customer | Not Implemented | Eligible Professional views attachments; non-eligible direct access denied; upload failure never silently succeeds. | None found |
| FR-REQ-004 | **Publish Request and Professional Visibility.** Publishing server-side exposes request only to approved, active, trade/area-eligible Professionals and starts bid countdown; publish/duration/expiry recorded consistently. | Customer/System | Partially Implemented | Only eligible Professionals see it; forced failure shows error, exposes none; expiry equals publish plus duration/extension. | request_screens.dart, worker_screens.dart |
| FR-REQ-005 | **Edit or Cancel Request Before Winner Selection.** Before winner selection Customer edits/cancels request, bidders informed of material changes/cancellation; afterwards booking rules apply. | Customer | Partially Implemented | Edits visible to eligible Professionals; post-cancellation bids rejected server-side; controls refused after winner. | request_screens.dart |
| FR-REQ-006 | **Request Expiry Handling.** At bid-duration expiry (default 24h) without winner, request server-side closes to bids/selection, leaves open lists, Customer informed with repost options. | System/Customer | Broken | Expired request leaves open lists promptly; post-expiry bid/selection fail; countdown reaches explicit expired state. | request_screens.dart, worker_screens.dart |
| FR-REQ-007 | **View Own Requests and Status.** Customer views own requests filtered open/winner-selected/completed/cancelled/expired with accurate status mirroring linked booking. | Customer | Partially Implemented | Each request appears once under true state; shown status equals server; others' never appear. | request_screens.dart, journey_screens.dart |
| FR-REQ-008 | **Request Detail and Privacy.** Owner/authorised admin see full request; eligible Professional sees bidding fields/coarse area only, exact address/contact after booking acceptance; others denied. | Customer/Professional/Admin | Partially Implemented | Each viewer class gets exactly permitted fields; pre-acceptance private fields absent; denials leak nothing. | firestore.rules, worker_screens.dart |

### Bidding and Counteroffers

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-BID-001 | **Eligible Professional Views Open Requests.** Eligible Professional browses relevant open requests with category/description/coarse area/schedule/attachments/time remaining/bid count, without exact address/private contact. | Professional | Partially Implemented | Feed excludes expired/cancelled/won/out-of-trade/out-of-area; unapproved/suspended get no details; timer matches server. | worker_screens.dart, firestore.rules |
| FR-BID-002 | **Submit Bid.** Eligible Professional bids PKR price, optionally message/timing/inclusions/exclusions; one active bid per Professional per request. | Professional | Partially Implemented | Valid bid lists correctly; invalid price creates none; post-expiry/duplicate-active rejected. | worker_screens.dart, firestore.rules |
| FR-BID-003 | **Edit or Withdraw Bid Before Close.** Before close/selection Professional edits/withdraws bid; edits visible to Customer, withdrawn unselectable with chat closed except system notice. | Professional | Not Implemented | Edited price shown/bookable; withdrawn selection rejected server-side; post-expiry/selection changes rejected. | None found |
| FR-BID-004 | **Bid Visibility Rules.** Only the owning customer, authorised admin, eligible professionals for that request, and each bidder for their own bid may view bids. | System, Customer, Professional, Admin | Partially Implemented | Access tests return only permitted bids; unauthorised direct access reveals no price or identity. | firestore.rules; journey_screens.dart |
| FR-BID-005 | **Customer Compares Bids.** The owning customer compares pending bids by price, profile, rating, experience, message, timing, and counteroffer state, with price sorting and chat access. | Customer | Partially Implemented | Every pending bid appears once; price sorting is correct; no private contact details exposed. | journey_screens.dart |
| FR-BID-006 | **Counteroffer by Customer.** The customer may counter a pending bid with price and optional message; it takes effect only if the professional accepts. | Customer | Partially Implemented | No booking uses an unaccepted counter price; superseded counters cannot be accepted. | journey_screens.dart |
| FR-BID-007 | **Professional Responds to Counteroffer.** The bid owner may accept a counteroffer, reject it retaining the original bid, or revise the bid price. | Professional | Not Implemented | Accepted counter sets booking price; rejected counter leaves original price selectable. | None found |
| FR-BID-008 | **Select One Winner Atomically.** Selecting one pending bid atomically closes the request, closes other bids, and creates one booking at the agreed price. | Customer, System | Partially Implemented | Parallel selections create exactly one booking and selected bid; further bids are rejected. | journey_screens.dart; firestore.rules |
| FR-BID-009 | **Reject or Expire Losing Bids.** Non-winning pending bids close as not selected, expired, cancelled, or declined, with each professional notified of the reason. | System, Customer | Partially Implemented | After selection, expiry, or cancellation, zero bids remain pending and reasons are correct. | journey_screens.dart; worker_screens.dart |
| FR-BID-010 | **Bid Duration Presets, Countdown, and One Extension.** Admin manages duration presets; default is 24 hours from visibility, with one customer extension of +24 hours only. | Admin, Customer, System | Not Implemented | Default expiry is 24 hours; second extension is rejected; deactivation leaves live expiries unchanged. | None found |

### Booking Management

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-BOOK-001 | **Booking Created Awaiting Professional Acceptance.** Winner selection creates one booking awaiting professional acceptance, without exact-address disclosure or commission deduction. | System, Customer, Professional | Not Implemented | Each selection creates one matching awaiting-acceptance booking; progress and exact address remain unavailable. | None found |
| FR-BOOK-002 | **Professional Accepts Booking with Wallet/Commission-Reserve Check.** Acceptance requires balance covering the initial 5% global commission reserve, excluding documented approved extras; customers pay professionals directly, Hunar holds none. | Professional, System | Not Implemented | Sufficient balance reserves correctly once; insufficient balance blocks without reserve or state change. | None found |
| FR-BOOK-003 | **Professional Declines Booking.** The selected professional may decline while awaiting acceptance, optionally giving a reason; next steps and consequences remain open owner decisions. | Professional, System | Partially Implemented | Decline is timestamped and visible; no reserve exists; declined booking cannot later be accepted. | worker_screens.dart |
| FR-BOOK-004 | **Confirmed Booking Detail.** Both parties and authorised admin view service, price, extras, schedule, status, counterpart profile, chat, and exact address only where permitted. | Customer, Professional, Admin | Partially Implemented | Party views agree; unauthorised or unknown identifiers reveal no booking data. | journey_screens.dart; worker_screens.dart |
| FR-BOOK-005 | **Professional Updates Progress.** Only the selected professional advances confirmed bookings through on-the-way, arrived/in-progress, and work-done, with timestamped customer-visible transitions. | Professional | Partially Implemented | Valid transitions record once; customer-forced progress fails; terminal bookings cannot advance. | journey_screens.dart; firestore.rules |
| FR-BOOK-006 | **Customer Tracks Booking Journey.** The customer follows server status, timestamped progress, next step, chat, and consented live tracking during eligible active service. | Customer | Partially Implemented | Displayed status matches server; stale location shows age and is never labelled live. | journey_screens.dart; chat_screens.dart |
| FR-BOOK-007 | **Cancellation Request Handling.** Either party may request cancellation with reason; actor, time, prior state, and outcome are recorded, while fees remain open owner decisions. | Customer, Professional, Admin | Partially Implemented | Cancellation records are complete; no fee is charged before approved policy exists. | journey_screens.dart; admin_ops.dart |
| FR-BOOK-008 | **Booking History and Status Mirroring.** Customer and professional histories mirror server booking status, including completed, cancelled, declined, and expired records, without request-status contradictions. | Customer, Professional | Broken | Completed bookings appear under Done for both parties; list, detail, and server statuses match. | request_screens.dart; worker_screens.dart |

### Chat and Communication

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-CHAT-001 | **Chat Opens After Bid.** Per-bid chat opens after bid submission, continues for the winner into booking, and closes to new messages for losing bids. | Customer, Professional, System | Partially Implemented | Chat is unavailable before bidding, available after, and losing-bid chats reject new messages. | chat_screens.dart; journey_screens.dart |
| FR-CHAT-002 | **Send and Receive Text Messages in Real Time.** Conversation participants exchange ordered, preserved text messages in real time, with supported message actions behaving consistently. | Customer, Professional | Fully Implemented | Messages arrive without refresh, retain server order, and non-participant sends fail. | chat_screens.dart; chat_models.dart |
| FR-CHAT-003 | **Media Attachments in Chat.** Participants send photos and supported documents, video, or voice notes within limits, with progress, preview, retry, and conversation privacy. | Customer, Professional | Fully Implemented | Supported media persists after reopen; limit violations store nothing; failures never appear delivered. | chat_screens.dart |
| FR-CHAT-004 | **Read, Typing, and Presence Indicators.** Conversations show truthful delivery/read and typing indicators, and presence only where reliably known and privacy-consistent. | Customer, Professional, System | Partially Implemented | Read appears only after opening; typing clears promptly; unsupported presence is not shown. | chat_screens.dart |
| FR-CHAT-005 | **Block and Report in Chat.** Participants may block the other party and report conversations or messages with reasons for authorised admin moderation. | Customer, Professional, Admin | Partially Implemented | Blocked messages are rejected server-side; reports appear to admin with full context. | chat_screens.dart; admin_ops2.dart |
| FR-CHAT-006 | **Chat Access Control and Media Privacy.** Only conversation participants and authorised admin may access chat or media; signed-in status alone never grants another conversation's attachments. | System, Admin | Partially Implemented | Non-participant content and direct-media access fail; authorised admin access requires permission. | firestore.rules; chat_screens.dart |
| FR-CHAT-007 | **Chat Error Handling; No Demo Substitution.** Failed messages show retryable failure and connection loss honestly; real conversations never silently switch to demo or fabricated content. | System, Customer, Professional | Broken | Forced failure delivers nothing, retry delivers once, and no demo content appears as real. | chat_screens.dart; demo_store.dart |

### Maps, Location and Live Tracking

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-MAP-001 | **Location Permission and Privacy Consent.** Location is used only with permission for stated purposes, with graceful manual alternatives and no background tracking outside consented sessions. | Customer, Professional, System | Partially Implemented | Denial still allows manual pin selection and records zero position updates. | location_picker.dart; place_suggestions.dart |
| FR-MAP-002 | **Customer Service-Location Selection.** Customers select physical service location by adjustable map pin, place search, current location, or saved address before confirming. | Customer | Fully Implemented | Confirmed coordinates match final pin; geocoding failure never fabricates an address. | location_picker.dart; profile_extras.dart |
| FR-MAP-003 | **Map-Based Professional Discovery.** Customers discover approved professionals by map and list, filtered by category and search, showing coarse location only. | Customer | Fully Implemented | Shown professionals are approved and matching; pins never reveal exact base coordinates. | map_search_screen.dart; home_screens.dart |
| FR-MAP-004 | **Distance and Radius Filtering.** Discovery and request matching respect customer distance limits, professional coverage radius, trade, and privacy-safe approximate distances. | Customer, Professional, System | Partially Implemented | Shown professionals fall within radius; out-of-coverage professionals cannot view or bid. | map_search_screen.dart; worker_screens.dart |
| FR-MAP-005 | **Exact-Address Disclosure Rules.** Customer exact address goes only to the selected professional after acceptance and authorised admin; professional exact base location stays private. | System, Customer, Professional, Admin | Partially Implemented | Access tests reveal exact address only after acceptance or to authorised admin. | firestore.rules; location_picker.dart |
| FR-MAP-006 | **Live Tracking Start During Active Service.** With explicit consent during eligible active service, the professional shares updating location, last-updated time, and ETA where available. | Professional, Customer, System | UI Only | Movement updates customer map at defined interval; stale positions lose live labelling. | chat_screens.dart; map_search_screen.dart |
| FR-MAP-007 | **Live Tracking Stop and Retention.** Tracking stops on arrival, session end, cancellation, completion, consent withdrawal, or window expiry; location history is retained only for the approved period (OD-08). | Professional, System, Customer | Not Implemented | Each stop trigger records zero new positions; older history is deleted or anonymised. | None found |
| FR-MAP-008 | **Route Guidance.** After acceptance, only the selected professional receives route guidance and ETA to the customer's exact service address. | Professional, Customer | Partially Implemented | Selected professional gets correct route; unauthorised users cannot obtain exact-address directions. | map_search_screen.dart; location_picker.dart |

### Wallet and Transactions

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-WALLET-001 | **Professional Wallet Account and Balance View.** Each approved professional has one commission-only wallet showing available, reserved, and total balances; service payments remain direct. | Professional, System | Not Implemented | Available plus reserved reconciles to ledger; retrieval failure never displays zero balance. | None found |
| FR-WALLET-002 | **Transaction History and Auditable Ledger.** Every balance event is recorded once in an append-only ledger with type, amount, references, actor, timestamp, and idempotency key. | Professional, Admin, System | Not Implemented | All balance changes reconcile to one complete entry; cross-professional access is denied. | None found |
| FR-WALLET-003 | **Bank-Transfer Top-Up Submission with Proof.** Professionals submit bank-transfer amount, reference, date, sender details, and private proof, creating a pending request without balance change. | Professional, System | Not Implemented | Valid submission creates one pending request; duplicates and invalid amounts are rejected. | None found |
| FR-WALLET-004 | **Administrator Verifies or Rejects Bank-Transfer Top-Up.** Authorised admin verifies pending transfers against statement and proof, or rejects with mandatory reason, recording the auditable decision. | Admin, System, Professional | Not Implemented | Verification credits once; rejection credits zero; concurrent decisions produce one outcome. | None found |
| FR-WALLET-005 | **Balance Credit Exactly Once (Idempotency).** Verified bank-transfer and confirmed Safepay credits apply exactly once per payment despite retries, duplicates, or concurrent processing. | System | Not Implemented | Ten replays credit once; distinct equal payments each credit once. | None found |
| FR-WALLET-006 | **Insufficient-Balance Handling.** Insufficient available balance blocks commission reserve, showing required amount, balance, shortfall, and Safepay-card or bank-transfer top-up options. | Professional, System | Not Implemented | One paisa short blocks; exact balance succeeds; available balance never goes negative. | None found |
| FR-WALLET-007 | **Administrator Wallet Inspection and Audited Adjustment.** Authorised admin inspects wallets and makes exceptional reasoned adjustments as ledger entries; second-admin approval remains an open decision. | Admin, System | Not Implemented | Admin figures reconcile; adjustments carry identity and reason without touching reserved funds. | None found |

### Safepay Integration

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-SAFEPAY-001 | **Initiate Card Top-Up.** Professionals initiate PKR card top-ups through server-side initiated records with unique reference and idempotency key; amount limits remain open. | Professional, System | Not Implemented | Initiation binds correct wallet and amount, changes no balance, and exposes no card data. | None found |
| FR-SAFEPAY-002 | **Hosted Checkout Redirect and Return.** Professionals pay through Safepay hosted checkout; return results are informational and never credit without verified server confirmation. | Professional, Safepay, System | Not Implemented | Crafted success returns credit zero; abandoned checkout leaves resolvable pending or expired state. | None found |
| FR-SAFEPAY-003 | **Webhook Verification and Idempotent Credit.** Verified Safepay webhooks matching reference, amount, and currency credit exactly once; forged, mismatched, or duplicate notifications never credit. | Safepay, System | Not Implemented | Valid webhook credits once across replays; forged or tampered webhooks credit zero. | None found |
| FR-SAFEPAY-004 | **Payment Failure, Cancellation, and Expiry Handling.** Failed, declined, cancelled, abandoned, or expired top-ups never credit, show safe reasons, and allow retry as a new attempt. | Professional, Safepay, System | Not Implemented | Unsuccessful attempts credit zero and reach terminal or explicitly pending-reconciliation states. | None found |
| FR-SAFEPAY-005 | **Reconciliation and Administrator Verification View.** Admin views and reconciles all Safepay attempts, webhook outcomes, ledger entries, and flagged mismatches through recorded resolution. | Admin, System | Not Implemented | Credited top-ups equal Safepay ledger credits; re-verification cannot double-credit. | None found |
| FR-SAFEPAY-006 | **Refund/Correction of Top-Up Errors (Open, Controlled Process).** Top-up errors use audited correction without invented refund promises; this creates no service-payment refund, as Hunar holds none. | Admin, Professional, System | Not Implemented | Corrections require recorded case, admin identity, and reason, and reconcile in ledger. | None found |

### Commission Management

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-COMM-001 | **Global Commission Rate Configuration (Initial 5%).** Admin views and changes one audited global commission rate, initially 5%, applying prospectively from booking acceptance. | Admin, System | Not Implemented | Fresh deployment defaults to 5%; changes affect new acceptances only and are audit-logged. | None found |
| FR-COMM-002 | **Commission Calculation Base (Agreed Service Charge).** Commission applies the acceptance-time rate to the agreed service charge, excluding documented customer-approved materials, travel, and tips, rounded half-up. | System | Not Implemented | PKR 10,000 at 5% yields PKR 500.00; client-tampered values cannot alter calculation. | None found |
| FR-COMM-003 | **Reserve Commission on Booking Acceptance.** Booking acceptance atomically reserves commission from available to reserved balance, creating ledger and reserved commission records. | Professional, System | Not Implemented | Acceptance reserves exactly once; failure leaves balances and booking unchanged. | None found |
| FR-COMM-004 | **Block Acceptance on Insufficient Balance.** Acceptance is blocked when available balance is below required reserve, showing shortfall and top-up options without partial reserve. | Professional, System | Not Implemented | One paisa short blocks unchanged; exact balance succeeds; client bypass fails. | None found |
| FR-COMM-005 | **Deduct Commission on Completion.** On immediate COMPLETED, reserved commission is deducted exactly once; direct customer payment remains separate from Hunar. | System, Professional | Not Implemented | Duplicate completion events deduct once; incomplete bookings incur no deduction. | None found |
| FR-COMM-006 | **Release Reserve on Valid Cancellation or Decline.** Valid pre-completion cancellation or decline releases reserved commission once, without undecided cancellation charges or penalties. | System, Customer, Professional, Admin | Not Implemented | Available balance increases by exact reserve; completed bookings cannot obtain release. | None found |
| FR-COMM-007 | **Commission Records and Administrator Reporting.** Commission records preserve booking, charge, rate, amount, and state history; admin reporting reconciles to ledgers, professionals see only their own. | Admin, Professional, System | Not Implemented | Period deducted totals equal ledger deductions; cross-professional access is denied. | None found |

### Service Completion and Disputes

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-DISP-001 | **Professional Marks Completed (Immediate COMPLETED).** Assigned professional marks service complete; booking becomes COMPLETED immediately, commission deduction triggers, 12-hour dispute window opens, customer notified. | Professional; System | Partially Implemented | Valid action completes immediately; customer-forced completion always denied; no auto-completion. | journey_screens.dart; firestore.rules |
| FR-DISP-002 | **Customer Acknowledgement of Completion.** Customer may acknowledge service and optionally declare amount paid directly; acknowledgement never affects completion, commission, or dispute deadline. | Customer; System | Partially Implemented | Acknowledgement changes no state or deadline; declared payment labelled customer-declared only. | journey_screens.dart |
| FR-DISP-003 | **Raise Dispute Within 12-Hour Window, With Evidence.** Customer raises dispute within 12 hours of completion with reason, description, and evidence; professional and administrators notified. | Customer; System | Not Implemented | Dispute at +11:59 accepted, +12:01 refused; evidence private to parties. | None found |
| FR-DISP-004 | **Commission Frozen (Stays Deducted) During Dispute.** Commission remains DEDUCTED from dispute creation until administrator decision, with no automatic reversal, refund, or wallet credit. | System; Administrator | Not Implemented | Raising dispute changes no balance; records cross-reference each other. | None found |
| FR-DISP-005 | **Administrator Reviews Dispute Evidence.** Administrator reviews booking, charge, completion records, complaint, response, evidence, chat, commission, and prior history; may request further information. | Administrator; System | Not Implemented | All materials accessible in one view; internal notes hidden from parties. | None found |
| FR-DISP-006 | **Administrator Decides Dispute Outcome.** Administrator records final reasoned decision (taxonomy OD-DISP-04), notifies parties; commission reversal only if owner-authorised (OD-COMM-01), never automatic platform refund. | Administrator; System | Not Implemented | Closed cases carry outcome, reasoning, administrator, timestamp; both parties notified. | None found |
| FR-DISP-007 | **Late Dispute Exception Handling (Open Decision).** Post-window disputes are not accepted; any exception is OD-DISP-01, so customer is informed window closed and directed to support/reporting. | Customer; Administrator; System | Not Implemented | Late attempts create no case and change no commission. | None found |

### Reviews and Ratings

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-REV-001 | **Review Eligibility Check.** System checks server-side that booking is customer's own, COMPLETED, names professional, and unreviewed; rechecked at submission; deadline OD-REV-01. | Customer; System | Broken | Eligibility only for own completed unreviewed bookings; forged identifiers rejected. | journey_screens.dart; firestore.rules |
| FR-REV-002 | **Submit Rating and Review (Once per Booking).** Eligible customer submits 1–5 star rating and optional text, stored bound server-side to booking, customer, and professional. | Customer; System | Partially Implemented | One review per booking; stored professional always matches booking. | journey_screens.dart; firestore.rules |
| FR-REV-003 | **Display Reviews and Aggregate Rating.** Profiles show average rating, count, and non-hidden reviews reverse-chronologically with pagination, computed only from eligible non-hidden reviews. | Customer/Visitor; Professional; System | Partially Implemented | Ratings 5, 4, 4 show 4.3 and count 3; hidden excluded. | journey_screens.dart; models.dart |
| FR-REV-004 | **Professional Response to a Review.** Reviewed professional may post one attributed public response, moderated like reviews; launch enablement subject to OD-REV-03. | Professional; System | Not Implemented | Only reviewed professional responds once; response never alters rating. | None found |
| FR-REV-005 | **Review Moderation (Hide/Remove).** Administrator hides/unhides violating reviews or responses with recorded reason; hidden content excluded immediately; deletion pending OD-REV-04. | Administrator; System | Partially Implemented | Hidden review leaves profile, average, count immediately; actions audited. | admin_ops2.dart; firestore.rules |
| FR-REV-006 | **Anti-Fraud Review Integrity.** Bookings and reviews are server-validated and bound with one-per-booking uniqueness; clients cannot fabricate bookings, reviews, ratings, aggregates, or completion. | System; Administrator | Broken | Fabricated booking/review attempts fail; aggregates not client-writable. | firestore.rules; functions/index.ts |

### Notifications

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-NOTIF-001 | **In-App Notification Centre.** Each user sees own notifications reverse-chronologically with pagination, read state, and unread badge; notifications created server-side only. | Customer; Professional; Administrator; System | Partially Implemented | Users cannot read others' notifications; badge equals actual unread count. | notifications.dart; journey_screens.dart |
| FR-NOTIF-002 | **Push Notification Registration and Delivery.** App registers device tokens server-side with permission handling, refreshes stale tokens, delivers push respecting preferences; sign-out stops delivery. | Customer; Professional; System | Not Implemented | Events push to backgrounded app; sign-out stops account pushes. | pubspec.yaml; functions/index.ts |
| FR-NOTIF-003 | **Event Notifications (Bid, Booking, Chat, Dispute, Wallet).** Relevant parties notified in-app and by push for bid, booking, chat, dispute, wallet, commission, and insufficient-balance events without sensitive leakage. | System; Customer; Professional; Administrator | Partially Implemented | Each event reaches exactly correct recipients; completion states dispute deadline. | notifications.dart; journey_screens.dart |
| FR-NOTIF-004 | **Administrator Announcements.** Administrator sends announcements to defined audiences in-app and by push per preferences; recorded with author, audience, content, delivery outcome. | Administrator; System | Partially Implemented | Audience over 500 fully reached in-app; delivery counts reconcile. | admin_ops.dart; firestore.rules |
| FR-NOTIF-005 | **Notification Preferences Enforcement.** Users control category/channel preferences enforced server-side at send time; mandatory categories pending OD-NOTIF-02; no decorative toggles. | Customer; Professional; System | UI Only | Disabling category stops its pushes; preferences persist across devices. | profile_extras.dart; notifications.dart |
| FR-NOTIF-006 | **Deep Links and Mark-Read Behaviour.** Opening notification navigates authorised user to subject and marks read; mark-one/mark-all persist consistently across devices. | Customer; Professional; System | Partially Implemented | Each type links correctly; forged links to others' subjects denied. | journey_screens.dart |

### Administrator Dashboard

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-ADMIN-001 | **Administrator Sign-In with Fail-Closed Second Factor.** Administrator signs in by email/password, then must pass server-enforced second factor before console access; failures deny access. | Administrator | Partially Implemented | Second-factor outage denies all sign-ins; password alone grants nothing. | admin_auth_screens.dart; functions/totp.ts |
| FR-ADMIN-002 | **Dashboard Overview.** Console shows pending CNIC, requests, bookings, disputes, wallet verifications, tickets, reports from complete server-side counts, linking to queues. | Administrator | Partially Implemented | Counts equal underlying records beyond 500; ungranted modules hidden. | admin_screens.dart; admin_core.dart |
| FR-ADMIN-003 | **Customer Management (Suspend / Reactivate).** Administrator searches customers, views activity, suspends/reactivates with reason; suspension enforced server-side against sign-in and all actions. | Administrator | Partially Implemented | Suspended customer denied sign-in and authenticated calls; actions audited. | admin_people.dart; functions/index.ts |
| FR-ADMIN-004 | **Professional Management.** Administrator searches professionals, views verification, ratings, bookings, suspends/reactivates with reason; suspended/unverified professionals cannot bid or accept work. | Administrator | Partially Implemented | Suspended professional cannot bid via UI or direct API. | admin_people.dart; admin_screens.dart |
| FR-ADMIN-005 | **CNIC Verification Queue and Actions.** Submitted CNIC documents enter queue; administrator views privately via time-limited access, approves or rejects with mandatory rejection reason. | Administrator | Not Implemented | Non-approved professionals blocked from bidding; documents denied to others. | None found |
| FR-ADMIN-006 | **Request and Booking Oversight and Intervention.** Administrator inspects physical requests/bookings, bids, price, timeline, chat; performs authorised reasoned interventions, notified and audit-logged. | Administrator | Partially Implemented | Interventions without module/step-up rejected; booking/commission states stay consistent. | admin_ops.dart; functions/index.ts |
| FR-ADMIN-007 | **Dispute Queue Access and Resolution Entry.** In-window and approved late disputes appear in queue with evidence and commission state; administrator decides finally, no automatic refund/reversal. | Administrator | Not Implemented | All in-window disputes queued; commission deducted throughout review. | None found |
| FR-ADMIN-008 | **Review and Report Moderation Actions (Console).** Administrator moderates reported users, chats, reviews in context; hides reviews, resolves reports, suspends accounts with audited reasons. | Administrator | Partially Implemented | Hidden reviews contribute zero rating/count; actions attributable in audit. | admin_ops2.dart; functions/index.ts |
| FR-ADMIN-009 | **Administrator Account and Role Management.** Super Administrator creates administrators, assigns least-privilege modules, resets second factor, disables accounts; last Super Administrator protected; no self-registration. | Super Administrator | Partially Implemented | Out-of-module operations denied; disabling invalidates session within one request. | admin_ops2.dart; functions/index.ts |
| FR-ADMIN-010 | **Audit Log Viewing.** Administrator searches immutable server-written audit log by actor, action, target, date, covering sensitive operations with reasons and timestamps. | Super Administrator | Partially Implemented | Sensitive operations produce entries; forged client entries always rejected. | admin_ops2.dart; admin_core.dart |

### Reports and Analytics

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-REPORT-001 | **Operational KPI Reporting.** Console reports period KPIs: requests, bids, bookings, completion/dispute rates, pending queues, response indicators, computed server-side with timezone stated. | Administrator | Partially Implemented | KPIs reconcile exactly above and below 500 records. | admin_screens.dart; admin_ops2.dart |
| FR-REPORT-002 | **Booking and Request Analytics.** Physical requests/bookings analysed by category, area, status, time, conversion, average price, cancellation/dispute rates; no digital dimensions. | Administrator | Partially Implemented | Breakdowns sum to period total; conversion matches hand calculation. | admin_ops2.dart |
| FR-REPORT-003 | **Commission and Wallet Financial Reports.** Reports show commission reserved/deducted/reversed/outstanding, wallet movements, Safepay top-ups and bank transfers reconciled to ledger; never platform-held service payments. | Administrator | Not Implemented | Totals equal ledger sums; reserved/deducted never double-counted. | None found |
| FR-REPORT-004 | **User and Professional Growth Reporting.** Growth reports show registrations, email-verified and CNIC-approved professionals, active/suspended users, churn, category/area breakdowns over time. | Administrator | Partially Implemented | Totals reconcile with accounts; trend buckets sum to total. | admin_screens.dart; admin_ops2.dart |
| FR-REPORT-005 | **Report Export.** Administrator exports reports and audit log server-side to tabular file for chosen filters, minimising personal data, audit-logging export. | Administrator | Not Implemented | Export rows/totals match report beyond 500 rows; exports audited. | None found |
| FR-REPORT-006 | **Data Accuracy and Pagination Beyond Caps.** Admin lists, counts, analytics, exports use complete server aggregation/cursor pagination; no silent caps, unavoidable limits surfaced with true total. | System | Partially Implemented | Datasets of 501 and 5,000 fully reflected everywhere. | admin_core.dart; admin_ops2.dart |

### Support and Moderation

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-SUPPORT-001 | **User Creates Support Ticket.** Email-verified user creates ticket with category, subject, description, optional booking/attachments; receives reference; validated and rate-limited server-side. | Customer; Professional | Broken | Valid tickets appear in user list and admin queue. | admin_screens.dart; firestore.rules |
| FR-SUPPORT-002 | **User Views and Replies to Ticket.** User lists tickets, reads thread/admin replies, replies while open, notified of responses and closure. | Customer; Professional | Not Implemented | Owner-only access; admin reply always notifies user. | None found |
| FR-SUPPORT-003 | **Administrator Triages, Responds to, and Closes Tickets.** Administrator triages, replies, requests information, escalates, closes with resolution; internal notes hidden; SLA only when owner-set. | Administrator | Broken | Transitions attributable/timestamped; internal notes invisible; queue paginates fully. | admin_screens.dart |
| FR-SUPPORT-004 | **Report User, Chat, or Review.** User reports user, chat, or review with reason/evidence into moderation queue, reporter identity protected, duplicates grouped. | Customer; Professional | Partially Implemented | All target types reach queue; reported party cannot identify reporter. | admin_ops2.dart; firestore.rules |
| FR-SUPPORT-005 | **Moderation Actions (Block / Suspend / Hide).** Moderation hides reviews, warns/suspends users with reason/audit; user blocking server-side prevents blocked party initiating chat/contact. | Administrator; User | Partially Implemented | Blocked party cannot initiate chat via UI or API. | admin_ops2.dart; functions/index.ts |
| FR-SUPPORT-006 | **Help and FAQ Content Management.** Administrator publishes/unpublishes help/FAQ and owner-approved support information visible without app update; drafts never user-visible. | Administrator; Customer; Professional | Not Implemented | Published changes appear without release; drafts denied to users. | profile_screen.dart; firestore.rules |

### Platform Configuration

| ID | Requirement | Actor | Status | Acceptance check | Evidence |
|---|---|---|---|---|---|
| FR-CONFIG-001 | **Bid-Duration Preset Management.** Administrator manages bid-duration presets (default 24 hours, one 24-hour extension) within owner bounds; changes affect new requests only, audit-logged. | Administrator | Not Implemented | Preset change applies without release; in-flight deadlines unchanged. | None found |
| FR-CONFIG-002 | **Global Commission Setting.** Super Administrator sets single global commission (initially 5%, professional-only, agreed charge excluding approved extras); prospective, step-up confirmed, audit-logged. | Super Administrator | Not Implemented | Earlier bookings settle old rate, later bookings new rate. | None found |
| FR-CONFIG-003 | **Maintenance Mode Enforcement.** Super Administrator enables maintenance with message; non-admins server-side blocked from requests, bids, bookings, chat, transactions; administrators retain access. | Super Administrator; System | Broken | Maintenance rejects all non-admin writes; disabling restores operation. | admin_ops2.dart |
| FR-CONFIG-004 | **Announcements Management.** Administrator composes targeted announcements, sends/schedules, reviews delivery; full audience reached without cap, respecting preferences and maintenance mode. | Administrator | Partially Implemented | Audience over 500 fully delivered; log counts match audience. | admin_ops.dart; functions/index.ts |
| FR-CONFIG-005 | **Branding and Platform Settings.** Administrator manages app name, logo, popular areas, support display propagating without release; uploads validated, changes audit-logged. | Administrator | Partially Implemented | Branding change visible without release; invalid uploads rejected safely. | admin_branding.dart; admin_ops.dart |
| FR-CONFIG-006 | **Security Settings, Session, and Step-Up Policy.** Super Administrator configures fail-closed second factor, session timeouts/lock, step-up, lockout, revocation within safe bounds that cannot weaken protections. | Super Administrator; System | Partially Implemented | Sensitive operations without step-up denied; policy cannot weaken below bounds. | admin_core.dart; functions/totp.ts |


### Requirement status by module

| Module | FRs | Fully | Partially | UI Only | Not Implemented | Broken | Requires Verification |
|---|---:|---:|---:|---:|---:|---:|---:|
| Authentication and Account Management | 10 | 4 | 5 | 0 | 1 | 0 | 0 |
| Customer Module | 8 | 5 | 3 | 0 | 0 | 0 | 0 |
| Professional Module | 8 | 1 | 7 | 0 | 0 | 0 | 0 |
| Professional Verification and Approval | 7 | 0 | 5 | 0 | 2 | 0 | 0 |
| Service Categories | 6 | 0 | 4 | 0 | 1 | 0 | 1 |
| Service Requests | 8 | 0 | 6 | 0 | 1 | 1 | 0 |
| Bidding and Counteroffers | 10 | 0 | 7 | 0 | 3 | 0 | 0 |
| Booking Management | 8 | 0 | 5 | 0 | 2 | 1 | 0 |
| Chat and Communication | 7 | 2 | 4 | 0 | 0 | 1 | 0 |
| Maps, Location and Live Tracking | 8 | 2 | 4 | 1 | 1 | 0 | 0 |
| Wallet and Transactions | 7 | 0 | 0 | 0 | 7 | 0 | 0 |
| Safepay Integration | 6 | 0 | 0 | 0 | 6 | 0 | 0 |
| Commission Management | 7 | 0 | 0 | 0 | 7 | 0 | 0 |
| Service Completion and Disputes | 7 | 0 | 2 | 0 | 5 | 0 | 0 |
| Reviews and Ratings | 6 | 0 | 3 | 0 | 1 | 2 | 0 |
| Notifications | 6 | 0 | 4 | 1 | 1 | 0 | 0 |
| Administrator Dashboard | 10 | 0 | 8 | 0 | 2 | 0 | 0 |
| Reports and Analytics | 6 | 0 | 4 | 0 | 2 | 0 | 0 |
| Support and Moderation | 6 | 0 | 2 | 0 | 2 | 2 | 0 |
| Platform Configuration | 6 | 0 | 3 | 0 | 2 | 1 | 0 |
| **Total** | **147** | **14** | **76** | **2** | **46** | **8** | **1** |

---

## 3. Non-functional requirements

Numeric targets are baseline targets for owner confirmation unless they restate an approved decision; owner may revise them before release acceptance.
They make performance and quality testable rather than asserted.

| ID | Requirement | Measure |
|---|---|---|
| NFR-SEC-001 | TLS for all client–server and server–provider communication; no cleartext for auth, codes, payments, or personal data | Test/inspection |
| NFR-SEC-002 | Passwords stored only as strong salted hashes by identity provider; never store or log plaintext passwords, codes, tokens, or card data | Test/inspection |
| NFR-SEC-003 | Email verification tokens/codes single-use, time-limited, attempt-limited server-side, rate-limited per account, email, and network source | Code validity ≤10 min; ≤5 failed attempts per code |
| NFR-SEC-004 | Administrator second factor enforced server-side and fails closed; no sensitive admin access on password alone | Test/inspection |
| NFR-SEC-005 | Sensitive admin actions authorised server-side by role/permission and written to a tamper-resistant audit log clients cannot create, edit, or delete | Test/inspection |
| NFR-SEC-006 | Authorisation checked server-side on every read and write; hiding UI is not access control | Test/inspection |
| NFR-SEC-007 | Rate limiting and abuse controls on registration, login, verification, password reset, bidding, chat, notifications, support, payment initiation | Test/inspection |
| NFR-SEC-008 | Release builds signed with owner-controlled keys; debug signing is release-blocking; signing secrets never committed | Test/inspection |
| NFR-SEC-009 | Dependencies reviewed for known vulnerabilities before release and periodically after; Critical/High exploitable findings block release unless owner risk-accepts | At least monthly |
| NFR-SEC-010 | Authorisation suite passes pre-production: cross-user, role escalation, suspended, unapproved professionals, admin step-up | Test/inspection |
| NFR-PRI-001 | CNIC/identity documents private, over TLS, accessible only to owning professional and authorised admins via time-limited access; no public/guessable URLs | Test/inspection |
| NFR-PRI-002 | Exact address only to customer, authorised admins, selected professional after acceptance; bidders get area/approximate location | Test/inspection |
| NFR-PRI-003 | Professional's exact base location not publicly readable; discovery uses coarse area or rounded coordinates | Test/inspection |
| NFR-PRI-004 | Live location requires explicit consent, clear active indicator, automatic stop at service end or user stop, approved retention period only | Retention: OD-08 |
| NFR-PRI-005 | Chat messages/media accessible only to participants and authorised admins for safety, dispute, or legal reasons, audit-logged | Test/inspection |
| NFR-PRI-006 | Personal data collected only for stated purposes, covered by privacy notice, exportable/deletable under FR-AUTH-010 and OD-09 | Test/inspection |
| NFR-PRI-007 | Analytics/logs exclude passwords, codes, tokens, CNIC numbers/images, exact addresses, chat content, payment secrets | Test/inspection |
| NFR-PERF-001 | Primary screens (home, search, requests, bookings, chat inbox) load promptly on mid-range Android, stable 4G, excluding provider outages | Loading state ≤1 s; initial load ≤3 s, 95th percentile |
| NFR-PERF-002 | Bid submission/selection, booking acceptance, completion, dispute submission complete or return clear error; duplicate taps create no duplicates | ≤5 s at 95th percentile, normal load |
| NFR-PERF-003 | Growable lists use pagination/bounded queries; no unbounded streams | Test/inspection |
| NFR-PERF-004 | Images compressed/resized for upload, cached for display; single attachment limit and progress/retry defined in Section 5, enforced client- and server-side | Test/inspection |
| NFR-PERF-005 | Live tracking updates balance usefulness and battery; degrade gracefully without GPS/network | Every 10–30 s while moving |
| NFR-REL-001 | Money/state transitions (winner selection, acceptance, commission reserve/deduct/release, wallet credit) atomic/transactional and idempotent under retries and duplicate events | Test/inspection |
| NFR-REL-002 | Failed writes shown as failed with retry; never substitute demo data or report unconfirmed success | Test/inspection |
| NFR-REL-003 | Core-journey service availability, excluding announced maintenance, subject to owner confirmation and provider capability | 99.5% monthly |
| NFR-REL-004 | Growth without architectural change, load-tested before scale claims | ≥10,000 users; 1,000 approved professionals; 500 concurrent sessions |
| NFR-REL-005 | Scheduled jobs (bid expiry, dispute-window closing, notification retries) idempotent, monitored, alerting on repeated failure | Test/inspection |
| NFR-REL-006 | Offline/interrupted connectivity preserves input where practical, marks unsent items, reconciles on reconnect without duplicates | Test/inspection |
| NFR-USE-001 | Primary tasks completable via guided flow: progress, plain-language validation, clear next action | Test/inspection |
| NFR-USE-002 | Data screens have loading/empty/error/retry states; errors say what happened/what to do, no internal codes/stack traces | Test/inspection |
| NFR-USE-003 | Consistent terminology across customer, professional, admin experiences for request, bid, booking, completion, dispute, wallet, commission states | Test/inspection |
| NFR-ACC-001 | Text usable at large system font scaling without losing essential actions; adequate touch targets where practical | 200% font scaling; targets ≥44×44 logical px |
| NFR-ACC-002 | Status never conveyed by colour alone; also labelled in text; essential-text contrast meets WCAG 2.1 AA where practical | WCAG 2.1 AA |
| NFR-ACC-003 | Interactive elements on primary journeys have accessible labels for screen readers | Test/inspection |
| NFR-COMP-001 | Tested on owner-approved Android range and low/mid/high-end devices before release; iOS not claimed supported until configured, signed, tested | Test/inspection |
| NFR-COMP-002 | Handles small/large phone screens, portrait primary, safe areas, keyboard overlap without hiding essential actions | Test/inspection |
| NFR-MAIN-001 | Business rules implemented once in server-side logic or shared validated modules, not duplicated inconsistently across clients/prototypes/legacy | Test/inspection |
| NFR-MAIN-002 | Analysis, unit/widget, backend/rules, integration smoke tests in CI | Every main-branch change |
| NFR-MAIN-003 | Environment-varying configuration (endpoints, public client identifiers, feature flags) environment-managed; secrets server-side only | Test/inspection |
| NFR-MAIN-004 | Dead prototype/legacy code removed or archived outside product tree under approved cleanup | Test/inspection |
| NFR-DATA-001 | Financial/booking records append-oriented; corrections are new ledger/audit entries, never silent history edits | Test/inspection |
| NFR-DATA-002 | Wallet, commission, payment-verification, dispute, approval, sensitive admin records carry actor, timestamp, previous/new state, reason where applicable | Test/inspection |
| NFR-DATA-003 | Production backups encrypted, access-controlled, restore-tested; recovery objectives owner-confirmed | Backup at least daily; restore test at least quarterly; target RPO ≤24 h, RTO ≤8 h |
| NFR-DATA-004 | Rating aggregates recomputed or transactionally maintained server-side so averages match eligible reviews | Test/inspection |
| NFR-DATA-005 | Clock-dependent rules (bid expiry, dispute window) use server time, not device time | Test/inspection |
| NFR-AUD-001 | Admin audit records retained for owner-approved period, searchable by administrator, action, target, date | Retention: owner-approved period |
| NFR-AUD-002 | Detect and alert on integrity anomalies: duplicate wallet credits, negative balances, multiple winners per request, reviews without eligible bookings | Test/inspection |

## 4. Business rules

| ID | Rule |
|---|---|
| BR-001 | **Physical services only:** only physical, real-world services in admin-managed categories; no digital/online freelancing categories created, listed, searched, or bid upon. |
| BR-002 | **Email verification only:** customers and professionals verify email; no SMS/phone verification required; phone, if collected, is optional contact only. |
| BR-003 | **Registration is not approval:** eligibility only after admin approval of profile and CNIC/identity documents; pending/rejected/suspended professionals get/win no customer work. |
| BR-004 | **Identity privacy:** CNIC/identity documents are private verification records, never public profile content. |
| BR-005 | **Eligible bidding:** only approved, email-verified, non-suspended professionals whose skills match the category (and any approved coverage rule) may view open-request details and bid. |
| BR-006 | **One winner:** exactly one professional wins a request; selection is atomic; afterwards no other bid can be accepted. |
| BR-007 | **Bid visibility:** open bids only to owning customer, authorised admins, eligible professionals for that request; never public/ineligible/unrelated users. |
| BR-008 | **Bid duration:** admin manages duration presets (create/deactivate); default 24 hours; countdown starts when request is published and visible to eligible professionals. |
| BR-009 | **One extension:** one extension of 24 additional hours under FR-BID conditions; no second extension. |
| BR-010 | **Counteroffer consent:** counteroffer price is agreed only when the professional explicitly accepts; customer cannot accept their own counteroffer for the professional. |
| BR-011 | **Selection then acceptance:** selection creates booking awaiting acceptance; confirmed/active only on winner acceptance under BR-013, unless approved future rule states otherwise. |
| BR-012 | **Chat after bid:** customer–professional chat for a request opens after that professional bids; no bid relationship, no chat access. |
| BR-013 | **Wallet gate and reserve:** on booking acceptance, check wallet balance and reserve commission; insufficient available balance blocks acceptance. |
| BR-014 | **Direct service payment:** customer pays professional directly; Hunar does not collect, hold, escrow, or guarantee service payment; in-app records are declarations, not custody. |
| BR-015 | **One global commission:** one platform-wide rate, initially 5%, admin-configurable; no per-category rates unless separately approved; changes prospective per FR-COMM, never rewriting existing reserves/deductions. |
| BR-016 | **Commission lifecycle:** reserved on acceptance, deducted on completion, released only under approved cancellation/decline/dispute outcome; stays deducted while a dispute is undecided. |
| BR-017 | **Wallet funding only:** top-ups only via Safepay card payment or admin-verified bank transfer; no other gateway approved; wallet funding is not service payment. |
| BR-018 | **Exactly-once credit:** each verified top-up credits the wallet exactly once despite duplicate callbacks, retries, or admin double-action. |
| BR-019 | **Withdrawals unresolved:** no withdrawal/payout promise, provider, fee, or timeline approved in this version; balances exist for commission obligations until a separate approved policy. |
| BR-020 | **Immediate completion:** professional marking a physical service complete makes the booking COMPLETED immediately; no automatic 24-hour completion. |
| BR-021 | **12-hour dispute window:** customer may dispute within 12 hours after completion; admin reviews and decides; late disputes have no automatic right; exceptions need owner approval. |
| BR-022 | **Review eligibility:** only eligible completed bookings, once per booking, bound to its professional; fabricated/self/duplicate/ineligible reviews prevented server-side. |
| BR-023 | **Location privacy/consent:** exact address only after acceptance, to selected professional; live tracking only during eligible active service with consent, indication, stop controls; static pin ≠ live tracking. |
| BR-024 | **No silent demo success:** demo data never presented as live request, bid, booking, message, payment, or approval; live failure shown as failure. |
| BR-025 | **Administrator authority:** sensitive decisions need authenticated, authorised, second-factor-verified, audit-logged access; approval/bank-transfer/dispute decisions final within platform, subject to approved appeal policy. |
| BR-026 | **Suspension effect:** suspended customer/professional loses transactional access per Sections 2 and 8; suspension does not erase financial, dispute, or audit records. |
| BR-027 | **Maintenance mode honesty:** if enabled, maintenance mode actually restricts defined actions with a clear message; a no-op setting is not presented as a control. |
| BR-028 | **Self-dealing prohibition:** no creating a request and bidding on, winning, completing, disputing, or reviewing it through any account/role combination controlled by the same person, where detectable under approved identity rules. |

## 5. External integrations

Required capability ≠ current implementation: current technology is evidence, not a mandate. Firebase is current only; the friend's existing project/configuration is not a requirement and must not enter production without owner ownership/review. No project IDs/keys are specified.

| Integration | Purpose | Requirement | Current evidence/status |
|---|---|---|---|
| EI-01 Mobile app UI | Customer/professional experience | Consistent Flutter experience, role-appropriate navigation, states, accessibility per Section 3; prototype/legacy screens must not ship as product screens | Flutter app in `lib/features/`, `lib/core/`; `lib/screens/` prototypes are not product UI |
| EI-02 Administrator interface | Admin console/flavour | Second factor, module permissions, queues, configuration, reports, audit; server-side authorisation mandatory | In-app admin flavour (`ADMIN_BUILD`) in `lib/features/admin/`; legacy web admin orphaned |
| EI-03 Authentication | Registration and sessions | Email/password, email verification, login/logout, password reset, session management, admin second factor fail-closed; email only for users, phone not a gate; provider owner-managed | Firebase Auth plus custom email-code service and phone-OTP paths in code |
| EI-04 Backend data/business logic | Transactional core | Transactional storage, server-side validation, scheduled expiry, notifications, audit, integrity checks behind authenticated APIs/rules; vendor not mandated; client writes must not bypass trust rules | Firestore, Cloud Functions, security rules in repo (current only) |
| EI-05 File/image/document storage | Documents/media | Private identity documents, chat media, attachments, profile/portfolio images; type/size validation; time-limited authorised access; private design required before verification acceptance | Cloud storage narrowly for chat media/branding; profile photo as data URL; no CNIC upload |
| EI-06 Maps/location | Discovery/tracking | Maps, place search/geocoding, reverse geocoding, distance/radius, routing, consented live updates; terms/keys owner-managed | Open tiles, place search, GPS, picker, radius filter; static chat pin; live tracking/routing required |
| EI-07 Safepay card wallet funding | Professional wallet top-ups by card only | Hosted card checkout, signed webhook/callback verification, idempotent exactly-once credit, reconciliation; only approved card provider; no card data on Hunar client/servers beyond provider-hosted flow | Not implemented; manual registration-fee references are not this interface |
| EI-08 Bank-transfer verification | Professional wallet top-ups by transfer | Professional submits proof/reference; admin verifies against owner bank records, approves/rejects; exactly-once credit; bank details/procedure are operational owner inputs, not embedded secrets | Manual fee-reference verification exists for a different purpose |
| EI-09 Email delivery | Verification/account email | Verification, reset, important account/transaction emails; anti-enumeration, rate limits, delivery monitoring; owner-managed domain/provider, SPF/DKIM/DMARC pre-launch | Provider email links plus custom email-code backend |
| EI-10 Push notifications | Event alerts | Token registration, permission handling, push for bids/bookings/chat/disputes/wallet, deep links, preference enforcement, token lifecycle and invalid-token cleanup | In-app notifications only; push dependency declared but unused |
| EI-11 Support contact channels | User support | In-app tickets as primary record; optional approved phone/email/help content; no personal numbers hardcoded as platform support identity | Help screen with external deep links and static FAQ; admin ticket queue without user creation |

All integrations: timeouts, safe retry-with-idempotency, error mapping, monitoring, no false success on provider failure. Webhooks/callbacks signature-authenticated (or equivalent), replay-protected, exactly-once. Public client identifiers restricted by app identity/quota where supported; secrets server-side only. Uploads enforce type/size/ownership server-side, reject executable/unsafe content, malware-scan before download where practical. Deep links open only authorised content, else login/access-denied without leaking details.

## 6. Data requirements

Logical, vendor-independent model (documents, relational, or both if integrity/transactions/privacy/audit hold). Server time governs publication, bid closing, extension, completion, dispute deadlines. Money: integer minor units/exact decimals, never binary floating point for ledgers; commission rounding documented (target: half-up to nearest paisa, owner-confirmed). Deletion must not erase wallet/commission/booking/dispute/review-integrity/audit records; personal data anonymised per FR-AUTH-010 and OD-09. Public/private professional data separable; transitions validate actor/state/eligibility server-side and are recorded.

| Entity | Purpose | Key relationships |
|---|---|---|
| User | Identity: email, verification, status, timestamps; password hash at identity provider only | Customer/professional profiles link to it |
| CustomerProfile | Display name, photo, optional phone, saved addresses (private), notification preferences | Belongs to User |
| ProfessionalProfile | Bio, experience, coarse area, private base location, availability, approval, rating aggregate | Belongs to User; categories via ProfessionalSkill; public view excludes exact location/documents |
| ProfessionalSkill | Services and indicative prices per category | Links professional to physical ServiceCategory (many-to-many) |
| ProfessionalDocument | CNIC front/back, certificates; private file reference, review status/reason | Belongs to professional; admin access audit-logged |
| ServiceCategory | Admin-managed category, physical/active flags, sort order, optional guide price | Only physical active categories transactable; classifies skills and requests |
| ServiceRequest | Description, private location/coarse area, schedule, attachments, status, bid window/extension | Customer + category; many Bids; ≤1 winning Bid/Booking |
| Bid | Price, message, estimated duration, status | Belongs to request and professional; unique active bid per professional per request unless revision rules allow versions |
| Counteroffer | Proposed price/terms and response | Belongs to Bid; agreed only on professional acceptance |
| Booking | Agreed price, status, acceptance/start/completion times, dispute deadline | One per request; links customer, professional, winning bid, commission record |
| ChatRoom | Request-scoped conversation, optional booking link, status | Created after bid from a Bid; participants only; many messages |
| ChatMessage | Type, body, media, sent/read/edit/delete times | ChatRoom; media private to participants |
| Wallet | Currency, available/reserved balances, status | One per professional; balances derived from and reconciled to ledger |
| WalletTransaction | Append-only ledger entry with idempotency key and actor | Belongs to Wallet; references source record |
| CommissionRecord | Rate, base, amount, state (reserved/deducted/released/disputed) and timestamps | One per booking unless approved correction entries used |
| PaymentVerificationRecord | Safepay/bank-transfer evidence, reference, status, verifier, idempotency key | Links evidence to WalletTransaction; duplicates rejected |
| Dispute | Reason, evidence, status, admin decision | Belongs to booking; one active dispute per booking; within window unless approved exception |
| Review | Rating, text, moderation status; booking-derived unique key | Exactly one eligible review per booking, bound to its customer/professional |
| Notification | Type, title, body, deep link, read/delivery state | Recipient User; push tracked separately where practical |
| SupportTicket | Category, subject, status, priority, assignee | Raised by User; many SupportMessages |
| SupportMessage | Body and attachments | Belongs to ticket; participants and authorised admins only |
| Announcement | Audience, title, body, active window, status | Admin-managed; delivery recorded |
| BidDurationPreset | Label, duration hours, default/active flags | Admin-managed; default 24 hours; used by ServiceRequest |
| PlatformSetting | Key/value/version for commission rate, maintenance mode, support content | Changes audit-logged |
| AdminAuditRecord | Admin action, target, previous/new state, reason, lawful context | Append-only, server-written |
| Report | Reporter, target, reason, status, moderation outcome | Filed by User for user/chat/review moderation |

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
    PAYMENT_VERIFICATION_RECORD ||--o| WALLET_TRANSACTION : credits
    USER ||--o{ NOTIFICATION : receives
    USER ||--o{ SUPPORT_TICKET : raises
    SUPPORT_TICKET ||--o{ SUPPORT_MESSAGE : contains
    USER ||--o{ REPORT : files
    USER ||--o{ ANNOUNCEMENT : creates
    USER ||--o{ PLATFORM_SETTING : updates
    USER ||--o{ ADMIN_AUDIT_RECORD : performs
```

**Professional approval:** Draft → PendingReview (submit profile and CNIC) → Approved, or Rejected with reason → PendingReview on correction/resubmission; Approved ⇄ Suspended (admin suspend/reinstate).

**Request/bid/booking:** Draft → Open on publish (countdown starts; one 24 h extension) → WinnerSelected / Expired / Cancelled; WinnerSelected → BookingAwaitingAcceptance → Confirmed (accept + reserve) or Declined (no reserve); Confirmed → OnTheWay → InProgress, or Confirmed → InProgress → Completed on mark-complete (deduct); Confirmed → Cancelled via approved path (release); Completed → Disputed → Completed on admin decision.

**Dispute:** WindowOpen on completion → Raised within 12 hours → UnderAdminReview → Decided; or WindowOpen → ClosedNoDispute after 12 hours.

---

## 7. Use cases

### UC-01 Customer registration and email verification
**Actor:** Guest/Customer, System, email provider.
**Precondition:** Not signed in; email not already registered as a customer under the approved account model.
**Main flow:** 1 Select customer registration → 2 Enter name, email, password → 3 System validates and creates unverified account → 4 System sends verification link/code → 5 Customer verifies within validity period → 6 System marks email verified server-side → 7 Customer completes profile and reaches home.
**Alternative:** Invalid/expired code: clear error and rate-limited resend. Existing email: non-enumerating response with login/reset options. No phone/SMS verification fallback.
**Postcondition:** Verified customer account exists; unverified accounts cannot publish requests, bid, chat, or transact.

### UC-02 Professional registration
**Actor:** Guest/Professional, System.
**Precondition:** Not signed in as the professional account being created.
**Main flow:** 1 Select professional registration → 2 Register and verify email → 3 Enter profile, physical skills/categories, services, experience, area, availability → 4 Upload CNIC/identity documents to private storage → 5 Submit for administrator review → 6 System sets Pending Review and notifies professional and administrators.
**Alternative:** Incomplete profile/documents: draft saved, missing items listed, submission blocked. Non-physical category: selection prevented. Duplicate-identity signals: flagged for review.
**Postcondition:** Professional is pending, not approved, and ineligible for customer-facing transactions.

### UC-03 Professional verification by administrator
**Actor:** Administrator, Professional, System.
**Precondition:** Professional is Pending Review with profile/documents submitted; administrator is authenticated with second factor and verification permission.
**Main flow:** 1 Open verification queue → 2 Review profile, skills, and CNIC via private time-limited access → 3 Approve → 4 System sets Approved, records reviewer/time, audit-logs, notifies professional → 5 Professional becomes eligible for matching requests, subject to availability and wallet rules.
**Alternative:** Reject with recorded reason; professional may correct and resubmit. Unreadable documents: request re-upload. Second factor unavailable: sensitive access denied (fail closed).
**Postcondition:** Decision, reason, reviewer, and timestamp recorded; documents remain private.

### UC-04 Customer creates a service request
**Actor:** Customer, System, eligible professionals.
**Precondition:** Customer is email-verified, active, not suspended; category is an active physical category.
**Main flow:** 1 Select physical category → 2 Describe work, add attachments, location, preferred timing → 3 Review approximate-area disclosure and publish → 4 System validates, stores exact location privately, sets closing time from preset (default 24 hours), starts countdown when visible → 5 Notify eligible professionals → 6 Customer sees open request and bids.
**Alternative:** Validation failure: fields identified, input preserved. No eligible professionals: request stays open until expiry/extension/cancellation; customer informed honestly. Publish failure: error and retry, no demo substitute.
**Postcondition:** Open request with server-recorded publication/closing times; exact address not public.

### UC-05 Professional submits a bid
**Actor:** Professional, Customer, System.
**Precondition:** Professional is approved, email-verified, active, skill-matched; request open within bid window.
**Main flow:** 1 Open eligible request (category, description, approximate area, timing, permitted bid visibility) → 2 Enter price, message, duration/availability → 3 System validates eligibility/window server-side and records bid → 4 Notify customer → 5 Per-bid chat becomes available.
**Alternative:** Closed window/ineligible: rejected with reason. Duplicate active bid: edit/withdraw existing bid instead. Invalid price: validation error, input preserved.
**Postcondition:** One active bid from the professional exists; customer can compare it; per-bid chat available.

### UC-06 Customer selects a professional
**Actor:** Customer, winning/other bidding professionals, System.
**Precondition:** Request open; at least one valid bid; customer owns the request.
**Main flow:** 1 Compare bids, profiles, ratings, prices, messages → 2 Optionally counteroffer; professional accepts/declines → 3 Select one bid as winner → 4 System atomically marks it selected, closes request to new bids, rejects/expires other bids, creates booking awaiting professional acceptance → 5 Notify winning and losing professionals.
**Alternative:** Racing selections: exactly one succeeds. Withdrawn/expired bid: selection fails; choose another valid bid if still open. Accepting own counteroffer without professional consent: blocked.
**Postcondition:** Exactly one winner; booking awaits professional acceptance; no second winner possible.

### UC-07 Customer–professional chat
**Actor:** Customer, Professional, System.
**Precondition:** Professional has bid on the customer's request; both accounts active.
**Main flow:** 1 Open per-bid conversation → 2 Exchange text/supported media → 3 System shows delivery/read state where supported and notifies per preferences → 4 After selection and booking acceptance, winning conversation continues as booking conversation.
**Alternative:** Unauthorised access denied without leaking content. Send failure marked failed with retry; never converted to demo. Abuse: block/report and administrator moderation.
**Postcondition:** Messages/media stored privately for participants only.

### UC-08 Professional wallet funding
**Actor:** Professional, Safepay or bank, Administrator (bank transfer), System.
**Precondition:** Professional active; wallet exists; method is Safepay card or bank transfer.
**Main flow:** Safepay: 1 Enter amount → 2 System creates pending payment and redirects to hosted checkout → 3 Pay by debit/credit card → 4 Signed webhook/callback received → 5 System verifies signature, amount, reference and credits exactly once with ledger entry → 6 Balance/history updated. Bank: 1 Transfer to owner-controlled account → 2 Submit amount, reference, proof → 3 Administrator verifies (UC-09) → 4 Credit exactly once on approval.
**Alternative:** Failure/cancellation: no credit, clear status, retry allowed. Duplicate webhook: acknowledged without duplicate credit. Mismatch: held for administrator review, not auto-credited.
**Postcondition:** Balance and auditable history reflect each verified top-up exactly once; this is not customer service payment.

### UC-09 Administrator verifies a bank transfer
**Actor:** Administrator, Professional, System.
**Precondition:** Pending transfer with amount, reference, proof; administrator has wallet-verification permission and second-factor session.
**Main flow:** 1 Open pending transfer → 2 Check owner bank records for matching amount/reference → 3 Approve → 4 System credits wallet exactly once, links payment to ledger, audit-logs, notifies professional.
**Alternative:** No matching credit: reject or request corrected proof with reason; no credit. Duplicate reference: second credit blocked and flagged. Missing permission/step-up: denied.
**Postcondition:** Transfer approved/rejected with reviewer, time, reason; wallet history consistent.

### UC-10 Professional accepts a booking
**Actor:** Professional, Customer, System.
**Precondition:** Booking awaiting acceptance; professional is the winning, approved, active professional; agreed price and commission rate known.
**Main flow:** 1 Review booking and location-disclosure rules → 2 Accept → 3 System calculates commission, checks available balance, atomically reserves commission and confirms booking → 4 Exact address becomes visible → 5 Notify customer; live-tracking eligibility begins under service rules.
**Alternative:** Insufficient balance: acceptance blocked with required top-up and funding path; booking remains awaiting acceptance subject to open timeout policy. Decline: customer notified; request handling per approved policy (re-opening undecided). Concurrent accept/decline: one transition succeeds.
**Postcondition:** Confirmed booking with commission reserved, or recorded decline/block with no reserve.

### UC-11 Professional completes a service
**Actor:** Professional, Customer, System.
**Precondition:** Booking confirmed/in progress; professional assigned and active.
**Main flow:** 1 Update progress as applicable → 2 Mark complete → 3 System immediately sets COMPLETED, records server time, deducts reserved commission, stops tracking, starts 12-hour dispute window → 4 Notify customer, who may acknowledge, dispute in-window, review when eligible → 5 Customer pays professional directly outside Hunar custody; any declaration is a record only.
**Alternative:** Disagreement: dispute within 12 hours (UC-12); commission stays deducted. Wrong actor/state: denied. Network failure: not shown recorded until server confirms.
**Postcondition:** COMPLETED with commission deducted and dispute deadline recorded; no 24-hour auto-completion.

### UC-12 Customer raises a dispute
**Actor:** Customer, Professional, Administrator, System.
**Precondition:** Booking COMPLETED; server time within 12 hours of completion; no active dispute for the booking.
**Main flow:** 1 Open completed booking, select raise dispute → 2 Choose reason, describe issue, attach evidence → 3 System records dispute, notifies professional/administrators, marks commission disputed while remaining deducted → 4 Professional may respond with evidence.
**Alternative:** Window expired: deadline and any approved exception/support path explained; no automatic dispute right created. Duplicate: existing dispute shown. Upload failure: draft preserved, retry offered.
**Postcondition:** Active dispute for administrator review; no automatic reversal.

### UC-13 Administrator resolves a dispute
**Actor:** Administrator, Customer, Professional, System.
**Precondition:** Active dispute; administrator has dispute permission and second-factor session; evidence available or response period passed under operational policy.
**Main flow:** 1 Review booking, bids, authorised chat, completion record, evidence, commission record → 2 Record decision and rationale → 3 System applies approved outcome, updates booking/dispute/commission states, audit-logs, notifies both parties.
**Alternative:** Insufficient evidence: request more, keep open. Outcome beyond approved policy (e.g. reversal/compensation): escalate to owner; no invented refund mechanism. Conflict of interest: reassign where staffing permits.
**Postcondition:** Dispute decided with rationale; parties notified; financial records match decision.

### UC-14 Administrator changes the global commission
**Actor:** Administrator, System, professionals.
**Precondition:** Administrator has platform-configuration permission and second-factor session; rate within owner-approved bounds.
**Main flow:** 1 Open settings, see current global rate (initially 5%) → 2 Enter new percentage, effective time, reason → 3 System validates, audit-logs old/new values, applies prospectively to bookings accepted after effective time → 4 Notify professionals via approved channels.
**Alternative:** Invalid rate rejected, current rate unchanged. Existing reserves/deductions unchanged. Missing step-up: denied.
**Postcondition:** One global rate active; historical records retain rate applied at acceptance.

## 8. Acceptance criteria

Production release requires evidence (tests, inspected configuration, owner-approved records), not merely existing screens.

### Accounts and verification
- [ ] Register, email-verify, log in/out, reset/change password, and restore valid sessions; unverified/suspended accounts cannot transact, even with a prior session.
- [ ] No SMS/phone verification required for registration, login, professional eligibility, or booking.
- [ ] Email verification is server-validated, single-use, attempt/rate-limited; clients cannot set verified/approval/role flags.
- [ ] Professionals cannot bid/win before administrator approval of profile and CNIC; rejection reason and resubmission work.
- [ ] CNIC/documents are private, short-lived authorised access only, never public/logged/listed; administrator views/downloads audit-logged; retention/deletion per approved schedule.
- [ ] Auth/reset/verification use anti-enumeration responses and rate limits; role/permission checks enforced server-side.

### Marketplace, bidding, and booking
- [ ] Only administrator-managed physical categories are transactable; non-physical categories cannot be selected, searched as services, or bid upon.
- [ ] Discovery by category/area/map/distance exposes only coarse location and public profile data—no exact address, documents, wallet, or private contact.
- [ ] Requests support description, location, timing, attachments; exact address stays private before acceptance; failed writes show honest errors/retry, never demo data.
- [ ] Only eligible approved professionals view open-request details and bid; bid visibility follows BR-007; one active bid per professional/request.
- [ ] Default bid duration 24 hours from publication/visibility; administrator presets work; exactly one 24-hour extension; expiry enforced server-side.
- [ ] Counteroffers require professional acceptance; winner selection is atomic—exactly one winner under concurrency tests; losing bids closed.
- [ ] Booking lifecycle enforced: selection → awaiting acceptance → acceptance with wallet check → confirmed/active → progress → immediate completion; history correctly shows open/booked/completed/cancelled/disputed, including Done.

### Chat and maps
- [ ] Chat opens only after a bid; rooms/messages/media participant-only with authorised, unguessable media access; text/media, delivery state, block/report, and moderation work.
- [ ] Map discovery, location selection, route guidance, and consent-based live tracking during eligible active service work on tested devices, with visible indicator/stop; a static pin is never presented as live tracking.
- [ ] Tracking stops per service rules; location history minimised/retained only per approved policy; exact/live location never publicly readable.

### Wallet, commission, and Safepay
- [ ] Wallet funding only by Safepay card and administrator-verified bank transfer; no other gateway/fee channel presented as funding.
- [ ] Safepay webhooks signature-verified, replay-protected, amount/reference-checked, idempotent; duplicate webhooks/references never double-credit; mismatches held for review.
- [ ] One global commission, initially 5%, administrator-configurable prospectively with audit; reserves on acceptance, deducts on completion, releases only under approved outcomes.
- [ ] Insufficient balance blocks acceptance with clear funding path; sufficient balance reserves atomically; balances/ledger server-validated, corrections as new entries with actor/reason.
- [ ] Customers pay professionals directly; no flow presents Hunar as collecting, holding, or escrowing service payment.
- [ ] Withdrawals are not promised or implemented until a separate approved provider/policy exists (unresolved, OD-01).

### Completion, disputes, and reviews
- [ ] Professional completion immediately records COMPLETED with server time, stops tracking, deducts commission, starts 12-hour dispute window; no 24-hour auto-completion; wrong actor/state denied.
- [ ] In-window disputes accept reason/evidence, notify parties/administrators, allow professional response, and keep commission deducted until administrator decision with rationale.
- [ ] Reviews only once per eligible completed booking, bound to correct professional; no self/fabricated reviews; aggregates server-maintained; moderation effective.
- [ ] Anomaly checks flag negative balances, duplicate credits, multiple winners, ineligible reviews, and commission records without bookings.

### Admin and support
- [ ] Administrators are individually attributable, least-privilege, second-factor protected, fail-closed, with step-up for sensitive actions; direct backend writes cannot bypass.
- [ ] Within permissions, administrators manage users, professionals/verification, categories, requests/bookings, bid presets, commission, wallets, payment verification, disputes, reviews/reports, announcements, support, maintenance, settings.
- [ ] Users create/view/reply to support tickets; administrators triage/respond/close; maintenance mode actually restricts defined actions.
- [ ] Push and in-app notifications deliver bid/booking/chat/dispute/wallet/announcement events per preferences, with working deep links and token lifecycle.
- [ ] Sensitive actions appear in a tamper-resistant, server-written audit log; reports accurate beyond small caps or paginated/exportable.

### Quality and release
- [ ] No open Critical/High defects against this SRS; Medium defects have owner-approved workarounds/deferrals.
- [ ] Analysis, unit/widget, backend/security-rules, and integration smoke tests pass in CI for the release commit, recorded with commit identifier.
- [ ] Authorisation tests prove cross-user, unapproved-professional, suspended-user, and administrator-bypass attempts fail; uploads type/size-checked server-side.
- [ ] Release builds owner-signed, with no prototype/demo screens, server secrets, debug signing, or another person's backend configuration.
- [ ] Owner-managed backend, email domain, maps, push, Safepay, bank, app-store, and signing accounts configured; privacy/terms, support process, backup-restore test, incident contacts ready.
- [ ] Launch-affecting open decisions decided and incorporated by SRS revision, or explicitly deferred with the feature disabled and not promised.

## 9. Existing implementation gaps and open decisions

### 9.1 Gap register

Inspected commit `main` @ `8285507`; a screen's existence does not prove a feature works, and deployed-backend behaviour remains runtime-unverified where noted.

| Gap | Requirement(s) | Current → Required | Severity |
|---|---|---|---|
| GAP-01 | FR-ADMIN-001, FR-CONFIG-006 | Admin second factor fails open and direct writes bypass it → server-enforced, fail-closed second factor/step-up for all sensitive admin actions | Critical |
| GAP-02 | FR-BOOK-001, FR-REV-001, FR-REV-006 | Client-asserted booking/review integrity; fabricated bookings, self-completion, unlimited fake reviews possible → server-validated creation/transitions, one eligible review per booking | Critical |
| GAP-03 | FR-AUTH-003, FR-AUTH-004 | Email code has no server attempt limit; verification flags client-writable, not authoritative → server-validated, single-use, attempt/rate-limited, authoritative verified flag; no phone gate | Critical |
| GAP-13 | FR-WALLET-001..007 | No wallet, ledger, bank-transfer top-up, or balance gate → wallet with auditable ledger and exactly-once verified credits | Critical |
| GAP-14 | FR-SAFEPAY-001..006 | No Safepay; manual fee references use non-approved channels → Safepay card top-ups with verified idempotent webhooks only | Critical |
| GAP-15 | FR-COMM-001..007, FR-BOOK-002 | No commission config/reserve/deduction/release/balance block → one global rate initially 5%, reserve on acceptance, deduct on completion, block if insufficient | Critical |
| GAP-24 | NFR-SEC-008, NFR-COMP-001 | Debug-signed releases; iOS config/permissions absent; no CI → owner release signing, tested platforms, CI quality gates | Critical |
| GAP-04 | FR-AUTH-001, FR-AUTH-002, FR-AUTH-005 | Phone/SMS registration, login, reset verification paths exist → email verification only; phone never mandatory; migrate affected accounts | High |
| GAP-05 | FR-VERIF-001, FR-VERIF-002 | No CNIC/portfolio upload; approval without document evidence → private CNIC submission and administrator review before approval | High |
| GAP-06 | FR-CAT-005, FR-CAT-004, FR-PROF-002 | Non-physical categories included; hardcoded single-trade selection → physical-only administrator-managed categories; multi-skill selection from live list | High |
| GAP-07 | FR-REQ-004, FR-BID-009, FR-BID-010 | Short/hardcoded expiry ignored in lists; no presets/countdown/extension → admin presets, 24h default, one +24h extension, server expiry enforcement | High |
| GAP-08 | FR-BID-006, FR-BID-007, FR-BID-008 | Customer can accept own counteroffer; non-transactional acceptance leaves offers pending → professional consent and atomic single-winner selection with losing-bid closure | High |
| GAP-09 | FR-BOOK-008, FR-CUST-008 | Done tab unreachable; request status never leaves booked → accurate completed/cancelled/disputed booking history | High |
| GAP-10 | FR-REQ-004, FR-CHAT-007 | Failed request/chat writes silently become demo data → honest failure/retry, demo isolation, no substitution for live writes | High |
| GAP-11 | FR-MAP-004, FR-MAP-005, FR-VERIF-002 | Approved-worker records world-readable incl. exact base location → coarse public location; exact address only after acceptance; private documents | High |
| GAP-12 | FR-MAP-006, FR-MAP-007, FR-MAP-008 | Single static pin; no live tracking/route guidance → consent-based live tracking in active service, stop controls, routing, retention | High |
| GAP-16 | FR-DISP-001..007 | Customer can force completion; no 12h window/evidence/admin decision/commission hold → immediate COMPLETED, 12h dispute, admin decision, commission held deducted | High |
| GAP-17 | FR-NOTIF-002, FR-NOTIF-005 | Push claimed but no token/messaging code; preferences decorative → real push plus in-app notifications, preference enforcement, deep links | High |
| GAP-18 | FR-SUPPORT-001, FR-SUPPORT-003, FR-CONFIG-003 | Admin queue without user ticket creation; maintenance toggle write-only → ticket create/reply workflow; maintenance enforcement | High |
| GAP-21 | FR-CHAT-006, FR-SUPPORT-005 | Chat media readable by any signed-in user; moderation incomplete → participant-only media, block/report, effective moderation | High |
| GAP-23 | FR-CONFIG-001, FR-CONFIG-002 | No bid-duration preset or global commission configuration → administrator-managed presets and one global rate with audit | High |
| GAP-25 | NFR-MAIN-002, NFR-SEC-010 | 262 Dart/37 JS tests exist unrun; no rules/integration tests; 104 golden failures committed → passing analysis/unit/widget/backend/rules/integration tests in CI | High |
| GAP-27 | EI-03, EI-04, OD-12 | Existing backend is another implementation's; deployed state/ownership/migration unverified → owner-managed backend with tested migration/cutover | High |
| GAP-19 | FR-AUTH-008, FR-AUTH-009, FR-AUTH-010 | Always starts at Welcome; suspended users ungated; no change password; deletion cascade incomplete → session-aware start, suspension gate, change password, complete deletion/anonymisation | Medium |
| GAP-20 | FR-CUST-005, FR-REQ-003, FR-PROF-004, FR-PROF-005 | Search lacks price/rating/availability filters; no request photos/portfolio; availability on/off only → approved filters, attachments, portfolio, working-hours availability | Medium |
| GAP-22 | FR-ADMIN-010, FR-REPORT-005, FR-REPORT-006 | Client-written/forgeable audit; client-computed capped analytics; no export → server-written audit, accurate paginated reports/export | Medium |
| GAP-26 | FR-CUST-004, FR-PROF-001 | Prototype screens/orphaned legacy projects duplicate real app → one identifiable product tree; prototype/legacy removed or archived, excluded from release | Medium |
| GAP-28 | FR-REV-003, FR-REV-005 | Rating aggregates unreliable; moderation integrity depends on GAP-02 → server-maintained aggregates and effective moderation | Medium |

### 9.2 Open decisions

Unresolved only; implementers must not invent these policies. **Withdrawals remain unresolved (OD-01): not offered or promised until provider/policy are approved.**

| ID | Decision needed | Interim rule |
|---|---|---|
| OD-01 | Withdrawals/payouts: provider, eligibility, fees, minimum, timeline, tax | Not offered or promised |
| OD-02 | Cancellation, no-show, late arrival, rescheduling, fees, commission release | No invented fees; approved administrator process only |
| OD-03 | Commission reversal/compensation after dispute outcomes | Stays deducted until administrator decision; mechanics need approval |
| OD-04 | Coverage geography, discovery radius, out-of-area rules | Claim only configured/tested areas |
| OD-05 | Materials/travel/tips/extras in commission base and agreed price | Base is agreed service charge until defined |
| OD-06 | Pricing guidance, taxes, invoicing/receipts, post-acceptance price changes | No tax/invoice promise beyond records produced |
| OD-07 | Chat media types, size limits, retention, administrator access | Conservative limits; retain for service/dispute/safety only |
| OD-08 | Tracking precision, update interval, history retention, offline behaviour | Consent-based active-service tracking; minimise retention |
| OD-09 | Retention periods, deletion/anonymisation schedule, export, legal review | Minimise collection; keep accountability records |
| OD-10 | Administrator role granularity, approval limits, separation of duties | Least privilege; step-up and audit |
| OD-11 | Safepay production/KYC, webhooks, settlement, top-up refunds/chargebacks, bank details | Sandbox/test only until owner accounts ready |
| OD-12 | Owner backend selection, migration, data migration, cutover | No production reliance on existing friend's configuration |
| OD-13 | Support hours, response targets, escalation, dispute deadlines | Publish only staffed commitments |
| OD-14 | Languages/localisation incl. Urdu; accessibility target | English only until localisation tested |
| OD-15 | App-store accounts, signing keys, minimum OS, release channels, updates | No store release without owner signing/accounts |
| OD-16 | Dual customer/professional role vs separate accounts; self-dealing detection | Enforce eligibility and self-dealing prohibition either way |
| OD-17 | Professional decline/timeout after selection; request re-opening | No invented timeout; owner/administrator process |
| OD-18 | Professional registration/listing fees, if any | No fee approved; existing fee flow not a requirement |
| OD-19 | Guest browsing scope before registration | Public information only |
| OD-20 | Voice/video calling | Out of scope this version |

### 9.3 Recommended fix order

1. **Trust and safety first:** GAP-01 (admin second factor), GAP-02 (booking/review integrity), GAP-03/GAP-04 (email-only verification), GAP-11/GAP-21 (location/document/chat privacy).
2. **Money module:** GAP-13 (wallet), GAP-14 (Safepay), GAP-15/GAP-23 (commission and configuration), with exactly-once ledger tests.
3. **Core journey correctness:** GAP-05/GAP-06 (CNIC, physical categories), GAP-07/GAP-08 (bid timing and single winner), GAP-09/GAP-10 (history, honest failures), GAP-16 (completion/disputes).
4. **Operations:** GAP-17 (push), GAP-18 (support/maintenance), GAP-12 (live tracking), GAP-19/GAP-20/GAP-22/GAP-28.
5. **Release readiness:** GAP-24 (signing/platforms/CI), GAP-25 (run and extend tests), GAP-26 (prototype/legacy cleanup), GAP-27 (owner backend migration and runtime verification).

No Critical or High gap may remain open at production acceptance (Section 8).
