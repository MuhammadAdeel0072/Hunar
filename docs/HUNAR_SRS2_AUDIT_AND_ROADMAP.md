# Hunar: SRS 2.0 audit and implementation roadmap

Code reviewed: `main` at `bdec5e7`. Proposed spec: `docs/SRS.md` 2.0-draft. Status: **for approval, nothing implemented**.

How evidence was gathered: code and rules reading, plus probes of the real `firestore.rules` on a local Firestore emulator. The live Firebase project, published rules, real devices and live data were not checked.

## 1. Corrections to the gap analysis

| Item | Gap analysis | Verified result |
|---|---|---|
| FR-CUS-023 selection | May exceed the 20-lookup limit | **Wrong.** Passed with 1, 2, 3, 5, 8, 10, 15, 20, 30 and 49 quotations. A control confirmed the emulator enforces the limit at 21 different documents |
| FR-ADM-016 staff intervention | Implemented | **Defect.** Force-complete is refused for super and booking administrators. The rules reach Firestore's limit of 1,000 expressions per request. The same rule branches pass when unrelated branches are removed |
| FR-ADM-022 top-ups | Implemented | **Defect.** A professional at minus Rs 200 from commission who tops up Rs 200 is marked as having paid the Rs 500 registration fee. There is no fee ledger entry. When a payments-only administrator does this approval, it is refused by the same expression limit |
| FR-CUS-013 schedule | Implemented | **Partial.** `validateRequestInput` is tested but never called by the app, and the rules do not check the time. A past time today can be published |
| FR-CUS-019 edit request | Implemented | **Partial.** No schedule edit; quoting professionals are not told of edits |
| FR-CUS-022 counteroffer | Implemented | **Partial.** Amount only, no message |
| FR-CUS-033 reschedule | Implemented | **Partial.** A pending new time can be accepted during work and after completion |
| FR-ADM-029, FR-SYS-038 reviews | Implemented | **Partial.** Hiding a review does not change the average or count |

Corrected totals: Implemented 35 (was 42), Partial 59 (53), Defect 16 (14), Not implemented 57 (57), Needs verification 0 (1). Total 167.

**Confirmed by probe:** exact address readable by any notified professional and still readable after a decline; exact base location readable without signing in; trade approval bypass from start to finish; no reopening after a decline; no review after a decided dispute; commission deducted on the professional's action alone; acceptance down to minus Rs 250.

**Not in the gap analysis:**

- The expression limit is a design constraint. Bookings, wallets and workers are already close to it, and SRS 2.0 adds states and checks to all three.
- Any approved professional can raise `offerCount` on any open request without quoting.
- The customer's app chooses who is notified. The rules accept invented professional IDs.
- Fee status and the list of dismissed requests are also publicly readable for approved professionals.
- Any administrator, whatever their module, can write an arbitrary audit entry.
- Every merge to `main` publishes the web app and an APK, without running tests.

**Existing checks, run on a copy of the repository:**

- Security Rules tests: 9 of 9 pass. This is their first recorded run. They do not cover force-complete, top-ups or the fee.
- `flutter analyze`: 53 notices, no errors or warnings.
- Flutter tests (without the golden and screenshot files): 688 pass, 35 fail. Nine failures are confirmed as real: eight tests no longer match the code, and one expects the missing `ci.yml`. One more fails only because of Windows path separators. The other 25 are not fully diagnosed: many are screen-image comparisons, and some passed with Unix line endings. All 13 golden and screenshot tests also fail, with most of the image differing. These need checking on the project's pinned Flutter version (tests expect 3.50.1; this computer has 3.47.5).

A test gate cannot be switched on until these are resolved, so that work is part of R0.

## 2. Architecture decision needed first (Q1)

Security Rules currently do all server-side checking. Customer-confirmed completion with extra charges, an invoice and commission needs more checks than today's completion, and today's force-complete already fails.

| Option | For | Against |
|---|---|---|
| **A. Cloud Functions for money and booking changes (recommended)** | No expression limit; also provides push, scheduled jobs and trusted matching | Needs the Blaze plan to deploy. Can be built and tested free in the emulator |
| B. Rules only | Stays on the free plan | Must be restructured and measured. Increment 2 may not fit |

R0 and most of R1 can proceed under either option. The choice is needed before R1's booking-state work.

The SDA needs rewriting before R1. It forbids paid infrastructure, fixes one booking per request, defers the wallet and assumes immediate completion.

## 3. Decisions for the owner

| No. | Decision | Recommendation | Blocks |
|---|---|---|---|
| Q1 / OD-21 | Functions on Blaze, or rules only | Functions; separate staging project with a budget alert | R1 booking states, R2 |
| OD-27 | Administrator second factor | Require it before real customers | R1 |
| OD-29, OD-24 | Identity check method; launch trades | In person, store the result only; electrician, plumber, AC | R1 |
| Q5 | Professionals already approved | Grant their approved trades only after staff review, not automatically | R1 |
| OD-17 | Time to accept a booking | Reminder and staff queue, no automatic decline | R1 |
| OD-22, OD-25 | Commission in the pilot; negative wallet | Keep 5%; choose zero or minus Rs 250 explicitly | R1 |
| OD-18, Q6 | Fee terms; professionals wrongly marked paid | Disable the fee until set; review affected accounts by hand | R0 data check, R4 |
| OD-05 | What commission covers | Labour and approved extra labour | R2 |
| Q2 | Extra labour raises commission beyond the wallet balance | Allow completion and record the shortfall as a debt | R2 |
| OD-23, OD-07 | Customer never confirms; photo limits | Reminder then staff; SRS limits | R2 |
| OD-30, Q7 | Dispute window; does rework restart it? | Longer than 12 hours; restart once after rework | R2, R3 |
| Q3 | WF-12 releases commission on the customer's report, but FR-SYS-022 says "confirmed no-show" | Hold until the professional replies or staff decide. Otherwise it is an easy way to avoid commission | R3 |
| Q4, OD-03 | Commission when a disputed job returns to work | Never deduct twice; adjust only by a new ledger entry | R3 |
| OD-02, 04, 10, 13, 14, 16, 19, 28 | Remaining pilot decisions | SRS position | R3, R4 |
| "Proposed" items | FR-CUS-017, 024, 030; FR-PRO-016, 037; FR-ADM-009, 015, 039; FR-SYS-034, 035 | Approve 017 and 024 with R1; 016 and 039 with R2; 015 and 034 with R4 | As stated |

## 4. Dependencies and order

R0 → R1 → R2 → R3 → R4 → pilot → R5 → R6.

Changes to the SRS order: FR-ADM-012 moves to increment 1 (optional budget needs it); FR-CUS-014 moves to 2 (job photos need the store); FR-ADM-039 moves to 2 (customer confirmation creates stalled jobs). R0 is new.

Critical chains:

1. Per-trade approval → matching → request visibility → quotations.
2. Private address record → booking confirmation → address release → contact sharing.
3. Booking attempts → standby → decline recovery → request status.
4. Itemised quotation → extra charges → customer confirmation → commission → invoice → dispute adjustment.
5. Photo store → job evidence → disputes.

## 5. Security risks

| Risk | Control |
|---|---|
| Address or base location stays exposed in old records after the code is fixed | Data clean-up is part of the release, not a follow-up |
| A tighter rule silently refuses a valid action | Test every allowed action, not only refusals. Track expression use |
| Customer-triggered commission deduction lets a customer affect a wallet | Function, or a rule bound to one booking and exact amount |
| Start code guessed or read | Customer-only record; 5 attempts |
| Matching done by the customer's app | Trusted matching under option A; otherwise check trade on read and quote |
| Administrator account is stolen | Second factor, least privilege, bound audit entries |
| Published rules differ from the repository | Compare them before R0 starts |

## 6. Regression risks

| Risk | Control |
|---|---|
| Older installed apps write old record shapes and are refused by new rules | Minimum-version check first; accept both shapes for one release; use maintenance mode at cut-over |
| Existing `booking_{requestId}` IDs are used by ledger, dispute and review IDs | Keep them valid; new attempts use new IDs |
| Requests stuck on "booked" | One repair script, tried on an exported copy first |
| Existing active bookings during the completion change | Finish them under the old path |
| Commission history changes | Never recalculate past ledger entries |
| Code comments record owner rules that SRS 2.0 reverses (early address, chat closure, password-only) | Update the tests that lock in the old behaviour in the same change |
| Merging publishes immediately | Add the test gate in R0 before any other merge |

## 7. Requirement-by-requirement roadmap

"Status" is my verified status. "Needs" lists requirements (without the FR- prefix), decisions and questions.

### R0. Safety net and urgent fixes (20)

Test gate on every pull request; stop automatic publishing until it passes; compare published rules; fix the expression-limit failures and the false fee status; baseline tests for existing features. Exit: all legitimate actions pass in the emulator.

| ID | Requirement | Priority | Status | Work | Needs |
|---|---|---|---|---|---|
| FR-CUS-001 | Register customer account | P0 | Implemented | Keep. Add AT-01 to the test gate. | - |
| FR-CUS-005 | Browse categories and services | P0 | Implemented | Keep. Test activation and deactivation. | - |
| FR-PRO-001 | Register professional account | P0 | Implemented | Keep. Test. | - |
| FR-PRO-002 | Create profile | P0 | Implemented | Keep. Test. | - |
| FR-PRO-030 | View wallet and ledger | P0 | Implemented | Keep. Test that the ledger equals the balance. | - |
| FR-PRO-031 | Top up by bank transfer | P0 | Implemented | Keep. A reference reused by a different professional is not detected; show a warning to staff. | ADM-022 |
| FR-ADM-003 | Manage customers | P0 | Implemented | Keep. Test. | - |
| FR-ADM-010 | Manage categories and services | P0 | Implemented | Keep. Test. | - |
| FR-ADM-016 | Monitor requests and bookings | P0 | **Defect** (was Implemented) | Force-complete is refused by the rules (expression limit). Fix before relying on staff rescue. | rules budget |
| FR-ADM-022 | Verify top-ups | P0 | **Defect** (was Implemented) | Top-up approval can mark the fee paid when it was not. Payments staff are refused when the balance is negative. | rules budget, OD-18 |
| FR-ADM-033 | Maintenance mode | P1 | Implemented | Keep. Also use it for the rules cut-over. | - |
| FR-SYS-001 | Verify email | P0 | Implemented | Keep. Test. | - |
| FR-SYS-002 | Sign in, sign out and restore sessions | P0 | Implemented | Keep. Test. | - |
| FR-SYS-005 | Prevent self-dealing | P0 | Implemented | Keep. Add AT-36. | OD-16 |
| FR-SYS-006 | Show failures honestly | P0 | Implemented | Keep. Test. | - |
| FR-SYS-011 | Request location permission | P0 | Implemented | Keep. Test. | - |
| FR-SYS-012 | Close expired requests | P0 | Implemented | Keep. Test. | - |
| FR-SYS-013 | Restrict quotation visibility | P0 | Implemented | Keep. Test. | - |
| FR-SYS-020 | Reserve commission | P0 | Implemented | Keep. Test. | OD-25 |
| FR-SYS-024 | Credit a payment once | P0 | Implemented | Keep. Test repeated approval. | - |

### R1. Make it safe (54)

Exit: SRS increment 1 checks (AT-06, 10, 14, 15, 20, 24, 28, 32, 36) plus data clean-up verified.

| ID | Requirement | Priority | Status | Work | Needs |
|---|---|---|---|---|---|
| FR-CUS-003 | Manage saved addresses | P1 | Implemented | Keep. Add a rules test that no other user can read saved addresses. | SYS-009 |
| FR-CUS-006 | Find professionals | P1 | Defect | Stop silently dropping professionals with no pin. Require the pin before approval and filter by approved trade. | PRO-003, ADM-007 |
| FR-CUS-007 | View professional profile | P0 | Partial | Show each approved trade with check type and date. Replace the unused single "verified" flag. | ADM-006, ADM-007 |
| FR-CUS-009 | Manual service request | P0 | Defect | Remove the silent "Electrician" default. Require a chosen category. | - |
| FR-CUS-013 | Location and schedule | P0 | **Partial** (was Implemented) | Block past times: the validator is tested but never called, and the rules do not check. Add "as soon as possible" and a time window. | - |
| FR-CUS-017 | Optional budget and price guidance | P0 | Defect | Make budget optional. The rules reject an empty budget, so rules and app change together. Remove the fixed Rs 300 to 800 guide. | ADM-012 |
| FR-CUS-018 | Review and publish | P0 | Partial | Publish the public request and the private address record in one transaction, with a review screen. | SYS-009 |
| FR-CUS-019 | Edit, withdraw or extend a request | P0 | **Partial** (was Implemented) | Add schedule editing. Tell quoting professionals about edits (only withdrawal notifies today). | SYS-036 |
| FR-CUS-020 | View requests with accurate status | P0 | Defect | Show the true status from request and booking together. | SYS-018 |
| FR-CUS-023 | Select a professional | P0 | **Implemented** (was Needs verification) | Selection passed with 1 to 49 quotations. Keep that test, then adapt it to standby and new booking IDs. | SYS-014, SYS-015 |
| FR-CUS-024 | Withdraw a selection | P0 | Partial | Let the customer withdraw a selection before acceptance and return to the other quotations. | SYS-015, SYS-016 |
| FR-CUS-025 | Recover after a decline | P0 | Defect | After a decline: choose another, reopen or cancel, without re-entering details. | SYS-014 to 016 |
| FR-CUS-033 | Reschedule | P1 | **Partial** (was Implemented) | Block accepting a new time once work has started. It was accepted both in progress and after completion. | SYS-017 |
| FR-CUS-034 | Cancel a booking | P0 | Partial | Require a cancellation reason in app and rules. | SYS-017, OD-02 |
| FR-CUS-038 | Submit a review | P0 | Defect | No preselected stars. Allow a review once a dispute is closed. | SYS-017 |
| FR-PRO-003 | Set base location and service area | P0 | Defect | Move the exact base point to a private record. Publish a rounded point. Require the pin. | SYS-007 |
| FR-PRO-004 | Select trades | P0 | Partial | Selecting a trade creates an application, not permission. | ADM-007 |
| FR-PRO-007 | Submit identity evidence | P0 | Not implemented | Record the result of an in-person check. Store no image. | OD-29 |
| FR-PRO-008 | Submit trade evidence | P0 | Not implemented | Record trade evidence type and result for each trade. | OD-24, OD-29 |
| FR-PRO-009 | Submit for review and track status | P0 | Partial | Status per trade with reason and resubmission. | ADM-005 to 007 |
| FR-PRO-010 | Apply for an additional trade | P0 | Defect | New trades wait for approval while existing trades keep working. | ADM-007 |
| FR-PRO-011 | Set availability | P0 | Implemented | Keep. Extend the same check to the self-join rule, which ignores it. | SYS-007 |
| FR-PRO-013 | Receive relevant requests | P0 | Defect | Send only area and distance, no address. | SYS-009 |
| FR-PRO-014 | Dismiss a request | P1 | Implemented | Move the dismissed list off the publicly readable record. | PRO-003 |
| FR-PRO-017 | Edit or withdraw a quotation | P0 | Implemented | Keep. Retest with standby. | SYS-015 |
| FR-PRO-018 | Respond to a counteroffer | P1 | Implemented | Keep. Retest with itemised prices in R2. | PRO-015 |
| FR-PRO-019 | Accept a booking | P0 | Implemented | Keep. Release the address at this step. The credit limit is an owner decision. | SYS-010, OD-25, OD-17 |
| FR-PRO-020 | Decline a booking | P0 | Partial | Require a decline reason. The rules reject one today. | SYS-016 |
| FR-PRO-021 | View exact address and directions | P0 | Partial | Show the address only after confirmation, with a map link. | SYS-010 |
| FR-PRO-022 | Update progress | P0 | Implemented | Keep. Add an arrival time for later no-show and reliability use. | SYS-017 |
| FR-PRO-027 | Reschedule or cancel | P0 | Partial | Reason required. The customer can recover the request. | SYS-016 |
| FR-PRO-036 | Professional dashboard | P0 | Implemented | Keep. Check counts against lists after the status change. | SYS-018 |
| FR-ADM-001 | Administrator sign-in | P0 | Partial | Second factor, enforced by the server. | OD-27 |
| FR-ADM-004 | Manage professionals | P0 | Partial | Suspend one trade or the whole account. | ADM-007 |
| FR-ADM-005 | Verification queue | P0 | Partial | Queue per trade application. | PRO-004 |
| FR-ADM-006 | Decide identity verification | P0 | Partial | Record method, result, person and date. | OD-29 |
| FR-ADM-007 | Decide each trade | P0 | Not implemented | Approval record for each trade, written only by staff. | SYS-007, OD-24 |
| FR-ADM-011 | Restrict to legitimate local services | P0 | Partial | Remove Tutor from the seed script and check live categories. | live-data access |
| FR-ADM-012 | Manage price guidance | P0 | Not implemented | Guidance per category. Moved from increment 4 because CUS-017 needs it. | OD-06 |
| FR-ADM-029 | Moderate content and users | P1 | **Partial** (was Implemented) | Hiding a review leaves the average and count unchanged. Recalculate both. Add a reason. | SYS-038 |
| FR-ADM-035 | Manage administrators and roles | P0 | Partial | Assign roles by a controlled script or function. | OD-10 |
| FR-ADM-036 | Audit log | P0 | Partial | Tie every sensitive action to its audit entry. Any admin can write arbitrary entries today. | rules budget |
| FR-SYS-007 | Match professionals by rules | P0 | Partial | Match by approved trade, area and availability. Close the self-join bypass. | ADM-007, OD-04 |
| FR-SYS-009 | Limit location before booking | P0 | Defect | Public request holds area only. The address goes in a private record. | - |
| FR-SYS-010 | Release and withdraw exact address | P0 | Defect | Release the address when the booking is confirmed. Withdraw it on cancellation or after the set period. | SYS-009, OD-09 |
| FR-SYS-014 | Create one active booking | P0 | Partial | One active booking per request, with a numbered attempt. Old IDs stay valid. | - |
| FR-SYS-015 | Hold and close other quotations | P0 | Defect | Work out standby from the request status instead of rewriting each quotation. | SYS-014 |
| FR-SYS-016 | Reopen a request | P0 | Not implemented | Reopen keeps details and quotations that are still valid. | SYS-014, SYS-015 |
| FR-SYS-017 | Enforce booking states | P0 | Partial | New state table. "Completion submitted" and dispute exits are switched on in R2 and R3. | rules budget |
| FR-SYS-018 | Keep request and booking status consistent | P0 | Defect | Change request and booking status in one operation. Repair requests stuck on "booked". | SYS-017 |
| FR-SYS-022 | Release commission | P0 | Implemented | Keep. No-show release is added in R3. | question Q3 |
| FR-SYS-030 | Chat after a quotation | P0 | Implemented | Keep. Allow a new chat link for each attempt. | SYS-014 |
| FR-SYS-038 | Protect review integrity | P0 | **Partial** (was Implemented) | Hidden reviews still count in the average. | ADM-029 |
| FR-SYS-040 | Protect identity documents | P0 | Not implemented | Met in the pilot by storing no images. Add a test that no such field is accepted. | OD-29 |

### R2. Job record (22)

Exit: AT-12, 16 to 19, 31.

| ID | Requirement | Priority | Status | Work | Needs |
|---|---|---|---|---|---|
| FR-CUS-014 | Request photos | P0 | Not implemented | Build the shared private photo store here, one increment earlier than the SRS, because job photos need it. | OD-07, OD-21, SYS-027 |
| FR-CUS-021 | Compare quotations | P0 | Partial | Compare itemised totals, rating, completed jobs and distance. | PRO-015 |
| FR-CUS-026 | Track the booking | P0 | Partial | Timeline with new states and a call option. | SYS-017, SYS-034 |
| FR-CUS-027 | Confirm job start | P0 | Not implemented | Show a start code held in a customer-only record. | PRO-023 |
| FR-CUS-028 | Approve or reject additional charges | P0 | Not implemented | Approve or reject each change proposal. Approved lines are locked. | PRO-024, OD-05 |
| FR-CUS-029 | Confirm completion | P0 | Not implemented | Customer confirms completion. This becomes the commission trigger. | PRO-026, SYS-021, OD-23 |
| FR-CUS-031 | View the final invoice | P0 | Not implemented | Show the invoice. | SYS-025 |
| FR-CUS-032 | Record direct payment | P0 | Not implemented | Record method and amount as a declaration, not proof of payment. | CUS-031 |
| FR-CUS-040 | View service history | P0 | Partial | History with invoice and photos. | SYS-026 |
| FR-PRO-015 | Submit an itemised quotation | P0 | Partial | Itemised quotation: visit, labour, materials, travel. Total is calculated. | OD-05, SYS-019 |
| FR-PRO-016 | Quote for inspection first | P0 | Not implemented | Inspection-first quotation. Marked "Proposed", so it needs approval. | OD-05 |
| FR-PRO-023 | Start the job | P0 | Not implemented | Start with the customer's code. Limit attempts to 5. | CUS-027 |
| FR-PRO-024 | Propose additional charges | P0 | Not implemented | Propose extra work with reason and price. | CUS-028 |
| FR-PRO-025 | Record parts and materials | P0 | Not implemented | Parts list. Photo above the configured amount. | CUS-014, OD-05 |
| FR-PRO-026 | Submit completion | P0 | Partial | Submit completion with a photo. Do not complete directly. | CUS-014, SYS-017 |
| FR-PRO-029 | View earnings | P0 | Partial | Gross, commission and net per job. | SYS-025 |
| FR-ADM-039 | Stalled booking queue | P0 | Not implemented | Stalled-job queue. Moved from increment 4: customer confirmation creates stalled jobs. | CUS-029, OD-23 |
| FR-SYS-019 | Calculate commission | P0 | Defect | Commission on labour and approved extra labour, not materials or travel. | PRO-015, OD-05 |
| FR-SYS-021 | Deduct commission | P0 | Partial | Deduct when the customer confirms, on the final amount. | CUS-029, question Q2 |
| FR-SYS-025 | Generate the invoice | P0 | Not implemented | Fixed invoice created at completion. No tax claim. | OD-06, SYS-019 |
| FR-SYS-026 | Maintain the job record | P0 | Partial | One record of quotation, changes, evidence, invoice and payment. | SYS-025 |
| FR-SYS-027 | Control access to evidence | P0 | Not implemented | Private access rules for all evidence. | CUS-014, OD-21 |

### R3. Help every customer (14)

Exit: AT-05, 07, 22, 23.

| ID | Requirement | Priority | Status | Work | Needs |
|---|---|---|---|---|---|
| FR-CUS-008 | Choose request method | P0 | Partial | Add the second entry point (describe a problem) that creates the same request record. | CUS-010 |
| FR-CUS-010 | Guided problem description | P0 | Not implemented | Add a guided description form per category. | ADM-013 (seed list is enough) |
| FR-CUS-011 | Suggested category with confirmation | P0 | Not implemented | Suggest a category by keyword and require the customer to confirm it. | CUS-010 |
| FR-CUS-012 | "Not sure" requests | P0 | Not implemented | Add "Not sure", which creates a "Needs review" request that notifies nobody. The rules accept any category text today. | ADM-014, SYS-018 |
| FR-CUS-035 | Report a no-show | P0 | Not implemented | No-show report after the grace period. | PRO-022, OD-02, question Q3 |
| FR-CUS-036 | Submit a complaint or dispute | P0 | Partial | Dispute types, photos, and complaints before completion. | CUS-014, OD-30 |
| FR-CUS-037 | Track a dispute | P0 | Partial | Show dispute stage, decision, remedy and deadline. | ADM-025, ADM-026 |
| FR-PRO-028 | Respond to a dispute | P0 | Not implemented | Professional's reply and evidence. | CUS-036 |
| FR-ADM-014 | Triage "Not sure" requests | P0 | Not implemented | Queue to assign a category and release the request. | CUS-012 |
| FR-ADM-024 | Investigate disputes | P0 | Partial | Evidence, notes and information requests. | CUS-036, PRO-028 |
| FR-ADM-025 | Decide a dispute | P0 | Partial | Decision with a remedy that moves the booking out of "disputed". | SYS-017, OD-03 |
| FR-ADM-026 | Track the remedy | P0 | Not implemented | Track the remedy to completion. | ADM-025 |
| FR-ADM-027 | Record a financial adjustment | P0 | Not implemented | New ledger entry that reverses commission. Never edit the old one. | OD-03 |
| FR-SYS-023 | Protect commission during a dispute | P0 | Implemented | Keep. Extend to new dispute exits. | question Q4 |

### R4. Run the pilot (16)

Exit: AT-08, 11, 26, 30 and the Section 14.3 checklist.

| ID | Requirement | Priority | Status | Work | Needs |
|---|---|---|---|---|---|
| FR-PRO-032 | View and pay the registration fee | P0 | Partial | Show terms, waiver and receipt. Fix the false "paid" status in R0 first. | SYS-028, OD-18 |
| FR-ADM-002 | Dashboard | P0 | Partial | Add triage, unanswered and stalled queues. | ADM-014, 015, 039 |
| FR-ADM-015 | Unanswered request queue | P0 | Not implemented | Unanswered queue based on real quotations, not `offerCount`, which any approved professional can inflate. | SYS-007, OD-13 |
| FR-ADM-018 | Configure the registration fee | P0 | Partial | Amount, enabled, mandatory, category, effective date. Remove the Rs 500 fallback. | OD-18 |
| FR-ADM-019 | Fee history and individual waivers | P0 | Not implemented | Fee history and waivers with reason. | SYS-028 |
| FR-ADM-020 | Configure commission | P0 | Partial | Limits, effective time and reason. The rate on a booking stays fixed. | OD-22 |
| FR-ADM-021 | View financial records | P0 | Partial | Reconciled commission report. | SYS-021, SYS-025 |
| FR-ADM-028 | Manage support tickets | P0 | Implemented | Keep. Extend for user replies. | SYS-039 |
| FR-ADM-032 | Configure business rules | P0 | Partial | Validated limits and reasons. The settings record itself starts in R1. | Section 12.5 approval |
| FR-SYS-003 | Reset or change password | P0 | Partial | In-app password change for customers and professionals. | - |
| FR-SYS-028 | Record fee terms per professional | P0 | Not implemented | Copy fee terms to each professional at registration. | OD-18 |
| FR-SYS-029 | Apply the mandatory fee gate | P0 | Partial | Gate availability only when a fee is mandatory. | SYS-028 |
| FR-SYS-034 | Share contact details after confirmation | P0 | Not implemented | Share numbers after confirmation, using the address-release rule. "Proposed". | SYS-010 |
| FR-SYS-036 | In-app notifications | P0 | Partial | New event types. Each increment adds its own; R4 completes the set. | - |
| FR-SYS-037 | Push notifications | P0 | Not implemented | Server sender. A foreground message must not change the screen. | OD-21 |
| FR-SYS-039 | Support tickets | P0 | Partial | User replies on a ticket. | ADM-028 |

### R5. After the pilot (P1) (30)

Order by pilot evidence.

| ID | Requirement | Priority | Status | Work | Needs |
|---|---|---|---|---|---|
| FR-CUS-002 | Manage profile | P1 | Implemented | Keep. Regression test only. | - |
| FR-CUS-004 | Manage favourite professionals | P1 | Implemented | Keep. Test that a suspended favourite shows as unavailable. | - |
| FR-CUS-015 | Voice note on a request | P1 | Not implemented | Reuse the chat recorder and the photo store. | CUS-014 |
| FR-CUS-022 | Counteroffer or reject a quotation | P1 | **Partial** (was Implemented) | Add the message to a counteroffer. Only an amount can be sent. | PRO-015 |
| FR-CUS-030 | Report work finished | P1 | Not implemented | Customer reports the work finished when the professional has not. | CUS-029 |
| FR-CUS-039 | Book again | P1 | Not implemented | Prefill from a finished job. | CUS-040 |
| FR-CUS-041 | Manage notification preferences | P1 | Not implemented | Preferences for non-essential notices. | SYS-036 |
| FR-PRO-005 | Define services and indicative charges | P1 | Partial | Services and charges per trade. | PRO-004 |
| FR-PRO-006 | Upload portfolio | P1 | Not implemented | Portfolio upload using the photo store. | CUS-014 |
| FR-PRO-012 | Set working hours | P1 | Not implemented | Weekly hours used in matching. | SYS-007 |
| FR-PRO-033 | View ratings and feedback | P1 | Partial | Add reliability figures. | SYS-041 |
| FR-PRO-035 | View job and customer history | P1 | Partial | Show the customer's display name. | SYS-026 |
| FR-ADM-008 | Configure verification requirements | P1 | Not implemented | Editable checklist per trade. | ADM-007 |
| FR-ADM-009 | Verification expiry and re-check | P1 | Not implemented | Expiry and re-check. "Proposed". The approval audit ID must change first: a second approval is refused today. | ADM-007 |
| FR-ADM-013 | Manage suggestion keywords | P1 | Not implemented | Edit suggestion keywords in the app. | CUS-011 |
| FR-ADM-017 | Assist reassignment | P1 | Not implemented | Staff suggest replacements. The customer still chooses. | SYS-016 |
| FR-ADM-023 | Adjust a wallet | P1 | Not implemented | Adjustment entry with reason and second approver. | ADM-027, OD-10 |
| FR-ADM-030 | Send announcements | P1 | Partial | Remove the 500-user limit. Needs a server sender. | OD-21 |
| FR-ADM-031 | Manage notifications | P1 | Not implemented | Delivery record. | SYS-037 |
| FR-ADM-034 | Manage branding, areas and help | P1 | Partial | Editable help. Correct the OTP text and pilot areas now. | OD-04 |
| FR-ADM-037 | Reports and analytics | P1 | Partial | True totals instead of a 500-request sample. | OD-21 |
| FR-ADM-038 | Export reports | P1 | Partial | Complete the exports. | ADM-037 |
| FR-SYS-004 | Delete account | P1 | Partial | Web deletion page. Delete private records too. | OD-09 |
| FR-SYS-008 | Rank matches | P1 | Partial | Rank by distance, rating and reliability. | SYS-041 |
| FR-SYS-031 | Chat media | P1 | Implemented | Move media to file storage in production. | OD-21 |
| FR-SYS-032 | Read and presence indicators | P2 | Implemented | Already live although classed as "Future". Correct the SRS label. | - |
| FR-SYS-033 | Block and report | P1 | Partial | Report a person, request or review. | - |
| FR-SYS-035 | Post-job conversation | P1 | Not implemented | Chat after completion, if approved. | OD-28 |
| FR-SYS-041 | Calculate reliability | P1 | Not implemented | Calculate from reasons and arrival times. | PRO-022 |
| FR-SYS-042 | Customer reassurance on warranty | P1 | Not implemented | Wording only after a decision. | OD-26 |

### R6. Future (11)

Not planned in detail.

| ID | Requirement | Priority | Status | Work | Needs |
|---|---|---|---|---|---|
| FR-CUS-016 | Speech-to-text assistance | P2 | Not implemented | Feasibility trial only. | CUS-015 |
| FR-CUS-042 | Home maintenance record | P2 | Not implemented | Future. | SYS-026 |
| FR-CUS-043 | Maintenance reminders | P2 | Not implemented | Future. Needs scheduled jobs. | OD-21 |
| FR-CUS-044 | Property and landlord accounts | P3 | Not implemented | Future. | - |
| FR-PRO-034 | Respond to a review | P2 | Not implemented | Future. | - |
| FR-PRO-037 | Business tools | P3 | Not implemented | Future. Marked "Proposed". | - |
| FR-SYS-043 | Card top-up through a payment provider | P2 | Partial | Keep crediting blocked. | OD-11 |
| FR-SYS-044 | Integrated customer payments | P2 | Not implemented | Future. | - |
| FR-SYS-045 | Live tracking | P3 | Not implemented | Future. | OD-08 |
| FR-SYS-046 | Maintenance plans | P3 | Not implemented | Future. | - |
| FR-SYS-047 | Urgent service | P3 | Not implemented | Future. | - |
