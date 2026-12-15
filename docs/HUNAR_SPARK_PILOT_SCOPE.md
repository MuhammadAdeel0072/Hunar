# Hunar — Firebase Spark Pilot Scope
| Item | Detail |
|---|---|
| Document version | 1.0.1 (proposed fast-track Phase 0 documentation reconciliation; minor document-control revision of committed v1.0) |
| Date | 2026-12-14 |
| Status | **v1.0 committed on `docs/spark-pilot-architecture` @ `dc6b98a`. This v1.0.1 fast-track Phase 0 completion revision is proposed for the sole approved target branch `fix/hunar-lib-test-stabilization` (strict owner branch rule, 2026-12-14), awaiting owner approval to commit. The 147 dispositions and 11 exclusions are unchanged.** |
| Owner decision | **Option A — Firebase Spark Pilot Architecture, officially approved by Anti on 2026-12-14** |
| Functional source | SRS v1.1, `docs/SRS_HUNAR_CURRENT.md` (unchanged) |
| Architecture / plan | `docs/SDA_HUNAR.md` (v1.2 committed @ `dc6b98a`; proposed v1.2.1), `docs/HUNAR_IMPLEMENTATION_PHASE_PLAN.md` (v1.1 committed @ `dc6b98a`; proposed v1.1.1) |
| Repository baseline | `tcintern-007/Hunar` `main` @ `8285507eee0851783b66fa7431050f1379023694` (untouched) |
| Final status | **Fast-track Phase 0 completion proposed, awaiting owner approval to commit the reconciled documentation set. OD-15 platform choice resolved: preserve Android + iOS support (build verification separate; iOS requires macOS later). Implementation has NOT started; Phase 1 not begun.** |

> Pilot exclusions and waivers in this document are **not** permanent deletion of SRS requirements. Every original SRS functional requirement is preserved in the traceability matrix with a pilot disposition and restoration conditions.

## 1. Approved architecture and constraints

Approved: Flutter; Firebase Authentication; Cloud Firestore; Firebase Cloud Messaging receiving only where supported; Firebase Spark free plan ONLY; Firebase Security Rules; Firebase App Check where available; Firebase Hosting for suitable static content; Firebase-only backend/cloud infrastructure.

Strictly prohibited: Firebase Blaze; billing account activation; Supabase; Appwrite; AWS; separate Node.js/NestJS backend hosting; any alternative backend/cloud provider; paid infrastructure or subscriptions.

Security requirements: no client-trusted wallet balances; no fake payment confirmations; no embedded service-account credentials; no client-writable admin roles; no public CNIC documents; no client-asserted email verification; no reliance on client timers for security-sensitive deadlines (Rules use `request.time` and lazy expiry); no false claims of server-side verification where no trusted backend exists.

## 2. Pilot inclusions

Only features genuinely securable within Spark: email/password authentication and Firebase Auth email verification links; Customer, Professional and Admin roles (admin role documents, console bootstrap); text-based profiles; service categories and discovery; text-based service requests; professional bidding and counteroffers; atomic booking selection and booking state transitions; text-based chat; service completion and 12-hour dispute submission; reviews with booking eligibility checks; in-app notifications; basic admin management and moderation; Firestore security and App Check; unit, widget and Firestore Rules tests.

## 3. Explicit pilot exclusions

1. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** CNIC image upload and in-app document storage/review deferred.
2. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Safepay automated wallet top-ups deferred.
3. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Production wallet funding and commission processing deferred.
4. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Real-money wallet acceptance restrictions deferred.
5. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Automated FCM push sending deferred.
6. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** SMTP-based custom transactional email deferred; use Firebase Auth email links.
7. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Private user media uploads deferred.
8. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Live-tracking history and automated tracking workflows deferred.
9. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Scheduled background jobs and automated expiry/reminders deferred.
10. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Managed backups/PITR and automated financial reconciliation unavailable under Spark.
11. **DEFERRED — SPARK LIMITATION / WAIVED FOR PILOT — OWNER APPROVED:** Payouts and withdrawals remain unavailable and unapproved.

No insecure workarounds are authorised for these limitations: no wallet credit from client callbacks/screenshots, no embedded Safepay/FCM/SMTP/Admin credentials, no CNIC blobs in Firestore/RTDB, no client-asserted verification/admin/payment flags.

## 4. Spark limitations, quotas and scale ceilings

| Service | Spark position |
|---|---|
| Authentication | Email/password and verification/reset links available; phone auth not a Spark path; Identity Platform/MFA imposes 3,000 DAU ceiling and Flutter TOTP Requires Verification. |
| Cloud Firestore | 1 GiB stored, 50,000 reads/day, 20,000 writes/day, 20,000 deletes/day, 10 GiB egress/month. Quota exhaustion is an availability cliff. |
| Security Rules | Core enforcement layer; 10 document-access calls per operation, 20 per transaction/batch. |
| Cloud Functions | Unavailable: production deployment requires Blaze. No trusted execution, webhooks, secrets, scheduler, or push/email sender. |
| Firebase Storage | Unavailable for new owner project: Blaze required. No private CNIC/media storage. |
| FCM | Receiving/token registration only; automated sending deferred. |
| App Check / Hosting / Remote Config / Crashlytics / Analytics / Performance | Available within quotas; Hosting static only; Remote Config non-secrets only. |
| Scheduler / backups / PITR / export | Unavailable under Spark. Lazy deadline enforcement only; no managed disaster recovery. |

Illustrative scale ceiling (labelled assumption): about 1,000 DAU/day at 50 Firestore reads/session, 500 at 100 reads, 250 at 200 reads, before read-quota exhaustion. This is a closed pilot, not SRS production scale.

## 5. Security boundaries and residual risks

Flutter clients are untrusted; Firestore Security Rules are the only deployed enforcement layer. Rules validate Auth UID and `email_verified`, role/eligibility documents, ownership, field whitelists, immutable fields, enumerated state transitions, deterministic IDs/amounts/deadlines, server `request.time`, and atomic transaction/batch pairing via `getAfter()`. App Check attests app/device, not user authorisation or business truth.

Residual risks: admin compromise/dishonesty as manual oracle for vetting/disputes; Firebase Console/Admin SDK bypass of Rules; one broad Rules `allow` voiding invariants; Rules access-call limits on complex transitions; Sybil/collusive fake bookings/reviews; GPS spoofing; Spark quota denial-of-service; no scan-verified reconciliation, backups, PITR, authoritative audit, scheduler, or push sender; stale statuses and missing notifications at deadlines; maps/tiles are outside Firebase and require further owner approval.

## 6. SRS traceability matrix

Disposition labels: `IN PILOT SCOPE` · `DEFERRED — SPARK LIMITATION` · `WAIVED FOR PILOT — OWNER APPROVED` · `REQUIRES FURTHER OWNER APPROVAL`.

**Disposition tally:** IN PILOT SCOPE: 100 · DEFERRED — SPARK LIMITATION: 30 · WAIVED FOR PILOT — OWNER APPROVED: 11 · REQUIRES FURTHER OWNER APPROVAL: 6 · Total: 147.

### Authentication and Account Management

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-AUTH-001 | Register Customer Account | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-002 | Register Professional Account | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-003 | Verify Email Address (Link or Code, Server-Validated) | IN PILOT SCOPE | Firebase Auth email verification links only; custom code/SMTP retired. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-004 | Resend Email Verification | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-005 | Log In | IN PILOT SCOPE | Email/password; admin second factor subject to FR-ADMIN-001 gate. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-006 | Log Out | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-007 | Reset Forgotten Password | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-008 | Session Persistence, Restore and Suspended-Account Gate | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-009 | Change Password While Signed In | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 2 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-AUTH-010 | Account Deletion / Deactivation and Data Handling | REQUIRES FURTHER OWNER APPROVAL | Guaranteed deletion cascade/anonymisation and retention policy unresolved; no trusted backend/scheduler. | Phase 2 | Owner retention/legal decision plus deletion design; manual console process only if approved. |

### Customer Module

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-CUST-001 | View and Edit Customer Profile | WAIVED FOR PILOT — OWNER APPROVED | Text-only pilot; media/portfolio/icon-upload/typing-presence/evidence-upload/branding-upload parts waived. Core text function remains in pilot. | Phase 4 | Restore media parts with private storage; presence only if quota/abuse design approved. |
| FR-CUST-002 | Manage Saved Addresses | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CUST-003 | Manage Favourite Professionals | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CUST-004 | Browse Approved Professionals | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CUST-005 | Search and Filter Physical Service Categories and Professionals | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CUST-006 | View Professional Profile | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CUST-007 | View Booking and Request History (Including Done) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CUST-008 | Notification Preferences and Account Settings | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Professional Module

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-PROF-001 | Create Professional Profile | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-PROF-002 | Select Physical Skills / Categories (Multiple) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-PROF-003 | Define Services and Prices | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-PROF-004 | Experience, Biography and Portfolio | WAIVED FOR PILOT — OWNER APPROVED | Text-only pilot; media/portfolio/icon-upload/typing-presence/evidence-upload/branding-upload parts waived. Core text function remains in pilot. | Phase 3 | Restore media parts with private storage; presence only if quota/abuse design approved. |
| FR-PROF-005 | Availability and Working Hours | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-PROF-006 | View Eligible Service Requests | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-PROF-007 | Manage Bookings and Jobs | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-PROF-008 | Earnings Summary | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Professional Verification and Approval

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-VERIF-001 | Submit CNIC / Identity Documents | DEFERRED — SPARK LIMITATION | No Firebase Storage/private document service on Spark; CNIC must not be public or stored in Firestore/RTDB blobs. | Phase 3 | Owner approves compliant private storage + trusted backend/billing decision; then implement upload, signed access, audit, retention. |
| FR-VERIF-002 | Identity Document Privacy and Access Control | DEFERRED — SPARK LIMITATION | No Firebase Storage/private document service on Spark; CNIC must not be public or stored in Firestore/RTDB blobs. | Phase 3 | Owner approves compliant private storage + trusted backend/billing decision; then implement upload, signed access, audit, retention. |
| FR-VERIF-003 | Submit Profile and Documents for Review | WAIVED FOR PILOT — OWNER APPROVED | Pilot: text profile submitted; document submission deferred, manual out-of-app vetting, no CNIC images stored. | Phase 3 | Restore with CNIC storage path above. |
| FR-VERIF-004 | Administrator Review Queue | IN PILOT SCOPE | Text-profile/manual-vetting queue only; no CNIC images. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-VERIF-005 | Approve Professional | IN PILOT SCOPE | Approval flag set by admin after manual out-of-app vetting. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-VERIF-006 | Reject Professional with Reason and Allow Resubmission | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-VERIF-007 | Suspend / Reinstate Professional and Enforce Eligibility | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Service Categories

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-CAT-001 | Administrator Creates Physical Service Category | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CAT-002 | Administrator Edits, Deactivates and Reorders Categories | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CAT-003 | Customer Browses Service Categories | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CAT-004 | Professional Selects from Live Administrator Categories | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CAT-005 | Physical-Services-Only Enforcement | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 3 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CAT-006 | Category Icons, Descriptions and Guide Prices | WAIVED FOR PILOT — OWNER APPROVED | Text-only pilot; media/portfolio/icon-upload/typing-presence/evidence-upload/branding-upload parts waived. Core text function remains in pilot. | Phase 3 | Restore media parts with private storage; presence only if quota/abuse design approved. |

### Service Requests

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-REQ-001 | Create Request: Category and Description | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REQ-002 | Create Request: Location and Schedule Details | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REQ-003 | Request Photos and Attachments | DEFERRED — SPARK LIMITATION | Private user media uploads deferred; no Storage on Spark. | Phase 5 | Owner-approved private storage, validation/scanning, signed access. |
| FR-REQ-004 | Publish Request and Professional Visibility | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REQ-005 | Edit or Cancel Request Before Winner Selection | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REQ-006 | Request Expiry Handling | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REQ-007 | View Own Requests and Status | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REQ-008 | Request Detail and Privacy | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Bidding and Counteroffers

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-BID-001 | Eligible Professional Views Open Requests | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-002 | Submit Bid | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-003 | Edit or Withdraw Bid Before Close | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-004 | Bid Visibility Rules | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-005 | Customer Compares Bids | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-006 | Counteroffer by Customer | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-007 | Professional Responds to Counteroffer | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-008 | Select One Winner Atomically | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-009 | Reject or Expire Losing Bids | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BID-010 | Bid Duration Presets, Countdown, and One Extension | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 5 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Booking Management

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-BOOK-001 | Booking Created Awaiting Professional Acceptance | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BOOK-002 | Professional Accepts Booking with Wallet/Commission-Reserve Check | WAIVED FOR PILOT — OWNER APPROVED | Real-money wallet acceptance restriction/commission processing waived for pilot; booking acceptance has no funded-wallet gate. | Phase 6 | Restore with production wallet/commission above and owner money policies. |
| FR-BOOK-003 | Professional Declines Booking | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BOOK-004 | Confirmed Booking Detail | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BOOK-005 | Professional Updates Progress | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BOOK-006 | Customer Tracks Booking Journey | IN PILOT SCOPE | Booking status journey only; live location deferred. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BOOK-007 | Cancellation Request Handling | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-BOOK-008 | Booking History and Status Mirroring | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Chat and Communication

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-CHAT-001 | Chat Opens After Bid | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CHAT-002 | Send and Receive Text Messages in Real Time | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CHAT-003 | Media Attachments in Chat | DEFERRED — SPARK LIMITATION | Private user media uploads deferred; no Storage on Spark. | Phase 6 | Owner-approved private storage, validation/scanning, signed access. |
| FR-CHAT-004 | Read, Typing, and Presence Indicators | WAIVED FOR PILOT — OWNER APPROVED | Text-only pilot; media/portfolio/icon-upload/typing-presence/evidence-upload/branding-upload parts waived. Core text function remains in pilot. | Phase 6 | Restore media parts with private storage; presence only if quota/abuse design approved. |
| FR-CHAT-005 | Block and Report in Chat | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CHAT-006 | Chat Access Control and Media Privacy | IN PILOT SCOPE | Text chat access control; media privacy deferred with media. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CHAT-007 | Chat Error Handling; No Demo Substitution | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 6 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Maps, Location and Live Tracking

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-MAP-001 | Location Permission and Privacy Consent | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 / 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-MAP-002 | Customer Service-Location Selection | IN PILOT SCOPE | Text/coarse-area location selection; map picker needs maps decision. | Phase 4 / 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-MAP-003 | Map-Based Professional Discovery | REQUIRES FURTHER OWNER APPROVAL | Firebase provides no maps/tiles/routing; OSM exception not approved in pilot decision. | Phase 4 / 8 | Owner grants narrow maps-data exception or approves a maps provider; verify terms/quotas. |
| FR-MAP-004 | Distance and Radius Filtering | IN PILOT SCOPE | Coarse distance/radius from stored coordinates, privacy-safe. | Phase 4 / 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-MAP-005 | Exact-Address Disclosure Rules | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 4 / 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-MAP-006 | Live Tracking Start During Active Service | DEFERRED — SPARK LIMITATION | Live-tracking history/automated tracking deferred; no scheduler/retention enforcement. | Phase 4 / 8 | Owner approves tracking scope, retention/consent design and any required backend/maps decisions. |
| FR-MAP-007 | Live Tracking Stop and Retention | DEFERRED — SPARK LIMITATION | Live-tracking history/automated tracking deferred; no scheduler/retention enforcement. | Phase 4 / 8 | Owner approves tracking scope, retention/consent design and any required backend/maps decisions. |
| FR-MAP-008 | Route Guidance | REQUIRES FURTHER OWNER APPROVAL | Firebase provides no maps/tiles/routing; OSM exception not approved in pilot decision. | Phase 4 / 8 | Owner grants narrow maps-data exception or approves a maps provider; verify terms/quotas. |

### Wallet and Transactions

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-WALLET-001 | Professional Wallet Account and Balance View | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-WALLET-002 | Transaction History and Auditable Ledger | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-WALLET-003 | Bank-Transfer Top-Up Submission with Proof | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-WALLET-004 | Administrator Verifies or Rejects Bank-Transfer Top-Up | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-WALLET-005 | Balance Credit Exactly Once (Idempotency) | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-WALLET-006 | Insufficient-Balance Handling | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-WALLET-007 | Administrator Wallet Inspection and Audited Adjustment | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |

### Safepay Integration

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-SAFEPAY-001 | Initiate Card Top-Up | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-SAFEPAY-002 | Hosted Checkout Redirect and Return | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-SAFEPAY-003 | Webhook Verification and Idempotent Credit | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-SAFEPAY-004 | Payment Failure, Cancellation, and Expiry Handling | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-SAFEPAY-005 | Reconciliation and Administrator Verification View | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-SAFEPAY-006 | Refund/Correction of Top-Up Errors (Open, Controlled Process) | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |

### Commission Management

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-COMM-001 | Global Commission Rate Configuration (Initial 5%) | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-COMM-002 | Commission Calculation Base (Agreed Service Charge) | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-COMM-003 | Reserve Commission on Booking Acceptance | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-COMM-004 | Block Acceptance on Insufficient Balance | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-COMM-005 | Deduct Commission on Completion | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-COMM-006 | Release Reserve on Valid Cancellation or Decline | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |
| FR-COMM-007 | Commission Records and Administrator Reporting | DEFERRED — SPARK LIMITATION | No trusted backend/webhook endpoint/secrets on Spark; production wallet/commission/Safepay deferred. No client-trusted balances or fake confirmations. | Phase 7 | Owner approves trusted backend + billing/provider decisions, Safepay KYC/fee-bearer, ledger reconciliation design. |

### Service Completion and Disputes

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-DISP-001 | Professional Marks Completed (Immediate COMPLETED) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-DISP-002 | Customer Acknowledgement of Completion | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-DISP-003 | Raise Dispute Within 12-Hour Window, With Evidence | WAIVED FOR PILOT — OWNER APPROVED | Text-only pilot; media/portfolio/icon-upload/typing-presence/evidence-upload/branding-upload parts waived. Core text function remains in pilot. | Phase 8 | Restore media parts with private storage; presence only if quota/abuse design approved. |
| FR-DISP-004 | Commission Frozen (Stays Deducted) During Dispute | WAIVED FOR PILOT — OWNER APPROVED | Real-money wallet acceptance restriction/commission processing waived for pilot; booking acceptance has no funded-wallet gate. | Phase 8 | Restore with production wallet/commission above and owner money policies. |
| FR-DISP-005 | Administrator Reviews Dispute Evidence | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-DISP-006 | Administrator Decides Dispute Outcome | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-DISP-007 | Late Dispute Exception Handling (Open Decision) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Reviews and Ratings

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-REV-001 | Review Eligibility Check | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REV-002 | Submit Rating and Review (Once per Booking) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REV-003 | Display Reviews and Aggregate Rating | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REV-004 | Professional Response to a Review | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REV-005 | Review Moderation (Hide/Remove) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REV-006 | Anti-Fraud Review Integrity | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 8 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Notifications

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-NOTIF-001 | In-App Notification Centre | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 10 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-NOTIF-002 | Push Notification Registration and Delivery | DEFERRED — SPARK LIMITATION | Automated FCM push sending deferred; FCM receiving/token only, no trusted sender. | Phase 10 | Owner-approved trusted sender/backend; then preference/deep-link delivery. |
| FR-NOTIF-003 | Event Notifications (Bid, Booking, Chat, Dispute, Wallet) | IN PILOT SCOPE | In-app event notifications only; push deferred. | Phase 10 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-NOTIF-004 | Administrator Announcements | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 10 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-NOTIF-005 | Notification Preferences Enforcement | IN PILOT SCOPE | In-app preferences only; push preferences deferred. | Phase 10 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-NOTIF-006 | Deep Links and Mark-Read Behaviour | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 10 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Administrator Dashboard

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-ADMIN-001 | Administrator Sign-In with Fail-Closed Second Factor | REQUIRES FURTHER OWNER APPROVAL | Admin TOTP/MFA in Flutter and in-app admin role management require verification/privileged operations; role documents + console bootstrap only in pilot. | Phase 9 | Verify Identity Platform/TOTP support and DAU ceiling, or owner approves trusted admin backend. |
| FR-ADMIN-002 | Dashboard Overview | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-ADMIN-003 | Customer Management (Suspend / Reactivate) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-ADMIN-004 | Professional Management | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-ADMIN-005 | CNIC Verification Queue and Actions | DEFERRED — SPARK LIMITATION | No Firebase Storage/private document service on Spark; CNIC must not be public or stored in Firestore/RTDB blobs. | Phase 9 | Owner approves compliant private storage + trusted backend/billing decision; then implement upload, signed access, audit, retention. |
| FR-ADMIN-006 | Request and Booking Oversight and Intervention | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-ADMIN-007 | Dispute Queue Access and Resolution Entry | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-ADMIN-008 | Review and Report Moderation Actions (Console) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-ADMIN-009 | Administrator Account and Role Management | REQUIRES FURTHER OWNER APPROVAL | Admin TOTP/MFA in Flutter and in-app admin role management require verification/privileged operations; role documents + console bootstrap only in pilot. | Phase 9 | Verify Identity Platform/TOTP support and DAU ceiling, or owner approves trusted admin backend. |
| FR-ADMIN-010 | Audit Log Viewing | IN PILOT SCOPE | Append-only client-submitted audit entries; not tamper-proof server audit. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Reports and Analytics

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-REPORT-001 | Operational KPI Reporting | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REPORT-002 | Booking and Request Analytics | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REPORT-003 | Commission and Wallet Financial Reports | DEFERRED — SPARK LIMITATION | Financial reports/export deferred with wallet/commission; no reconciliation/export backend. | Phase 9 | Restore with production money module and reporting design. |
| FR-REPORT-004 | User and Professional Growth Reporting | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-REPORT-005 | Report Export | DEFERRED — SPARK LIMITATION | Financial reports/export deferred with wallet/commission; no reconciliation/export backend. | Phase 9 | Restore with production money module and reporting design. |
| FR-REPORT-006 | Data Accuracy and Pagination Beyond Caps | WAIVED FOR PILOT — OWNER APPROVED | Pilot reporting is bounded/paginated client aggregation within Spark quotas; complete server aggregation waived. | Phase 9 | Restore with trusted reporting/backend and scale decision. |

### Support and Moderation

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-SUPPORT-001 | User Creates Support Ticket | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-SUPPORT-002 | User Views and Replies to Ticket | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-SUPPORT-003 | Administrator Triages, Responds to, and Closes Tickets | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-SUPPORT-004 | Report User, Chat, or Review | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-SUPPORT-005 | Moderation Actions (Block / Suspend / Hide) | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-SUPPORT-006 | Help and FAQ Content Management | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |

### Platform Configuration

| Original requirement ID | Original requirement | Pilot disposition | Reason for deferral/waiver | Relevant implementation phase | Conditions required to restore in a future version |
|---|---|---|---|---|---|
| FR-CONFIG-001 | Bid-Duration Preset Management | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CONFIG-002 | Global Commission Setting | WAIVED FOR PILOT — OWNER APPROVED | Real-money wallet acceptance restriction/commission processing waived for pilot; booking acceptance has no funded-wallet gate. | Phase 9 | Restore with production wallet/commission above and owner money policies. |
| FR-CONFIG-003 | Maintenance Mode Enforcement | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CONFIG-004 | Announcements Management | IN PILOT SCOPE | Securable with Auth/Firestore/Rules/App Check within Spark quotas. | Phase 9 | Already in pilot; full SRS scale/assurance needs owner-approved production architecture. |
| FR-CONFIG-005 | Branding and Platform Settings | WAIVED FOR PILOT — OWNER APPROVED | Text-only pilot; media/portfolio/icon-upload/typing-presence/evidence-upload/branding-upload parts waived. Core text function remains in pilot. | Phase 9 | Restore media parts with private storage; presence only if quota/abuse design approved. |
| FR-CONFIG-006 | Security Settings, Session, and Step-Up Policy | REQUIRES FURTHER OWNER APPROVAL | Admin TOTP/MFA in Flutter and in-app admin role management require verification/privileged operations; role documents + console bootstrap only in pilot. | Phase 9 | Verify Identity Platform/TOTP support and DAU ceiling, or owner approves trusted admin backend. |

## 7. NFR, business-rule and use-case disposition summary

- **NFRs:** Pilot retains security/privacy/usability requirements that Rules/App Check/text-only design can meet. NFRs requiring trusted backend, private storage, scheduled jobs, backups/PITR, authoritative audit, push delivery, financial reconciliation, or production scale/availability are DEFERRED — SPARK LIMITATION or WAIVED FOR PILOT — OWNER APPROVED as mapped by their FR areas above; they are not deleted.
- **Business rules:** Physical-services-only, email-verification-only, single-winner, direct customer-to-professional payment, 24h + one extension, immediate COMPLETED + 12h dispute, and privacy rules remain IN PILOT SCOPE. Commission reserve/deduct, funded-wallet acceptance gate, Safepay/bank funding, and CNIC-document rules are DEFERRED/WAIVED for pilot as above; original rules remain the restoration target.
- **Use cases:** UC-01, UC-02, UC-04, UC-05, UC-06, UC-07 (text), UC-11, UC-12, UC-13 (text evidence) IN PILOT SCOPE. UC-03 manual-vetting variant WAIVED FOR PILOT — OWNER APPROVED. UC-08, UC-09, UC-14 DEFERRED — SPARK LIMITATION. UC-10 IN PILOT SCOPE without wallet-reserve check (waived).

## 8. Future restoration conditions

Restoring any deferred feature requires a new explicit owner decision approving the necessary trusted backend, private storage, billing/provider, maps, money-policy, retention/legal, and scale arrangements, plus SRS/SDA/plan revision and security re-verification. No provider is recommended or selected by this pilot scope. Payouts/withdrawals additionally require an approved provider and policy (OD-01) and remain unavailable and unapproved.

## 9. Remaining owner decisions

Pilot cohort/geography/categories and quota-exhaustion behaviour; maps/tiles exception; admin count/provisioning and TOTP verification; manual vetting process; cancellation/decline, dispute-reversal, commission-base, retention/deletion, support, dual-role and geography policies at their phase gates. Settled decisions are not reopened: OD-12 Spark pilot approved and OD-15 platform choice resolved (preserve Android + iOS support). Spark-deferred and later-phase items do not block fast-track Phase 0 completion. **This v1.0.1 reconciliation is proposed, awaiting owner approval to commit. Implementation has NOT started; Phase 1 not begun.**
