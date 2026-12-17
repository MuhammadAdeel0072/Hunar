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
            availablePaisa: 200000, feePaisa: 50000, alreadyCharged: false),
        150000);
    final wallet =
        File('lib/features/worker/wallet_screen.dart').readAsStringSync();
    expect(wallet, contains('Pay through wallet'));
    expect(wallet, contains('runTransaction'));
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('Worker pays the one-time registration fee'));
    expect(rules, contains('availBefore() >= feeSettingPaisa()'));
    expect(rules, contains("id == request.auth.uid"));
    expect(rules, isNot(contains('Registration-fee debit at worker approval')));
  });
}
