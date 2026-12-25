import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';

void main() {
  final now = DateTime(2026, 12, 16, 2);

  group('My Requests All tab', () {
    test('All is first and matches every status', () {
      expect(myRequestTabs.first, 'All');
      for (final status in [
        'open',
        'booked',
        'completed',
        'cancelled',
        'expired'
      ]) {
        expect(
            myRequestTabMatches(
                'All',
                {
                  'status': status,
                  'expiresAt': now.add(const Duration(hours: 1))
                },
                now),
            isTrue,
            reason: status);
      }
    });

    test('existing filters keep meaning', () {
      final openNoOffers = {
        'status': 'open',
        'offerCount': 0,
        'expiresAt': now.add(const Duration(hours: 1))
      };
      final openOffers = {...openNoOffers, 'offerCount': 2};
      expect(myRequestTabMatches('Open', openNoOffers, now), isTrue);
      expect(myRequestTabMatches('Open', openOffers, now), isFalse);
      expect(myRequestTabMatches('Offers', openOffers, now), isTrue);
      expect(myRequestTabMatches('Booked', {'status': 'booked'}, now), isTrue);
      expect(
          myRequestTabMatches('Done', {'status': 'completed'}, now), isTrue);
    });

    test('status chip labels', () {
      expect(
          myRequestStatusLabel(
              {'status': 'open', 'offerCount': 3, 'expiresAt': now.add(const Duration(hours: 1))},
              now),
          'Offers');
      expect(myRequestStatusLabel({'status': 'completed'}, now), 'Done');
      expect(myRequestStatusLabel({'status': 'booked'}, now), 'Booked');
      expect(
          myRequestStatusLabel(
              {'status': 'open', 'expiresAt': now.subtract(const Duration(minutes: 1))},
              now),
          'Expired');
    });
  });

  group('accept offer block reason', () {
    final req = {
      'customerId': 'cust1',
      'status': 'open',
      'expiresAt': now.add(const Duration(hours: 5)),
    };
    final offer = {'status': 'pending', 'price': 500};

    test('open unexpired pending offer can be accepted', () {
      expect(
          acceptOfferBlockReason(
              request: req, offer: offer, customerId: 'cust1', now: now),
          isNull);
    });

    test('offered status also acceptable', () {
      expect(
          acceptOfferBlockReason(
              request: {...req, 'status': 'offered'},
              offer: offer,
              customerId: 'cust1',
              now: now),
          isNull);
    });

    test('expiry only when deadline really passed', () {
      final reason = acceptOfferBlockReason(
          request: {...req, 'expiresAt': now.subtract(const Duration(minutes: 1))},
          offer: offer,
          customerId: 'cust1',
          now: now);
      expect(reason, contains('expired'));
    });

    test('booked request and withdrawn offer give exact reasons', () {
      expect(
          acceptOfferBlockReason(
              request: {...req, 'status': 'booked'},
              offer: offer,
              customerId: 'cust1',
              now: now),
          contains('already booked'));
      expect(
          acceptOfferBlockReason(
              request: req,
              offer: {'status': 'withdrawn'},
              customerId: 'cust1',
              now: now),
          contains('withdrawn'));
    });
  });

  group('missing-document reads (published-rules safe)', () {
    test('chat opens via participant query, not get of missing doc', () {
      final src = File('lib/features/chat/chat_screens.dart').readAsStringSync();
      expect(src, contains("where('participants', arrayContains: me)"));
      final openChat = src.substring(
          src.indexOf('Future<void> openChat('),
          src.indexOf('Future<void> openChatWithWorker('));
      expect(openChat, isNot(contains('await ref.get()')));
    });

    test('accept does not tx.get the not-yet-existing booking', () {
      final src =
          File('lib/core/data/booking_repository.dart').readAsStringSync();
      final select = src.substring(
          src.indexOf('Future<String> select('), src.indexOf('Moves a booking'));
      expect(select, isNot(contains('tx.get(_booking(')));
      expect(select, contains('acceptOfferBlockReason'));
      expect(src, isNot(contains('may have expired or already been decided')));
    });

    test('rules allow get on missing chat/booking docs', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('!exists(/databases/\$(db)/documents/chats/\$(id))'));
      expect(
          rules, contains('!exists(/databases/\$(db)/documents/bookings/\$(id))'));
    });
  });

  group('counter-offer top banner + single tap', () {
    final n = {
      'type': 'new_offer',
      'title': 'Professional updated offer price',
      'body': 'Cook • Rs. 1,400 → Rs. 1,500',
      'requestId': 'r9',
      'read': false,
    };

    test('new unread offer notification banners, initial/seen/read do not', () {
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: false, alreadySeen: false, notification: n),
          isTrue);
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: true, alreadySeen: false, notification: n),
          isFalse);
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: false, alreadySeen: true, notification: n),
          isFalse);
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: false,
              alreadySeen: false,
              notification: {...n, 'read': true}),
          isFalse);
      expect(
          shouldShowNotificationBanner(
              isInitialSnapshot: false,
              alreadySeen: false,
              notification: {...n, 'type': 'announcement'}),
          isTrue); // owner rule: every event banners
    });

    test('one tap deep-links straight to that request offers page', () {
      expect(notificationDeepLink(n), '/request/r9/offers');
    });

    test('banner host wired in app shell; worker price change notifies', () {
      final main = File('lib/main.dart').readAsStringSync();
      expect(main, contains('NotificationBannerHost'));
      final worker =
          File('lib/features/worker/worker_screens.dart').readAsStringSync();
      expect(worker, contains('Professional updated offer price'));
      expect(worker, contains('_notifyCustomerPrice'));
      final journey =
          File('lib/features/journey/journey_screens.dart').readAsStringSync();
      final tap = journey.substring(journey.indexOf('Single tap, single push'));
      expect(tap.indexOf('context.push(route'),
          lessThan(tap.indexOf("docs[i].reference.update")));
    });
  });
}
