# R0 Implementation Plan: safety net and urgent fixes

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Status: for approval. Nothing in this plan has been implemented.**

**Goal:** Fix the two confirmed financial defects, switch the registration fee off by setting, and make automated tests block every merge and published build.

**Architecture:** Critical booking and financial operations move to Cloud Functions, built and tested in the local emulator. The live project stays on the free plan, so the app keeps its current Security Rules path until the Blaze upgrade. A build setting chooses the path. Security Rules keep authorisation and access control.

**Tech stack:** Flutter 3.50.1 (the version the README pins), Firestore Security Rules, Cloud Functions for Firebase (TypeScript, Node.js 22), Firebase Local Emulator Suite, GitHub Actions.

**Spec:** `docs/SRS.md` 2.0-draft. **Evidence:** `docs/HUNAR_SRS2_AUDIT_AND_ROADMAP.md`. **Code baseline:** `main` at `bdec5e7`.

## 1. Owner decisions this plan follows

| No. | Decision (25 December 2026) | Effect on R0 |
|---|---|---|
| D1 | Cloud Functions for critical booking and financial transactions. Rules for authorisation and access. Free plan during development; Blaze when preparing for production | Tasks 4 to 7. Nothing is deployed in R0 |
| D2 | Approved professionals keep approval only for their already-approved trade. Every other trade needs separate verification | Applied in R1. R0 takes a snapshot first (Task 9), because professionals can still edit their trades |
| D3 | A reported no-show never releases commission by itself. The professional may respond. A disputed report needs an investigation and a documented decision | Contract fixed in section 5.4. Built in R3 |
| D4 | Registration fee disabled for the initial pilot, still configurable by administrators | Task 8 |

D2 replaces the recommendation in question Q5 of the audit document. The rest of that document is unchanged by these decisions.

## 2. Scope

**In R0:** 20 requirements rated R0 in the roadmap, plus the parts of FR-ADM-018, FR-ADM-036, FR-PRO-032 and FR-SYS-029 needed for the fixes.

**Not in R0:** address privacy, per-trade approval, decline recovery, request statuses (R1); customer-confirmed completion, itemised prices (R2); no-show and dispute decisions (R3). **The address exposure and trade bypass therefore remain after R0.** R0 is not a pilot release.

## 3. Global constraints

- Money is integer paisa. Commission is 500 basis points (5%), rounded half up: `floor((price × bps + 50) / 100)` paisa for a price in rupees.
- Ledger entries are never edited or deleted. A correction is a new entry.
- Record IDs already in use stay valid: `booking_{requestId}`, `{bookingId}_commission_reserve`, `_commission_release`, `_commission_deduction`, `_earnings_record`, `{fundingRequestId}_credit`, `regfee_{uid}`.
- Never fall back from a Cloud Function to a direct write for a financial operation.
- Emulators use the project ID `demo-hunar`. Firebase documents that `demo-` projects cannot reach live resources.
- Publishing rules, changing live data and deploying functions are separate steps, each needing the owner's approval.
- No personal data or credentials in the repository, test fixtures or CI logs.

## 4. Root causes

### 4.1 Force-complete is refused (FR-ADM-016)

**Symptom:** an administrator with the right permission cannot complete a stuck booking. Cancelling works.

**Cause:** Firestore allows 1,000 rule expressions per request. Force-complete writes the booking, wallet, two ledger entries and an audit entry together. Each one re-checks the others, and the rules also evaluate the unrelated branches. The total passes 1,000, so Firestore refuses the write.

**Evidence:**

| Rules tested on the emulator | Super administrator | Bookings administrator |
|---|---|---|
| Current | Refused | Refused |
| Same conditions, reordered so unrelated branches stop early | Allowed | Refused |
| Unrelated branches removed | Allowed | Allowed |

Reordering is not a dependable fix. The margin is small, and R1 and R2 add checks.

**A second defect waits behind it.** `functions/src/index.ts` already contains `adminBookingAction`. It completes or cancels a booking **without touching the wallet or ledger**, so the commission would stay reserved for ever. It is not deployed, but `npm run deploy` would publish it.

### 4.2 The fee is marked paid when it was not (FR-ADM-022)

**Symptom:** a professional at minus Rs 200 from commission tops up Rs 200 and is recorded as having paid the Rs 500 fee. No fee entry exists.

**Cause:** the code dates from when the fee was charged at approval, so a negative balance meant an unpaid fee. Fees are no longer charged that way, and commission can now take a balance to minus Rs 250. Three places still treat "negative balance cleared" as "fee paid":

- `applyTopUp().feeFullyCovered` in `lib/core/data/registration_fee.dart`
- both fee updates in `lib/features/admin/admin_wallet.dart` (inside and after the transaction)
- the second half of `feeVerifiedBound()` in `firestore.rules`

### 4.3 Payments staff are refused on the same approval (FR-ADM-022)

**Cause:** the false fee update adds a fifth record to the transaction and passes the 1,000 limit. A super administrator succeeds because permission checks stop early. Removing the false update should fix this without functions; Task 3 must prove it.

### 4.4 The fee cannot be switched off (FR-ADM-018, FR-SYS-029)

**Cause:** if the setting is missing or invalid, the app and the rules both use Rs 500. A fee of 0 still shows as "Unpaid", and approval still asks for an override.

### 4.5 Defects reach users untested (NFR-MAIN-002)

**Cause:** both workflows publish on every push to `main` without analysis or tests. The `ci.yml` named in the README does not exist. The rules tests cover none of the paths above. Many app tests check that source files contain certain text, so they fail when code is reworded and pass when behaviour is wrong.

## 5. Target design

### 5.1 Who does what

| Responsibility | Cloud Functions | Security Rules |
|---|---|---|
| Who may read a record | — | Yes |
| Simple own-record edits (profile, drafts, tickets) | — | Yes |
| Wallet, ledger and settlement | Yes | Refuse all app writes, from the Blaze cut-over |
| Booking changes that move money | Yes | Refuse app writes, from the cut-over |
| Permission for a financial action | Checks the signed-in user's claims again | Cannot apply: functions bypass the rules |
| Audit entry for a financial action | Written in the same transaction | No edits or deletion |

Because functions bypass the rules, every function must check identity, permission, account status and self-dealing itself.

### 5.2 Which function arrives when

| Operation | Stage | Requirements |
|---|---|---|
| `adminBookingAction` (cancel, force-complete) | **R0** | FR-ADM-016, FR-SYS-022, FR-ADM-036 |
| `decideTopUp` (approve, reject) | **R0** | FR-ADM-022, FR-SYS-024, FR-ADM-036 |
| Select, accept, decline, withdraw, cancel, reopen | R1 | FR-SYS-014 to 018, 020, 022 |
| Start code, extra charges, completion, invoice | R2 | FR-CUS-027 to 029, FR-SYS-019, 021, 025 |
| `reportNoShow`, `respondNoShow`, `decideNoShow`, dispute adjustment | R3 | FR-CUS-035, FR-ADM-025, 027 |
| Fee charge and waiver | R4 | FR-SYS-028, 029, FR-PRO-032 |

The R1 operations are not converted in R0 because R1 changes their states. Doing both would mean writing them twice.

### 5.3 R0 function contracts

**`adminBookingAction`**

- Input: `{ bookingId: string, action: 'cancel' | 'forceComplete', reason: string }`, reason 1 to 1,000 characters after trimming.
- Output: `{ ok: true, bookingId, status, alreadyApplied: boolean }`.
- Permission: super administrator, or the bookings module (including its accepted alias `requests`). Never the booking's own customer or professional.
- Cancel from `awaiting_acceptance`, `booked`, `on_the_way`, `in_progress`. Force-complete from the last three, and only when `commissionState` is `reserved`.
- One transaction: booking, wallet, ledger entries, matching request status, audit entry, two notifications.
- Same action repeated on a booking it already changed: returns `alreadyApplied: true` and writes nothing.
- Commission differs from the formula, or the reserve is too small: refuses with `failed-precondition` and changes nothing.

**`decideTopUp`**

- Input: `{ fundingRequestId: string, decision: 'approve' | 'reject', reason?: string }`. Reason required to reject.
- Output: `{ ok: true, status, availablePaisa, alreadyApplied }`.
- Permission: super administrator or payments module. Never the professional's own request.
- Only `bank_transfer` requests in `pending`. Credits exactly the stored amount.
- Never changes `feeStatus`.

Error codes for both: `unauthenticated`, `permission-denied`, `invalid-argument`, `not-found`, `failed-precondition`.

### 5.4 No-show contract (decision D3, built in R3)

Reported → professional responds → accepted: commission released. Disputed, or no reply in the allowed time: administrator investigates and records a decision and reason → commission adjusted by a new ledger entry.

**Known gap until R1:** there is no no-show report today, but a customer can cancel an accepted booking and commission is released at once. A customer could use this instead of a report. R1 must ask for a cancellation reason and send "the professional did not arrive" to this process instead of releasing commission.

## 6. Tasks

Each task is one pull request unless stated. Order: 1 → 2 → 3 → 4 → 5 and 6 → 7 → 8 → 10. Task 9 can start any time after Task 1.

### Task 1: Make the test suite trustworthy

**Requirements:** NFR-MAIN-002, NFR-MAIN-001; protects all R0 requirements.

**Files:** modify the `test/*.dart` files below; no `lib/` change unless a test exposes a real fault, which is reported first.

| Test file | Why it fails | Planned treatment |
|---|---|---|
| `payment_realtime_credit_test.dart` | Expects rule text since rewritten | Replace with an emulator test (Task 3) |
| `stage2_p0_money_binding_test.dart` | Expects the fee to be charged at approval | Replace with an emulator test |
| `admin_area_c_test.dart` | Expects old approval fallback text | Test the approval outcome |
| `admin_stabilization_test.dart` | Expects no password step-up; the code has one | Update to the current behaviour |
| `chat_unread_ticks_test.dart` | Expects offline after 5 minutes; the code uses 7 | Update the expected value |
| `request_timer_admin_approval_test.dart` | Expects no countdown; the screen has one | Update to the current behaviour |
| `stage3_p1_security_test.dart` | Expects "Later" to open `/categories` | Check the route against FR-SYS-001, then fix the test or report a fault |
| `v517_approved_removed_test.dart` | Expects old query text | Test the queue contents |
| `free_map_location_test.dart` | Fails only on Windows path separators | Normalise the path |
| `stage4_p2_test.dart` | Expects the missing `ci.yml` | Passes after Task 2; update to the final workflow |

On this computer 35 tests fail, plus all 13 golden and screenshot tests. Beyond the ten above, 25 are not fully diagnosed.

- [ ] **Step 1:** Run the full suite on Flutter 3.50.1 on Linux. Record every failure as *outdated test*, *environment* or *real fault*.
- [ ] **Step 2:** Treat each one. Do not delete a test unless a behaviour test replaces it; note the replacement in the pull request.
- [ ] **Step 3:** Regenerate golden images only on Linux with 3.50.1. The owner reviews each changed image.
- [ ] **Step 4:** Run `flutter analyze` and `flutter test`. Expected: 0 errors, 0 failures, 0 skipped without a written reason.

### Task 2: Block untested merges and publishing

**Requirements:** NFR-MAIN-002, NFR-SEC-008, NFR-SEC-010.

**Files:** create `.github/workflows/ci.yml`; modify `.github/workflows/build-apk.yml`, `.github/workflows/pages.yml`, `rules-tests/README.md`.

`ci.yml` runs on pull requests and can be called by the other workflows (`workflow_call`). Jobs: `flutter` (3.50.1, analyse, test), `rules` (Java 21, emulator) and, after Task 4, `functions`.

- [ ] **Step 1:** Add `ci.yml`. Open a draft pull request with a deliberately failing test. Expected: check fails.
- [ ] **Step 2:** Make the Pages build depend on `ci.yml`. Use Flutter 3.50.1 in all workflows.
- [ ] **Step 3:** Make the APK workflow manual-only until a release signing key exists. Today it can publish a debug-signed APK.
- [ ] **Step 4:** Remove the deliberate failure. Expected: all checks pass.
- [ ] **Step 5 (owner, GitHub settings):** protect `main`: pull request required, the three checks required, no direct push.

Tasks 1 and 2 may share one branch, because the gate cannot pass until the suite is clean.

### Task 3: Emulator tests for critical rules

**Requirements:** FR-ADM-016, 022, 033; FR-SYS-005, 012, 013, 020, 024; FR-PRO-030, 031; FR-CUS-001, 005; NFR-SEC-006, NFR-SEC-010.

**Files:** create `rules-tests/helpers.mjs`, `rules-tests/money.test.mjs`, `rules-tests/access.test.mjs`, `firebase.emulator.json`; modify `rules-tests/package.json`.

`firebase.emulator.json` is used only with `--config`. The live `firebase.json` stays unchanged.

`helpers.mjs` produces: `as(uid, claims?)`, `seed(fn)`, `acceptBooking(db, booking)`, `completeBooking(db, booking)`, `approveTopUp(db, request, { markFee })`, `forceComplete(db, booking)`.

- [ ] **Step 1:** Write these tests with exact expected results.

| Test | Expected before R0 | Expected after R0 |
|---|---|---|
| Accept: Rs 1,000 job reserves 5,000 paisa | Allowed | Allowed |
| Accept that would leave less than −25,000 paisa | Refused | Refused |
| Accept repeated | Refused, balance unchanged | Same |
| Plain top-up by a payments administrator | Allowed | Allowed |
| Top-up of 20,000 on a balance of −20,000, by a payments administrator, fee untouched | Record the result | **Allowed** |
| Same top-up also marking the fee paid | Allowed for a super administrator (defect) | **Refused for everyone** |
| Top-up of own request; second approval of one request | Refused | Refused |
| Force-complete by direct write | Refused (limit) | Refused (use the function) |
| Professional edits own wallet or any ledger entry | Refused | Refused |
| Read another person's wallet, quotation or ticket | Refused | Refused |
| Quote after expiry, on own request, or when suspended | Refused | Refused |
| New request during maintenance | Refused | Refused |

- [ ] **Step 2:** Run them against the unchanged rules. Expected: results match the first column. Mark the defect rows as expected failures, with the task that will fix each.
- [ ] **Step 3:** For every allowed financial write, report its result in the test output. A valid action refused by the 1,000 limit must fail the suite.

Run: `firebase emulators:exec --config firebase.emulator.json --project demo-hunar --only firestore "node --test rules-tests/"`

### Task 4: Functions foundation

**Requirements:** NFR-SEC-006, NFR-REL-001, NFR-MAIN-001, FR-ADM-036.

**Files:** modify `functions/package.json`, `functions/src/index.ts`; create `functions/src/shared/auth.ts`, `shared/audit.ts`, `finance/money.ts`, `functions/test/`, `test-vectors/commission.json`; move the existing functions to `functions/src/legacy.ts`.

**Interfaces produced:**

```ts
requireModule(req: CallableRequest, module: AdminModule): Promise<AdminActor>   // { uid, role }
auditRecord(a: { action; actorId; workerId; amountPaisa; reference; reason }): AuditDoc
commissionPaisa(agreedPricePkr: number, bps: number): number
release(w: Balances, amount: number): Balances    // available + amount, reserved − amount
deduct(w: Balances, amount: number): Balances     // reserved − amount
credit(w: Balances, amount: number): Balances     // available + amount
```

- [ ] **Step 1:** Move Node.js from 20 to 22. Update `firebase-functions` and `firebase-admin`, reading their migration notes first. Check Google's runtime support schedule again before any deployment.
- [ ] **Step 2:** Export only functions reviewed in this plan. The old ones stay in `legacy.ts`, not exported, until the stage that needs them. This prevents the unsafe `adminBookingAction` and the old matching trigger from being deployed.
- [ ] **Step 3:** Remove the compiled `functions/lib` from version control and build it in CI, so old compiled code cannot be deployed. This changes repository contents; confirm in review.
- [ ] **Step 4:** `requireModule` accepts the same module aliases as `moduleAlias()` in the rules. Today the function accepts only one spelling, so a valid administrator could be refused.
- [ ] **Step 5:** Test `commissionPaisa` from `test-vectors/commission.json` in both TypeScript and Dart: Rs 1,000 → 5,000; Rs 1 → 5; Rs 333 → 1,665; Rs 1,000 at 0 bps → 0; Rs 3 at 250 bps → 8 (half up).
- [ ] **Step 6:** Test that `release` and `deduct` refuse an amount above the reserve.

### Task 5: Correct `adminBookingAction`

**Requirements:** FR-ADM-016, FR-SYS-022, FR-ADM-036, FR-SYS-005, NFR-REL-001, NFR-DATA-002.

**Files:** create `functions/src/finance/bookingAdmin.ts`, `functions/test/bookingAdmin.test.ts`.

- [ ] **Step 1:** Write emulator tests. Starting point: price Rs 1,000, available 95,000, reserved 5,000.

| Test | Expected |
|---|---|
| Force-complete by super and by bookings administrator, from each allowed state | Booking `completed`, `deducted`; wallet 95,000 / 0; deduction 5,000 and earnings 100,000 recorded; request `completed`; one audit entry; two notifications |
| Cancel after acceptance | Booking `cancelled`, `released`; wallet 100,000 / 0; release entry 5,000; request `cancelled` |
| Cancel before acceptance | No wallet or ledger change |
| Force-complete before acceptance | `failed-precondition`, nothing changed |
| Ten calls at the same moment | One settlement; the others `alreadyApplied` |
| Two administrators: one cancels, one completes | Exactly one succeeds |
| No sign-in, wrong module, own booking, blank reason | Correct error code, nothing changed |
| Commission does not match the formula; reserve too small | `failed-precondition`, nothing changed |
| Zero commission | Completes with 0-amount entries |
| Professional's account already deleted | Completes without failing on the missing profile |

- [ ] **Step 2:** Run. Expected: fail.
- [ ] **Step 3:** Implement the contract in section 5.3, using the same record shapes the app writes today.
- [ ] **Step 4:** Run. Expected: pass.

### Task 6: Correct top-up approval

**Requirements:** FR-ADM-022, FR-SYS-024, FR-PRO-030, FR-PRO-031, FR-ADM-036.

**Files:** create `functions/src/finance/topups.ts`, `functions/test/topups.test.ts`; modify `lib/features/admin/admin_wallet.dart`, `lib/core/data/registration_fee.dart`, `firestore.rules` (`feeVerifiedBound`), `test/payment_realtime_credit_test.dart`.

This fix reaches the live app on the free plan, because it only removes the false fee update.

- [ ] **Step 1:** Write function tests: 20,000 on −20,000 gives 0 and `feeStatus` stays `unpaid`; ten simultaneous approvals credit once; reject credits nothing and needs a reason; own request refused; Safepay requests refused.
- [ ] **Step 2:** Implement `decideTopUp`.
- [ ] **Step 3:** In the app, remove both fee updates and `feeFullyCovered`. Keep the message showing how much covered the negative balance.
- [ ] **Step 4:** In the rules, remove the `walletFundingRequests` half of `feeVerifiedBound`. Keep the half that verifies a real fee payment.
- [ ] **Step 5:** Warn staff when the same transfer reference was used by another professional. A warning only: references can repeat between banks.
- [ ] **Step 6:** Run Task 3's tests. Expected: "after R0" column. If payments staff are still refused, stop and report; do not loosen a rule.

### Task 7: Route the app to the correct backend

**Requirements:** FR-ADM-016, FR-ADM-022, FR-SYS-006, NFR-REL-002.

**Files:** create `lib/core/data/server_operations.dart`, `test/server_operations_test.dart`; modify `lib/core/build_flags.dart`, `lib/main.dart`, `lib/features/admin/admin_core.dart`, `lib/features/admin/admin_wallet.dart`, `lib/features/admin/admin_ops.dart`.

**Interfaces produced:**

```dart
enum CriticalBackend { rules, functions }
const kCriticalBackend = String.fromEnvironment('CRITICAL_BACKEND', defaultValue: 'rules');
const kUseEmulators = bool.fromEnvironment('USE_EMULATORS', defaultValue: false);
Future<Map<String, dynamic>> callServerOperation(String name, Map<String, dynamic> data);
```

| Build | Cancel | Force-complete | Top-up |
|---|---|---|---|
| `rules` (free plan, default) | Direct write, as today | Button disabled with an explanation; staff can cancel | Direct write, corrected |
| `functions` (emulator now, Blaze later) | Function | Function | Function |

- [ ] **Step 1:** Tests: an unknown setting means `rules`; a function error or timeout never causes a direct write; after a timeout the app says the result is unknown and asks the administrator to refresh.
- [ ] **Step 2:** Implement. With `USE_EMULATORS`, start Firebase with `demo-hunar`. Refuse this setting in release builds.
- [ ] **Step 3:** In `functions` mode, do not write the app's extra audit entry. The function already writes one.

### Task 8: Switch the registration fee off

**Requirements:** FR-ADM-018 (enable/disable part), FR-PRO-032, FR-SYS-029, BR-041, BR-043.

**Files:** modify `lib/core/data/registration_fee.dart`, `registration_fee_payment.dart`, `journey_logic.dart`, `lib/features/worker/wallet_screen.dart`, `worker_screens.dart`, `lib/features/admin/admin_screens.dart`, `scripts/seed_firestore.mjs`, `firestore.rules`, `test/registration_fee_wallet_pay_test.dart`.

New field: `settings/fees.registrationFeeEnabled` (true or false). **Missing or invalid means disabled.** The amount is kept, so the fee can be enabled later without an app update. Categories, waivers and effective dates remain in R4.

- [ ] **Step 1:** Tests: missing, `false` and invalid values are disabled; `true` with a valid amount is enabled; `true` with no amount is disabled, never Rs 500.
- [ ] **Step 2:** App, when disabled: no fee card, amount, status or "pay the fee" wording for professionals; no fee override question at approval. Administrators keep the settings screen, with a clear on/off switch.
- [ ] **Step 3:** Rules: `feeSettingOk()` also requires the field to be true; new `feePayments` are refused when disabled; the field must be true or false. An existing pending payment can still be decided.
- [ ] **Step 4:** Keep the approval record shape (`feeOverride`, `feeStatusAtApproval`) unchanged, so older and newer builds both work.
- [ ] **Step 5:** Emulator tests: paying while disabled is refused and changes no balance; paying while enabled still works and charges the configured amount once.

### Task 9: Snapshot and data repair tools

**Requirements:** FR-ADM-022, FR-PRO-030, NFR-DATA-001, NFR-DATA-002, NFR-SEC-011. Prepares FR-ADM-007 and FR-PRO-010 (D2).

**Files:** create `scripts/r0/report_baseline.mjs`, `scripts/r0/repair_false_fee.mjs`, `scripts/r0/README.md`, `scripts/r0/test/`.

`report_baseline.mjs` only reads. It lists by ID, without names or contact details:

1. Professionals with `feeStatus: verified` but no `regfee_{uid}` entry and no verified fee payment.
2. Approved professionals, their `mainTrade` and other `categories`.
3. Wallets that do not equal their ledger, and bookings whose commission state does not match it.
4. Requests still `booked` after the booking ended (count, for R1).

`repair_false_fee.mjs` works only from a list the owner has reviewed. Default is a dry run. It sets `feeStatus` to `unpaid`, removes `feeVerifiedRef` and writes one audit entry. It never touches a wallet or creates a debt. It skips any record changed since the report.

- [ ] **Step 1:** Build and test both on emulator data, including running the repair twice (second run changes nothing).
- [ ] **Step 2 (owner approval):** Run the report on the live project. Save the result outside the repository.
- [ ] **Step 3 (owner approval):** Repair reviewed records only.
- [ ] **Step 4 (owner):** Export the published rules from the Firebase console and compare them with the repository. Record the difference before any rules are published.

**Limit of the snapshot:** the database never recorded which trades an administrator saw at approval, and a professional can change `mainTrade` afterwards. See question 1 in section 12.

### Task 10: Baseline tests for existing R0 features

**Requirements and coverage:**

| Requirement | Test | Type |
|---|---|---|
| FR-CUS-001, FR-PRO-001 | One account per email; unverified account refused; unapproved professional cannot quote | Emulator, unit |
| FR-CUS-005, FR-ADM-010 | Turning a category on or off changes the list; old bookings still open; wrong module refused | Unit, emulator |
| FR-PRO-002 | Draft survives two sessions; missing items listed | Widget |
| FR-PRO-030, FR-PRO-031 | Ledger total equals the balance; duplicate reference refused; pending top-up changes nothing | Emulator |
| FR-ADM-003 | Suspended customer refused at the next action | Emulator |
| FR-ADM-016, FR-ADM-022 | Tasks 3, 5, 6 | Emulator |
| FR-ADM-033 | Maintenance blocks new requests, quotations and messages; administrators keep access | Emulator |
| FR-SYS-001, FR-SYS-002 | Verification gate; restored session opens the right home; signed-out user has no access | Unit, widget |
| FR-SYS-005 | Own request: quote, accept and review refused | Emulator |
| FR-SYS-006 | Network off: every main action reports failure | Widget |
| FR-SYS-011 | Location denied: request can still be completed by hand | Widget |
| FR-SYS-012, FR-SYS-013 | Late quotation refused; other professionals cannot read a quotation | Emulator |
| FR-SYS-020, FR-SYS-024 | Reserve and credit happen once under repetition | Emulator |

**Files:** create `rules-tests/baseline.test.mjs`, `test/r0_baseline_test.dart`; extend existing tests where one already covers the behaviour.

- [ ] **Step 1:** Write the missing tests. Expected: pass on current behaviour.
- [ ] **Step 2:** Report any that fail as a new defect. Do not change the requirement to match.

## 7. Security Rules changes in one place

**In R0** (repository only; publishing needs separate approval):

| Rule | Change | Effect |
|---|---|---|
| `feeVerifiedBound()` | Remove the top-up half | Tighter |
| `feeSettingOk()`, `feePayments` create | Require the fee to be enabled | Tighter |
| `settings/{id}` | `registrationFeeEnabled` must be true or false | Tighter |

No rule becomes looser.

**At the Blaze cut-over** (separate plan and approval): refuse all app writes to `wallets` and `walletTransactions`; refuse app decisions on `walletFundingRequests`; remove the administrator settlement branch on `bookings`. This cannot happen earlier: the live app on the free plan still needs those writes for acceptance and completion.

## 8. Migration and backward compatibility

| Situation | Handling |
|---|---|
| Older app, new rules: professional taps "Pay through wallet" | Refused, no money moves. The old error text is misleading but harmless |
| Older administrator app approving a top-up that clears a negative balance | Refused, because it still sends the false fee update. Administrators must update before the rules are published |
| New app, old rules | Works. The new app sends fewer changes |
| `settings/fees` without the new field | Fee is off. This is the intended pilot state |
| Professionals charged a fee at approval in the past | Entry `regfee_{uid}` stays. No refund or change is made automatically |
| Existing bookings and ledger entries | Same IDs and shapes. No migration |
| Functions and direct writes both available during change-over | Same record IDs and state checks, so an operation cannot settle twice |

**Release order after merge, each step approved separately:** report → administrators update → publish rules → confirm fee setting → repair reviewed records.

**Rollback:** revert the pull request; republish the previous rules from console history; use a `rules` build. Never delete ledger entries. A repaired fee status can be restored from the report.

## 9. Risks and dependencies

| Risk | Control |
|---|---|
| Stricter rules refuse a valid action | Test allowed actions as well as refusals; run the whole suite before and after |
| Emulator behaves differently from the live service | Repeat the financial tests on a staging project after the Blaze upgrade, before the cut-over |
| Functions bypass the rules, so a missed check exposes everything | Every function has refusal tests for sign-in, module, self-dealing and account status |
| Force-complete remains unavailable on the live free project | Stated in the app; cancellation still works |
| Merging to `main` publishes the web app | Task 2 is merged first |
| Golden images differ between systems | Generated only on the pinned version |
| Old functions deployed by accident | Not exported after Task 4 |
| Live data differs from the code's assumptions | Report runs before any repair |

**Needed from the owner:** answers in section 12; GitHub branch protection; Firebase console access for the rules export and reports; review of golden images. Release signing key and Blaze are not needed for R0.

**R1 cannot start until:** the architecture document `SDA_HUNAR.md` is updated for Cloud Functions, booking attempts and Blaze in production.

## 10. Acceptance criteria

| No. | Criterion |
|---|---|
| AC-1 | On Flutter 3.50.1: 0 analysis errors, 0 failing tests, every skipped test has a written reason |
| AC-2 | A pull request with a failing app, rules or functions test cannot be merged, and nothing is published. Shown by one deliberate failure of each |
| AC-3 | Force-complete and cancel succeed in the emulator for a super and a bookings administrator from every allowed state, with exact balances |
| AC-4 | 100 repeated or simultaneous calls to each R0 function produce one settlement or credit |
| AC-5 | A top-up that clears a negative balance never changes `feeStatus`, through the function or a direct write, and succeeds for payments staff |
| AC-6 | With the setting missing or off, no professional sees or can pay a fee. Turning it on works without an app update |
| AC-7 | Every R0 function refuses: no sign-in, wrong module, self-dealing and invalid input, changing nothing |
| AC-8 | All 20 R0 requirements have at least one automated test that passes |
| AC-9 | Commission results are identical in Dart, TypeScript and the rules for every shared test value |
| AC-10 | Every valid financial write in the rules suite succeeds, so none reaches the 1,000-expression limit |
| AC-11 | The repair changes only listed records, and a second run changes nothing |
| AC-12 | `firebase.json`, `.firebaserc` and `storage.rules` are unchanged, and nothing has been deployed |

## 11. Verification before merging

1. **Before fixing:** each defect has a test that shows it on the current code. Keep the output in the pull request.
2. **After fixing:** the same test passes, and the full suite runs, not only the new tests.
3. **CI:** all jobs pass on a clean machine.
4. **Rules review:** list each changed condition and confirm it is tighter. Compare allowed and refused results before and after.
5. **Emulator walk-through:** using the app with `USE_EMULATORS` and `CRITICAL_BACKEND=functions`: accept a booking, force-complete it, cancel another, approve and reject top-ups, turn the fee off and on. Repeat in `rules` mode.
6. **Independent review:** someone other than the author, or a fresh reviewer session, checks authorisation, repetition and partial failure.
7. **Traceability:** the pull request lists requirement, test and result.
8. **Owner approval** to merge. Publishing rules, repairing data and deploying are approved separately.

Commands, from the repository root:

```bash
flutter analyze && flutter test
npm --prefix functions ci && npm --prefix functions run build
firebase emulators:exec --config firebase.emulator.json --project demo-hunar \
  --only auth,firestore,functions \
  "node --test rules-tests/ && npm --prefix functions test"
```

## 12. Questions for the owner

1. **Which trade counts as "already approved" when a professional has several?** The database does not record it. *Recommendation:* keep the only trade where there is one. Where there are several, an administrator confirms which was approved, using `mainTrade` from the snapshot as a suggestion. All others wait for verification.
2. **Should the live free project get a temporary force-complete?** Reordered rules restore it for the super administrator only. *Recommendation:* no. Staff can cancel instead, and the function arrives with Blaze.
3. **May the APK workflow become manual-only until a signing key exists?** *Recommendation:* yes.

Only question 3 affects R0's first pull request. Without an answer to 1 or 2, R0 follows the recommendation.

## 13. Review focus

Conditions most likely to cause harm, and the task that tests each:

1. The connection drops after a function has settled the booking: the app must not repeat it by direct write (Task 7).
2. Two administrators act on one booking or top-up together (Tasks 5, 6).
3. An older booking has missing or inconsistent commission fields: refuse and change nothing (Task 5).
4. The fee settings record is missing or holds text instead of a number: fee stays off (Task 8).
5. A professional deletes the account or is suspended while a job is unsettled (Task 5).
