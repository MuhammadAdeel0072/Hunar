# Phase 8 — Service Completion, Disputes & Reviews

Branch `fix/hunar-lib-test-stabilization`, Spark only, no rules published by Muse.

## Mapping
- FR-DISP-001/002 completion + acknowledgement: Phase 6 reused (professional-only, immediate COMPLETED, no auto-completion).
- FR-DISP-003 dispute in 12h: customer creates deterministic `disputes/dispute_{bookingId}` + booking `disputed` in one batch; reason required ≤1000; rules re-check ownership, worker match, server-time window. Evidence upload deferred (Spark private storage).
- FR-DISP-004 commission frozen: dispute records `commissionState: deducted_frozen`; no balance/ledger change.
- FR-DISP-005/006 + FR-ADMIN-007 admin queue `/admin/disputes` (bookings module): detail, decision outcome (`customer_upheld`/`professional_upheld`/`no_action`), required reason, `decidedBy`/`decidedAt`, immutable `history/decision` audit entry. **No refund, wallet reversal, or commission adjustment is performed — taxonomy/financial consequences (OD-DISP-04/OD-COMM-01) require owner approval.**
- FR-DISP-007 late dispute: refused by client logic + rules; no case created.
- FR-REV-001/002/006 reviews: deterministic `reviews/review_{bookingId}`, own completed unreviewed booking only, worker must match booking, rating 1–5, text ≤500, server timestamp; rules enforce all; author cannot edit (only moderation hide/unhide).
- FR-REV-003 display: existing profile reviews list/aggregate reused; hidden excluded.
- FR-REV-004 professional response: deferred (OD-REV-03 undecided).
- FR-REV-005 moderation: existing admin hide/unhide reused.

## Security
Deny-by-default preserved; dispute decision fields admin-only; history append-only; clients cannot write decision/refund fields. Rules prepared for owner manual publication, not deployed; not emulator-tested.

## Tests
Phase 8 + Phase 2–7/auth regression and full suite/analyze results in final report.
