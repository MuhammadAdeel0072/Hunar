// Creating a request (FR-CUS-009, 013, 017, 018) at 360x740.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/models/models.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/features/admin/admin_price_guides.dart';
import 'package:hunar_near_me/features/request/request_screens.dart';

const place = LocationPoint(
    lat: 33.70153,
    lng: 73.04387,
    address: 'House 5, Street 2',
    areaLabel: 'G-9',
    landmark: 'Blue gate');
const draft = RequestDraft(
    category: 'Electrician',
    subService: 'Switch / socket repair',
    description: 'The switch is hot',
    location: place);

void main() {
  late ProviderContainer container;

  Future<void> open(WidgetTester tester, String start,
      {RequestDraft? initial,
      List<Override> overrides = const [],
      Future<String> Function(RequestDraft)? publish}) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    if (initial != null) {
      container.read(requestDraftProvider.notifier).state = initial;
    }
    GoRoute page(String path, Widget child) =>
        GoRoute(path: path, builder: (_, __) => child);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
            theme: buildTheme(),
            routerConfig: GoRouter(initialLocation: start, routes: [
              page('/request/new', const CreateRequestScreen()),
              page('/request/price', const PriceScreen()),
              page('/request/review', ReviewRequestScreen(publish: publish)),
              page('/request/waiting/r1', const Text('Waiting page')),
            ]))));
    await tester.pumpAndSettle();
  }

  testWidgets('nothing is chosen for the customer, each gap is named',
      (tester) async {
    await open(tester, '/request/new');
    expect(find.text('Electrician'), findsNothing);
    expect(find.text('Choose a trade'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Choose the trade you need.'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Choose where the work is.'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(requestDraftProvider).description, '');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the service must be chosen by the customer', (tester) async {
    await open(tester, '/request/new', overrides: [
      selectedCategoryProvider.overrideWith((ref) => 'Electrician'),
      selectedLocationProvider.overrideWith((ref) => place),
    ]);
    await tester.enterText(find.byType(TextField), 'The switch is hot');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Choose the service or problem.'), findsWidgets);
    await tester.tap(find.text('Choose the service or problem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch / socket repair').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Do you have a budget?'), findsOneWidget);
    final d = container.read(requestDraftProvider);
    expect(d.subService, 'Switch / socket repair');
    expect(d.scheduledAt, isNull);
  });

  testWidgets('no budget is needed, and no guide is invented', (tester) async {
    await open(tester, '/request/price', initial: draft);
    expect(find.textContaining('Usual price'), findsNothing);
    await tester.tap(find.text('Review request'));
    await tester.pumpAndSettle();
    expect(container.read(requestDraftProvider).price, isNull);
    expect(find.text('No budget given'), findsOneWidget);
  });

  testWidgets('the configured guide is shown for its service', (tester) async {
    await open(tester, '/request/price', initial: draft, overrides: [
      categoryDataProvider.overrideWith((ref) => Stream.value({
            'electrician': {
              'priceGuides': {
                'Switch / socket repair': {
                  'minPkr': 400,
                  'maxPkr': 900,
                  'unit': 'per visit',
                  'from': Timestamp.fromDate(DateTime(2026)),
                }
              }
            }
          })),
    ]);
    expect(
        find.text('Usual price: Rs. 400 to Rs. 900 per visit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('Review request'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a whole amount'), findsOneWidget);
  });

  testWidgets('review shows everything and says who sees the address',
      (tester) async {
    await open(tester, '/request/review', initial: draft.withPrice(700));
    for (final text in [
      'Electrician • Switch / socket repair',
      'The switch is hot',
      'As soon as possible',
      'Rs. 700',
      'House 5, Street 2\nBlue gate',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    await tester.scrollUntilVisible(
        find.textContaining('only the approximate area (G-9)'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed publish keeps the request, then it can succeed',
      (tester) async {
    var calls = 0;
    await open(tester, '/request/review', initial: draft, publish: (d) async {
      if (++calls == 1) throw Exception('offline');
      return 'r1';
    });
    await tester.tap(find.text('Publish request'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing was sent', skipOffstage: false),
        findsOneWidget);
    expect(
        container.read(requestDraftProvider).description, 'The switch is hot');
    await tester.tap(find.text('Publish request'));
    await tester.pumpAndSettle();
    expect(find.text('Waiting page'), findsOneWidget);
    expect(container.read(requestDraftProvider).location, isNull);
  });

  testWidgets('a time that has passed since step 1 is caught', (tester) async {
    var published = false;
    await open(tester, '/request/review',
        initial: draft.copyWith(
            scheduledAt: DateTime.now().subtract(const Duration(minutes: 1))),
        publish: (d) async {
      published = true;
      return 'r1';
    });
    await tester.tap(find.text('Publish request'));
    await tester.pumpAndSettle();
    expect(published, isFalse);
    expect(find.textContaining('has not passed', skipOffstage: false),
        findsOneWidget);
  });

  testWidgets('staff set and remove a price guide', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Map<String, dynamic>? saved;
    await tester.pumpWidget(MaterialApp(
        home: AdminPriceGuidesScreen(
            categoryId: 'electrician',
            category: const {
              'name': 'Electrician',
              'subOptions': ['Fan']
            },
            save: (g) async => saved = g)));
    expect(find.text('Not set'), findsOneWidget);
    await tester.tap(find.text('Fan'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Lowest price (Rs.)'), '900');
    await tester.enterText(
        find.widgetWithText(TextField, 'Highest price (Rs.)'), '500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    await tester.enterText(
        find.widgetWithText(TextField, 'Highest price (Rs.)'), '1500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((saved!['Fan'] as Map)['maxPkr'], 1500);
    expect(find.text('Rs. 900 to Rs. 1,500 per visit'), findsOneWidget);
    await tester.tap(find.text('Fan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(saved, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
