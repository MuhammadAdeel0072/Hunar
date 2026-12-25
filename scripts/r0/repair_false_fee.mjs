#!/usr/bin/env node
// Corrects a registration fee that was marked paid without a payment, for
// reviewed records only (docs/R0_IMPLEMENTATION_PLAN.md, Task 9). See README.md.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { functionsRequire, openProject, parseArgs } from './lib.mjs';

const { FieldValue } = functionsRequire('firebase-admin/firestore');

/**
 * Handles each entry the owner set to `repair: true`. Writes only with
 * apply. Never touches a wallet and never creates a debt.
 */
export async function repair(db, entries, { operator, apply = false } = {}) {
  if (apply && !operator) throw new Error('Name who runs this with --operator <admin uid>.');
  const results = [];
  for (const { uid } of entries.filter((e) => e.repair === true)) {
    const entry = entries.find((e) => e.uid === uid);
    const result = await db.runTransaction(async (tx) => {
      const ref = db.collection('workers').doc(uid);
      const worker = await tx.get(ref);
      const ledger = await tx.get(db.collection('walletTransactions').doc(`regfee_${uid}`));
      const payments = await tx.get(db.collection('feePayments').where('workerId', '==', uid));
      if (!worker.exists) return 'skipped: profile not found';
      if (worker.get('feeStatus') !== 'verified') return 'skipped: not marked paid';
      if (worker.updateTime.toDate().toISOString() !== entry.updateTime) return 'skipped: changed since the report';
      if (ledger.exists || payments.docs.some((p) => p.get('status') === 'verified')) {
        return 'skipped: a payment exists';
      }
      if (!apply) return 'would repair';
      tx.update(ref, {
        feeStatus: 'unpaid', feeVerifiedRef: FieldValue.delete(), updatedAt: FieldValue.serverTimestamp(),
      });
      tx.create(db.collection('auditLog').doc(`repair_false_fee_${uid}`), {
        action: 'repair_false_fee', actorId: operator, workerId: uid, amountPaisa: 0,
        reference: uid, previousFeeVerifiedRef: worker.get('feeVerifiedRef') ?? null,
        createdAt: FieldValue.serverTimestamp(),
      });
      return 'repaired';
    });
    results.push({ uid, result });
  }
  return results;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  if (typeof args.list !== 'string') throw new Error('Name the reviewed report with --list <path>.');
  const reviewed = JSON.parse(readFileSync(args.list, 'utf8'));
  if (reviewed.project !== args.project) throw new Error(`This report is for ${reviewed.project}.`);
  const results = await repair(openProject(args), reviewed.feeMarkedPaidWithoutPayment,
    { operator: args.operator, apply: args.apply === true });
  for (const r of results) console.log(`${r.uid}: ${r.result}`);
  console.log(args.apply === true ? 'Done.' : `Dry run: ${results.length} checked, nothing changed. Add --apply to write.`);
}
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  main().catch((e) => { console.error(e.message); process.exitCode = 1; });
}
