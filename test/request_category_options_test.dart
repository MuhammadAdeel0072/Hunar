import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/request_options.dart';

void main() {
  group('category-specific request options', () {
    test('Cook gets cooking options, never repair/installation', () {
      final options = requestOptionsForCategory('Cook');
      expect(options, contains('Daily home cooking'));
      expect(options, contains('Event / party cooking'));
      expect(options, isNot(contains('Repair')));
      expect(options, isNot(contains('Installation')));
      expect(options, isNot(contains('Maintenance')));
    });

    test('each seeded trade gets its own related options', () {
      expect(requestOptionsForCategory('Painter'), contains('Full home paint'));
      expect(requestOptionsForCategory('Electrician'),
          contains('Wiring / short circuit'));
      expect(requestOptionsForCategory('Plumber'), contains('Leakage repair'));
      expect(
          requestOptionsForCategory('AC Repair'), contains('AC not cooling'));
      expect(requestOptionsForCategory('Mechanic'), contains('Battery'));
      expect(
          requestOptionsForCategory('Carpenter'), contains('Furniture repair'));
      expect(requestOptionsForCategory('Cleaning'),
          contains('Full home cleaning'));
      expect(requestOptionsForCategory('Tailor'),
          contains('Shalwar kameez stitching'));
      expect(requestOptionsForCategory('Gardener'),
          contains('Lawn mowing / trimming'));
    });

    test('admin-renamed categories still match by keyword', () {
      expect(requestOptionsForCategory('Home Cook'),
          contains('Daily home cooking'));
      expect(
          requestOptionsForCategory('AC Technician'), contains('Gas refill'));
      expect(requestOptionsForCategory('House Painting'),
          contains('Single room paint'));
    });

    test('unknown custom category falls back to generic options', () {
      expect(requestOptionsForCategory('Mason'), genericRequestOptions);
      expect(requestOptionsForCategory(''), genericRequestOptions);
    });

    test('changing category never keeps the previous trade option', () {
      // Painter pick must not be saved on a Cook request.
      expect(effectiveRequestOption('Cook', 'Wall repair + paint'),
          'Daily home cooking');
      expect(effectiveRequestOption('Cook', 'Repair'), 'Daily home cooking');
      // A valid pick for the same category is preserved.
      expect(effectiveRequestOption('Cook', 'Event / party cooking'),
          'Event / party cooking');
      expect(effectiveRequestOption('Painter', ''), 'Full home paint');
    });

    test('new request screen uses category options and saves the pick', () {
      final src =
          File('lib/features/request/request_form_screens.dart').readAsStringSync();
      expect(src, contains('categorySubOptionsProvider'));
      expect(src, contains('resolveRequestOptions(category, live[key]'));
      expect(src, contains("services.contains(_service) ? _service : ''"));
      expect(src, contains('subService: service'));
      expect(src, isNot(contains("static const _subs")));
    });

    test('what do you need is a single dropdown, not option chips', () {
      final src =
          File('lib/features/request/request_form_screens.dart').readAsStringSync();
      expect(src, contains('DropdownButtonFormField<String>'));
      expect(src, contains("ValueKey('what-do-you-need-\$category-"));
      expect(src, contains('DropdownMenuItem(value: s, child: Text(s))'));
      expect(src, isNot(contains('SelectChip(')));
    });

    test('admin stored subOptions win, empty shows Other, missing defaults',
        () {
      expect(
          resolveRequestOptions('Carpenter', ['Door repair', 'Shelf making'],
              hasStoredField: true),
          ['Door repair', 'Shelf making']);
      expect(resolveRequestOptions('Mason', const [], hasStoredField: true),
          ['Other']);
      expect(resolveRequestOptions('Carpenter', null, hasStoredField: false),
          contains('Furniture repair'));
      expect(resolveRequestOptions('Mason', null, hasStoredField: false),
          ['Other']);
    });

    test('sanitizeSubOptions trims, dedupes and caps', () {
      expect(
          sanitizeSubOptions([' Door repair ', 'door repair', 'x', 5, 'Shelf']),
          ['Door repair', 'Shelf']);
      expect(sanitizeSubOptions(List.generate(30, (i) => 'Option $i')).length,
          20);
      expect(sanitizeSubOptions('nope'), isEmpty);
    });

    test('admin categories form edits subOptions, rules validate list', () {
      final admin =
          File('lib/features/admin/admin_screens.dart').readAsStringSync();
      expect(admin, contains('What do you need? options'));
      expect(admin, contains("'subOptions': subOptions"));
      expect(admin, contains('Add option'));
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('request.resource.data.subOptions is list'));
      expect(rules, contains('request.resource.data.subOptions.size() <= 20'));
    });
  });
}
