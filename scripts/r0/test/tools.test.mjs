import { test, beforeEach } from 'node:test';
import assert from 'node:assert/strict';
import { openProject } from '../lib.mjs';
import { report } from '../report_baseline.mjs';
import { repair } from '../repair_false_fee.mjs';

const project = 'demo-hunar-r0-tools';
const db = openProject({ project });
const put = async (docs) => { for (const [p, d] of Object.entries(docs)) await db.doc(p).set(d); };
const entry = (type, amountPaisa, rest = {}) => ({ workerId: 'good', type, amountPaisa, ...rest });

beforeEach(async () => {
  await fetch(`http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${project}/databases/(default)/documents`, { method: 'DELETE' });
  await put({
    // Marked paid by a top-up: the defect.
    'workers/wrong': { displayName: 'Private Name', status: 'approved', feeStatus: 'verified', feeVerifiedRef: 'wrong_t1', mainTrade: 'Plumber', categories: ['Plumber', 'Painter'] },
    // Really paid, from the wallet and by a verified payment.
    'workers/good': { status: 'approved', feeStatus: 'verified', mainTrade: 'Electrician', categories: ['Electrician'] },
    'workers/transfer': { status: 'draft', feeStatus: 'verified' },
    'workers/unpaid': { status: 'approved', feeStatus: 'unpaid' },
    'feePayments/p1': { workerId: 'transfer', status: 'verified' },
    'walletTransactions/good_t1_credit': entry('bank_topup', 100000),
    'walletTransactions/regfee_good': entry('registration_fee', 50000),
    'walletTransactions/b1_commission_reserve': entry('commission_reserve', 5000, { bookingId: 'b1' }),
    'walletTransactions/b1_commission_deduction': entry('commission_deduction', 5000, { bookingId: 'b1' }),
    'walletTransactions/b1_earnings_record': entry('earnings_record', 100000, { bookingId: 'b1' }),
    'walletTransactions/b2_commission_reserve': entry('commission_reserve', 2000, { bookingId: 'b2' }),
    'wallets/good': { availablePaisa: 43000, reservedPaisa: 2000 },
    'wallets/wrong': { availablePaisa: 700, reservedPaisa: 0 },
    'bookings/b1': { status: 'completed', commissionState: 'deducted' },
    'bookings/b2': { status: 'cancelled', commissionState: 'released' },
    'requests/r1': { status: 'booked', bookingId: 'b1' },
    'requests/r2': { status: 'open' },
  });
});

test('report finds each problem and nothing else', async () => {
  const r = await report(db);
  assert.deepEqual(r.feeMarkedPaidWithoutPayment.map((e) => [e.uid, e.feeVerifiedRef, e.repair]), [['wrong', 'wrong_t1', false]]);
  assert.deepEqual(r.approvedTrades.find((e) => e.uid === 'wrong').otherTrades, ['Painter']);
  assert.deepEqual(r.walletsNotMatchingLedger, [{ uid: 'wrong', wallet: [700, 0], ledger: [0, 0] }]);
  assert.deepEqual(r.bookingsNotMatchingLedger.map((e) => e.bookingId), ['b2']);
  assert.equal(r.requestsStillBookedAfterBookingEnded, 1);
  assert.ok(!JSON.stringify(r).includes('Private Name'));
});

test('repair: dry run writes nothing, apply corrects once, a second run changes nothing', async () => {
  const [found] = (await report(db)).feeMarkedPaidWithoutPayment;
  const list = [{ ...found, repair: true }];
  assert.deepEqual(await repair(db, [found], { operator: 'a1', apply: true }), []);
  assert.equal((await repair(db, list))[0].result, 'would repair');
  assert.equal((await db.doc('workers/wrong').get()).get('feeStatus'), 'verified');
  await assert.rejects(repair(db, list, { apply: true }), /operator/);

  assert.equal((await repair(db, list, { operator: 'a1', apply: true }))[0].result, 'repaired');
  const after = (await db.doc('workers/wrong').get()).data();
  assert.equal(after.feeStatus, 'unpaid');
  assert.ok(!('feeVerifiedRef' in after));
  assert.equal((await db.doc('wallets/wrong').get()).get('availablePaisa'), 700);
  assert.equal((await db.doc('auditLog/repair_false_fee_wrong').get()).get('previousFeeVerifiedRef'), 'wrong_t1');

  assert.match((await repair(db, list, { operator: 'a1', apply: true }))[0].result, /^skipped/);
  assert.equal((await db.collection('auditLog').get()).size, 1);
});

test('repair skips a record that changed or was paid after the report', async () => {
  const [found] = (await report(db)).feeMarkedPaidWithoutPayment;
  const list = [{ ...found, repair: true }];
  await put({ 'walletTransactions/regfee_wrong': { workerId: 'wrong', type: 'registration_fee', amountPaisa: 50000 } });
  assert.equal((await repair(db, list, { operator: 'a1', apply: true }))[0].result, 'skipped: a payment exists');
  await db.doc('walletTransactions/regfee_wrong').delete();
  await db.doc('workers/wrong').update({ mainTrade: 'Painter' });
  assert.equal((await repair(db, list, { operator: 'a1', apply: true }))[0].result, 'skipped: changed since the report');
});

test('a live project is refused without --live and never mixed with the emulator', () => {
  assert.throws(() => openProject({ project: 'some-live-project', live: true }), /demo-/);
  const host = process.env.FIRESTORE_EMULATOR_HOST;
  delete process.env.FIRESTORE_EMULATOR_HOST;
  try {
    assert.throws(() => openProject({ project: 'some-live-project' }), /approve/);
    assert.throws(() => openProject({ project }), /FIRESTORE_EMULATOR_HOST/);
  } finally { process.env.FIRESTORE_EMULATOR_HOST = host; }
});
