import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import 'journey_logic.dart' show notificationDocShape;
import 'registration_fee.dart';
import 'wallet_logic.dart';
import 'transactions.dart';

/// Result of Pay through wallet. [balanceAfterPaisa] is set on paid.
class RegistrationFeePaymentResult {
  const RegistrationFeePaymentResult(this.outcome,
      {this.feePaisa = 0, this.balanceAfterPaisa});
  final String outcome; // paid | already-paid | insufficient | disabled
  final int feePaisa;
  final int? balanceAfterPaisa;
  bool get paid => outcome == 'paid';
}

/// Deducts the one-time registration fee directly from the worker's
/// existing wallet balance (Rs.3000 -> Rs.2500 for a Rs.500 fee) and
/// marks the fee Paid. No top-up request and no Admin approval or
/// Admin notification: the balance was already Admin-approved when
/// it was topped up. Deterministic ledger id makes a double
/// deduction impossible.
///
/// The worker's own notification is written AFTER the money
/// transaction commits, best-effort: its `registration_fee_paid`
/// type needs the newest published rules, and bundling it into the
/// money transaction made the whole payment fail with
/// permission-denied whenever those rules were not published yet
/// (the wallet/ledger/Paid bindings predate the notification type).
Future<RegistrationFeePaymentResult> payRegistrationFeeThroughWallet(
    FirebaseFirestore db, String uid) async {
  final result =
      await db.runTransactionChecked<RegistrationFeePaymentResult>((tx) async {
    final workerRef = db.collection('workers').doc(uid);
    final walletRef = db.collection('wallets').doc(uid);
    final ledgerRef =
        db.collection('walletTransactions').doc(registrationFeeLedgerId(uid));
    final worker = (await tx.get(workerRef)).data() ?? {};
    final wallet = await tx.get(walletRef);
    final settings =
        (await tx.get(db.collection('settings').doc('fees'))).data();
    final alreadyCharged = (await tx.get(ledgerRef)).exists;
    if (!registrationFeeEnabled(settings)) {
      return const RegistrationFeePaymentResult('disabled');
    }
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
    return RegistrationFeePaymentResult('paid',
        feePaisa: feePaisa, balanceAfterPaisa: after);
  });
  if (result.paid) {
    // Best-effort only: a missing notification (e.g. the newest
    // rules are not published yet) must never undo or fail a fee
    // that has already been deducted and marked Paid.
    try {
      final notifRef = db.collection('notifications').doc('regfee_paid_$uid');
      if (!(await notifRef.get()).exists) {
        await notifRef.set(notificationDocShape(
          userId: uid,
          senderId: uid,
          type: 'registration_fee_paid',
          title: 'Registration fee paid',
          body:
              'Rs. ${result.feePaisa ~/ 100} registration fee was deducted from your wallet. '
              'Your wallet balance is now Rs. ${((result.balanceAfterPaisa ?? 0) / 100).toStringAsFixed(2)}.',
          createdAt: FieldValue.serverTimestamp(),
        ));
      }
    } catch (e) {
      debugPrint('registration fee notification skipped: $e');
    }
  }
  return result;
}

/// Clear worker-facing reason when paying throws, instead of a
/// bare "try again" that hides a rules/publish problem.
String registrationFeePaymentErrorMessage(Object e) {
  if (e is FirebaseException) {
    debugPrint('registration fee payment failed: ${e.code} ${e.message ?? ''}');
    return switch (e.code) {
      'permission-denied' =>
        'Payment was blocked by server rules (permission-denied). Publish the latest Firestore rules, then try again.',
      'unavailable' ||
      'deadline-exceeded' =>
        'Network problem (${e.code}). Check your connection and try again.',
      'unauthenticated' =>
        'Session expired (unauthenticated). Log in again, then pay.',
      _ => 'Could not pay registration fee (${e.code}). Try again.',
    };
  }
  debugPrint('registration fee payment failed: $e');
  return 'Could not pay registration fee. Try again.';
}

/// Worker-facing message for a payment result.
String registrationFeePaymentMessage(RegistrationFeePaymentResult r) =>
    switch (r.outcome) {
      'paid' =>
        'Registration fee paid: Rs. ${r.feePaisa ~/ 100} deducted from your wallet. '
            'Balance: Rs. ${((r.balanceAfterPaisa ?? 0) / 100).toStringAsFixed(2)}.',
      'already-paid' => 'Registration fee is already paid.',
      'disabled' => 'There is no registration fee to pay right now.',
      _ =>
        'Wallet balance is not enough for the Rs. ${r.feePaisa ~/ 100} fee. Top up first, then pay.',
    };
