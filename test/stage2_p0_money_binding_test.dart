import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart'
    show bookingDocShape;
import 'package:hunar_near_me/core/data/registration_fee.dart';
import 'package:hunar_near_me/core/data/wallet_logic.dart';

/// Stage 2 P0 regression tests: commission formula, wallet/ledger
/// atomic binding, counter-offer clearing, admin self-dealing bans.
/// Rules assertions are source-level (no Firestore emulator in this
/// repo's test setup); pure-logic assertions run for real.
void main() {
  final rules = File('firestore.rules').readAsStringSync();
  final journey =
      File('lib/features/journey/journey_screens.dart').readAsStringSync();
  final bookings =
      File('lib/core/data/booking_repository.dart').readAsStringSync();
  final worker =
      File('lib/features/worker/worker_screens.dart').readAsStringSync();
  final adminCore =
      File('lib/features/admin/admin_core.dart').readAsStringSync();
  final adminWallet =
      File('lib/features/admin/admin_wallet.dart').readAsStringSync();

  group('counter-offer clearing (P0-3)', () {
    test('re-counter fields clear counterAccepted', () {
      final f = counterOfferFields(450);
      expect(f['counterPrice'], 450);
      expect(f['counterAccepted'], isFalse);
      expect(f['status'], 'countered');
    });

    test('stale counterAccepted never prices the booking', () {
      // Worker accepted counter 550 (price moved), customer then
      // re-countered 400: status countered again, so the valid
      // price is the worker price, not the unaccepted 400.
      expect(
          agreedBidPrice({
            'price': 550,
            'counterPrice': 400,
            'counterAccepted': true,
            'status': 'countered',
          }),
          550);
      // Exact accepted-counter state still prices at the counter.
      expect(
          agreedBidPrice({
            'price': 550,
            'counterPrice': 550,
            'counterAccepted': true,
            'status': 'pending',
          }),
          550);
      // Tampered flag without price move falls back to own price.
      expect(
          agreedBidPrice({
            'price': 600,
            'counterPrice': 100,
            'counterAccepted': true,
            'status': 'pending',
          }),
          600);
    });

    test('client writes use the clearing shape everywhere', () {
      expect(journey, contains('counterOfferFields(price)'));
      // Re-offer (both write paths) and edit-bid clear counter state.
      expect("'counterPrice': null,".allMatches(worker).length,
          greaterThanOrEqualTo(3));
      expect(rules, contains("request.resource.data.get('counterAccepted', true) == false"));
    });

    test('offer updates are whitelisted, legacy subcollection closed', () {
      expect(rules, contains('allow create, update, delete: if false;'));
      expect(rules, contains("hasOnly(['status', 'counterPrice', 'counterAccepted'])"));
      // No offer write may touch identity/createdAt.
      expect(rules, isNot(contains("unchanged(['requestId', 'workerId', 'createdAt'])")));
    });
  });

  group('commission formula (P0-1)', () {
    test('client half-up formula matches the rules inequality', () {
      for (final price in [1, 7, 333, 1000, 99999]) {
        for (final bps in [0, 1, 250, 500, 5000]) {
          final c = commissionPaisa(agreedPricePkr: price, bps: bps);
          // Rules: 100c-50 <= price*bps < 100c+50.
          expect(100 * c - 50 <= price * bps, isTrue,
              reason: 'price=$price bps=$bps c=$c');
          expect(price * bps < 100 * c + 50, isTrue,
              reason: 'price=$price bps=$bps c=$c');
          // Zero commission only when the formula says so.
          if (bps > 0 && price * bps >= 50) expect(c, greaterThan(0));
        }
      }
    });

    test('booking shape stamps commission pending', () {
      final b = bookingDocShape(
        requestId: 'r1',
        customerId: 'c1',
        workerId: 'w1',
        workerName: 'W',
        category: 'Electrician',
        agreedPrice: 1000,
        offerId: 'r1_w1',
        scheduledAt: null,
        createdAt: 'ts',
        commissionBps: 500,
        commissionPaisa: 5000,
      );
      expect(b['commissionState'], 'pending');
      expect(b['commissionPaisa'], 5000);
    });

    test('rules validate commission from settings at create+accept', () {
      expect(rules, contains('function settingsBps()'));
      expect(rules, contains('commissionBps == settingsBps()'));
      expect(rules, contains('100 * paisa - 50 <= price * bps'));
      expect(bookings, contains("collection('settings').doc('system')"));
    });
  });

  group('wallet/ledger atomic binding (P0-2)', () {
    test('getAfter binding helpers and deterministic ledgers', () {
      expect(rules, contains('function walletAfterOk('));
      expect(rules, contains('function ledgerAfterOk('));
      expect(rules, contains("'lastOpRef'"));
      expect(bookings, contains("'lastOp': type"));
      expect(rules, contains("id == request.resource.data.bookingId + '_commission_reserve'"));
      expect(rules, contains("id == request.resource.data.bookingId + '_commission_deduction'"));
      expect(rules, contains("id == request.resource.data.bookingId + '_commission_release'"));
      expect(rules, contains("id == request.resource.data.bookingId + '_earnings_record'"));
      // Safepay credit path disabled on Spark.
      expect(rules, isNot(contains("'safepay_topup'")));
    });

    test('zero-commission completion still settles exactly once', () {
      expect(bookings, contains("if (to == 'completed' && !reserved)"));
      expect(bookings, contains("'completed' => 'commission_deduction'"));
      expect(bookings, isNot(contains('commission > 0')));
    });

    test('-Rs.250 reserve floor preserved in rules and logic', () {
      expect(rules, contains('availablePaisa\', 0) >= -25000'));
      expect(const WalletBalances(0, 0).reserve(25000).availablePaisa, -25000);
      expect(() => const WalletBalances(0, 0).reserve(25001),
          throwsStateError);
    });
  });

  group('admin self-dealing + audit (P0-5)', () {
    test('no self-credit/approve/verify/suspend in rules', () {
      expect(rules, contains("hasModule('payments') && request.auth.uid != id"));
      expect(rules, contains('request.auth.uid != resource.data.workerId'));
      expect(rules, contains('request.auth.uid != uid'));
      expect(adminWallet, contains("throw StateError('self-decide')"));
      expect(adminCore, contains('You cannot approve your own worker profile.'));
    });

    test('payments module only for wallet credit, amount capped', () {
      expect(rules, contains('amountPaisa <= 100000000'));
      // Approvals module can no longer move wallet balances except
      // the bound registration-fee debit.
      expect(rules, isNot(contains("hasModule('payments') || hasModule('approvals'))\n            && request.resource.data.availablePaisa")));
    });

    test('deterministic audit required for admin money actions', () {
      expect(rules, contains('function auditAfterOk('));
      expect(adminWallet, contains("'wallet_topup_\$id'"));
      // The fee is no longer charged at approval: only the worker's own
      // wallet payment writes the regfee_ ledger entry.
      expect(adminCore, isNot(contains('regfee_')));
      expect(adminCore, isNot(contains('registrationFeeLedgerId')));
      expect(registrationFeeLedgerId('w1'), 'regfee_w1');
      expect(
          File('lib/core/data/registration_fee_payment.dart')
              .readAsStringSync(),
          contains('registrationFeeLedgerId(uid)'));
      expect(adminCore, contains("action: 'approveWorker'"));
      expect(rules, contains("['approveWorker']"));
      expect(adminCore, contains('booking_admin_cancel'));
    });
  });
}
