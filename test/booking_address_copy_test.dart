import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';

void main() {
  test('address only after both sides accepted', () {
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
}
