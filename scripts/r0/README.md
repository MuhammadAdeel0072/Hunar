# R0 data tools

`report_baseline.mjs` only reads. `repair_false_fee.mjs` corrects professionals recorded as having paid the registration fee when no payment exists. Both need `npm ci` in `functions/` first.

**A run on the live project needs the owner's approval each time.** Without `--live`, both tools refuse any project that is not a `demo-` emulator project.

## Report

```
node scripts/r0/report_baseline.mjs --project <id> --live --out <file outside the repository>
```

It needs Google application default credentials with read access. It lists IDs only, never names or contact details:

| Field | Meaning |
|---|---|
| `feeMarkedPaidWithoutPayment` | Fee marked paid, but no fee entry and no verified payment |
| `approvedTrades` | Approved professionals, main trade and other trades |
| `walletsNotMatchingLedger` | `[available, reserved]` in paisa, stored and added up from the ledger |
| `bookingsNotMatchingLedger` | Commission state does not match the ledger |
| `requestsStillBookedAfterBookingEnded` | Count only; corrected in R1 |
| `unknownLedgerTypes` | Old entry types that the totals leave out |

## Repair

1. Review each entry in `feeMarkedPaidWithoutPayment`. Set `"repair": true` on the ones to correct.
2. Dry run: `node scripts/r0/repair_false_fee.mjs --project <id> --live --list <file>`
3. Write: add `--apply --operator <admin uid>`.

It sets the fee to unpaid and writes one audit entry. It never changes a wallet or creates a debt. It skips records that changed since the report, so a second run changes nothing. To undo a repair, restore `feeStatus` and `feeVerifiedRef` from the report.
