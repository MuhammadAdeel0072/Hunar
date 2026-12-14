import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hunar_near_me/core/location/free_map.dart';
import 'package:hunar_near_me/features/home/map_search_screen.dart';
import 'package:hunar_near_me/features/location/location_picker.dart';
import 'package:latlong2/latlong.dart';

const _mapFiles = [
  'lib/features/home/map_search_screen.dart',
  'lib/features/location/location_picker.dart',
  'lib/features/chat/chat_screens.dart',
];

void main() {
  group('Free map tiles (OSM pilot)', () {
    test('single shared OSM tile config, no subdomains, attribution', () {
      expect(freeMapTileUrlTemplate,
          'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
      expect(freeMapTileUrlTemplate, isNot(contains('{s}')));
      expect(freeMapAttribution, '© OpenStreetMap contributors');
      expect(freeMapUserAgentPackageName, 'pk.hunarnearme.hunar_near_me');
      expect(freeMapMaxNativeZoom, 19);
    });

    test('every map surface uses the shared config; no CARTO/Esri left', () {
      for (final f in _mapFiles) {
        final s = File(f).readAsStringSync();
        expect(s, contains('freeMapTileUrlTemplate'), reason: f);
        expect(s, contains('freeMapUserAgentPackageName'), reason: f);
        expect(s, contains('freeMapAttribution'), reason: f);
        expect(s, isNot(contains('cartocdn')), reason: f);
        expect(s, isNot(contains('arcgisonline')), reason: f);
        expect(s, isNot(contains('subdomains')), reason: f);
        expect(s, isNot(contains('Satellite view')), reason: f);
      }
      // The URL literal itself lives in exactly one place.
      final hits = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => f.readAsStringSync().contains('tile.openstreetmap.org'))
          .map((f) => f.path)
          .toList();
      expect(hits, ['lib/core/location/free_map.dart']);
    });
  });

  group('Current-location outcome logic (pure)', () {
    test('granted: whileInUse and always, service on', () {
      for (final p in [
        LocationPermission.whileInUse,
        LocationPermission.always
      ]) {
        expect(currentLocationOutcome(serviceEnabled: true, permission: p),
            CurrentLocationOutcome.granted);
      }
    });

    test('denied / deniedForever / service disabled / undetermined', () {
      expect(
          currentLocationOutcome(
              serviceEnabled: true, permission: LocationPermission.denied),
          CurrentLocationOutcome.denied);
      expect(
          currentLocationOutcome(
              serviceEnabled: true,
              permission: LocationPermission.deniedForever),
          CurrentLocationOutcome.deniedForever);
      // Service-off wins even with permission granted or denied forever.
      for (final p in LocationPermission.values) {
        expect(currentLocationOutcome(serviceEnabled: false, permission: p),
            CurrentLocationOutcome.serviceDisabled);
      }
      expect(
          currentLocationOutcome(
              serviceEnabled: true,
              permission: LocationPermission.unableToDetermine),
          CurrentLocationOutcome.failure);
    });

    test('messages are distinct and always keep the manual fallback', () {
      const fallback = 'Search for an area on the map instead.';
      expect(
          currentLocationMessage(CurrentLocationOutcome.granted,
              manualFallback: fallback),
          isNull);
      final disabled = currentLocationMessage(
          CurrentLocationOutcome.serviceDisabled,
          manualFallback: fallback)!;
      final denied = currentLocationMessage(CurrentLocationOutcome.denied,
          manualFallback: fallback)!;
      final forever = currentLocationMessage(
          CurrentLocationOutcome.deniedForever,
          manualFallback: fallback)!;
      final failure = currentLocationMessage(CurrentLocationOutcome.failure,
          manualFallback: fallback)!;
      expect(disabled, contains('Location services are off'));
      expect(denied, contains('Location permission is off'));
      expect(forever, contains('blocked'));
      expect(forever, contains('Settings'));
      expect(failure, contains('not found'));
      for (final m in [disabled, denied, failure]) {
        expect(m, endsWith(fallback));
      }
      // Denied-forever keeps the fallback too (lower-cased after "or").
      expect(forever.toLowerCase(),
          contains('search for an area on the map instead.'));
      expect({disabled, denied, forever, failure}.length, 4);
    });

    test('marker shows only after a successful fix', () {
      expect(showCurrentLocationMarker(null), isFalse);
      expect(showCurrentLocationMarker(const LatLng(31.47, 74.27)), isTrue);
    });

    test('one-shot only: no stream/background/upload APIs in map screens', () {
      for (final f in _mapFiles.take(2)) {
        final s = File(f).readAsStringSync();
        expect(s, contains('getCurrentPosition'), reason: f);
        expect(s, isNot(contains('getPositionStream')), reason: f);
        expect(s, isNot(contains('getLastKnownPosition')), reason: f);
        expect(s, contains('showCurrentLocationMarker(_myPosition)'),
            reason: f);
        expect(s, contains("tooltip: 'Current location'"), reason: f);
        expect(s, contains('CurrentLocationIcon'), reason: f);
        expect(s, isNot(contains('explore_outlined')), reason: f);
      }
    });

    test('iOS usage description present; Android permissions kept', () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('NSLocationWhenInUseUsageDescription'));
      expect(plist, isNot(contains('NSLocationAlways')));
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('ACCESS_FINE_LOCATION'));
      expect(manifest, contains('ACCESS_COARSE_LOCATION'));
      expect(manifest, isNot(contains('ACCESS_BACKGROUND_LOCATION')));
    });
  });

  group('Current-location button and marker widgets', () {
    testWidgets('icon: my_location idle, spinner while locating',
        (tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(body: CurrentLocationIcon(loading: false))));
      expect(find.byIcon(Icons.my_location), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(body: CurrentLocationIcon(loading: true))));
      expect(find.byIcon(Icons.my_location), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
        'map search: current-location button, attribution, no satellite '
        'toggle, no my-position marker before a fix', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
            home: MapSearchScreen(showTiles: false, debugWorkers: [])),
      ));
      await tester.pump();
      expect(find.byIcon(Icons.my_location), findsOneWidget);
      expect(find.byTooltip('Current location'), findsOneWidget);
      expect(find.byIcon(Icons.layers_outlined), findsNothing);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      // No misleading centre dot before any GPS fix.
      expect(find.byType(CurrentLocationMarker), findsNothing);
      // Manual fallback UI is intact: search + zoom controls.
      expect(find.text('Search here — area or service'), findsOneWidget);
      expect(find.byTooltip('Zoom in'), findsOneWidget);
      expect(find.byTooltip('Zoom out'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'location picker: current-location button, attribution, centre pin '
        'fallback, no my-position marker before a fix', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: LocationPickerScreen(showTiles: false)),
      ));
      await tester.pump();
      expect(find.byIcon(Icons.my_location), findsOneWidget);
      expect(find.byTooltip('Current location'), findsOneWidget);
      expect(find.byIcon(Icons.layers_outlined), findsNothing);
      expect(find.text('© OpenStreetMap contributors'), findsOneWidget);
      expect(find.byType(CurrentLocationMarker), findsNothing);
      // Manual fallback intact: search, pin, confirm.
      expect(find.text('Search here — find a place'), findsOneWidget);
      expect(find.text('Confirm location'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
