import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/notification_logic.dart';

void main() {
  group('worker offers permission-denied fix', () {
    final journey =
        File('lib/features/journey/journey_screens.dart').readAsStringSync();
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();

    test('worker offers query is filtered to own offers (rules-compatible)',
        () {
      // Rules are not filters: querying every offer on a request as a
      // worker is denied because other workers' offers are unreadable.
      expect(journey, contains(".where('workerId', isEqualTo: _uid)"));
      expect(journey, contains('isCustomer'));
    });

    test('offers errors are friendly, no raw code shown', () {
      final offersSection = journey.substring(
          journey.indexOf('class OffersScreen'),
          journey.indexOf('class BookingDetailScreen'));
      expect(offersSection, isNot(contains('describeLoadError')));
      expect(offersSection, isNot(contains('Code:')));
      expect(offersSection, contains('Request not available'));
      expect(offersSection, contains('No offer sent yet'));
    });

    test('my bids error is friendly, no raw code shown', () {
      final bids = worker.substring(worker.indexOf('class MyBidsScreen'));
      expect(bids, isNot(contains('describeLoadError')));
    });

    test('worker offer notifications open My bids, not customer offers', () {
      expect(
          notificationDeepLink(
              {'type': 'offer_countered', 'requestId': 'r1'}),
          '/worker/bids');
      expect(
          notificationDeepLink({'type': 'new_offer', 'requestId': 'r1'}),
          '/request/r1/offers');
    });
  });
}
