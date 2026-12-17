import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';

void main() {
  test('announcement opens detail, never duplicate notifications', () {
    expect(
        notificationDeepLink({'type': 'announcement', 'announcementId': 'a1'}),
        '/announcement/a1');
    expect(
        notificationDeepLink({'type': 'announcement'}), '/announcement/detail');
    expect(notificationOpensDetail({'type': 'announcement'}), isTrue);
  });
  test('all types route somewhere single-push, none to notifications', () {
    final cases = <Map<String, dynamic>>[
      {'type': 'new_request'},
      {'type': 'new_offer', 'requestId': 'r1'},
      {'type': 'offer_countered', 'requestId': 'r1'},
      {'type': 'offer_declined'},
      {'type': 'offer_withdrawn', 'requestId': 'r1'},
      {'type': 'offer_accepted', 'bookingId': 'b1'},
      {'type': 'booking_update', 'bookingId': 'b1'},
      {'type': 'chat_message', 'chatId': 'c1'},
      {'type': 'wallet_update'},
      {'type': 'dispute_update', 'bookingId': 'b1'},
      {'type': 'dispute_update'},
      {'type': 'support_update'},
      {'type': 'verification_update'},
      {'type': 'announcement', 'announcementId': 'a1'},
      {},
    ];
    for (final n in cases) {
      final route = notificationDeepLink(n);
      expect(route, isNot('/notifications'), reason: '$n');
      expect(route, isNot('/worker/notifications'), reason: '$n');
    }
    expect(notificationOpensDetail({'type': 'verification_update'}), isTrue);
    expect(
        notificationOpensDetail({'type': 'booking_update', 'bookingId': 'b'}),
        isFalse);
  });
  test('detail page title+body, back fallback, list single push guard', () {
    final j =
        File('lib/features/journey/journey_screens.dart').readAsStringSync();
    expect(j, contains('class NotificationDetailScreen'));
    expect(j, contains("SelectableText(n['body']"));
    expect(j, contains("'/worker/notifications' : '/notifications'"));
    expect(j, contains("route != '/notifications'"));
    expect(j, contains('notificationOpensDetail(n)'));
    final r = File('lib/core/router/app_router.dart').readAsStringSync();
    expect(r, contains("path: '/announcement/:id'"));
    expect(r, contains("path: '/notification-detail'"));
  });
}
