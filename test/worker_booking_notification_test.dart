import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/booking_logic.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';

void main() {
  group('worker booking notification + top banner', () {
    final booking = {
      'type': 'offer_accepted',
      'title': 'New booking received',
      'body': 'Cook • Rs. 1,500 — tap to view and accept the booking.',
      'requestId': 'r1',
      'bookingId': 'booking_r1',
      'read': false,
    };

    test('new booking banners for the worker like customer offers', () {
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: false,
              alreadySeen: false,
              notification: booking),
          isTrue);
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: false,
              alreadySeen: false,
              notification: {...booking, 'type': 'booking_update'}),
          isTrue);
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: true,
              alreadySeen: false,
              notification: booking),
          isFalse);
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: false,
              alreadySeen: false,
              notification: {...booking, 'read': true}),
          isFalse);
    });

    test('one tap deep-links straight to the booking page', () {
      expect(notificationDeepLink(booking), '/booking/booking_r1');
    });

    test('accepting an offer notifies the worker about the booking', () {
      final journey =
          File('lib/features/journey/journey_screens.dart').readAsStringSync();
      expect(journey, contains("title: 'New booking received'"));
      expect(journey, contains('tap to view and accept the booking'));
    });
  });

  group('accept booking error reasons', () {
    test('permission denial is not disguised as a connection error', () {
      final msg = bookingUpdateErrorMessage(
          Exception('[cloud_firestore/permission-denied] denied'), 'booked');
      expect(msg, contains('permission was denied'));
      expect(msg, isNot(contains('check your connection')));
    });

    test('wallet credit limit, stale and network get exact reasons', () {
      expect(
          bookingUpdateErrorMessage(
              StateError('wallet-credit-limit'), 'booked'),
          contains('-Rs. 250'));
      expect(bookingUpdateErrorMessage(StateError('stale-booking'), 'booked'),
          contains('already updated'));
      expect(
          bookingUpdateErrorMessage(
              Exception('[cloud_firestore/unavailable]'), 'booked'),
          contains('No connection'));
    });

    test('rules whitelist commission fields written on accept', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains("'commissionPaisa', 'commissionBps',"));
      expect(rules, contains("'commissionState'])"));
    });
  });

  group('booking detail UI', () {
    test('premium header, accept/decline row, chat + schedule row', () {
      final journey =
          File('lib/features/journey/journey_screens.dart').readAsStringSync();
      expect(journey, contains("label: 'Accept booking'"));
      expect(journey, contains("'Decline this booking?'"));
      expect(journey, contains("label: 'Chat'"));
      expect(journey, contains("label: 'New schedule'"));
      expect(journey, contains('A customer booked you.'));
      expect(journey, contains('bookingUpdateErrorMessage(e, status)'));
    });
  });
}
