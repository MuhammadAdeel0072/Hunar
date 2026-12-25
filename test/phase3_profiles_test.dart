import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart'
    show eligibleNotifiedWorkerIds, workerOffersCategory;
import 'package:hunar_near_me/core/data/providers.dart'
    show categoriesProvider;
import 'package:hunar_near_me/features/worker/profile_completeness.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart'
    show WorkerProfileEditScreen;

/// Phase 3: professional profiles, live multi-category selection,
/// completeness-gated submission and manual vetting workflow
/// (FR-PROF-001..005, FR-VERIF-003..007, FR-CAT-001..006).
/// CNIC upload (FR-VERIF-001/002) and portfolio media stay deferred
/// on the Spark pilot; nothing here touches Firebase.
void main() {
  group('sanitizeCategories', () {
    test('dedupes, trims and preserves selection order', () {
      expect(
        sanitizeCategories(
            [' Plumber ', 'Electrician', 'Plumber', ''], const []),
        ['Plumber', 'Electrician'],
      );
    });

    test('drops categories no longer in the live admin list', () {
      expect(
        sanitizeCategories(
          ['Electrician', 'Astrologer', 'Plumber'],
          ['Electrician', 'Plumber', 'Solar Panel Installation'],
        ),
        ['Electrician', 'Plumber'],
      );
    });

    test('keeps the selection when no live list exists yet', () {
      expect(sanitizeCategories(['Electrician'], const []), ['Electrician']);
    });

    test('caps at maxCategories', () {
      final many = [for (var i = 0; i < 15; i++) 'Cat$i'];
      expect(sanitizeCategories(many, const []).length, maxCategories);
    });
  });

  group('parseServicesStrict', () {
    test('parses valid lines, ignoring blanks', () {
      final r = parseServicesStrict('Fan repair: 500\n\nTap fixing: 800\n');
      expect(r.isValid, isTrue);
      expect(r.services, [
        {'name': 'Fan repair', 'price': 500},
        {'name': 'Tap fixing', 'price': 800},
      ]);
    });

    test('invalid lines are reported, never silently dropped', () {
      final r = parseServicesStrict(
          'Fan repair 500\n: 300\nWiring: abc\nFree check: 0\n'
          'Negative: -50\nGood: 100');
      expect(r.isValid, isFalse);
      expect(r.errors.length, 5);
      expect(r.services, [
        {'name': 'Good', 'price': 100},
      ]);
    });

    test('duplicate service names are an error', () {
      final r = parseServicesStrict('Fan repair: 500\nfan repair: 600');
      expect(r.isValid, isFalse);
      expect(r.errors.single, contains('twice'));
    });

    test('empty text yields no services and no errors', () {
      final r = parseServicesStrict('  \n');
      expect(r.isValid, isTrue);
      expect(r.services, isEmpty);
    });
  });

  group('missingProfileFields', () {
    List<String> missing({
      String displayName = 'Bilal Hussain',
      List<String> categories = const ['Electrician'],
      String areaLabel = 'Johar Town, Lahore',
      String bio = 'Certified electrician with home wiring experience.',
      int? experienceYears = 5,
      double? radiusKm = 10,
      int? baseFee = 500,
      List<Map<String, dynamic>> services = const [
        {'name': 'Fan repair', 'price': 500},
      ],
    }) =>
        missingProfileFields(
          contactPhone: '03001234567',
          displayName: displayName,
          categories: categories,
          areaLabel: areaLabel,
          bio: bio,
          experienceYears: experienceYears,
          radiusKm: radiusKm,
          baseFee: baseFee,
          services: services,
        );

    test('a complete profile has nothing missing', () {
      expect(missing(), isEmpty);
    });

    test('boundary values pass: 0 years, 0 fee, radius 1 and 50', () {
      expect(missing(experienceYears: 0, baseFee: 0, radiusKm: 1), isEmpty);
      expect(missing(radiusKm: 50), isEmpty);
    });

    test('each gap is itemised', () {
      final m = missing(
        displayName: 'Al',
        categories: const [],
        areaLabel: ' ',
        bio: 'too short',
        experienceYears: null,
        radiusKm: 51,
        baseFee: -1,
        services: const [],
      );
      expect(m.length, 8); // phone valid in helper; 8 other gaps
      expect(m.join('\n'), contains('At least one category'));
    });

    test('blank numerics and invalid services count as missing', () {
      expect(missing(experienceYears: null).length, 1);
      expect(missing(radiusKm: 0).length, 1);
      expect(
          missing(services: const [
            {'name': 'Free', 'price': 0},
          ]).length,
          1);
    });
  });

  group('multi-category eligibility', () {
    ({String id, Map<String, dynamic> data}) w(
            String id, Map<String, dynamic> data) =>
        (id: id, data: data);

    test('workerOffersCategory checks list and legacy mainTrade', () {
      expect(
          workerOffersCategory({
            'status': 'approved',
            'mainTrade': 'Electrician',
            'categories': ['Electrician', 'Plumber'],
            'approvedTrades': ['Electrician', 'Plumber'],
          }, 'Plumber'),
          isTrue);
      expect(
          workerOffersCategory(
              {'status': 'approved', 'mainTrade': 'Plumber'}, 'Plumber'),
          isTrue);
      expect(
          workerOffersCategory({
            'mainTrade': 'Electrician',
            'categories': ['Electrician'],
          }, 'Plumber'),
          isFalse);
      expect(workerOffersCategory({}, 'Plumber'), isFalse);
    });

    test('second selected category confers notification eligibility', () {
      final ids = eligibleNotifiedWorkerIds(
        workers: [
          w('multi', {
            'status': 'approved',
            'available': true,
            'mainTrade': 'Electrician',
            'categories': ['Electrician', 'Plumber'],
            'approvedTrades': ['Electrician', 'Plumber'],
          }),
          w('legacy', {
            'status': 'approved',
            'available': true,
            'mainTrade': 'Plumber',
          }),
          w('other', {
            'status': 'approved',
            'available': true,
            'mainTrade': 'Painter',
            'categories': ['Painter', 'Carpenter'],
          }),
          w('suspended', {
            'status': 'suspended',
            'available': true,
            'mainTrade': 'Plumber',
            'categories': ['Plumber'],
          }),
          w('unapproved', {
            'status': 'under_review',
            'available': true,
            'categories': ['Plumber'],
          }),
        ],
        category: 'Plumber',
        customerId: 'cust',
      );
      expect(ids, ['multi', 'legacy']);
    });
  });

  group('source guards', () {
    final rules = File('firestore.rules').readAsStringSync();
    final screen =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();

    test('rules bound categories and gate the submit transition', () {
      expect(rules, contains('function workerCategoriesOk(d)'));
      expect(rules, contains('d.categories.size() >= 1'));
      expect(rules, contains('d.categories.size() <= 10'));
      expect(rules, contains('d.mainTrade is string'));
      // Self-submit: draft/rejected -> under_review needs a verified
      // e-mail and at least one stored category.
      final submit = rules.substring(
          rules.indexOf("resource.data.status in ['draft', 'rejected']"));
      expect(submit, contains('contactVerified()'));
      expect(submit, contains('request.resource.data.categories.size() >= 1'));
      // contactVerified stays e-mail-only (Phase 2).
      expect(rules, contains('function contactVerified() { return emailVerified(); }'));
    });

    test('edit screen is live multi-select, e-mail-only, shows reason', () {
      expect(screen, contains('categoriesProvider'));
      expect(screen, contains('FilterChip'));
      expect(screen, contains("'categories': categories"));
      expect(screen, contains('categories.first'));
      expect(screen, contains('parseServicesStrict'));
      expect(screen, contains('missingProfileFields'));
      expect(screen, contains('_rejectReason'));
      expect(screen, contains('Resubmit for admin review'));
      // The old phone-or-e-mail gate and single hardcoded dropdown
      // are gone from this screen.
      expect(screen, isNot(contains('phoneNumber')));
      expect(screen, isNot(contains('phoneVerified')));
      expect(screen, isNot(contains('Main profession')));
    });
  });

  group('worker profile edit widget (no Firebase)', () {
    Future<void> pumpScreen(
        WidgetTester tester, List<String> liveCategories) async {
      tester.view.physicalSize = const Size(900, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            categoriesProvider
                .overrideWith((ref) => Stream.value(liveCategories)),
          ],
          child: const MaterialApp(home: WorkerProfileEditScreen()),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('live categories render as multi-select chips',
        (tester) async {
      await pumpScreen(
          tester, ['Electrician', 'Plumber', 'Solar Panel Installation']);
      // Admin-created category is selectable without an app update;
      // no bundled/starter list is substituted for the live list.
      expect(find.widgetWithText(FilterChip, 'Solar Panel Installation'),
          findsOneWidget);
      expect(find.textContaining('Starter list'), findsNothing);
      expect(find.textContaining('At least one category'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Electrician'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'Plumber'));
      await tester.pumpAndSettle();

      final chips = tester
          .widgetList<FilterChip>(find.byType(FilterChip))
          .where((c) => c.selected)
          .length;
      expect(chips, 2);
      // Completeness card no longer lists the category gap.
      expect(find.textContaining('At least one category'), findsNothing);
      expect(find.text('Profile incomplete'), findsOneWidget);
    });

    testWidgets(
        'empty live list is a genuine empty state: no bundled '
        'categories are substituted', (tester) async {
      await pumpScreen(tester, const []);
      expect(find.byType(FilterChip), findsNothing);
      expect(find.widgetWithText(FilterChip, 'Electrician'), findsNothing);
      expect(find.widgetWithText(FilterChip, 'Plumber'), findsNothing);
      expect(
          find.textContaining('No service categories are available yet'),
          findsOneWidget);
      // The profile still reports the missing category honestly.
      expect(find.textContaining('At least one category'), findsOneWidget);
    });
  });
}
