// Shared location, schedule, budget and price guidance
// (FR-SYS-009, FR-CUS-013, FR-CUS-017, FR-ADM-012, NFR-PRI-008).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/request_details.dart';
import 'package:hunar_near_me/core/models/models.dart';

void main() {
  final now = DateTime(2026, 12, 25, 10);
  const place = LocationPoint(
      lat: 33.70153,
      lng: 73.04387,
      address: 'House 5, Street 2, G-9/1',
      areaLabel: 'G-9',
      landmark: 'Blue gate');

  group('shared location', () {
    test('holds the area and a rounded point, nothing exact', () {
      final shared = sharedPlace(place);
      expect(shared, {
        'location': {'areaLabel': 'G-9'},
        'geo': const GeoPoint(33.70, 73.04),
      });
    });

    test('a rounded point is within 1 km of the exact one', () {
      for (final lat in [33.7049, 33.70501, -33.6951, 0.0049]) {
        final p = roundedPoint(lat, 73.0449);
        expect(haversineKm(lat, 73.0449, p.latitude, p.longitude), lessThan(1));
      }
    });

    test('the private record keeps everything needed for the visit', () {
      final p = privatePlace(place, 'now');
      expect(p['geo'], const GeoPoint(33.70153, 73.04387));
      expect(p['address'], 'House 5, Street 2, G-9/1');
      expect(p['landmark'], 'Blue gate');
      expect(p.keys, isNot(contains('customerId')));
    });

    test('rounding never hides a professional whose area covers the job', () {
      // 9.8 km away with a 10 km radius: rounding the base can add
      // almost 1 km, which must not leave the professional out.
      const jobLat = 33.70, jobLng = 73.04;
      const baseLat = 33.7845, baseLng = 73.0749;
      expect(haversineKm(jobLat, jobLng, baseLat, baseLng), lessThan(10));
      final base = roundedPoint(baseLat, baseLng);
      expect(
          eligibleNotifiedWorkerIds(
              workers: [
                (
                  id: 'w1',
                  data: {
                    'status': 'approved',
                    'available': true,
                    'mainTrade': 'Electrician',
                    'radiusKm': 10,
                    'base': {'lat': base.latitude, 'lng': base.longitude},
                  }
                )
              ],
              category: 'Electrician',
              customerId: 'c1',
              lat: jobLat,
              lng: jobLng),
          ['w1']);
    });
  });

  group('schedule', () {
    final tomorrow = DateTime(2026, 12, 26, 14);
    test('as soon as possible has no times', () {
      expect(scheduleFields(null, 2),
          {'timing': 'asap', 'scheduledAt': null, 'scheduledUntil': null});
    });
    test('a window keeps its start and end', () {
      expect(scheduleFields(tomorrow, 3), {
        'timing': 'scheduled',
        'scheduledAt': Timestamp.fromDate(tomorrow),
        'scheduledUntil': Timestamp.fromDate(DateTime(2026, 12, 26, 17)),
      });
    });
    test('a past time is refused, a later one today is fine', () {
      expect(scheduleError(DateTime(2026, 12, 25, 9, 59), now),
          'Choose a time that has not passed.');
      expect(scheduleError(now, now), isNotNull);
      expect(scheduleError(DateTime(2026, 12, 25, 10, 30), now), isNull);
      expect(scheduleError(null, now), isNull);
    });
    test('labels', () {
      expect(scheduleLabel(const {'timing': 'asap'}), 'As soon as possible');
      expect(scheduleLabel(scheduleFields(tomorrow, 3)),
          '26/12/2026, 2:00 PM to 5:00 PM');
      expect(scheduleLabel(scheduleFields(DateTime(2026, 12, 26, 23), 2)),
          '26/12/2026, 11:00 PM to 27/12/2026, 1:00 AM');
      // Requests made before time windows existed.
      expect(scheduleLabel({'scheduledAt': Timestamp.fromDate(tomorrow)}),
          '26/12/2026, 2:00 PM');
      expect(scheduleLabel(const {}), 'As soon as possible');
    });
  });

  test('a budget is optional', () {
    expect(budgetLabel(const {'proposedPrice': 1500}), 'Rs. 1,500');
    expect(budgetLabel(const {'proposedPrice': null}), 'No budget given');
    expect(budgetLabel(const {}), 'No budget given');
    expect(parseBudget('  '), (value: null, error: null));
    expect(parseBudget('1500'), (value: 1500, error: null));
    expect(parseBudget('0').error, isNotNull);
    expect(parseBudget('abc').error, isNotNull);
  });

  group('price guidance', () {
    Map<String, dynamic> category(DateTime from) => {
          'priceGuides': {
            'Fan': {
              'service': 'Fan',
              'minPkr': 500,
              'maxPkr': 1500,
              'unit': 'per visit',
              'from': Timestamp.fromDate(from),
            }
          }
        };
    test('shows the configured range from its date', () {
      final c = category(DateTime(2026, 12, 1));
      expect(priceGuideFor(c, 'Fan', now)?.label,
          'Rs. 500 to Rs. 1,500 per visit');
      expect(priceGuideFor(c, 'Wiring', now), isNull);
      expect(priceGuideFor(const {}, 'Fan', now), isNull);
      expect(priceGuideFor(null, 'Fan', now), isNull);
    });
    test('a future or broken range is not shown', () {
      expect(priceGuideFor(category(DateTime(2027)), 'Fan', now), isNull);
      expect(
          priceGuideFor(const {
            'priceGuides': {
              'Fan': {'minPkr': 900, 'maxPkr': 100}
            }
          }, 'Fan', now),
          isNull);
    });
    test('staff cannot save a range that makes no sense', () {
      expect(priceGuideError('500', '1500', 'per visit'), isNull);
      expect(priceGuideError('1500', '500', 'per visit'), isNotNull);
      expect(priceGuideError('0', '500', 'per visit'), isNotNull);
      expect(priceGuideError('500', '', 'per visit'), isNotNull);
      expect(priceGuideError('500', '1500', ' '), isNotNull);
    });
  });

  test('an incomplete request names each missing field', () {
    expect(requestDetailErrors(category: '', service: '', description: 'abc'), {
      'category': 'Choose the trade you need.',
      'service': 'Choose the service or problem.',
      'description': 'Describe the problem in at least 5 characters.',
      'location': 'Choose where the work is.',
    });
    expect(
        requestDetailErrors(
            category: 'Electrician',
            service: 'Fan',
            description: 'Fan is not turning',
            location: place),
        isEmpty);
  });
}
