import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/registration_fee.dart';
import 'package:hunar_near_me/core/data/wallet_logic.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart'
    show offerFailureReason;

void main() {
  test('0 balance offer allowed, commission negative to -250 only', () {
    expect(offerBlockedReason(0), isNull);
    expect(offerBlockedReason(-24999), isNull);
    expect(offerBlockedReason(-25000), contains('-Rs. 250'));
    final b = const WalletBalances(0, 0).reserve(10000);
    expect(b.availablePaisa, -10000);
    expect(() => b.reserve(15001), throwsStateError);
  });

  test('deposit covers negative first, remainder stays', () {
    final t = applyTopUp(availablePaisa: -25000, amountPaisa: 50000);
    expect(t.feeCoveredPaisa, 25000);
    expect(t.availablePaisa, 25000);
  });

  test('offer failure always gives a reason', () {
    for (final code in [
      'permission-denied',
      'unavailable',
      'already-exists',
      'failed-precondition',
      'unauthenticated',
      'unknown',
    ]) {
      expect(offerFailureReason(code), startsWith('Offer not sent'));
    }
  });

  test('admin payments unify fee + wallet top-ups realtime', () {
    final screens =
        File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(screens, contains('WalletFundingList(shrinkWrap: true)'));
    expect(screens, contains("collection('walletFundingRequests')"));
    final wallet =
        File('lib/features/admin/admin_wallet.dart').readAsStringSync();
    expect(wallet, contains(".where('status', isEqualTo: 'pending')"));
    expect(wallet, contains('.snapshots()'));
  });

  test('registration fee via wallet only, short guidance', () {
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(worker,
        contains('Status: Unpaid. One-time only, paid through your wallet.'));
    expect(worker, isNot(contains('Send fee payment for verification')));
  });

  test('realtime: dashboard, requests, contact use snapshots', () {
    final screens =
        File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(screens, contains('.snapshots()'));
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(worker, contains("collection('workers').doc(me).snapshots()"));
    final core = File('lib/features/admin/admin_core.dart').readAsStringSync();
    expect(core, isNot(contains('FutureBuilder')));
  });

  test('rules allow owner reserve to -250, no self-credit', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('availablePaisa >= -25000'));
    // A fee debit must equal the configured fee: the wallet may only go
    // down, by the ledger amount, and the ledger amount is the setting.
    expect(rules,
        contains('availBefore() > request.resource.data.availablePaisa'));
    expect(rules,
        contains('request.resource.data.amountPaisa == feeSettingPaisa()'));
  });

  // The balance check is written twice, so the emulator tests in
  // rules-tests/ stay green while either copy remains. This guards each.
  test('rules: wallet balance must cover the registration fee, in both places',
      () {
    // Comments removed and spacing collapsed, so a commented-out check
    // does not count and reformatting does not matter.
    final rules = File('firestore.rules')
        .readAsLinesSync()
        .map((l) => l.replaceFirst(RegExp(r'//.*'), ''))
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    String ruleWith(String marker) => rules
        .split(RegExp(r'(?=\ballow )'))
        .singleWhere((r) => r.startsWith('allow ') && r.contains(marker));

    final ledger = ruleWith("request.resource.data.type == 'registration_fee'");
    expect(
        ledger,
        contains('&& walletBeforeAvail(request.resource.data.workerId)'
            ' >= request.resource.data.amountPaisa &&'));

    final worker = ruleWith(
        ".hasOnly(['feeStatus', 'feeVerifiedRef', 'feePaidAt', 'updatedAt'])");
    expect(
        worker,
        contains('&& walletBeforeAvail(uid) >= getAfter(/databases/\$(db)'
            '/documents/walletTransactions/\$(\'regfee_\' + uid))'
            '.data.amountPaisa &&'));
  });
}
