# Phase 3 — Profiles, Categories & Professional Onboarding

Status: implemented locally on `fix/hunar-lib-test-stabilization`
(starting commit `a561912`, Phase 2), uncommitted pending owner
review. Firebase project `hunar-near-me-2026`, Spark only. No
Blaze, no deployed Cloud Functions, no paid infrastructure, no
Storage. Existing screens and layout are preserved; this phase
closes the profile/category/vetting gaps inside them.

Owner action: paste the updated `firestore.rules` into Firebase
Console and publish (rules deployment is owner-manual per the
Phase 1 decision). Until published, the previously published
rules remain in force and the new category shape is enforced by
the client only.

## Requirement mapping (SRS `SRS_HUNAR_CURRENT.md`)

| FR | State before Phase 3 | Phase 3 change | State after |
|---|---|---|---|
| FR-CUST-001 View/edit customer profile | Fully implemented | None needed; reused as-is | Fully implemented |
| FR-PROF-001 Create professional profile | Fully implemented | Draft now also stores `categories[]`; completeness card shows accurate completion state | Fully implemented |
| FR-PROF-002 Select multiple categories | Partial (single hardcoded trade) | Live multi-select `FilterChip`s from `categoriesProvider`; 1–10 categories; eligibility for every selected category | Implemented (pilot scope) |
| FR-PROF-003 Services and prices | Partial (invalid lines silently dropped) | Strict parser: invalid/duplicate/zero-price lines are reported and block saving; nothing is silently dropped | Implemented (pilot scope; per-service description/basis still not modelled) |
| FR-PROF-004 Experience, biography, portfolio | Partial | Experience/bio are completeness-gated (bio ≥ 20 chars, experience 0–70). Portfolio photos remain **deferred** (no private/public media storage on Spark pilot) | Partial — portfolio deferred |
| FR-PROF-005 Availability & working hours | Partial | Availability toggle reused (approved-only, enforced in UI + rules). Per-day **working hours deferred** | Partial — working hours deferred |
| FR-VERIF-001 Submit CNIC documents | Not implemented | None — **deferred** by Spark pilot scope (no private document storage) | Deferred |
| FR-VERIF-002 Identity document privacy | Not implemented | None — **deferred** with FR-VERIF-001; no CNIC data is collected or stored anywhere | Deferred |
| FR-VERIF-003 Submit for review | Partial (phone-or-email gate, no completeness) | Submit requires a complete profile (itemised missing list) **and** a verified e-mail only; rules enforce e-mail + ≥1 category on the transition | Implemented (manual vetting; document snapshot N/A while CNIC deferred) |
| FR-VERIF-004 Admin review queue | Partial | Reused existing admin queue (approvals module, fail-closed admin from Phase 2) | Partial (admin second factor still pending owner decision) |
| FR-VERIF-005 Approve professional | Partial | Reused; approval now makes the professional eligible in **all** selected categories, not just the primary trade | Partial (notification/audit as before) |
| FR-VERIF-006 Reject with reason + resubmission | Partial (reason stored, never shown) | `rejectReason` is displayed on the edit screen with fix-and-resubmit guidance; button reads "Resubmit for admin review"; rules already allow `rejected → under_review` / `rejected → draft` | Implemented (pilot scope) |
| FR-VERIF-007 Suspend / reinstate | Partial | Reused admin suspend/reinstate; suspended professionals are excluded from eligibility (`workerVisibleToCustomers` requires `approved`) and the edit screen now shows a suspended notice with no resubmit path | Partial (existing-session enforcement is rules-based, as before) |
| FR-CAT-001 Admin creates category | Partial | Reused live `categories` collection; a newly created active category is immediately selectable in the worker form without an app update | Partial (uniqueness/attributes as before) |
| FR-CAT-002 Edit/deactivate/reorder | Partial | Deactivated/renamed categories disappear from the chips, are flagged on the form ("No longer available… removed when you save") and are stripped on save by the sanitizer; admin order (`sortOrder`) is honoured by `categoriesProvider` | Partial (affected-professional notification not added) |
| FR-CAT-003 Customer browses categories | Partial | Reused (home already reads live categories) | Partial, unchanged |
| FR-CAT-004 Professional selects from live categories | Not implemented (hardcoded dropdown) | Worker form reads the live admin list; bundled list is only a labelled fallback when no live categories exist/are reachable | Implemented (pilot scope) |
| FR-CAT-005 Physical-services-only | Partial | Selection is limited to the admin-managed list; free-text categories are impossible in the form. Physical-only content of that list remains an admin responsibility | Partial, unchanged in enforcement |
| FR-CAT-006 Icons/descriptions/guide prices | Requires runtime verification | Unchanged; chips show category names only, no fabricated guide prices | Unchanged |

## Data model: `categories[]` + `mainTrade` compatibility

`workers/{uid}` gains one field; nothing is renamed or removed:

- `categories: List<String>` — selected live category names in
  selection order, 1–10 entries once submitted. The first entry
  is the primary trade.
- `mainTrade: String` — unchanged legacy field, now always
  written as `categories.first` (or `''` for an empty draft) so
  existing readers (search cards, admin lists, demo data, older
  app versions) keep working.

Loading is backward compatible: documents with only `mainTrade`
open with that trade pre-selected; documents with `categories[]`
open with the full selection. Eligibility
(`workerOffersCategory` in `lib/core/data/journey_logic.dart`)
matches when the list contains the category **or** `mainTrade`
equals it, so legacy and new documents behave identically. This
is used both when a customer request computes
`notifiedWorkerIds` and when the worker's incoming-requests list
filters by category.

No migration is required. A legacy professional who never opens
the form keeps matching through `mainTrade`; the first save from
the new form writes `categories[]`.

## Completeness and validation (pure logic)

`lib/features/worker/profile_completeness.dart` (no Firebase or
Flutter types) holds the rules, shared by the completeness card
and the submit gate:

- `missingProfileFields(...)` — itemised gaps: display name
  ≥ 3 chars, ≥ 1 category, non-empty base area, bio ≥ 20 chars,
  experience filled in (0–70; 0 = new to the trade), radius
  1–50 km, base fee filled in and ≥ 0 (0 = price on request),
  ≥ 1 service with price > 0.
- `sanitizeCategories(selected, live)` — trims, dedupes
  (selection order preserved), drops entries no longer in the
  live admin list, caps at 10. With no live list (nothing seeded
  / offline) the selection is kept, since the form is showing
  the labelled bundled fallback.
- `parseServicesStrict(text)` — "Name: price" per line; missing
  colon, empty name, non-numeric/zero/negative price and
  duplicate names each produce a line-numbered error. Saving is
  blocked while any error exists (previously such lines were
  silently dropped).

Drafts may be saved incomplete (only malformed input — bad
service lines, non-numeric numbers, a too-short name — blocks a
draft save). Submission requires the missing list to be empty.

## Workflow

```
            save draft            submit (complete + email verified)
  (none) ───────────────► draft ─────────────────────► under_review
                            ▲                               │     │
                            │ reopen (self)          approve│     │reject + reason
                         rejected ◄─────────────────────────┘     ▼
                            │                                  approved
                            └──── resubmit (complete + email) ──► under_review
  approved ──admin suspend──► suspended ──admin reinstate──► approved
```

- **Draft** — not discoverable, not eligible
  (`workerVisibleToCustomers` requires `approved` + available).
- **Submit** — client gate: completeness itemised + Firebase
  `emailVerified == true` (the user record is reloaded first, so
  verifying in another tab is picked up). E-mail is the only
  verification channel; the old phone-or-e-mail check and the
  `users/{uid}` phone-flag fallback are removed. Rules enforce
  the same transition server-side (below).
- **Admin review** — existing approvals-module queue; approve /
  reject-with-reason and their field whitelists are unchanged.
  Approval records `approvedBy`/`approvedAt` and the fee-override
  fields exactly as before; the registration-fee flow is
  untouched and still never blocks approval.
- **Rejected** — the admin's `rejectReason` is shown on the edit
  screen; the professional fixes the profile and resubmits
  (`rejected → under_review`) or reopens as draft. History is
  preserved on the document (the reason stays until a later
  decision overwrites it; the worker cannot edit it — rules list
  it as admin-only/unchanged for self-writes).
- **Suspended** — admin-only transition from `approved`;
  immediately ineligible for discovery/notification, edit screen
  shows a suspended notice and offers no resubmit. Reinstatement
  restores `approved` (availability stays off until the worker
  switches it back on, as before).
- An approved professional editing categories/services saves
  without re-review (pre-existing behaviour for `mainTrade`,
  kept); category changes take effect for eligibility at once.

## Firestore rules changes (`workers/{uid}`)

- New `workerCategoriesOk(d)` helper: if `categories` is present
  it must be a list of 1–10 entries; if `mainTrade` is present it
  must be a string. Applied to worker create and to all three
  self-update paths (profile edit, submit/reopen, fee-pending).
  Admin paths keep their existing affected-keys whitelists, so
  categories cannot change during approval/suspension.
- Self-submit transition (`draft|rejected → under_review`) now
  additionally requires `contactVerified()` (e-mail-verified
  token, Phase 2) and a stored `categories` list with ≥ 1 entry.
  Reopening `rejected → draft` does not require either.
- Self-approval remains impossible: workers can only move
  `draft|rejected → under_review` or `rejected → draft`; status,
  ratings, verified badge, fee state, `rejectReason` and approval
  fields stay admin-only/unchanged for self-writes, exactly as
  before.
- Known limit: rules cannot check each selected category against
  the live `categories` collection without a document read per
  entry, so live-list membership is enforced by the client
  sanitizer; rules enforce shape and bounds. Full completeness
  (bio length, services, radius…) is likewise client-gated;
  rules enforce the e-mail + category core of FR-VERIF-003.
- The pre-existing admin fee-verification path can still move a
  `draft|rejected` profile to `under_review` when a fee payment
  is verified; that is an admin action, not a self-submit, and
  is unchanged.

## Reused vs new

Reused: `categoriesProvider` (live, active-only, admin-ordered),
worker edit/dashboard/requests screens and layout, admin
approval/rejection/suspension, fee flow, availability toggle,
photo sync, `workerVisibleToCustomers`, request notification
computation.

New: `lib/features/worker/profile_completeness.dart`;
`workerOffersCategory` in `journey_logic.dart`; multi-select
chips + completeness/reject/suspended cards in
`WorkerProfileEditScreen` (now a Riverpod `Consumer`);
`workerCategoriesOk` + submit gate in `firestore.rules`;
`test/phase3_profiles_test.dart`; this document.

## Tests

`test/phase3_profiles_test.dart` covers, without Firebase:
category sanitizing (dedupe/order/live-filter/cap), strict
service parsing (valid, each invalid shape, duplicates),
itemised completeness incl. boundary values, multi-category and
legacy-`mainTrade` eligibility (incl. suspended/unapproved
exclusion), rules/client source guards (category bounds,
e-mail-only submit gate, no phone gate or hardcoded dropdown
left in the screen), and widget tests with an overridden
`categoriesProvider` (live chips incl. an admin-created
category, two-chip selection clearing the category gap, labelled
starter fallback when the live list is empty).

Run on the owner's machine (no Flutter toolchain in the VM):
`flutter analyze` and `flutter test test/phase3_profiles_test.dart`,
then the full suite. Golden files were not regenerated.

## Spark constraints and deferred items

Everything here is client + rules only: no Cloud Functions, no
Storage, no paid services. Deferred by pilot scope, unchanged:
CNIC submission/privacy (FR-VERIF-001/002), portfolio media
(FR-PROF-004), per-day working hours (FR-PROF-005), exact
base-location privacy hardening (approved worker documents are
still publicly readable — keep private data off them), admin
second factor for the review queue, and affected-professional
notification on category deactivation (FR-CAT-002).
