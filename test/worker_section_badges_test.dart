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
    // First run: existing feedback counts once.
    expect(bidFeedbackCount(offers, null), 3);
  });

  test('wallet badge counts decided top-ups and new ledger', () {
    final funding = [
      {'status': 'approved', 'reviewedAt': after()},
      {'status': 'rejected', 'reviewedAt': before()},
      {'status': 'pending', 'createdAt': after()},
    ];
    final ledger = [
      {'createdAt': after()},
      {'createdAt': before()},
    ];
    expect(walletEventCount(funding, ledger, seen), 2);
    expect(walletEventCount(funding, ledger, null), 2);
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
