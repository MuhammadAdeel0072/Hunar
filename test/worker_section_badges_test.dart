import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';
import 'package:hunar_near_me/core/data/worker_badges.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final seen = DateTime(2026, 12, 16, 2);
  Timestamp after() => Timestamp.fromDate(seen.add(const Duration(hours: 1)));
  Timestamp before() =>
      Timestamp.fromDate(seen.subtract(const Duration(hours: 1)));

  test('bid badge counts new feedback only', () {
    final offers = [
      {'status': 'countered', 'updatedAt': after()},
      {'status': 'accepted', 'updatedAt': after()},
      {'status': 'not_selected', 'updatedAt': before()},
      {'status': 'pending', 'updatedAt': after()},
    ];
    expect(bidFeedbackCount(offers, seen), 2);
    // First run: old history must NOT inflate (phantom badge 3
    // with one visible record).
    expect(bidFeedbackCount(offers, null), 0);
  });

  test('wallet badge counts visible ledger only, no double count', () {
    // One approved top-up = funding doc + ledger entry, but only
    // the ledger record is visible in Wallet, so badge = 1.
    final ledger = [
      {'createdAt': after(), 'type': 'bank_topup'},
      {'createdAt': before(), 'type': 'registration_fee'},
    ];
    expect(walletEventCount(ledger, seen), 1);
    // First run: old history counts zero (phantom badge 6).
    expect(walletEventCount(ledger, null), 0);
  });

  test('markSeen bumps revision so on-screen badge clears', () async {
    SharedPreferences.setMockInitialValues({});
    final beforeRev = WorkerBadgeSeen.revision.value;
    await WorkerBadgeSeen.markSeen('bids', 'u1');
    expect(WorkerBadgeSeen.revision.value, greaterThan(beforeRev));
  });

  test('badge label caps at 9+', () {
    expect(notificationBadgeLabel(1), '1');
    expect(notificationBadgeLabel(9), '9');
    expect(notificationBadgeLabel(10), '9+');
  });

  test('seen stamp persists per section and account', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await WorkerBadgeSeen.seenAt('bids', 'u1'), isNull);
    await WorkerBadgeSeen.markSeen('bids', 'u1');
    expect(await WorkerBadgeSeen.seenAt('bids', 'u1'), isNotNull);
    expect(await WorkerBadgeSeen.seenAt('wallet', 'u1'), isNull);
    expect(await WorkerBadgeSeen.seenAt('bids', 'u2'), isNull);
  });
}
