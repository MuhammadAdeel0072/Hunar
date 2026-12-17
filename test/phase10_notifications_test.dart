import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';

void main() {
  group('Phase 10 preferences (FR-NOTIF-005)', () {
    test('disabling a category suppresses only that category', () {
      const prefs = {'notifyOffers': false};
      expect(notificationAllowed(prefs, 'new_offer'), isFalse);
      expect(notificationAllowed(prefs, 'chat_message'), isTrue);
      expect(notificationAllowed(prefs, 'booking_update'), isTrue);
    });
    test('announcements/disputes never suppressed by toggles', () {
      const prefs = {
        'notifyOffers': false,
        'notifyChat': false,
        'notifyBookings': false,
      };
      expect(notificationAllowed(prefs, 'announcement'), isTrue);
      expect(notificationAllowed(prefs, 'dispute_update'), isTrue);
    });
    test('unread badge equals allowed unread count', () {
      final items = [
        {'read': false, 'type': 'new_offer'},
        {'read': false, 'type': 'chat_message'},
        {'read': true, 'type': 'chat_message'},
      ];
      expect(unreadNotificationCount(items, const {}), 2);
      expect(
          unreadNotificationCount(items, const {'notifyChat': false}), 1);
    });
  });

  group('Phase 10 deep links (FR-NOTIF-006)', () {
    test('each subject links to its authorised route', () {
      expect(notificationDeepLink({'type': 'new_request'}),
          '/worker/requests');
      expect(notificationDeepLink({'bookingId': 'b1'}), '/booking/b1');
      expect(notificationDeepLink({'chatId': 'c1'}), '/chat/c1');
      expect(notificationDeepLink({'requestId': 'r1'}),
          '/request/r1/offers');
      expect(notificationDeepLink({'type': 'support_update'}), '/support');
      expect(notificationDeepLink({'type': 'wallet_update'}),
          '/worker/wallet');
      expect(notificationDeepLink({}), '/notification-detail');
    });
  });

  group('Phase 10 FCM receiving (FR-NOTIF-002)', () {
    test('token registration requires sign-in, permission, token', () {
      expect(
          shouldRegisterToken(
              signedIn: true, permissionGranted: true, token: 't'),
          isTrue);
      expect(
          shouldRegisterToken(
              signedIn: false, permissionGranted: true, token: 't'),
          isFalse);
      expect(
          shouldRegisterToken(
              signedIn: true, permissionGranted: false, token: 't'),
          isFalse);
      expect(
          shouldRegisterToken(
              signedIn: true, permissionGranted: true, token: null),
          isFalse);
    });
    test('device token doc id stable and does not contain token', () {
      expect(deviceTokenDocId('abc'), deviceTokenDocId('abc'));
      expect(deviceTokenDocId('abc'), isNot(contains('abc')));
    });
    test('event types include chat/dispute/wallet/support', () {
      expect(
          notificationTypes,
          containsAll([
            'chat_message',
            'dispute_update',
            'wallet_update',
            'support_update',
            'verification_update',
          ]));
    });
    test('rules: owner-only device tokens, new types, recipient read', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('match /users/{uid}/deviceTokens/{tokenId}'));
      expect(rules, contains("'chat_message'"));
      expect(rules, contains('resource.data.userId == request.auth.uid'));
    });
    test('FCM service: permission, refresh, sign-out invalidation', () {
      final src = File('lib/core/data/fcm_service.dart').readAsStringSync();
      expect(src, contains('requestPermission'));
      expect(src, contains('onTokenRefresh'));
      expect(src, contains('deleteToken'));
      expect(src, contains('onMessageOpenedApp'));
      expect(src, contains('getInitialMessage'));
      expect(src, isNot(contains('serverKey')));
    });
  });
}
