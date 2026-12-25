import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/location/place_suggestions.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('reverse geocoding', () {
    test('parses Nominatim display_name and area', () {
      final r = parseReverseGeocode({
        'display_name': 'Main Boulevard, Johar Town, Lahore, Pakistan',
        'address': {'suburb': 'Johar Town', 'city': 'Lahore'},
      });
      expect(r!.address, contains('Johar Town'));
      expect(r.area, 'Johar Town');
    });
    test('empty/error response yields null, coordinates kept by caller', () {
      expect(parseReverseGeocode({'error': 'Unable to geocode'}), isNull);
    });
    test('reverseGeocode failure returns null, never fabricates', () async {
      final r = await reverseGeocode(const LatLng(31.47, 74.27),
          fetcher: (_) async => throw StateError('offline'));
      expect(r, isNull);
    });
    test('reverseGeocode success via injected fetcher', () async {
      final r = await reverseGeocode(const LatLng(33.72, 73.04),
          fetcher: (_) async => jsonEncode({
                'display_name': 'Blue Area, Islamabad, Pakistan',
                'address': {'city': 'Islamabad'}
              }));
      expect(r!.area, 'Islamabad');
    });
    test('manual address fallback, geocoded wins', () {
      expect(resolveLocationAddress(geocoded: '', manual: ' House 1 '),
          'House 1');
      expect(resolveLocationAddress(geocoded: 'Geo', manual: 'Manual'),
          'Geo');
      expect(resolveLocationAddress(geocoded: '', manual: ''), '');
    });
  });

  group('profile separation (source guards)', () {
    final local = File('lib/features/profile/local_profile.dart')
        .readAsStringSync();
    final extras = File('lib/features/profile/profile_extras.dart')
        .readAsStringSync();
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    test('no photo mirroring between customer and worker docs', () {
      expect(local, isNot(contains('mirrorPhotoToWorkerDoc')));
      expect(extras, isNot(contains('mirrorPhotoToWorkerDoc')));
      expect(worker, isNot(contains('LocalProfile.instance.photoData')));
    });
    test('cache scoped per uid, customer doc authoritative', () {
      expect(local, contains('_ownerUid != uid'));
      expect(local, contains("if (m['name'] is String) name ="));
    });
    test('worker profile writes only workers doc fields', () {
      expect(worker, contains("collection('workers').doc(me)"));
      expect(worker, contains("'displayName': _name.text.trim()"));
    });
  });

  group('chat + booking integrity (source guards)', () {
    final rules = File('firestore.rules').readAsStringSync();
    test('chat linkage cannot attach unrelated booking', () {
      expect(rules, contains('losing bidders cannot'));
      expect(rules, contains('parentChat().customerId'));
    });
    test('accept transaction rejects existing booking/invalid winner', () {
      // The request says whether a booking is active; two selections at
      // the same moment are tested in rules-tests/lifecycle.test.mjs.
      final bookings =
          File('lib/core/data/booking_repository.dart').readAsStringSync();
      final select = bookings.substring(
          bookings.indexOf('Future<String> select('),
          bookings.indexOf('Moves a booking'));
      expect(select, contains('quoteSelectable(winner, request)'));
      expect(select, contains('workerId == _uid'));
      expect(select.indexOf('throw StateError'),
          lessThan(select.indexOf('tx.set(')));
    });
    test('unused categories imports removed', () {
      for (final f in [
        'lib/features/home/map_search_screen.dart',
        'lib/features/worker/worker_screens.dart'
      ]) {
        expect(File(f).readAsStringSync(),
            isNot(contains("data/categories.dart")));
      }
    });
  });
}
