import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';

void main() {
  final now = DateTime(2026, 12, 15, 22);

  test('notification badge: 1..9 then 9+', () {
    expect(notificationBadgeLabel(1), '1');
    expect(notificationBadgeLabel(3), '3');
    expect(notificationBadgeLabel(9), '9');
    expect(notificationBadgeLabel(10), '9+');
    expect(notificationBadgeLabel(99), '9+');
  });

  test('badge widget is realtime and used on every notifications entry', () {
    final badge =
        File('lib/core/widgets/notification_badge.dart').readAsStringSync();
    expect(badge, contains(".where('read', isEqualTo: false)"));
    expect(badge, contains('.snapshots()'));
    expect(badge, contains('notificationBadgeLabel(count)'));
    for (final f in [
      'lib/features/home/home_screens.dart',
      'lib/features/worker/worker_screens.dart',
      'lib/features/profile/profile_screen.dart',
    ]) {
      expect(File(f).readAsStringSync(), contains('Notification'),
          reason: f);
    }
    expect(File('lib/features/home/home_screens.dart').readAsStringSync(),
        contains('NotificationBadgeIcon'));
    expect(File('lib/features/worker/worker_screens.dart').readAsStringSync(),
        contains('NotificationBadgeIcon'));
    expect(File('lib/features/profile/profile_screen.dart').readAsStringSync(),
        contains('NotificationCountPill'));
  });

  test('Cook scenario: approved, fee paid, notified, open = eligible', () {
    expect(
      offerEligibilityReason(
        worker: const {
          'status': 'approved',
          'feeStatus': 'verified',
          'mainTrade': 'Cook',
          'categories': ['Cook'],
          'available': true,
        },
        request: {
          'customerId': 'cust1',
          'category': 'Cook',
          'status': 'open',
          'expiresAt': now.add(const Duration(hours: 5)),
          'notifiedWorkerIds': ['w1'],
        },
        workerId: 'w1',
        now: now,
      ),
      isNull,
    );
  });

  test('first offer must not get() a missing offer document', () {
    final src =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(src, isNot(contains('final existing = await offerRef.get()')),
        reason:
            'get() on a missing offer doc is permission-denied by the '
            'read rule (resource.data on null) — the offer-not-sent bug');
    expect(src, contains(".where('workerId', isEqualTo: _uid)"));
    expect(src, contains(".where('requestId', isEqualTo: request.id)"));
  });

  test('stale notified list: only blocker, self-join attempted', () {
    final worker = {
      'status': 'approved',
      'mainTrade': 'Cook',
      'categories': ['Cook'],
    };
    final request = {
      'customerId': 'cust1',
      'category': 'Cook',
      'status': 'open',
      'expiresAt': now.add(const Duration(hours: 5)),
      'notifiedWorkerIds': ['someone-else'],
    };
    expect(
        offerEligibilityReason(
            worker: worker, request: request, workerId: 'w1', now: now),
        contains('notified'));
    expect(
        offerEligibilityReason(
            worker: worker,
            request: request,
            workerId: 'w1',
            now: now,
            ignoreNotified: true),
        isNull,
        reason: 'notified list is the only blocker -> self-join path');
    final src =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(src, contains('FieldValue.arrayUnion([_uid])'));
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('self-joins a stale'));
    expect(rules, contains('!exists(/databases/\$(db)/documents/offers/\$(id))'));
  });

  test('category case/spaces: cook matches Cook, spelling repaired', () {
    final worker = {
      'status': 'approved',
      'mainTrade': 'cook',
      'categories': ['cook'],
    };
    expect(workerOffersCategory(worker, 'Cook'), isTrue);
    expect(workerCategorySpellingDiffers(worker, 'Cook'), isTrue);
    expect(
        workerCategorySpellingDiffers(
            {'mainTrade': 'Cook', 'categories': ['Cook']}, 'Cook'),
        isFalse);
    expect(
        offerEligibilityReason(
          worker: worker,
          request: {
            'customerId': 'cust1',
            'category': 'Cook',
            'status': 'open',
            'expiresAt': now.add(const Duration(hours: 5)),
            'notifiedWorkerIds': ['w1'],
          },
          workerId: 'w1',
          now: now,
        ),
        isNull);
    // Notified computation also matches case-insensitively.
    final ids = eligibleNotifiedWorkerIds(
      workers: [(id: 'w1', data: {...worker, 'available': true})],
      category: 'Cook',
      customerId: 'cust1',
    );
    expect(ids, ['w1']);
  });
}
