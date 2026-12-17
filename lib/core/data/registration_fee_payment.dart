import 'package:cloud_firestore/cloud_firestore.dart';

import 'journey_logic.dart' show notificationDocShape;
import 'registration_fee.dart';
import 'wallet_logic.dart';

/// Result of Pay through wallet. [balanceAfterPaisa] is set on paid.
class RegistrationFeePaymentResult {
  const RegistrationFeePaymentResult(this.outcome,
      {this.feePaisa = 0, this.balanceAfterPaisa});
  final String outcome; // paid | already-paid | insufficient
  final int feePaisa;
  final int? balanceAfterPaisa;
  bool get paid => outcome == 'paid';
}

/// Deducts the one-time registration fee directly from the worker's
/// existing wallet balance (Rs.3000 -> Rs.2500 for a Rs.500 fee),
/// marks the fee Paid and writes the worker's own notification in
/// the same transaction. No top-up request and no Admin approval or
/// Admin notification: the balance was already Admin-approved when
/// it was topped up. Deterministic ledger/notification ids make a
/// double deduction impossible.
Future<RegistrationFeePaymentResult> payRegistrationFeeThroughWallet(
    FirebaseFirestore db, String uid) async {
  return db.runTransaction<RegistrationFeePaymentResult>((tx) async {
    final workerRef = db.collection('workers').doc(uid);
    final walletRef = db.collection('wallets').doc(uid);
    final ledgerRef =
        db.collection('walletTransactions').doc(registrationFeeLedgerId(uid));
    final notifRef = db.collection('notifications').doc('regfee_paid_$uid');
    final worker = (await tx.get(workerRef)).data() ?? {};
    final wallet = await tx.get(walletRef);
    final settings =
        (await tx.get(db.collection('settings').doc('fees'))).data();
    final alreadyCharged = (await tx.get(ledgerRef)).exists;
    final feePaisa = registrationFeePaisa(settings);
    final b = WalletBalances.from(wallet.data());
    if ('${worker['feeStatus'] ?? 'unpaid'}' == 'verified' ||
        worker['feeRequired'] == false) {
      return RegistrationFeePaymentResult('already-paid', feePaisa: feePaisa);
    }
    if (!canPayRegistrationFee(worker,
        feePaisa: feePaisa,
        availablePaisa: b.availablePaisa,
        alreadyCharged: alreadyCharged)) {
      return RegistrationFeePaymentResult('insufficient', feePaisa: feePaisa);
    }
    final after = availableAfterManualRegistrationFee(
        availablePaisa: b.availablePaisa,
        feePaisa: feePaisa,
        alreadyCharged: alreadyCharged);
    if (!alreadyCharged) {
      tx.set(walletRef, {
        'workerId': uid,
        'availablePaisa': after,
        'reservedPaisa': b.reservedPaisa,
        'currency': 'PKR',
        'lastOp': 'registration_fee',
        'lastOpRef': 'registration_fee',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.set(ledgerRef, {
        'workerId': uid,
        'type': 'registration_fee',
        'amountPaisa': feePaisa,
        'currency': 'PKR',
        'status': 'completed',
        'reference': 'registration_fee',
        'actorId': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    tx.update(workerRef, {
      'feeStatus': 'verified',
      'feeVerifiedRef': 'wallet',
      'feePaidAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    tx.set(
        notifRef,
        notificationDocShape(
          userId: uid,
          senderId: uid,
          type: 'registration_fee_paid',
          title: 'Registration fee paid',
          body:
              'Rs. ${feePaisa ~/ 100} registration fee was deducted from your wallet. '
              'Your wallet balance is now Rs. ${(after / 100).toStringAsFixed(2)}.',
          createdAt: FieldValue.serverTimestamp(),
        ));
    return RegistrationFeePaymentResult('paid',
        feePaisa: feePaisa, balanceAfterPaisa: after);
  });
}

/// Worker-facing message for a payment result.
String registrationFeePaymentMessage(RegistrationFeePaymentResult r) =>
    switch (r.outcome) {
      'paid' =>
        'Registration fee paid: Rs. ${r.feePaisa ~/ 100} deducted from your wallet. '
            'Balance: Rs. ${((r.balanceAfterPaisa ?? 0) / 100).toStringAsFixed(2)}.',
      'already-paid' => 'Registration fee is already paid.',
      _ =>
        'Wallet balance is not enough for the Rs. ${r.feePaisa ~/ 100} fee. Top up first, then pay.',
    };
