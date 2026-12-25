# Hunar: SRS Changelog

**From version 1.1 (approved 14 December 2026) to version 2.0 (draft, not approved). 25 December 2026.**

Version 1.1, `docs/SRS_HUNAR_CURRENT.md`, is unchanged and stays in force until the owner approves version 2.0.

## 1. Overview

| | Version 1.1 | Version 2.0 draft |
|---|---:|---:|
| Functional requirements | 147 | 167 |
| Business rules | 28 | 43 |
| Non-functional requirements | 47 | 63 |
| Use cases | 14 | 23 |
| Numbered open decisions | 20 | 30 |

- **No version 1.1 functional requirement was removed.** All 147 are mapped in SRS Section 20.2. Several related items were combined.
- 55 requirements have no version 1.1 source.
- 10 requirements are marked "Proposed". They fill gaps in a workflow and need specific approval (Section 6 below).

## 2. Confirmed decisions and where they appear

| Decision | Main requirements and rules |
|---|---|
| Manual and guided requests with one shared workflow | FR-CUS-008 to 012, 015, 016; FR-ADM-013, 014; BR-029 |
| Firebase: free plan in development, paid plan in production | SRS Section 14.3; OD-12 resolved |
| Location privacy | FR-SYS-009, 010; FR-PRO-013, 021; BR-023; SRS Section 15.1 |
| Configurable registration fee | FR-ADM-018, 019; FR-PRO-032; FR-SYS-028, 029; BR-041 |
| Dispute outcomes | FR-CUS-036, 037; FR-PRO-028; FR-ADM-024 to 027; BR-038; SRS Section 12.3 |
| Proof for every job | FR-CUS-027 to 031; FR-PRO-023 to 026; FR-SYS-025 to 027; BR-032 to 034 |
| Verification by trade | FR-PRO-008, 010; FR-ADM-005 to 009; BR-030 |
| Rule-based matching | FR-SYS-007, 008, 041; BR-042 |
| Recovery after a decline | FR-CUS-025; FR-SYS-014 to 016; BR-031 |

## 3. Business rules changed

Rules not listed here are unchanged.

| Rule | Change | Reason |
|---|---|---|
| BR-005 Eligible professionals | Amended: approval by trade | Verification by trade |
| BR-006 One winner at a time | Amended | Allows a new attempt after a decline |
| BR-007 Quotation visibility | Amended: narrower | Protects fair competition; matches the code |
| BR-009 One extension | Clarified | Needed because requests can reopen |
| BR-011 Selection then acceptance | Unchanged in meaning | Wording only |
| BR-015 One global commission | Unchanged; base restated from v1.1 FR-COMM-002 | Wording only; rate unchanged at 5% |
| BR-016 Commission lifecycle | Amended | Confirmed: no commission for a job that was not completed |
| BR-020 Confirmed completion | **Replaced.** v1.1 made completion immediate on the professional's action | Confirmed: customer confirms completion |
| BR-021 Dispute window | Amended: also allowed during the job; length unchanged | No-shows and incomplete work happen before completion |
| BR-022 Review eligibility | Amended | Prevents a dispute from blocking a review for ever |
| BR-023 Location privacy | Strengthened by confirmed decision | Confirmed location decision |
| BR-025 Administrator authority | Amended: see OD-27 | Recorded code decision conflicts with v1.1 |
| BR-026 Suspension effect | Clarified; trade-level suspension added | Trade-level control |

New rules: BR-029 to BR-043.

## 4. Other changes

- **Statuses:** "Completion submitted" added to bookings; "Needs review", "Action needed", "Completed" and "Disputed" added to requests. "Disputed" is no longer a final state.
- **Pilot limits lifted for production:** the ban on a paid Firebase plan, and the text-only limit on photos and evidence, are superseded by the confirmed decisions.
- **Non-functional requirements:** all 47 keep their numbers, most now with a measurable target. New groups cover financial integrity, notifications, logging, errors and localisation.
- **Identifiers:** functional requirements now use four groups (CUS, PRO, ADM, SYS). Old module identifiers are retired but remain traceable.
- **Deferred:** Safepay top-up (P2) and live tracking (P3).

## 5. Open decisions

| State | Decisions |
|---|---|
| Open | OD-01, OD-09, OD-10, OD-15, OD-16, OD-19 |
| Partly resolved | OD-02, OD-03, OD-04, OD-05, OD-06, OD-14, OD-17, OD-18 |
| Proposed | OD-07, OD-13 |
| Deferred | OD-08, OD-11, OD-20 |
| Resolved | OD-12, OD-DISP-04 |
| New | OD-21, OD-22, OD-23, OD-24, OD-25, OD-26, OD-27, OD-28, OD-29, OD-30 |
| Carried | OD-COMM-01, OD-DISP-01, OD-NOTIF-02, OD-REV-01, OD-REV-03, OD-REV-04 |

**The commission rate has not changed.** It stays at 5% unless the owner decides otherwise (OD-22). No registration fee amount has been approved.

## 6. Proposed requirements needing specific approval

| ID | Requirement | Priority |
|---|---|---|
| FR-CUS-017 | Optional budget and price guidance | P0 |
| FR-CUS-024 | Withdraw a selection | P0 |
| FR-CUS-030 | Report work finished | P1 |
| FR-PRO-016 | Quote for inspection first | P0 |
| FR-PRO-037 | Business tools | P3 |
| FR-ADM-009 | Verification expiry and re-check | P1 |
| FR-ADM-015 | Unanswered request queue | P0 |
| FR-ADM-039 | Stalled booking queue | P0 |
| FR-SYS-034 | Share contact details after confirmation | P0 |
| FR-SYS-035 | Post-job conversation | P1 |

The values marked "Proposed" in SRS Section 12.5, the risk levels in Section 15.4 and the targets in Section 16 also need approval.

## 7. Requirements new since version 1.1

| ID | Requirement | Priority |
|---|---|---|
| FR-CUS-008 | Choose request method | P0 |
| FR-CUS-010 | Guided problem description | P0 |
| FR-CUS-011 | Suggested category with confirmation | P0 |
| FR-CUS-012 | "Not sure" requests | P0 |
| FR-CUS-015 | Voice note on a request | P1 |
| FR-CUS-016 | Speech-to-text assistance | P2 |
| FR-CUS-024 | Withdraw a selection | P0 |
| FR-CUS-027 | Confirm job start | P0 |
| FR-CUS-028 | Approve or reject additional charges | P0 |
| FR-CUS-030 | Report work finished | P1 |
| FR-CUS-031 | View the final invoice | P0 |
| FR-CUS-033 | Reschedule | P1 |
| FR-CUS-035 | Report a no-show | P0 |
| FR-CUS-037 | Track a dispute | P0 |
| FR-CUS-039 | Book again | P1 |
| FR-CUS-042 | Home maintenance record | P2 |
| FR-CUS-043 | Maintenance reminders | P2 |
| FR-CUS-044 | Property and landlord accounts | P3 |
| FR-PRO-008 | Submit trade evidence | P0 |
| FR-PRO-010 | Apply for an additional trade | P0 |
| FR-PRO-014 | Dismiss a request | P1 |
| FR-PRO-016 | Quote for inspection first | P0 |
| FR-PRO-023 | Start the job | P0 |
| FR-PRO-024 | Propose additional charges | P0 |
| FR-PRO-025 | Record parts and materials | P0 |
| FR-PRO-028 | Respond to a dispute | P0 |
| FR-PRO-032 | View and pay the registration fee | P0 |
| FR-PRO-036 | Professional dashboard | P0 |
| FR-PRO-037 | Business tools | P3 |
| FR-ADM-008 | Configure verification requirements | P1 |
| FR-ADM-009 | Verification expiry and re-check | P1 |
| FR-ADM-013 | Manage suggestion keywords | P1 |
| FR-ADM-014 | Triage "Not sure" requests | P0 |
| FR-ADM-015 | Unanswered request queue | P0 |
| FR-ADM-017 | Assist reassignment | P1 |
| FR-ADM-018 | Configure the registration fee | P0 |
| FR-ADM-019 | Fee history and individual waivers | P0 |
| FR-ADM-026 | Track the remedy | P0 |
| FR-ADM-027 | Record a financial adjustment | P0 |
| FR-ADM-031 | Manage notifications | P1 |
| FR-ADM-039 | Stalled booking queue | P0 |
| FR-SYS-005 | Prevent self-dealing | P0 |
| FR-SYS-008 | Rank matches | P1 |
| FR-SYS-016 | Reopen a request | P0 |
| FR-SYS-025 | Generate the invoice | P0 |
| FR-SYS-026 | Maintain the job record | P0 |
| FR-SYS-028 | Record fee terms per professional | P0 |
| FR-SYS-029 | Apply the mandatory fee gate | P0 |
| FR-SYS-034 | Share contact details after confirmation | P0 |
| FR-SYS-035 | Post-job conversation | P1 |
| FR-SYS-041 | Calculate reliability | P1 |
| FR-SYS-042 | Customer reassurance on warranty | P1 |
| FR-SYS-044 | Integrated customer payments | P2 |
| FR-SYS-046 | Maintenance plans | P3 |
| FR-SYS-047 | Urgent service | P3 |
