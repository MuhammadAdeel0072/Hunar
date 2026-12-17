import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/category_icons.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';

void main() {
  group('category icon picker', () {
    test('stored icon wins, empty/unknown falls back to keyword', () {
      expect(categoryIconFor('Plumber', 'solar'), Icons.solar_power_outlined);
      expect(categoryIconFor('Plumber', ''), Icons.plumbing_outlined);
      expect(categoryIconFor('Plumber', 'bogus'), Icons.plumbing_outlined);
      expect(categoryIconFor('Zebra rental', null), Icons.handyman_outlined);
      expect(isValidCategoryIconKey(''), isTrue);
      expect(isValidCategoryIconKey('solar'), isTrue);
      expect(isValidCategoryIconKey('bogus'), isFalse);
      expect(categoryIconChoices.length, greaterThanOrEqualTo(24));
    });

    test('rules whitelist matches curated keys, lists use stored icon', () {
      final rules = File('firestore.rules').readAsStringSync();
      for (final c in categoryIconChoices) {
        expect(rules, contains("'${c.key}'"), reason: c.key);
      }
      final providers = File('lib/core/data/providers.dart').readAsStringSync();
      expect(providers, contains('categoryIconsProvider'));
      for (final f in [
        'lib/features/home/home_screens.dart',
        'lib/features/home/map_search_screen.dart',
        'lib/features/journey/journey_screens.dart',
        'lib/features/auth/auth_screens.dart',
        'lib/features/auth/profession_picker.dart',
      ]) {
        expect(File(f).readAsStringSync(), contains('categoryIconFor'),
            reason: f);
      }
      final admin =
          File('lib/features/admin/admin_screens.dart').readAsStringSync();
      expect(admin, contains("'icon': icon"));
      expect(admin, contains('categoryIconChoices'));
    });

    testWidgets('editor: one option field, add chip, pick icon',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: AdminCategoryEditorSheet(
              isNew: true,
              initialName: '',
              initialPricing: 'negotiable',
              initialOptions: ['Leak repair'],
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Add an option'), findsOneWidget);
      expect(find.byType(InputChip), findsOneWidget);
      expect(find.text('Auto'), findsOneWidget);
      final field = find.widgetWithText(TextField, 'Add an option');
      await tester.scrollUntilVisible(field, 120,
          scrollable: find.byType(Scrollable).first);
      await tester.enterText(field, 'Tap fitting');
      await tester.tap(find.widgetWithText(OutlinedButton, 'Add option'));
      await tester.pumpAndSettle();
      expect(find.byType(InputChip), findsNWidgets(2));
      final save = find.widgetWithText(FilledButton, 'Save');
      expect(tester.getRect(save).bottom, lessThanOrEqualTo(740 - 260 + 1));
      expect(tester.takeException(), isNull);
    });
  });
}
