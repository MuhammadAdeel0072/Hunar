import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/registration_fee.dart';
import 'package:hunar_near_me/core/widgets/registration_fee_gate.dart';

void main() {
  group('fee switch', () {
    test('off unless exactly true with a valid amount', () {
      for (final settings in <Map<String, dynamic>?>[
        null,
        {},
        {'registrationFee': 500},
        {'registrationFee': 500, 'registrationFeeEnabled': false},
        {'registrationFee': 500, 'registrationFeeEnabled': 'true'},
        {'registrationFee': 500, 'registrationFeeEnabled': 1},
        {'registrationFeeEnabled': true},
        {'registrationFeeEnabled': true, 'registrationFee': 0},
        {'registrationFeeEnabled': true, 'registrationFee': -5},
        {'registrationFeeEnabled': true, 'registrationFee': '500'},
        {'registrationFeeEnabled': true, 'registrationFee': 100001},
        {'registrationFeeEnabled': true, 'registrationFee': double.nan},
      ]) {
        expect(registrationFeeEnabled(settings), isFalse, reason: '$settings');
      }
      expect(
          registrationFeeEnabled(
              {'registrationFeeEnabled': true, 'registrationFee': 750}),
          isTrue);
    });

    test('settings screen refuses an amount it cannot store', () {
      expect(registrationFeeInputError('', enabled: false), isNull);
      expect(registrationFeeInputError('0', enabled: false), isNull);
      expect(registrationFeeInputError('750', enabled: true), isNull);
      expect(registrationFeeInputError('', enabled: true), isNotNull);
      expect(registrationFeeInputError('0', enabled: true), isNotNull);
      for (final bad in ['abc', '-1', '100001', '7.5']) {
        expect(registrationFeeInputError(bad, enabled: false), isNotNull,
            reason: bad);
      }
    });

    testWidgets('professional sees no fee while the setting is unavailable',
        (tester) async {
      bool? shown;
      await tester.pumpWidget(RegistrationFeeGate(builder: (_, on) {
        shown = on;
        return const SizedBox.shrink();
      }));
      expect(shown, isFalse);
    });
  });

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
    // No amount is assumed when the setting is missing or invalid.
    expect(registrationFeePaisa({'registrationFee': '500'}), 0);
    expect(registrationFeePaisa(null), 0);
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
