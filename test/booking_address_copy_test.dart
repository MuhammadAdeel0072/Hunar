import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/request_details.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart'
    show approximatePlace;

void main() {
  // SRS 2.0 (FR-SYS-009) reverses the earlier rule that showed the
  // address before acceptance; rules-tests/privacy.test.mjs proves the
  // database refuses it.
  test('no address before confirmation, address after it', () {
    expect(bookingAddressVisible('awaiting_acceptance'), isFalse);
    expect(bookingAddressVisible('declined'), isFalse);
    expect(bookingAddressVisible('cancelled'), isFalse);
    for (final s in ['booked', 'on_the_way', 'in_progress', 'completed']) {
      expect(bookingAddressVisible(s), isTrue, reason: s);
    }
  });

  test('exact address read from request location', () {
    final a = bookingAddressOf(booking: const {}, request: const {
      'location': {
        'address': 'House 12, Street 3, G-11/2, Islamabad',
        'areaLabel': 'G-11',
        'landmark': 'Near park',
      }
    });
    expect(a.address, 'House 12, Street 3, G-11/2, Islamabad');
    expect(a.landmark, 'Near park');
  });

  test('booking detail has copy button with feedback', () {
    final src =
        File('lib/features/journey/journey_screens.dart').readAsStringSync();
    expect(src, contains("Key('copy-address')"));
    expect(src, contains('Clipboard.setData'));
    expect(src, contains('Address copied.'));
    expect(src, contains("'Customer address'"));
  });
  test('request and bid lists show an area and distance, no address', () {
    const request = {
      'location': {'areaLabel': 'G-11'},
      'geo': GeoPoint(33.70, 73.04),
    };
    expect(approximatePlace(request, const {'base': GeoPoint(33.67, 73.04)}),
        'G-11 • about 3 km away');
    expect(approximatePlace(request, const {'base': GeoPoint(33.70, 73.04)}),
        'G-11 • less than 1 km away');
    expect(approximatePlace(request, const {}), 'G-11');
    // An old request still holds an address; it is not shown.
    expect(
        approximatePlace(const {
          'location': {'areaLabel': 'G-11', 'address': 'House 12'}
        }, const {}),
        'G-11');
    final src =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(src, isNot(contains('customerAddressLine')));
  });

  test('directions open at the pin', () {
    expect(directionsUri(33.70153, 73.04387).toString(),
        'https://www.google.com/maps/dir/?api=1&destination=33.70153%2C73.04387');
  });
}
