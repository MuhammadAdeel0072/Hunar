import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/booking_logic.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/models/models.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';
import 'package:hunar_near_me/features/home/home_screens.dart';
import 'package:hunar_near_me/features/home/map_search_screen.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart';
import 'package:hunar_near_me/features/profile/profile_extras.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Decode the logo + category icons before the golden capture so the
/// image does not depend on asset-cache state / host speed (the same
/// screen rendered with blank icon boxes when captured uncached).
Future<void> _precacheHomeAssets(WidgetTester tester) async {
  await tester.runAsync(() async {
    final context = tester.element(find.byType(MaterialApp));
    for (final asset in const [
      'assets/logo/hunar_logo.png',
      'assets/images/cat_electrician.png',
      'assets/images/cat_plumber.png',
      'assets/images/cat_acrepair.png',
      'assets/images/cat_mechanic.png',
      'assets/images/cat_painter.png',
      'assets/images/cat_carpenter.png',
      'assets/images/cat_cleaning.png',
      'assets/images/cat_tutor.png',
    ]) {
      await precacheImage(AssetImage(asset), context);
    }
  });
  await tester.pump();
}

/// Isolated live-worker fixture (production has no seed workers).
Worker _worker({
  String id = 'worker_fixture_1',
  String name = 'Fixture Worker',
  String service = 'Electrician',
  double lat = 33.6844,
  double lng = 73.0479,
  double radiusKm = 15,
  int baseFee = 500,
}) =>
    Worker(
      id: id,
      name: name,
      service: service,
      areaLabel: 'Islamabad',
      rating: 4.8,
      reviewCount: 21,
      baseFee: baseFee,
      lat: lat,
      lng: lng,
      radiusKm: radiusKm,
      available: true,
      verified: true,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalProfile.instance.resetForTest();
  });

  group('live workers near the customer (v5.1.5)', () {
    test('workers inside their radius near Islamabad are listed', () {
      final near = filterWorkers(
        [
          _worker(id: 'isb1', lat: 33.70, lng: 73.05),
          _worker(id: 'isb2', service: 'Plumber', lat: 33.66, lng: 73.02),
          // Lahore worker with a small radius: not relocated to
          // Islamabad, simply out of range there.
          _worker(
              id: 'lhr1', lat: 31.4697, lng: 74.2728, radiusKm: 10),
        ],
        category: 'All',
        loc: const LocationPoint(lat: 33.6844, lng: 73.0479),
      );
      expect(near.map((w) => w.id), containsAll(['isb1', 'isb2']));
      expect(near.map((w) => w.id), isNot(contains('lhr1')));
      for (final w in near) {
        expect((w.lat - 33.6844).abs(), lessThan(0.1));
        expect((w.lng - 73.0479).abs(), lessThan(0.1));
      }
      // Near Lahore the Lahore worker is in range instead.
      final lahore = filterWorkers(
        [_worker(id: 'lhr1', lat: 31.4697, lng: 74.2728, radiusKm: 10)],
        category: 'All',
        loc: const LocationPoint(lat: 31.4697, lng: 74.2728),
      );
      expect(lahore.single.id, 'lhr1');
    });

    test('category filter is honest (no empty->all fallback)', () {
      final live = [
        _worker(id: 'e1'),
        _worker(id: 'e2', name: 'Second Electrician'),
        _worker(id: 'p1', service: 'Plumber'),
      ];
      expect(filterWorkers(live, category: 'Electrician').length, 2);
      expect(filterWorkers(live, category: 'All').length, 3);
      expect(filterWorkers(live, category: 'NoSuchTrade'), isEmpty);
      expect(filterWorkers(const [], category: 'Electrician'), isEmpty);
    });

    testWidgets('home shows live workers from the provider', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          workersProvider.overrideWith(
              (ref, category) => Stream.value([_worker()])),
          connectionStatusProvider.overrideWith(
              (ref) => const ConnectionStatus.connected(signedIn: true)),
          categoriesProvider
              .overrideWith((ref) => Stream.value(const ['Electrician'])),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(find.text('Fixture Worker'), 220,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('Fixture Worker'), findsOneWidget);
      expect(find.text('Demo'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home with no backend shows a genuine error, no samples',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: HomeScreen())));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.scrollUntilVisible(
          find.text('Live workers could not be loaded'), 220,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('Live workers could not be loaded'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(find.text('Demo'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home request card opens the request flow', (tester) async {
      _phoneSize(tester);
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
        GoRoute(
            path: '/request/new',
            builder: (_, __) =>
                const Scaffold(body: Center(child: Text('New request form')))),
      ]);
      await tester.pumpWidget(
          ProviderScope(child: MaterialApp.router(routerConfig: router)));
      await tester.pump();
      await tester.tap(find.text('Post a request and get offers'));
      await tester.pumpAndSettle();
      expect(find.text('New request form'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('map pins + sheet workers near centre, chat in card',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          connectionStatusProvider.overrideWith(
              (ref) => const ConnectionStatus.connected(signedIn: true)),
          categoriesProvider
              .overrideWith((ref) => Stream.value(const ['Electrician'])),
        ],
        child: MaterialApp(
            home: MapSearchScreen(showTiles: false, debugWorkers: [
              _worker(lat: 31.4697, lng: 74.2728)
            ])),
      ));
      await tester.pump();
      expect(find.textContaining('Rs. 500'), findsWidgets);
      expect(find.textContaining('Nearby workers'), findsOneWidget);
      expect(find.text('Fixture Worker'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('back navigation (v5.1.5)', () {
    testWidgets('chat thread has visible back button that pops',
        (tester) async {
      _phoneSize(tester);
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (_, __) => Scaffold(
                  body: Center(
                    child: Builder(
                      builder: (context) => FilledButton(
                        onPressed: () => context.push('/chat/cust1_work9'),
                        child: const Text('Open chat'),
                      ),
                    ),
                  ),
                )),
        GoRoute(
            path: '/chat/:id',
            builder: (_, s) => ChatRoomScreen(chatId: s.pathParameters['id']!)),
        GoRoute(path: '/chats', builder: (_, __) => const ChatInboxScreen()),
      ]);
      await tester.pumpWidget(
          ProviderScope(child: MaterialApp.router(routerConfig: router)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open chat'));
      await tester.pumpAndSettle();
      expect(find.byType(ChatRoomScreen), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Open chat'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'worker profile without backend: could-not-load state, '
        'back returns', (tester) async {
      _phoneSize(tester);
      final router = GoRouter(routes: [
        GoRoute(
            path: '/',
            builder: (_, __) => Scaffold(
                  body: Center(
                    child: Builder(
                      builder: (context) => FilledButton(
                        onPressed: () =>
                            context.push('/worker-profile/worker_fixture_1'),
                        child: const Text('Open profile'),
                      ),
                    ),
                  ),
                )),
        GoRoute(
            path: '/worker-profile/:id',
            builder: (_, s) =>
                WorkerProfileScreen(workerId: s.pathParameters['id']!)),
        GoRoute(
            path: '/chat/:id',
            builder: (_, s) => ChatRoomScreen(chatId: s.pathParameters['id']!)),
        GoRoute(path: '/chats', builder: (_, __) => const ChatInboxScreen()),
        GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
        GoRoute(
            path: '/request/new',
            builder: (_, __) => const Scaffold(body: Text('Request'))),
      ]);
      await tester.pumpWidget(
          ProviderScope(child: MaterialApp.router(routerConfig: router)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open profile'));
      await tester.pumpAndSettle();
      expect(find.byType(WorkerProfileScreen), findsOneWidget);
      expect(find.text('Profile could not be loaded'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(find.text('Chat'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Open profile'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('profile photo/edit/favourites/settings (v5.1.5)', () {
    testWidgets('edit profile saves name, bio, city and photo locally',
        (tester) async {
      _phoneSize(tester);
      // 1x1 transparent PNG.
      LocalProfile.instance.photoBase64 = base64Encode(base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII='));
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EditProfileScreen())));
      await tester.pumpAndSettle();
      expect(find.text('Add profile photo'), findsOneWidget);
      await tester.enterText(
          find.widgetWithText(TextField, 'Your name'), 'Muhammad Yasir');
      await tester.enterText(
          find.widgetWithText(
              TextField, 'For example: Looking for skilled help at home'),
          'BSSE student');
      await tester.enterText(
          find.widgetWithText(TextField, 'For example: Islamabad'),
          'Islamabad');
      await tester.tap(find.text('Save profile'));
      await tester.pumpAndSettle();
      expect(LocalProfile.instance.name, 'Muhammad Yasir');
      expect(LocalProfile.instance.city, 'Islamabad');
      expect(LocalProfile.instance.photoBytes, isNotNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('hunar_local_profile_v1'),
          contains('Muhammad Yasir'));
      expect(tester.takeException(), isNull);
    });

    testWidgets('favourite toggle + favourites list', (tester) async {
      _phoneSize(tester);
      await LocalProfile.instance.toggleFavourite('worker_fixture_1');
      expect(LocalProfile.instance.isFavourite('worker_fixture_1'), isTrue);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          workersProvider.overrideWith(
              (ref, category) => Stream.value([_worker()])),
        ],
        child: const MaterialApp(home: FavouritesScreen()),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Fixture Worker'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      await LocalProfile.instance.toggleFavourite('worker_fixture_1');
      await tester.pump();
      expect(find.textContaining('No favourite workers yet'), findsOneWidget);
    });

    testWidgets('saved addresses add + settings language/version',
        (tester) async {
      _phoneSize(tester);
      LocalProfile.instance.addresses
          .add({'label': 'Home', 'address': 'I-14, Islamabad'});
      await LocalProfile.instance.save();
      await tester.pumpWidget(const ProviderScope(
          child: MaterialApp(home: SavedAddressesScreen())));
      await tester.pumpAndSettle();
      expect(find.text('I-14, Islamabad'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: SettingsScreen())));
      await tester.pumpAndSettle();
      // English only: language row is display-only, no Urdu option.
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      await tester.scrollUntilVisible(
          find.textContaining('Version 5.1.11'), 120);
      expect(find.textContaining('Version 5.1.11'), findsOneWidget);
      expect(LocalProfile.instance.language, 'en');
      expect(tester.takeException(), isNull);
    });
  });

  group('customer loop (v5.1.5, live logic)', () {
    test('request -> offers -> accept -> booking -> complete', () {
      // Isolated fixtures for the live documents in the loop.
      final request = requestDocShape(
        customerId: 'cust1',
        category: 'Electrician',
        subService: 'Fan repair',
        description: 'Ceiling fan repair',
        location: const {'areaLabel': 'Islamabad'},
        geo: const {'lat': 33.6844, 'lng': 73.0479},
        proposedPrice: 800,
        notifiedWorkerIds: const ['worker_fixture_1', 'worker_fixture_2'],
        expiresAt: 't-exp',
        createdAt: 't1',
      );
      expect(request['status'], 'open');
      expect(request['notifiedCount'], 2);

      final offers = <({String id, Map<String, dynamic> data})>[
        (
          id: offerDocId('req1', 'worker_fixture_1'),
          data: offerDocShape(
            requestId: 'req1',
            workerId: 'worker_fixture_1',
            workerName: 'Fixture Worker',
            category: 'Electrician',
            price: 700,
            createdAt: 't2',
          )
        ),
        (
          id: offerDocId('req1', 'worker_fixture_2'),
          data: offerDocShape(
            requestId: 'req1',
            workerId: 'worker_fixture_2',
            workerName: 'Second Worker',
            category: 'Electrician',
            price: 750,
            createdAt: 't2',
          )
        ),
      ];
      expect(offers.every((o) => bidActive(o.data)), isTrue);

      final plan = winnerSelectionPlan(
          offers: offers, winnerOfferId: 'req1_worker_fixture_1');
      expect(plan['req1_worker_fixture_1'], 'accepted');
      expect(plan['req1_worker_fixture_2'], 'not_selected');

      final booking = bookingDocShape(
        requestId: 'req1',
        customerId: 'cust1',
        workerId: 'worker_fixture_1',
        workerName: 'Fixture Worker',
        category: 'Electrician',
        agreedPrice: 700,
        createdAt: 't3',
        offerId: 'req1_worker_fixture_1',
      );
      expect(booking['status'], 'awaiting_acceptance');
      // Only the assigned professional drives it to completion.
      expect(
          bookingTransitionAllowed(
              from: 'awaiting_acceptance',
              to: 'booked',
              isCustomer: false,
              isWorker: true),
          isTrue);
      expect(
          bookingTransitionAllowed(
              from: 'in_progress',
              to: 'completed',
              isCustomer: false,
              isWorker: true),
          isTrue);
      expect(
          bookingTransitionAllowed(
              from: 'in_progress',
              to: 'completed',
              isCustomer: true,
              isWorker: false),
          isFalse);
      expect(bookingHistoryGroup('completed'), 'done');
    });

    test('every worker gets their own chat thread; category offers match',
        () {
      final first = chatIdForPair('cust1', 'worker_fixture_1');
      final second = chatIdForPair('cust1', 'worker_fixture_2');
      expect(first, isNot(second));
      expect(chatIdForPair('worker_fixture_1', 'cust1'), first,
          reason: 'same pair, same thread from either side');
      final plumberOffers = [
        offerDocShape(
          requestId: 'req2',
          workerId: 'worker_fixture_3',
          workerName: 'Plumber One',
          category: 'Plumber',
          price: 900,
          createdAt: 't1',
        ),
      ];
      expect(
          plumberOffers.every((o) => o['category'] == 'Plumber'), isTrue);
      final request = requestDocShape(
        customerId: 'cust1',
        category: 'Plumber',
        subService: 'Leakage',
        description: 'Bathroom leakage',
        location: const {'areaLabel': 'Islamabad'},
        geo: const {'lat': 33.6844, 'lng': 73.0479},
        proposedPrice: 800,
        notifiedWorkerIds: const ['worker_fixture_3'],
        expiresAt: 't-exp',
        createdAt: 't1',
      );
      expect(request['category'], 'Plumber');
    });

    testWidgets(
        'offers screen without backend: genuine error, back present',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(const ProviderScope(
          child: MaterialApp(home: OffersScreen(requestId: 'req_fixture_1'))));
      await tester.pumpAndSettle();
      expect(find.text('Offers could not be loaded'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('goldens 360x740 (v5.1.5)', () {
    testWidgets('home without backend', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: HomeScreen())));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _precacheHomeAssets(tester);
      await expectLater(find.byType(HomeScreen),
          matchesGoldenFile('goldens/v515_home_360.png'));
    });
    testWidgets('map with no live workers', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
            home: MapSearchScreen(showTiles: false, debugWorkers: [])),
      ));
      await tester.pump();
      await expectLater(find.byType(MapSearchScreen),
          matchesGoldenFile('goldens/v515_map_360.png'));
    });
    testWidgets('worker profile backend unavailable', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(const ProviderScope(
          child: MaterialApp(
              home: WorkerProfileScreen(workerId: 'worker_fixture_1'))));
      await tester.pumpAndSettle();
      expect(find.text('Profile could not be loaded'), findsOneWidget);
      await expectLater(find.byType(WorkerProfileScreen),
          matchesGoldenFile('goldens/v515_worker_profile_360.png'));
    });
    testWidgets('chat thread backend unavailable with back button',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(const ProviderScope(
          child: MaterialApp(home: ChatRoomScreen(chatId: 'cust1_work9'))));
      await tester.pumpAndSettle();
      expect(find.text('Chat could not be loaded'), findsOneWidget);
      await expectLater(find.byType(ChatRoomScreen),
          matchesGoldenFile('goldens/v515_chat_360.png'));
    });
    testWidgets('edit profile', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: EditProfileScreen())));
      await tester.pumpAndSettle();
      await expectLater(find.byType(EditProfileScreen),
          matchesGoldenFile('goldens/v515_edit_profile_360.png'));
    });
  });
}
