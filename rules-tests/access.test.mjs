// Who may read, quote and post: allow and deny cases against the real rules.
import { test } from 'node:test';
import {
  doc, getDoc, setDoc, updateDoc, serverTimestamp, Timestamp,
} from 'firebase/firestore';
import {
  useRules, assertSucceeds, assertFails, superAdmin, paymentsAdmin,
  bookingsAdmin, audited, wallet, hoursFromNow, newRequest, postRequest,
} from './helpers.mjs';

const { as, anonymous, unverified, put } = useRules('access');

const request = (rest = {}) => ({
  customerId: 'c1', category: 'Electrician', subService: 'Fan',
  description: 'The fan does not turn', proposedPrice: 1000, status: 'open',
  notifiedWorkerIds: ['w1'], notifiedCount: 1, offerCount: 0,
  expiresAt: hoursFromNow(24), createdAt: Timestamp.now(), ...rest,
});
const quote = (rest = {}) => ({
  requestId: 'r1', workerId: 'w1', workerName: 'Worker', category: 'Electrician',
  price: 900, etaMinutes: 30, message: '', status: 'pending',
  createdAt: serverTimestamp(), ...rest,
});
const worker = (rest = {}) => ({
  status: 'approved', mainTrade: 'Electrician', categories: ['Electrician'], ...rest,
});
const sendQuote = (db, q = quote()) =>
  setDoc(doc(db, `offers/${q.requestId}_${q.workerId}`), q);

test('wallets are read only by their owner and payments staff', async () => {
  await put({ 'wallets/w1': wallet('w1', 1000) });
  await assertSucceeds(getDoc(doc(as('w1'), 'wallets/w1')));
  await assertSucceeds(getDoc(doc(as('p1', paymentsAdmin), 'wallets/w1')));
  await assertFails(getDoc(doc(as('w2'), 'wallets/w1')));
  await assertFails(getDoc(doc(as('b1', bookingsAdmin), 'wallets/w1')));
  await assertFails(getDoc(doc(anonymous(), 'wallets/w1')));
});

test('a quotation is hidden from other professionals', async () => {
  await put({ 'requests/r1': request(), 'offers/r1_w1': quote({ createdAt: Timestamp.now() }) });
  await assertSucceeds(getDoc(doc(as('w1'), 'offers/r1_w1')));
  await assertSucceeds(getDoc(doc(as('c1'), 'offers/r1_w1')));
  await assertFails(getDoc(doc(as('w2'), 'offers/r1_w1')));
});

test('a support ticket is read only by its owner and support staff', async () => {
  await put({ 'supportTickets/t1': { userId: 'c1', status: 'open', message: 'Help' } });
  await assertSucceeds(getDoc(doc(as('c1'), 'supportTickets/t1')));
  await assertSucceeds(getDoc(doc(as('s1', superAdmin), 'supportTickets/t1')));
  await assertFails(getDoc(doc(as('c2'), 'supportTickets/t1')));
});

test('quote: an approved, notified professional may quote', async () => {
  await put({ 'requests/r1': request(), 'workers/w1': worker() });
  await assertSucceeds(sendQuote(as('w1')));
});

test('quote: refused after the request expires', async () => {
  await put({ 'requests/r1': request({ expiresAt: hoursFromNow(-1) }), 'workers/w1': worker() });
  await assertFails(sendQuote(as('w1')));
});

test('quote: refused on the professional\'s own request', async () => {
  await put({ 'requests/r1': request({ customerId: 'w1' }), 'workers/w1': worker() });
  await assertFails(sendQuote(as('w1')));
});

test('quote: refused while suspended or not approved', async () => {
  await put({
    'requests/r1': request(), 'workers/w1': worker(),
    'users/w1': { name: 'Worker', status: 'suspended' },
  });
  await assertFails(sendQuote(as('w1')));
  await put({ 'users/w1': { name: 'Worker', status: 'active' } });
  for (const status of ['draft', 'under_review', 'rejected', 'suspended']) {
    await put({ 'workers/w1': worker({ status }) });
    await assertFails(sendQuote(as('w1')));
  }
});

test('request: a verified customer may post, others may not', async () => {
  await assertSucceeds(postRequest(as('c1'), newRequest(), undefined, 'r1'));
  await assertFails(postRequest(unverified('c1'), newRequest(), undefined, 'r2'));
  await assertFails(postRequest(anonymous(), newRequest(), undefined, 'r3'));
});

test('suspension stops the next action', async () => {
  const db = as('c1');
  await put({ 'users/c1': { name: 'Customer', status: 'active' } });
  await assertSucceeds(postRequest(db, newRequest(), undefined, 'r1'));
  await put({ 'users/c1': { name: 'Customer', status: 'suspended' } });
  await assertFails(postRequest(db, newRequest(), undefined, 'r2'));
});

test('maintenance stops new requests and quotations; staff keep access', async () => {
  await put({
    'settings/system': { maintenanceMode: true },
    'requests/r1': request(), 'workers/w1': worker(),
  });
  await assertFails(postRequest(as('c1'), newRequest(), undefined, 'r2'));
  await assertFails(sendQuote(as('w1')));
  await assertSucceeds(getDoc(doc(as('b1', bookingsAdmin), 'requests/r1')));
});

test('categories: only staff with the module may switch one off', async () => {
  await put({ 'categories/Electrician': { name: 'Electrician', active: true } });
  const off = (uid, claims) => audited(as(uid, claims), 'categories/Electrician',
    { active: false }, { action: 'category_toggle', actor: uid });
  await assertFails(off('c1'));
  await assertFails(off('p1', paymentsAdmin));
  await assertSucceeds(off('k1', { adminRole: 'operations', adminModules: ['categories'] }));
});

test('top-up request: pending only, and a duplicate reference is refused', async () => {
  const send = (over = {}) => setDoc(doc(as('w1'), 'walletFundingRequests/w1_trx-1'), {
    workerId: 'w1', method: 'bank_transfer', amountPaisa: 20000, currency: 'PKR',
    reference: 'TRX-1', senderName: 'Worker', status: 'pending',
    createdAt: serverTimestamp(), ...over,
  });
  await assertFails(send({ status: 'approved' }));
  await assertSucceeds(send());
  await assertFails(send());
});
