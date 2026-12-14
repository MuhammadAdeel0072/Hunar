# Phase 7 — Wallet & Commission Management

## Mapping
- FR-WALLET-001/002: wallet screen (`/worker/wallet`) available/reserved/total, append-only ledger.
- FR-WALLET-003/004/005: bank-transfer request (deterministic reference doc), admin queue (`/admin/wallet`), approve credits once in transaction, reject requires reason. Proof upload deferred (Spark private storage).
- FR-WALLET-006: insufficient available balance blocks booking acceptance with top-up guidance.
- FR-SAFEPAY-001..006: BLOCKED/FAIL-CLOSED on Spark. Request records `pending_verification` only; no checkout credit, no client/redirect trust, no secrets. Trusted webhook verification requires approved server infrastructure (Blaze/Functions or equivalent) — owner decision.
- FR-COMM-001/002: `settings/system.commissionBps` default 500 (5%), admin System settings, prospective, half-up integer paisa.
- FR-COMM-003/005/006: reserve on acceptance, deduct on completion (+earnings record), release on cancel/decline, all in booking transaction with deterministic ledger IDs.
- FR-DISP-004: dispute does not reverse deducted commission.
- Payouts/withdrawals deferred (unapproved provider/policy).

## Security / Spark limitation
Customers pay professionals directly; Hunar never holds service payments. Rules: owner/admin read, non-negative balances, owner total cannot increase, ledger append-only, funding create pending only, admin-only bank decision, Safepay cannot reach approved/credit. Client transactions are NOT a trusted server: a malicious client could attempt constrained balance manipulation; production financial processing requires server-side verification. This residual risk is documented, not claimed solved.

## Tests
Phase 7 unit/rules-guard tests plus Phase 5/6 regression; full suite and analyze results in delivery report.
