#!/usr/bin/env node
// Read-only data check (docs/R0_IMPLEMENTATION_PLAN.md, Task 9). See README.md.
import { writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { all, openProject, parseArgs } from './lib.mjs';

/** What each ledger type does to [available, reserved]. */
const EFFECT = {
  commission_reserve: [-1, 1],
  commission_release: [1, -1],
  commission_deduction: [0, -1],
  earnings_record: [0, 0],
  bank_topup: [1, 0],
  registration_fee: [-1, 0],
};
const ENDED = ['completed', 'cancelled', 'declined', 'disputed'];

export async function report(db) {
  const balance = new Map();
  const settled = new Map(); // bookingId -> set of ledger types
  const feeEntries = new Set();
  const unknownLedgerTypes = {};
  for await (const d of all(db, 'walletTransactions', ['workerId', 'type', 'amountPaisa', 'bookingId'])) {
    const { workerId, type, amountPaisa, bookingId } = d.data();
    if (d.id.startsWith('regfee_')) feeEntries.add(d.id.slice(7));
    if (bookingId) settled.set(bookingId, (settled.get(bookingId) ?? new Set()).add(type));
    const effect = EFFECT[type];
    if (!effect) { unknownLedgerTypes[type] = (unknownLedgerTypes[type] ?? 0) + 1; continue; }
    const b = balance.get(workerId) ?? [0, 0];
    balance.set(workerId, [b[0] + effect[0] * amountPaisa, b[1] + effect[1] * amountPaisa]);
  }

  const paidFee = new Set();
  for await (const d of all(db, 'feePayments', ['workerId', 'status'])) {
    if (d.get('status') === 'verified') paidFee.add(d.get('workerId'));
  }

  const feeMarkedPaidWithoutPayment = [];
  const approvedTrades = [];
  for await (const d of all(db, 'workers', ['status', 'feeStatus', 'feeVerifiedRef', 'mainTrade', 'categories'])) {
    const w = d.data();
    if (w.feeStatus === 'verified' && !feeEntries.has(d.id) && !paidFee.has(d.id)) {
      feeMarkedPaidWithoutPayment.push({
        uid: d.id, feeVerifiedRef: w.feeVerifiedRef ?? null,
        updateTime: d.updateTime.toDate().toISOString(), repair: false,
      });
    }
    if (w.status === 'approved') {
      const others = (w.categories ?? []).filter((c) => c !== w.mainTrade);
      approvedTrades.push({ uid: d.id, mainTrade: w.mainTrade ?? null, otherTrades: others });
    }
  }

  const walletsNotMatchingLedger = [];
  for await (const d of all(db, 'wallets', ['availablePaisa', 'reservedPaisa'])) {
    const ledger = balance.get(d.id) ?? [0, 0];
    balance.delete(d.id);
    const wallet = [d.get('availablePaisa') ?? 0, d.get('reservedPaisa') ?? 0];
    if (wallet[0] !== ledger[0] || wallet[1] !== ledger[1]) {
      walletsNotMatchingLedger.push({ uid: d.id, wallet, ledger });
    }
  }
  for (const [uid, ledger] of balance) {
    if (ledger[0] || ledger[1]) walletsNotMatchingLedger.push({ uid, wallet: null, ledger });
  }

  const bookingsNotMatchingLedger = [];
  const bookingStatus = new Map();
  for await (const d of all(db, 'bookings', ['status', 'commissionState'])) {
    const { status, commissionState = 'none' } = d.data();
    bookingStatus.set(d.id, status);
    const types = settled.get(d.id) ?? new Set();
    const expected = types.has('commission_deduction') ? ['deducted', 'deducted_frozen']
      : types.has('commission_release') ? ['released']
        : types.has('commission_reserve') ? ['reserved'] : ['pending', 'none'];
    if (!expected.includes(commissionState)
        || (types.has('commission_deduction') && types.has('commission_release'))) {
      bookingsNotMatchingLedger.push({ bookingId: d.id, status, commissionState, ledger: [...types].sort() });
    }
  }

  let requestsStillBookedAfterBookingEnded = 0;
  for await (const d of all(db, 'requests', ['status', 'bookingId'])) {
    if (d.get('status') === 'booked'
        && ENDED.includes(bookingStatus.get(d.get('bookingId') ?? `booking_${d.id}`))) {
      requestsStillBookedAfterBookingEnded++;
    }
  }

  return {
    createdAt: new Date().toISOString(),
    feeMarkedPaidWithoutPayment, approvedTrades, walletsNotMatchingLedger,
    bookingsNotMatchingLedger, requestsStillBookedAfterBookingEnded, unknownLedgerTypes,
  };
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (typeof args.out !== 'string') throw new Error('Name a file outside the repository with --out <path>.');
  const out = resolve(args.out);
  if (out.startsWith(fileURLToPath(new URL('../../', import.meta.url)))) {
    throw new Error('Save the report outside the repository: it lists account IDs.');
  }
  const r = { project: args.project, ...await report(openProject(args)) };
  writeFileSync(out, `${JSON.stringify(r, null, 2)}\n`, { flag: 'wx' });
  for (const [k, v] of Object.entries(r)) {
    if (Array.isArray(v)) console.log(`${k}: ${v.length}`);
    else if (typeof v === 'number') console.log(`${k}: ${v}`);
  }
  console.log(`Saved to ${out}`);
}
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  main().catch((e) => { console.error(e.message); process.exitCode = 1; });
}
