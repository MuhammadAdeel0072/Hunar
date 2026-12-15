import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/worker/profile_completeness.dart';
void main() {
  test('missing bio names field, current count, chars to add', () {
    final m = missingProfileFields(
        contactPhone: '03001234567', displayName: 'Ali Khan',
        categories: ['Plumber'], areaLabel: 'G-9', bio: 'Plumber',
        experienceYears: 2, radiusKm: 10, baseFee: 500,
        services: [{'name': 'Repair', 'price': 500}]);
    expect(m.single, contains('About your work description in Worker Profile'));
    expect(m.single, contains('currently 7 of 20'));
    expect(m.single, contains('add 13 more'));
  });
  test('worker edit shows counter/helper/focus; admin card shows bio', () {
    final w = File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(w, contains('/ \$minBioLength characters'));
    expect(w, contains('Add About your work description'));
    expect(w, contains('_bioFocus.requestFocus()'));
    final a = File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(a, contains('Cannot approve yet: About your work'));
    expect(a, contains('Request info'));
  });
}
