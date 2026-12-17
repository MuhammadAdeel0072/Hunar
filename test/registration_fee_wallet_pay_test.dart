import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/registration_fee.dart';

void main() {
  test('unpaid shown, paid after verified', () {
    expect(feeStatusInfo({'feeStatus': 'unpaid'}).label, 'Unpaid');
    expect(feeStatusInfo({'feeStatus': 'verified'}).label, 'Paid');
  });

  test('available gated by admin approval only, not fee', () {
    expect(
        workerVisibleToCustomers(
            {'status': 'approved', 'available': true, 'feeStatus': 'unpaid'}),
        isTrue);
    expect(
        workerVisibleToCustomers({
          'status': 'under_review',
          'available': true,
          'feeStatus': 'verified'
        }),
        isFalse);
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(worker, contains("if (v && status != 'approved')"));
    expect(worker, contains('Status: Unpaid'));
    final rules = File('firestore.rules').readAsStringSync();
    expect(
        rules,
        contains(
            "request.resource.data.get('available', false) == false\n            || resource.data.status == 'approved'"));
  });

  test('wallet pay deducts exactly once, rules bound, no admin fee approval',
      () {
    expect(
        availableAfterManualRegistrationFee(
            availablePaisa: 300000, feePaisa: 50000, alreadyCharged: false),
        250000);
    final wallet =
        File('lib/features/worker/wallet_screen.dart').readAsStringSync();
    expect(wallet, contains('Pay through wallet'));
    final service =
        File('lib/core/data/registration_fee_payment.dart').readAsStringSync();
    expect(service, contains('runTransaction'));
    expect(service, contains('registration_fee_paid'));
    expect(service, contains('regfee_paid_'));
    // Notification is best-effort AFTER the money transaction: bundling
    // it in denied the whole payment when the newest rules (with the
    // registration_fee_paid type) were not published yet.
    expect(service, isNot(contains('tx.set(\n        notifRef')));
    expect(service, contains('notification skipped'));
    expect(service, contains('registrationFeePaymentErrorMessage'));
    expect(service, contains('Publish the latest Firestore rules'));
    expect(registrationFeePaisa({'registrationFee': 500.0}), 50000);
    expect(registrationFeePaisa({'registrationFee': '500'}), 50000);
    expect(registrationFeePaisa(null), 50000);
    expect(wallet, contains('payRegistrationFeeThroughWallet'));
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    // Dashboard/profile deduct directly, never navigate to top-up.
    expect('payRegistrationFeeThroughWallet'.allMatches(worker).length,
        greaterThanOrEqualTo(2));
    expect(worker, isNot(contains("child: const Text('Pay through wallet')")));
    final rules2 = File('firestore.rules').readAsStringSync();
    expect(rules2, contains("type == 'registration_fee_paid'"));
    expect(rules2, contains("id == 'regfee_paid_' + request.auth.uid"));
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('Worker pays the one-time registration fee'));
    expect(rules, contains('availBefore() > request.resource.data.availablePaisa'));
    // feeSettingPaisa is type-safe and called only in the ledger
    // binding: repeated recomputation + a string/float setting
    // denied the whole transaction with permission-denied.
    expect(rules, contains("is number"));
    expect('feeSettingPaisa()'.allMatches(rules).length, lessThanOrEqualTo(5));
    expect(registrationFeePaisa({'registrationFee': 500.50}), 50050);
    expect(rules, contains("id == request.auth.uid"));
    expect(rules, isNot(contains('Registration-fee debit at worker approval')));
  });
}
