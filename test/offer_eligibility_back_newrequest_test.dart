import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/request_age.dart';

void main() {
  final now = DateTime(2026, 12, 15, 22);
  Map<String, dynamic> worker() => {
        'status': 'approved',
        'feeStatus': 'verified',
        'mainTrade': 'Cook',
        'categories': ['Cook'],
        'available': true,
      };
  Map<String, dynamic> request() => {
        'customerId': 'cust1',
        'category': 'Cook',
        'status': 'open',
        'expiresAt': now.add(const Duration(hours: 5)),
        'notifiedWorkerIds': ['w1'],
      };

  test('approved cook, fee paid, matching open request: eligible', () {
    expect(
        offerEligibilityReason(
            worker: worker(), request: request(), workerId: 'w1', now: now),
        isNull);
  });
  test('specific reasons, not generic', () {
    expect(
        offerEligibilityReason(
            worker: {...worker(), 'status': 'under_review'},
            request: request(),
            workerId: 'w1',
            now: now),
        contains('under_review'));
    expect(
        offerEligibilityReason(
            worker: worker(),
            request: {...request(), 'notifiedWorkerIds': ['other']},
            workerId: 'w1',
            now: now),
        contains('notified'));
    expect(
        offerEligibilityReason(
            worker: {...worker(), 'mainTrade': 'Plumber', 'categories': ['Plumber']},
            request: request(),
            workerId: 'w1',
            now: now),
        contains('Cook'));
    expect(
        offerEligibilityReason(
            worker: worker(),
            request: {...request(), 'status': 'booked'},
            workerId: 'w1',
            now: now),
        contains('booked'));
  });
  test('after 15 min label is no-one-accepted, not 15 min ago', () {
    final t0 = DateTime(2026, 12, 15, 21);
    expect(waitingAgeLabel(t0, t0.add(const Duration(minutes: 16))),
        'No one accepted this request');
    expect(waitingAgeLabel(t0, t0.add(const Duration(minutes: 3))),
        '3 min ago');
  });
  test('tab roots have no back arrow; New Request FAB green', () {
    final req = File('lib/features/request/request_screens.dart').readAsStringSync();
    expect(req, contains("label: const Text('New Request')"));
    expect(req, contains('FloatingActionButton.extended'));
    expect(req, isNot(contains("AppBackButton(fallback: '/requests')\n          title: const Text('My requests')")));
    final worker = File('lib/features/worker/worker_screens.dart').readAsStringSync();
    for (final t in ['Worker dashboard', 'Worker profile', 'New requests']) {
      expect(worker, isNot(contains("leading: const AppBackButton(fallback: '/worker'),\n          title: const Text('$t')")));
    }
    final chats = File('lib/features/chat/chat_screens.dart').readAsStringSync();
    expect(chats, contains("title: const Text('Chats')"));
    // offer write resilience present
    expect(worker, contains('offerEligibilityReason'));
    expect(worker, contains('writeOffer'));
  });
  test('admin payment approve: reads before writes, specific errors', () {
    final src = File('lib/features/admin/admin_wallet.dart').readAsStringSync();
    final tx = src.indexOf('runTransaction');
    final firstWrite = src.indexOf('tx.update(ref', tx);
    final walletRead = src.indexOf('tx.get(walletRef)', tx);
    expect(src.indexOf('tx.get(ledgerRef)', tx), inExclusiveRange(tx, firstWrite));
    expect(walletRead, greaterThan(tx));
    expect(walletRead, lessThan(firstWrite),
        reason: 'Firestore transactions require reads before writes');
    expect(src, contains('already-decided'));
    expect(src, contains('payments module'));
    expect(src, contains("'bank_topup'"));
  });
}
// Admin Payments tick/X regression: transaction reads before writes.
