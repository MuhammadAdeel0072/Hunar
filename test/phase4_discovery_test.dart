import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/models/models.dart';

Worker w(String id,
        {String name = 'Ali',
        String service = 'Electrician',
        List<String> categories = const [],
        String status = 'approved',
        bool available = true,
        double rating = 4.5,
        int fee = 800,
        double lat = 31.47,
        double lng = 74.27,
        double radius = 10,
        String area = 'Johar Town',
        List<String> services = const []}) =>
    Worker(
        id: id,
        name: name,
        service: service,
        areaLabel: area,
        rating: rating,
        reviewCount: 3,
        baseFee: fee,
        lat: lat,
        lng: lng,
        radiusKm: radius,
        available: available,
        verified: true,
        categories: categories,
        status: status,
        services: services);

void main() {
  group('Phase 4 discovery (FR-CUST-004/005)', () {
    final all = [
      w('1', categories: ['Electrician', 'AC Repair'], services: ['Wiring']),
      w('2',
          name: 'Bilal',
          service: 'Plumber',
          rating: 3.5,
          fee: 2000,
          available: false),
      w('3', name: 'Suspended', status: 'suspended'),
      w('4', name: 'Pending', status: 'pending'),
    ];
    test('only approved professionals are discoverable', () {
      expect(searchWorkers(all).map((e) => e.id), containsAll(['1', '2']));
      expect(searchWorkers(all).length, 2);
    });
    test('multi-category professional matches secondary category', () {
      expect(searchWorkers(all, category: 'ac repair').single.id, '1');
    });
    test('keyword searches name, service, area and services', () {
      expect(searchWorkers(all, query: 'bilal').single.id, '2');
      expect(searchWorkers(all, query: 'wiring').single.id, '1');
      expect(searchWorkers(all, query: 'johar').length, 2);
      expect(searchWorkers(all, query: 'nonexistent'), isEmpty);
    });
    test('filters combine and empty result is honest', () {
      expect(
          searchWorkers(all, availableOnly: true, minRating: 4, maxFee: 1000)
              .single
              .id,
          '1');
      expect(searchWorkers(all, availableOnly: true, maxFee: 100), isEmpty);
    });
    test('distance respects worker radius and customer cap', () {
      const loc = LocationPoint(lat: 31.47, lng: 74.27);
      final far = w('9', lat: 32.5, lng: 74.27, radius: 5);
      expect(searchWorkers([far], loc: loc), isEmpty);
      expect(
          searchWorkers(all,
              loc: const LocationPoint(lat: 31.48, lng: 74.27),
              maxDistanceKm: 0.01),
          isEmpty);
    });
  });

  group('Phase 4 location (FR-MAP-001)', () {
    test('granted / denied / forever / service disabled', () {
      expect(
          locationAccess(
              serviceEnabled: true, permission: LocationPermission.always),
          LocationAccess.granted);
      expect(
          locationAccess(
              serviceEnabled: true, permission: LocationPermission.denied),
          LocationAccess.denied);
      expect(
          locationAccess(
              serviceEnabled: true,
              permission: LocationPermission.deniedForever),
          LocationAccess.deniedForever);
      expect(
          locationAccess(
              serviceEnabled: false, permission: LocationPermission.always),
          LocationAccess.serviceDisabled);
    });
    test('screens check service state and keep manual fallback', () {
      for (final f in [
        'lib/features/home/map_search_screen.dart',
        'lib/features/location/location_picker.dart'
      ]) {
        final s = File(f).readAsStringSync();
        expect(s, contains('fetchCurrentPosition'), reason: f);
        expect(s, contains('manualFallback'), reason: f);
      }
      // The service-off wording lives in the shared pure helper.
      final helper = File('lib/core/location/free_map.dart').readAsStringSync();
      expect(helper, contains('Location services are off'));
      expect(helper, contains('isLocationServiceEnabled'));
    });
  });

  group('Phase 4 privacy and live categories', () {
    test('discovery coordinates are coarsened in the model', () {
      final s = File('lib/core/models/models.dart').readAsStringSync();
      expect(s, contains('(g.latitude * 100).round() / 100'));
    });
    test('map chips use live admin categories only, no bundled fallback',
        () {
      final s =
          File('lib/features/home/map_search_screen.dart').readAsStringSync();
      expect(s, contains('categoriesProvider'));
      expect(s, isNot(contains('fallbackCategories')));
      expect(s, contains('Clear filters'));
      // The category catalogue itself is live data: no static list
      // remains to substitute for an empty/unreachable live list.
      final categories =
          File('lib/core/data/categories.dart').readAsStringSync();
      expect(categories, isNot(contains('fallbackCategories')));
      expect(categories, isNot(contains("Category('")));
    });
    test('rules: approved workers public, others owner/admin only', () {
      final r = File('firestore.rules').readAsStringSync();
      expect(r, contains("resource.data.status == 'approved'"));
      expect(
          r, contains('match /{document=**} { allow read, write: if false; }'));
    });
  });
}
