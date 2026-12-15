import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/models/models.dart';
import 'package:hunar_near_me/core/location/place_suggestions.dart';
import 'package:hunar_near_me/core/location/suggestion_dropdown.dart';
import 'package:hunar_near_me/features/home/map_search_screen.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

const _nominatimJson = '''
[{"name":"Johar Town","display_name":"Johar Town, Lahore, Punjab, Pakistan",
"lat":"31.4697","lon":"74.2728","type":"suburb","class":"place",
"address":{"suburb":"Johar Town","city":"Lahore","state":"Punjab"}},
{"name":"Johar Town Block H","display_name":"Johar Town Block H, Lahore, Punjab, Pakistan",
"lat":"31.4650","lon":"74.2850","type":"neighbourhood","class":"place",
"address":{"city":"Lahore"}}]
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('live offer acceptance logic', () {
    // Isolated fixtures for live offer rows: accepting one offer
    // creates exactly one booking and closes every other active
    // bid; a counter-offer is recorded on the offer itself.
    final offers = <({String id, Map<String, dynamic> data})>[
      (
        id: 'req1_worker1',
        data: {'status': 'pending', 'price': 500, 'workerName': 'Worker One'}
      ),
      (
        id: 'req1_worker2',
        data: {'status': 'countered', 'price': 600, 'counterPrice': 550}
      ),
      (id: 'req1_worker3', data: {'status': 'declined', 'price': 450}),
    ];

    test('winner selection: one accepted, other active bids closed', () {
      final plan =
          winnerSelectionPlan(offers: offers, winnerOfferId: 'req1_worker1');
      expect(plan, {
        'req1_worker1': 'accepted',
        'req1_worker2': 'not_selected',
      });
      // Applying the plan leaves no active bid behind.
      for (final o in offers) {
        final status = plan[o.id] ?? o.data['status'];
        expect(bidActive({'status': status}), isFalse, reason: o.id);
      }
      expect(
          () => winnerSelectionPlan(
              offers: offers, winnerOfferId: 'req1_worker3'),
          throwsStateError,
          reason: 'a declined bid can never become the winner');
    });

    test('booking shape freezes the agreed price, one per request', () {
      final booking = bookingDocShape(
        requestId: 'req1',
        customerId: 'cust1',
        workerId: 'worker1',
        workerName: 'Worker One',
        category: 'Electrician',
        agreedPrice: agreedBidPrice(offers[1].data),
        createdAt: 't1',
        offerId: 'req1_worker2',
      );
      // A pending counter-offer never silently becomes the price:
      // only an explicitly accepted counter does.
      expect(booking['agreedPrice'], 600);
      expect(
          agreedBidPrice(
              {'price': 600, 'counterPrice': 550, 'counterAccepted': true}),
          550);
      expect(booking['status'], 'awaiting_acceptance');
      expect(bookingDocId('req1'), 'booking_req1');
      expect(offerDocId('req1', 'worker1'), 'req1_worker1');
    });
  });

  group('Place suggestions service', () {
    test('Pakistan-biased URI, parsing, distance and cache', () async {
      var calls = 0;
      final service = PlaceSuggestionService(fetcher: (uri) async {
        calls++;
        expect(uri.queryParameters['countrycodes'], 'pk');
        expect(uri.queryParameters['addressdetails'], '1');
        expect(uri.queryParameters['viewbox'], isNotNull);
        return _nominatimJson;
      });
      const centre = LatLng(31.4697, 74.2728);
      final first = await service.search('johar', centre);
      expect(first.length, 2);
      expect(first.first.name, 'Johar Town');
      expect(first.first.address, contains('Lahore'));
      expect(first.first.distanceKm, lessThan(0.1));
      final second = await service.search('johar', centre);
      expect(second.length, 2);
      expect(calls, 1, reason: 'repeat query served from cache');
      expect(await service.search('jo', centre), isEmpty,
          reason: 'under 3 chars never hits the API');
    });

    test('debouncer drops stale tasks, only latest runs', () async {
      final debouncer =
          SuggestionDebouncer(delay: const Duration(milliseconds: 30));
      final ran = <int>[];
      debouncer.run((gen) async => ran.add(1));
      debouncer.run((gen) async => ran.add(2));
      await Future<void>.delayed(const Duration(milliseconds: 90));
      expect(ran, [2]);
    });
  });

  testWidgets('Suggestion dropdown: typing shows rows, tap selects place',
      (tester) async {
    _phoneSize(tester);
    PlaceSuggestion? picked;
    final service =
        PlaceSuggestionService(fetcher: (_) async => _nominatimJson);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SuggestionDropdown(
          query: 'johar',
          centre: const LatLng(31.4697, 74.2728),
          service: service,
          onPlace: (p) => picked = p,
          onCurrentLocation: () {},
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Johar Town'), findsOneWidget);
    expect(find.textContaining('Lahore'), findsWidgets);
    await tester.tap(find.text('Johar Town'));
    expect(picked?.name, 'Johar Town');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Suggestion dropdown: service rows + no-results row',
      (tester) async {
    _phoneSize(tester);
    String? servicePicked;
    final service = PlaceSuggestionService(fetcher: (_) async => '[]');
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SuggestionDropdown(
          query: 'electrician',
          centre: const LatLng(31.4697, 74.2728),
          service: service,
          onPlace: (_) {},
          onCurrentLocation: () {},
          onService: (s) => servicePicked = s,
          // Live categories supplied by the caller; there is no
          // bundled category list behind the dropdown.
          serviceCategories: const ['Electrician', 'Plumber'],
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Electrician'), findsOneWidget);
    expect(find.textContaining('No place found'), findsOneWidget);
    await tester.tap(find.text('Electrician'));
    expect(servicePicked, 'Electrician');
  });

  testWidgets(
      'Suggestion dropdown: empty query shows current location, '
      'recents and popular areas', (tester) async {
    _phoneSize(tester);
    await RecentPlaces.add(const PlaceSuggestion(
        name: 'Gulberg',
        address: 'Gulberg, Lahore',
        point: LatLng(31.5204, 74.3587)));
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SuggestionDropdown(
          query: '',
          centre: const LatLng(31.4697, 74.2728),
          onPlace: (_) {},
          onCurrentLocation: () {},
          // Admin-configured popular areas supplied by the caller;
          // nothing is presented as popular by default.
          popularAreas: const {
            'Johar Town, Lahore': LatLng(31.4697, 74.2728),
          },
        ),
      ),
    ));
    await tester.pump();
    expect(find.text('Use my current location'), findsOneWidget);
    expect(find.text('Gulberg'), findsWidgets);
    expect(find.text('Johar Town, Lahore'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Offers screen: backend unavailable -> genuine error with retry, '
      'no sample offers', (tester) async {
    _phoneSize(tester);
    final router = GoRouter(routes: [
      GoRoute(
          path: '/',
          builder: (_, __) => const OffersScreen(requestId: 'req_fixture_1')),
      GoRoute(
          path: '/booking/:id',
          builder: (_, s) =>
              Scaffold(body: Text('Booking ${s.pathParameters['id']}'))),
      GoRoute(
          path: '/chat/:id',
          builder: (_, __) => const Scaffold(body: Text('Chat'))),
    ]);
    await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)));
    await tester.pump();
    expect(find.text('Offers could not be loaded'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.textContaining('Demo mode'), findsNothing);
    expect(find.text('Bilal Hussain'), findsNothing);
    expect(find.text('Accept'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Chats: backend unavailable -> genuine error with retry, '
      'no sample chats', (tester) async {
    _phoneSize(tester);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, __) => const ChatInboxScreen()),
      GoRoute(
          path: '/chat/:id',
          builder: (_, s) => ChatRoomScreen(chatId: s.pathParameters['id']!)),
      GoRoute(
          path: '/search',
          builder: (_, __) => const Scaffold(body: Text('Search'))),
      GoRoute(
          path: '/login',
          builder: (_, __) => const Scaffold(body: Text('Login'))),
    ]);
    await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)));
    await tester.pump();
    expect(find.text('Chats could not be loaded'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('View demo chats'), findsNothing);
    expect(find.text('Bilal Hussain'), findsNothing);
    expect(find.textContaining('Demo reply'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'Map screen at 360x740: search pill, live chips, sheet, '
      'genuine empty state when no live workers', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        connectionStatusProvider.overrideWith(
            (ref) => const ConnectionStatus.connected(signedIn: true)),
        categoriesProvider
            .overrideWith((ref) => Stream.value(const ['Electrician'])),
      ],
      child: const MaterialApp(
          home: MapSearchScreen(showTiles: false, debugWorkers: [])),
    ));
    await tester.pump();
    expect(find.text('Search here — area or service'), findsOneWidget);
    expect(find.text('Set home'), findsOneWidget);
    expect(find.text('Electrician'), findsWidgets);
    expect(find.textContaining('Nearby workers'), findsOneWidget);
    expect(find.text('Demo'), findsNothing);
    // No sample price/rating pins are invented for an empty map.
    expect(find.textContaining('Rs. 500'), findsNothing);
    // Free OSM basemap only: no satellite/layers toggle; clear
    // current-location button with tooltip (docs/FREE_MAP_LOCATION.md).
    expect(find.byIcon(Icons.layers_outlined), findsNothing);
    expect(find.byIcon(Icons.my_location), findsOneWidget);
    expect(find.byTooltip('Current location'), findsOneWidget);
    expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
    expect(find.byIcon(Icons.directions), findsOneWidget);
    // Expand the sheet: the genuine empty state, with real actions.
    await tester.drag(find.text('Nearby workers'), const Offset(0, -420));
    await tester.pumpAndSettle();
    expect(find.text('No live workers yet'), findsOneWidget);
    expect(find.text('Become a worker'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Golden: map screen 360x740', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(
          home: MapSearchScreen(showTiles: false, debugWorkers: [])),
    ));
    await tester.pump();
    await expectLater(find.byType(MapSearchScreen),
        matchesGoldenFile('goldens/v511_map_360.png'));
  });

  testWidgets('Golden: offers backend unavailable 360x740', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: OffersScreen(requestId: 'req_fixture_1')),
    ));
    await tester.pump();
    expect(find.text('Offers could not be loaded'), findsOneWidget);
    await expectLater(find.byType(OffersScreen),
        matchesGoldenFile('goldens/v511_offers_360.png'));
  });

  testWidgets('Golden: chat backend unavailable 360x740', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: ChatRoomScreen(chatId: 'cust1_work9')),
    ));
    await tester.pump();
    expect(find.text('Chat could not be loaded'), findsOneWidget);
    await expectLater(find.byType(ChatRoomScreen),
        matchesGoldenFile('goldens/v511_chat_360.png'));
  });

  test('live worker filtering: only approved workers, by live category',
      () {
    Worker fixture(String id, String service, {String status = 'approved'}) =>
        Worker(
          id: id,
          name: 'Worker $id',
          service: service,
          areaLabel: 'Johar Town, Lahore',
          rating: 4.5,
          reviewCount: 3,
          baseFee: 600,
          lat: 31.4697,
          lng: 74.2728,
          radiusKm: 10,
          available: true,
          verified: true,
          status: status,
        );
    final live = [
      fixture('w1', 'Electrician'),
      fixture('w2', 'Plumber'),
      fixture('w3', 'Electrician', status: 'under_review'),
    ];
    expect(filterWorkers(live, category: 'All').map((w) => w.id),
        containsAll(['w1', 'w2']));
    expect(filterWorkers(live, category: 'Electrician').single.id, 'w1');
    expect(filterWorkers(live, category: 'NoSuchTrade'), isEmpty,
        reason: 'an unmatched category is honestly empty, never '
            'backfilled with sample workers');
    expect(filterWorkers(const [], category: 'All'), isEmpty);
  });
}
