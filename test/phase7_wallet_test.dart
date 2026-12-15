import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/wallet_logic.dart';

void main() {
  test('commission 5% half-up integer paisa', () {
    expect(commissionPaisa(agreedPricePkr: 10000, bps: 500), 50000);
    expect(commissionPaisa(agreedPricePkr: 333, bps: 500), 1665);
    expect(commissionBps(null), 500);
    expect(commissionBps(99999), 5000);
  });
  test('reserve uses -Rs.250 credit, beyond limit blocks', () {
    // 0 balance: commission reserve goes negative within credit.
    final b = const WalletBalances(0, 0).reserve(25000);
    expect(b.availablePaisa, -25000);
    expect(b.reservedPaisa, 25000);
    expect(() => const WalletBalances(0, 0).reserve(25001),
        throwsStateError);
    expect(() => const WalletBalances(-25000, 25000).reserve(1),
        throwsStateError);
    expect(offerBlockedReason(0), isNull);
    expect(offerBlockedReason(-25000), contains('Top up'));
  });
  test('deduct and release exactly once semantics via balances', () {
    final b = const WalletBalances(0, 50000).deduct(50000);
    expect(b.totalPaisa, 0);
    expect(() => b.deduct(1), throwsStateError);
    expect(const WalletBalances(0, 50000).release(50000).availablePaisa,
        50000);
  });
  test('duplicate funding reference deterministic, safepay never credits',
      () {
    expect(fundingDocId('u1', ' REF 123 '), fundingDocId('u1', 'ref-123'));
    expect(safepayCanCredit(serverVerified: true), isFalse);
    expect(ledgerDocId('booking_r1', 'commission_reserve'),
        'booking_r1_commission_reserve');
  });
  test('rules guards: no client success payment or ledger mutation', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('walletFundingRequests'));
    expect(rules, contains("request.resource.data.status == 'pending_verification'"));
    expect(rules, contains('allow update, delete: if false;'));
    expect(rules, isNot(contains('safepay_credit')));
  });
}
