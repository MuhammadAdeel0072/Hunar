// v5.1.8 workstream A, after demo removal: real data only. Empty,
// offline and error states are genuine (with retry / real next
// actions) and no sample workers are ever substituted, plus an
// honest live-connection indicator.
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/models/models.dart';
import 'package:hunar_near_me/core/widgets/connection_status.dart';
import 'package:hunar_near_me/features/home/home_screens.dart';
import 'package:hunar_near_me/features/home/map_search_screen.dart';
import 'package:hunar_near_me/features/profile/profile_extras.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Worker _real({
  String id = 'real_1',
  String name = 'Real Worker',
  String service = 'Electrician',
  bool available = true,
  double rating = 4.5,
  double lat = 31.4697,
  double lng = 74.2728,
  double radiusKm = 10,
}) =>
    Worker(
      id: id,
      name: name,
      service: service,
      areaLabel: 'Johar Town, Lahore',
      rating: rating,
      reviewCount: 12,
      baseFee: 600,
      lat: lat,
      lng: lng,
      radiusKm: radiusKm,
      available: available,
      verified: true,
    );

Widget _home({
  required List<Worker> workers,
  required ConnectionStatus connection,
  List<String> categories = const [],
  Object? workersError,
}) =>
    ProviderScope(
      overrides: [
        workersProvider.overrideWith((ref, category) => workersError != null
            ? Stream<List<Worker>>.error(workersError)
            : Stream.value(workers)),
        connectionStatusProvider.overrideWith((ref) => connection),
        categoriesProvider.overrideWith((ref) => Stream.value(categories)),
      ],
      child: const MaterialApp(home: HomeScreen()),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('connection probe (v5.1.8)', () {
    test('server answer means connected, with sign-in state kept', () async {
      final s = await probeConnection(signedIn: true, ping: () async {});
      expect(s.isConnected, isTrue);
      expect(s.headline, 'Connected to live server');
      expect(s.signedIn, isTrue);
    });

    test('timeout and unavailable mean offline, with the code kept', () async {
      final t = await probeConnection(
          signedIn: true, ping: () => throw TimeoutException('slow'));
      expect(t.isConnected, isFalse);
      expect(t.headline, 'Offline — live data unavailable');
      expect(t.detail, 'timeout');

      final u = await probeConnection(
          signedIn: false,
          ping: () => throw FirebaseException(
              plugin: 'cloud_firestore', code: 'unavailable'));
      expect(u.isConnected, isFalse);
      expect(u.detail, 'unavailable');
    });

    test('permission answer still proves the server responded', () async {
      final s = await probeConnection(
          signedIn: true,
          ping: () => throw FirebaseException(
              plugin: 'cloud_firestore', code: 'permission-denied'));
      expect(s.isConnected, isTrue);
      expect(s.detail, contains('permission-denied'));
    });

    test('Firebase never started is offline, never connected', () async {
      final s = await probeConnection(signedIn: false, ping: null);
      expect(s.isConnected, isFalse);
    });
  });

  group('worker filtering (v5.1.8)', () {
    test('approved but busy workers stay listed, available first', () {
      final list = filterWorkers(
        [
          _real(id: 'busy', name: 'Busy One', available: false, rating: 5),
          _real(id: 'free', name: 'Free One', available: true, rating: 4),
        ],
        category: 'All',
      );
      expect(list.map((w) => w.id), ['free', 'busy']);
    });

    test('category match ignores case and spaces', () {
      final list = filterWorkers([_real(service: ' electrician ')],
          category: 'Electrician');
      expect(list, hasLength(1));
    });

    test('workers outside their service radius are excluded', () {
      final list = filterWorkers(
        [_real(lat: 33.6844, lng: 73.0479, radiusKm: 5)],
        category: 'All',
        loc: const LocationPoint(lat: 31.4697, lng: 74.2728),
      );
      expect(list, isEmpty);
    });
  });

  group('connection indicator (v5.1.8)', () {
    testWidgets('connected state', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          connectionStatusProvider.overrideWith(
              (ref) => const ConnectionStatus.connected(signedIn: true)),
        ],
        child: const MaterialApp(home: Scaffold(body: ConnectionStatusCard())),
      ));
      await tester.pump();
      expect(find.text('Connected to live server'), findsOneWidget);
      expect(find.textContaining('come from the server'), findsOneWidget);
      expect(find.text('Offline — live data unavailable'), findsNothing);
    });

    testWidgets('offline state with reason', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          connectionStatusProvider.overrideWith((ref) =>
              const ConnectionStatus.offline(
                  signedIn: true, detail: 'timeout')),
        ],
        child: const MaterialApp(home: Scaffold(body: ConnectionStatusCard())),
      ));
      await tester.pump();
      expect(find.text('Offline — live data unavailable'), findsOneWidget);
      expect(find.text('timeout'), findsOneWidget);
    });

    testWidgets('settings shows the connection indicator', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          connectionStatusProvider.overrideWith(
              (ref) => const ConnectionStatus.connected(signedIn: true)),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ));
      await tester.pump();
      expect(find.text('Connected to live server'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('home live presentation (v5.1.8)', () {
    testWidgets('live but empty: genuine empty state, no sample workers',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_home(
        workers: const [],
        connection: const ConnectionStatus.connected(signedIn: true),
        categories: const ['Solar Panel', 'Electrician'],
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Live categories from Firestore, not a bundled list.
      expect(find.text('Solar Panel'), findsOneWidget);
      // Home discovery header/categories push the worker section below
      // the 360x740 fold (lazy ListView); scroll it into view first.
      await tester.scrollUntilVisible(find.text('No live workers yet'), 220,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('No live workers yet'), findsOneWidget);
      expect(
          find.textContaining('connected to the live server'), findsOneWidget);
      expect(find.text('Post a request'), findsOneWidget);
      expect(find.text('Become a worker'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      // The old misleading banner must not claim the server is unconfigured.
      expect(
          find.textContaining('until server setup is complete'), findsNothing);
      // No sample/demo section is substituted below the empty state.
      expect(find.text('Demo workers'), findsNothing);
      expect(find.text('Demo'), findsNothing);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('live categories empty: no bundled categories substituted',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_home(
        workers: const [],
        connection: const ConnectionStatus.connected(signedIn: true),
        categories: const [],
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Explore services'), findsOneWidget);
      expect(find.text('Electrician'), findsNothing);
      expect(find.text('Plumber'), findsNothing);
      expect(find.text('Tutor'), findsNothing);
      await tester.scrollUntilVisible(find.text('No live workers yet'), 220,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('No live workers yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('offline: offline state with code and retry, no samples',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_home(
        workers: const [],
        connection:
            const ConnectionStatus.offline(signedIn: true, detail: 'timeout'),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.scrollUntilVisible(
          find.text('Live workers could not be loaded'), 220,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('Live workers could not be loaded'), findsOneWidget);
      expect(find.text('Code: timeout'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No live workers yet'), findsNothing);
      expect(find.text('Demo workers'), findsNothing);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('query error: named code and retry, no samples',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_home(
        workers: const [],
        connection: const ConnectionStatus.connected(signedIn: true),
        workersError: FirebaseException(
            plugin: 'cloud_firestore', code: 'permission-denied'),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.scrollUntilVisible(
          find.text('Live workers could not be loaded'), 220,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('Live workers could not be loaded'), findsOneWidget);
      expect(find.text('Code: permission-denied'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Demo workers'), findsNothing);
      expect(find.text('Demo'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('real workers: real only, busy worker visible',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_home(
        workers: [_real(name: 'Real Busy Worker', available: false)],
        connection: const ConnectionStatus.connected(signedIn: true),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.scrollUntilVisible(find.text('Real Busy Worker'), 220,
          scrollable: find.byType(Scrollable).first);
      await tester.pump();
      expect(find.text('Real Busy Worker'), findsOneWidget);
      expect(find.text('Busy'), findsOneWidget);
      expect(find.text('Demo workers'), findsNothing);
      expect(find.text('Demo'), findsNothing);
      expect(find.text('No live workers yet'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('map live presentation (v5.1.8)', () {
    testWidgets('real workers on map: no sample workers anywhere',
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
            home: MapSearchScreen(showTiles: false, debugWorkers: [_real()])),
      ));
      await tester.pump();
      expect(find.text('Real Worker'), findsOneWidget);
      expect(find.text('Demo'), findsNothing);
      expect(find.text('Demo workers'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'zero real workers: genuine empty state with real actions, '
        'no sample section', (tester) async {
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
      // Expand the nearby sheet so the whole empty state is built.
      await tester.drag(find.text('Nearby workers'), const Offset(0, -420));
      await tester.pumpAndSettle();
      expect(find.text('No live workers yet'), findsOneWidget);
      expect(find.text('Post a request'), findsWidgets);
      expect(find.text('Become a worker'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Demo workers'), findsNothing);
      expect(find.text('Demo'), findsNothing);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(find.text('Chat (Demo)'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('offline on map: could-not-load state with code',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          connectionStatusProvider.overrideWith((ref) =>
              const ConnectionStatus.offline(
                  signedIn: true, detail: 'timeout')),
          categoriesProvider
              .overrideWith((ref) => Stream.value(const <String>[])),
        ],
        child: const MaterialApp(
            home: MapSearchScreen(showTiles: false, debugWorkers: [])),
      ));
      await tester.pump();
      await tester.drag(find.text('Nearby workers'), const Offset(0, -420));
      await tester.pumpAndSettle();
      expect(find.text('Live workers could not be loaded'), findsOneWidget);
      expect(find.text('Code: timeout'), findsOneWidget);
      expect(find.text('No live workers yet'), findsNothing);
      expect(find.text('Demo workers'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('favourites (v5.1.8)', () {
    testWidgets(
        'live favourites only; stale ids that no longer resolve '
        'to a live worker are not shown', (tester) async {
      _phoneSize(tester);
      LocalProfile.instance.favourites
        ..clear()
        ..addAll(['real_1', 'stale_worker_id']);
      addTearDown(() => LocalProfile.instance.favourites.clear());
      await tester.pumpWidget(ProviderScope(
        overrides: [
          workersProvider
              .overrideWith((ref, category) => Stream.value([_real()])),
        ],
        child: const MaterialApp(home: FavouritesScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Live workers'), findsOneWidget);
      expect(find.text('Real Worker'), findsOneWidget);
      expect(find.text('Demo workers'), findsNothing);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no live favourites: genuine empty state', (tester) async {
      _phoneSize(tester);
      LocalProfile.instance.favourites
        ..clear()
        ..add('stale_worker_id');
      addTearDown(() => LocalProfile.instance.favourites.clear());
      await tester.pumpWidget(ProviderScope(
        overrides: [
          workersProvider
              .overrideWith((ref, category) => Stream.value([_real()])),
        ],
        child: const MaterialApp(home: FavouritesScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('No favourite workers yet'), findsOneWidget);
      expect(find.text('Browse workers'), findsOneWidget);
      expect(find.text('Real Worker'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('favourites load error: error state with retry',
        (tester) async {
      _phoneSize(tester);
      LocalProfile.instance.favourites
        ..clear()
        ..add('real_1');
      addTearDown(() => LocalProfile.instance.favourites.clear());
      await tester.pumpWidget(ProviderScope(
        overrides: [
          workersProvider.overrideWith((ref, category) =>
              Stream<List<Worker>>.error(FirebaseException(
                  plugin: 'cloud_firestore', code: 'permission-denied'))),
        ],
        child: const MaterialApp(home: FavouritesScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
          find.text('Favourite workers could not be loaded'), findsOneWidget);
      expect(find.textContaining('Code: permission-denied'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
