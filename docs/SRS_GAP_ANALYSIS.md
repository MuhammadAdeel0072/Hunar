# Hunar: SRS Gap Analysis

**Compares the code with SRS version 2.0 (draft). Not approved. 25 December 2026.**

| Item | Detail |
|---|---|
| Code reviewed | `main`, commit `bdec5e7` (17 December 2026) |
| Requirements | `docs/SRS.md`, 2.0-draft |
| Method | Reading the Flutter code, Security Rules, scripts and documents |
| **Not done** | Flutter tests or analysis, Security Rules tests, running the app, checking the live Firebase project, device testing |

**"Implemented" means found in the code, not proven to work.** File references point to this commit.

## 1. Summary

| Status | All requirements | P0 only |
|---|---:|---:|
| Implemented | 42 | 31 |
| Partial | 53 | 42 |
| Defect | 14 | 13 |
| Not implemented | 57 | 32 |
| Needs verification | 1 | 1 |
| **Total** | **167** | **119** |

The application has a sound base: accounts, competing quotations, commission ledger, chat and administrator queues. It is **not ready for a public pilot**. The five most serious gaps, judged from the repository's code and rules, are:

1. **Customer addresses are shared too early.** Up to 50 notified professionals can read the exact address and pin before booking.
2. **Trade approval can be bypassed.** An approved painter can add "Electrician" and receive electrical requests at once.
3. **Professionals' exact base locations are readable without signing in** once they are approved.
4. **A decline leaves the customer stuck.** Other quotations are closed and the request cannot reopen.
5. **There is no evidence of the work.** No itemised price, start confirmation, completion photo, customer confirmation or invoice exists.

## 2. Defects to correct first

| Requirement | Problem found | Priority |
|---|---|---|
| FR-CUS-006 Find professionals | Professionals with no map pin are dropped once a location is set (`providers.dart:202`); the pin is not required for approval. | P1 |
| FR-CUS-009 Manual service request | Works for a chosen trade, but a request started without one silently becomes "Electrician" (`request_screens.dart:204`). | P0 |
| FR-CUS-017 Optional budget and price guidance | A price is compulsory, and Rs 300 to 800 is shown for every trade (`request_screens.dart:232`, `:366`). | P0 |
| FR-CUS-020 View requests with accurate status | The request stays "booked" permanently (`bidding_logic.dart:272`; no rule moves it on). | P0 |
| FR-CUS-023 Select a professional | Implemented as one transaction that also updates every losing bid. It may exceed the 20-lookup limit with several bidders; test first. | P0 |
| FR-CUS-025 Recover after a decline | Other bids are closed at selection, and the request cannot reopen. | P0 |
| FR-CUS-038 Submit a review | A disputed booking can never be reviewed (`firestore.rules:1328`), and five stars are preselected (`journey_screens.dart:1709`). | P0 |
| FR-PRO-003 Set base location and service area | The pin is optional, and the exact point is readable by anyone once approved (`firestore.rules:376`). | P0 |
| FR-PRO-010 Apply for an additional trade | An approved professional can add a trade with immediate effect (`firestore.rules:393`; `worker_screens.dart:744`). | P0 |
| FR-PRO-013 Receive relevant requests | Matching works, but the exact address and pin are included (`worker_screens.dart:1819`). | P0 |
| FR-SYS-009 Limit location before booking | Exact address and pin are in the record readable by up to 50 professionals (`firestore.rules:757`). | P0 |
| FR-SYS-010 Release and withdraw exact address | No separate private record; address is available before confirmation. | P0 |
| FR-SYS-015 Hold and close other quotations | Quotations close at selection and cannot return. | P0 |
| FR-SYS-018 Keep request and booking status consistent | See FR-CUS-020. | P0 |
| FR-SYS-019 Calculate commission | Charged on the whole agreed price, because materials are not itemised. | P0 |

FR-CUS-023 is a suspected limit, not a confirmed defect. It needs a test in the Firestore emulator with 1, 5 and 20 quotations.

## 3. Partly implemented

| Requirement | What exists and what is missing | Priority | Type |
|---|---|---|---|
| FR-CUS-007 View professional profile | Profile exists. The single "verified" flag cannot be set by the app (`models.dart:107`); nothing is shown per trade. | P0 | Fix |
| FR-CUS-008 Choose request method | Only manual selection exists. | P0 | New |
| FR-CUS-018 Review and publish | Publishing works; exact address is currently disclosed (see FR-SYS-009). | P0 | Fix |
| FR-CUS-021 Compare quotations | Cards show name, price, arrival time and message only, with a "Lowest price" badge (`journey_screens.dart:766`). | P0 | Fix |
| FR-CUS-024 Withdraw a selection | The booking can be cancelled, but the other quotations stay closed. | P0 | New |
| FR-CUS-026 Track the booking | Status journey exists; there is no call option. | P0 | Fix |
| FR-CUS-034 Cancel a booking | Cancellation works, but no reason is requested (`journey_screens.dart:1438`). | P0 | Fix |
| FR-CUS-036 Submit a complaint or dispute | Text only, after completion only, within 12 hours. | P0 | Fix |
| FR-CUS-037 Track a dispute | The recorded decision is notified; there is no tracking of a remedy. | P0 | New |
| FR-CUS-040 View service history | Booking history exists without invoice or photos. | P0 | Fix |
| FR-PRO-004 Select trades | Up to 10 live categories can be chosen, but there is one approval for all. | P0 | Fix |
| FR-PRO-005 Define services and indicative charges | One base fee for all trades. | P1 | Fix |
| FR-PRO-009 Submit for review and track status | One overall status, with reason and resubmission. | P0 | Fix |
| FR-PRO-015 Submit an itemised quotation | One price, arrival time and message. | P0 | Fix |
| FR-PRO-020 Decline a booking | Decline works without a reason; the customer cannot recover the request. | P0 | Fix |
| FR-PRO-021 View exact address and directions | Address is available, but too early; copy only, with no map link. | P0 | Fix |
| FR-PRO-026 Submit completion | Immediate completion with no evidence (`journey_screens.dart:1383`). | P0 | Fix |
| FR-PRO-027 Reschedule or cancel | Works without a reason; the customer cannot recover the request. | P0 | Fix |
| FR-PRO-029 View earnings | Earnings total and ledger exist; no invoice or net breakdown. | P0 | Fix |
| FR-PRO-032 View and pay the registration fee | Payment through the wallet exists; there is no waiver, category or mandatory setting. | P0 | New |
| FR-PRO-033 View ratings and feedback | Ratings visible; no reliability measures. | P1 | Fix |
| FR-PRO-035 View job and customer history | History exists; the customer's name always shows as "Customer". | P1 | Fix |
| FR-ADM-001 Administrator sign-in | Email, password and role claim work. The second factor was removed by a recorded decision of 15 Dec 2026. | P0 | Fix |
| FR-ADM-002 Dashboard | Dashboard exists; triage and unanswered queues do not. | P0 | Fix |
| FR-ADM-004 Manage professionals | Whole-account suspension only. | P0 | Fix |
| FR-ADM-005 Verification queue | One queue for the whole profile; no evidence. | P0 | Fix |
| FR-ADM-006 Decide identity verification | Approval and rejection with reason exist; no method or result is recorded. | P0 | Fix |
| FR-ADM-011 Restrict to legitimate local services | The "Tutor" category is in the seed script (`scripts/seed_firestore.mjs`); live data was not inspected. | P0 | Fix |
| FR-ADM-018 Configure the registration fee | Only the amount can be set, and the app falls back to Rs 500 (`registration_fee.dart`). | P0 | New |
| FR-ADM-020 Configure commission | Rate can be set, default 5%; no effective time or approval record. | P0 | Fix |
| FR-ADM-021 View financial records | Fees and top-ups are visible; no reconciled commission report. | P0 | Fix |
| FR-ADM-024 Investigate disputes | Queue and detail exist without evidence, notes or information requests. | P0 | Fix |
| FR-ADM-025 Decide a dispute | Three outcomes and a reason, with no remedy or effect. | P0 | Fix |
| FR-ADM-030 Send announcements | Limited to 500 users (`admin_ops.dart:929`). | P1 | Fix |
| FR-ADM-032 Configure business rules | Bid presets, commission and system settings exist; limits and reasons are incomplete. | P0 | Fix |
| FR-ADM-034 Manage branding, areas and help | Branding, areas and contact exist; help is fixed text. Seed areas include one in Islamabad and none in Rawalpindi. | P1 | Fix |
| FR-ADM-035 Manage administrators and roles | Modules are enforced; accounts are assigned outside the app. | P0 | Fix |
| FR-ADM-036 Audit log | Entries are written by the administrator's app, in some cases after the action. | P0 | Fix |
| FR-ADM-037 Reports and analytics | Basic analytics use a sample of 500 requests. | P1 | Fix |
| FR-ADM-038 Export reports | Some lists export; not all reports. | P1 | Fix |
| FR-SYS-003 Reset or change password | Reset works; customers and professionals have no in-app change. | P0 | Fix |
| FR-SYS-004 Delete account | In-app deletion exists; no web page found. | P1 | Fix |
| FR-SYS-007 Match professionals by rules | Trade, availability and radius are used; approval is not per trade. | P0 | Fix |
| FR-SYS-008 Rank matches | Limited sorting only. | P1 | New |
| FR-SYS-014 Create one active booking | One booking per request for ever (`booking_{requestId}`), which prevents a second attempt. | P0 | Fix |
| FR-SYS-017 Enforce booking states | Strict rules exist for the current states; new states are needed. | P0 | Fix |
| FR-SYS-021 Deduct commission | Deducted once, on the professional's action and on the initial price. | P0 | Fix |
| FR-SYS-026 Maintain the job record | Booking data exists; no combined record or evidence. | P0 | New |
| FR-SYS-029 Apply the mandatory fee gate | The fee currently never gates work. | P0 | New |
| FR-SYS-033 Block and report | Only chats can be reported. | P1 | Fix |
| FR-SYS-036 In-app notifications | Works for current events; new events are needed. | P0 | Fix |
| FR-SYS-039 Support tickets | Create and view work; the user cannot reply. | P0 | Fix |
| FR-SYS-043 Card top-up through a payment provider | Sandbox demonstration only; crediting is blocked in the app. | P2 | Future |

## 4. Not implemented

| Requirement | What exists and what is missing | Priority | Type |
|---|---|---|---|
| FR-CUS-010 Guided problem description | No guided entry. | P0 | New |
| FR-CUS-011 Suggested category with confirmation | No suggestion logic. | P0 | New |
| FR-CUS-012 "Not sure" requests | No such option. | P0 | New |
| FR-CUS-014 Request photos | Photos are possible only in chat after a bid. | P0 | New |
| FR-CUS-015 Voice note on a request | Recording exists only in chat (`chat_screens.dart`). | P1 | New |
| FR-CUS-016 Speech-to-text assistance | Subject to feasibility testing with real voice samples. | P2 | Future |
| FR-CUS-027 Confirm job start | The professional starts the job alone. | P0 | New |
| FR-CUS-028 Approve or reject additional charges | One fixed price; no change process. | P0 | New |
| FR-CUS-029 Confirm completion | Completion is immediate on the professional's action. | P0 | New |
| FR-CUS-030 Report work finished | Only administrator force-complete exists. | P1 | New |
| FR-CUS-031 View the final invoice | No invoice. | P0 | New |
| FR-CUS-032 Record direct payment | No payment declaration. | P0 | New |
| FR-CUS-035 Report a no-show | Disputes are possible only after completion. | P0 | New |
| FR-CUS-039 Book again | Only through favourites or profile. | P1 | New |
| FR-CUS-041 Manage notification preferences | No working preference control found. | P1 | New |
| FR-CUS-042 Home maintenance record | Future phase. | P2 | Future |
| FR-CUS-043 Maintenance reminders | Future phase; needs scheduled jobs. | P2 | Future |
| FR-CUS-044 Property and landlord accounts | Future phase. | P3 | Future |
| FR-PRO-006 Upload portfolio | Displayed if present, but there is no upload. | P1 | New |
| FR-PRO-007 Submit identity evidence | No capture and no recorded check. In-person inspection needs no upload and works on the free plan. | P0 | New |
| FR-PRO-008 Submit trade evidence | No trade evidence. | P0 | New |
| FR-PRO-012 Set working hours | On/off switch only. | P1 | New |
| FR-PRO-016 Quote for inspection first | Not supported. | P0 | New |
| FR-PRO-023 Start the job | A tap starts the job. | P0 | New |
| FR-PRO-024 Propose additional charges | Not supported. | P0 | New |
| FR-PRO-025 Record parts and materials | Not supported. | P0 | New |
| FR-PRO-028 Respond to a dispute | The professional cannot respond in the dispute. | P0 | New |
| FR-PRO-034 Respond to a review | Not implemented; OD-REV-03 undecided. | P2 | Future |
| FR-PRO-037 Business tools | Future phase. | P3 | Future |
| FR-ADM-007 Decide each trade | One approval covers every selected trade. | P0 | New |
| FR-ADM-008 Configure verification requirements | Not configurable. | P1 | New |
| FR-ADM-009 Verification expiry and re-check | Not implemented. | P1 | New |
| FR-ADM-012 Manage price guidance | Guidance is fixed in code. | P0 | New |
| FR-ADM-013 Manage suggestion keywords | Not implemented. | P1 | New |
| FR-ADM-014 Triage "Not sure" requests | Not implemented. | P0 | New |
| FR-ADM-015 Unanswered request queue | Not implemented. Essential while push delivery is unproven. | P0 | New |
| FR-ADM-017 Assist reassignment | Not implemented. | P1 | New |
| FR-ADM-019 Fee history and individual waivers | Not implemented. | P0 | New |
| FR-ADM-023 Adjust a wallet | No adjustment function found. | P1 | New |
| FR-ADM-026 Track the remedy | Not implemented. | P0 | New |
| FR-ADM-027 Record a financial adjustment | Commission always stays deducted. | P0 | New |
| FR-ADM-031 Manage notifications | No sender, so no delivery record. | P1 | New |
| FR-ADM-039 Stalled booking queue | Not implemented. No scheduled jobs exist. | P0 | New |
| FR-SYS-016 Reopen a request | Not implemented. | P0 | New |
| FR-SYS-025 Generate the invoice | Not implemented. Tax wording is undecided (OD-06). | P0 | New |
| FR-SYS-027 Control access to evidence | Private file storage is not available on the free plan. | P0 | New |
| FR-SYS-028 Record fee terms per professional | The current setting is read each time. | P0 | New |
| FR-SYS-034 Share contact details after confirmation | No contact number or call option. | P0 | New |
| FR-SYS-035 Post-job conversation | Chat closes at completion, following an owner rule of 16 Dec 2026 recorded in `firestore.rules`. | P1 | New |
| FR-SYS-037 Push notifications | The app can receive, but nothing sends. Foreground messages would change the screen (`fcm_service.dart:46`). | P0 | New |
| FR-SYS-040 Protect identity documents | No storage yet. In-person inspection with no stored image satisfies the pilot. | P0 | New |
| FR-SYS-041 Calculate reliability | No reasons or arrival data are recorded. | P1 | New |
| FR-SYS-042 Customer reassurance on warranty | Not implemented. | P1 | New |
| FR-SYS-044 Integrated customer payments | Future phase. | P2 | Future |
| FR-SYS-045 Live tracking | Deferred. | P3 | Future |
| FR-SYS-046 Maintenance plans | Future phase. | P3 | Future |
| FR-SYS-047 Urgent service | Future phase. | P3 | Future |

## 5. Implemented in code, still to be tested

| Requirement | Evidence | Priority | Type |
|---|---|---|---|
| FR-CUS-001 Register customer account | `auth_screens.dart`, `auth_repository.dart` | P0 | Existing |
| FR-CUS-002 Manage profile | `profile_screen.dart` | P1 | Existing |
| FR-CUS-003 Manage saved addresses | `profile_extras.dart` | P1 | Existing |
| FR-CUS-004 Manage favourite professionals | `profile_extras.dart` | P1 | Existing |
| FR-CUS-005 Browse categories and services | `home_screens.dart`, `providers.dart` | P0 | Existing |
| FR-CUS-013 Location and schedule | `location_picker.dart`, `request_screens.dart` | P0 | Existing |
| FR-CUS-019 Edit, withdraw or extend a request | `request_screens.dart`, `firestore.rules` 765 to 800 | P0 | Existing |
| FR-CUS-022 Counteroffer or reject a quotation | `bidding_logic.dart`, `journey_screens.dart` | P1 | Existing |
| FR-CUS-033 Reschedule | `booking_logic.dart`, `firestore.rules` from 1219 | P1 | Existing |
| FR-PRO-001 Register professional account | `auth_screens.dart`, `worker_screens.dart` | P0 | Existing |
| FR-PRO-002 Create profile | `worker_screens.dart`, `profile_completeness.dart` | P0 | Existing |
| FR-PRO-011 Set availability | `worker_screens.dart` | P0 | Existing |
| FR-PRO-014 Dismiss a request | Stored on the public profile record; should move to a private record. | P1 | Existing |
| FR-PRO-017 Edit or withdraw a quotation | `worker_screens.dart`, `firestore.rules` 930 to 990 | P0 | Existing |
| FR-PRO-018 Respond to a counteroffer | `worker_screens.dart`, `bidding_logic.dart` | P1 | Existing |
| FR-PRO-019 Accept a booking | `journey_screens.dart`, `firestore.rules` 1105 to 1118. Credit limit differs from v1.1 (OD-25). | P0 | Existing |
| FR-PRO-022 Update progress | `booking_logic.dart`, `firestore.rules` | P0 | Existing |
| FR-PRO-030 View wallet and ledger | `wallet_screen.dart`, `firestore.rules` from 2103 | P0 | Existing |
| FR-PRO-031 Top up by bank transfer | `wallet_screen.dart`; no proof upload | P0 | Existing |
| FR-PRO-036 Professional dashboard | `worker_screens.dart` | P0 | Existing |
| FR-ADM-003 Manage customers | `admin_people.dart` | P0 | Existing |
| FR-ADM-010 Manage categories and services | `admin_screens.dart`, `providers.dart` | P0 | Existing |
| FR-ADM-016 Monitor requests and bookings | `admin_ops.dart`, `admin_core.dart` 660 to 820 | P0 | Existing |
| FR-ADM-022 Verify top-ups | `admin_wallet.dart` | P0 | Existing |
| FR-ADM-028 Manage support tickets | `admin_screens.dart` from 2175 | P0 | Existing |
| FR-ADM-029 Moderate content and users | `admin_ops2.dart` | P1 | Existing |
| FR-ADM-033 Maintenance mode | `notMaintenance()` in `firestore.rules` | P1 | Existing |
| FR-SYS-001 Verify email | `email_verification.dart`, `verify_email_screen.dart` | P0 | Existing |
| FR-SYS-002 Sign in, sign out and restore sessions | `auth_repository.dart`, `session_restore.dart` | P0 | Existing |
| FR-SYS-005 Prevent self-dealing | `firestore.rules`; OD-16 covers linked accounts | P0 | Existing |
| FR-SYS-006 Show failures honestly | Demo store no longer present in `lib/` | P0 | Existing |
| FR-SYS-011 Request location permission | `location_picker.dart`: single reading only | P0 | Existing |
| FR-SYS-012 Close expired requests | Checked at access time; no scheduled job | P0 | Existing |
| FR-SYS-013 Restrict quotation visibility | `firestore.rules` from 860. Stricter than v1.1 BR-007, which let eligible professionals see bids. | P0 | Existing |
| FR-SYS-020 Reserve commission | `firestore.rules` 1105 to 1118 | P0 | Existing |
| FR-SYS-022 Release commission | `firestore.rules` from 1161 | P0 | Existing |
| FR-SYS-023 Protect commission during a dispute | Deducted commission is frozen on dispute | P0 | Existing |
| FR-SYS-024 Credit a payment once | Fixed record identifiers | P0 | Existing |
| FR-SYS-030 Chat after a quotation | `chat_screens.dart`, `firestore.rules` | P0 | Existing |
| FR-SYS-031 Chat media | Stored inside database records, up to 650 KB; move to file storage for production | P1 | Existing |
| FR-SYS-032 Read and presence indicators | `chat_screens.dart`; presence can lag by minutes | P2 | Future |
| FR-SYS-038 Protect review integrity | `firestore.rules` 540 to 595 and from 1309 | P0 | Existing |

## 6. Non-functional gaps

| Area | Current position | Requirement |
|---|---|---|
| Rules testing | `rules-tests/rules.test.mjs` has 9 tests. No run was found, and none was made for this review | NFR-SEC-006, NFR-SEC-010 |
| Deployed rules | Project documents say the latest rules are not published. The live project was not checked | NFR-SEC-011 |
| Automated checks | The build and pages workflows contain no tests. The `ci.yml` named in the README does not exist | NFR-MAIN-002 |
| Release signing | The Android build can fall back to the debug key | NFR-SEC-008 |
| Administrator second factor | Not present | NFR-SEC-004, OD-27 |
| App attestation | Not enforced | NFR-SEC-012 |
| Backup and restore | None on the free plan | NFR-DATA-003 |
| Push notifications | The app can receive but nothing sends | NFR-NOT-001 |
| Scheduled jobs | None; expiry is checked when a record is used | NFR-REL-005 |
| Interface language | Fixed to English (`lib/main.dart:102`) | NFR-LOC-002 |
| Performance | No measurement found | NFR-PERF-001, NFR-SCA-001 |
| Privacy notice | Text does not match how addresses are shared | NFR-PRI-006 |
| Help text | Mentions mobile OTP, which the app does not use | NFR-USE-003 |
| iOS | Not configured for building or push messages | NFR-COMP-001 |
| Legacy code | Old backends and prototypes remain in the repository | NFR-MAIN-004 |

## 7. Booking status comparison

| SRS 2.0 | Code today | Gap |
|---|---|---|
| Awaiting acceptance | `awaiting_acceptance` | Add withdrawal that restores other quotations |
| Declined | `declined` | Record reason; allow a new attempt |
| Confirmed | `booked` | Release address only at this point |
| On the way | `on_the_way` | None in the transition |
| In progress | `in_progress` | Require start code |
| Completion submitted | Does not exist | Add |
| Completed | `completed`, set by the professional | Set by customer confirmation or administrator |
| Disputed | `disputed`, never leaves | Add exits after a decision |
| Cancelled | `cancelled` | Require reason; allow the request to reopen |
| Request statuses | `open`, `offered`, `booked`, `cancelled`; expired is calculated | Add Needs review, Action needed, Disputed and Completed |

## 8. Conflicts between documents and code

"SRS 2.0 position" is a draft position, not a decision.

| No. | Subject | Documents say | Code does | SRS 2.0 position |
|---|---|---|---|---|
| C-01 | Exact address | SRS 1.1: only after acceptance | Sent to all notified professionals, with a comment "per owner rule" | Confirmed decision: after confirmation only |
| C-02 | Registration fee | SRS 1.1: no fee approved (OD-18) | Rs 500 default, paid from the wallet, under an owner decision of 17 Dec 2026 noted in code | Confirmed: configurable; amount undecided |
| C-03 | Wallet balance | SRS 1.1: never negative | Allows minus Rs 250 | **Open: OD-25** |
| C-04 | Commission in the pilot | Pilot scope: deferred or waived | Reserved and deducted | **Open: OD-22** |
| C-05 | Commission base | SRS 1.1: excludes materials, travel and tips | Whole agreed price | Keep SRS 1.1; itemise the quotation |
| C-06 | Administrator second factor | SRS 1.1: required | Password only, under an owner decision of 15 Dec 2026 noted in code | **Open: OD-27** |
| C-07 | Paid Firebase plan | Pilot scope: prohibited | Free plan used | Confirmed: free for development, paid for production |
| C-08 | Completion | SRS 1.1: immediate, by the professional | Same | Replaced by customer confirmation |
| C-09 | Reviews after a dispute | SRS 1.1: completed bookings are eligible | Never possible | Allowed once the booking returns to Completed |
| C-10 | Quotation visibility | SRS 1.1: eligible professionals may see bids | Only the owner, author and staff | Keep the stricter code behaviour |
| C-11 | Chat after completion | SRS 1.1: does not say when chat closes | Closes at completion, under an owner rule of 16 Dec 2026 | **Open: OD-28** |
| C-12 | Physical services only | SRS 1.1: no remote services | Seed script includes "Tutor" | Keep SRS 1.1 |
| C-13 | Automated checks | README refers to `ci.yml` | File does not exist | Required by NFR-MAIN-002 |
| C-14 | Administrator build setting | README: off by default | On by default (`build_flags.dart:23`), under an owner decision of 16 Dec 2026 | Database rules must protect access whatever the setting |
| C-15 | Phone verification | `TRACEABILITY.md`: phone OTP | Email link | Email only |
| C-16 | Wallet documentation | `FIRESTORE_SCHEMA.md` contradicts itself on whether wallets are denied | Wallets work | Correct when the SDA is updated |
| C-17 | Architecture | Three older guides describe a NestJS backend | Firebase | Mark those guides as historical |

C-01 to C-06, C-11 and C-14 include rules recorded only in code comments. The owner should confirm them in writing.

## 9. Documents that will need updating after approval

No existing document was changed. After approval, update the SDA (data, rules, statuses, production infrastructure), pilot scope, launch checklist, Firestore schema, traceability file, README, privacy notice and help text.

## 10. Recommended next steps

1. Decide the items marked "Pilot" in SRS Section 22.
2. Set up the emulator and run the existing rules tests. Add tests for addresses, trade approval and quotation limits before changing rules.
3. Build Increment 1 (SRS Section 21.2) and plan the migration of existing addresses and approvals.
4. Hold any public pilot until Section 19.1 of the SRS is met.
