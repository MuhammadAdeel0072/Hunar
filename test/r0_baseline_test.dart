// Behaviour R0 must not break (docs/R0_IMPLEMENTATION_PLAN.md, Task 10).
// The database side is in rules-tests/baseline.test.mjs.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/core/actor_navigation.dart';
import 'package:hunar_near_me/core/data/booking_logic.dart';
import 'package:hunar_near_me/core/data/providers.dart'
    show selectedLocationProvider;
import 'package:hunar_near_me/core/data/registration_fee_payment.dart';
import 'package:hunar_near_me/core/router/app_router.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';
import 'package:hunar_near_me/features/location/location_picker.dart';
import 'package:hunar_near_me/features/worker/profile_completeness.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart'
    show offerFailureReason;

void main() {
  group('FR-SYS-001, FR-SYS-002: access and restored sessions', () {
    String? go(String path, {bool signedIn = true, bool verified = true}) =>
        appRedirect(
            path: path,
            signedIn: signedIn,
            firebaseReady: true,
            emailVerified: verified,
            adminBuild: true,
            adminSessionUnlocked: false);

    test('a restored session opens the home of its role', () {
      expect(loginRouteForAccount(roles: ['customer']), '/home');
      expect(loginRouteForAccount(roles: ['worker']), '/worker');
      expect(loginRouteForAccount(roles: ['customer', 'worker']), '/home');
      expect(
          loginRouteForAccount(
              roles: ['customer'], adminClaim: true, adminBuild: true),
          '/admin-login');
    });

    test('signed out: private screens are closed', () {
      for (final p in ['/requests', '/chats', '/worker', '/worker/wallet']) {
        expect(go(p, signedIn: false), '/login', reason: p);
      }
      expect(go('/admin', signedIn: false), '/admin-login');
    });

    test('not verified: only verification and sign-in are open', () {
      expect(go('/home', verified: false), '/verify-email');
      expect(go('/worker', verified: false), '/verify-email');
      expect(go('/verify-email', verified: false), isNull);
      expect(go('/home'), isNull);
    });
  });

  test('FR-PRO-002: every missing profile item is named', () {
    final missing = missingWorkerFieldsFromDocs(const {}, null);
    expect(missing.length, greaterThanOrEqualTo(5));
    final withTrade = missingWorkerFieldsFromDocs(const {
      'categories': ['Electrician'],
      'displayName': 'Worker One',
    }, null);
    expect(withTrade.length, lessThan(missing.length));
  });

  test('FR-SYS-006: with no network every main action says it failed', () {
    final offline = FirebaseException(
        plugin: 'cloud_firestore', code: 'unavailable', message: 'offline');
    final messages = {
      'accept a job': bookingUpdateErrorMessage(offline, 'booked'),
      'complete a job': bookingUpdateErrorMessage(offline, 'completed'),
      'send a quotation': offerFailureReason('unavailable'),
      'send a message': chatErrorMessage(offline),
      'pay the fee': registrationFeePaymentErrorMessage(offline),
      'administrator action': friendlyAdminError(offline),
    };
    for (final e in messages.entries) {
      expect(
          e.value.toLowerCase(), matches(RegExp('connection|network|internet')),
          reason: e.key);
      expect(e.value.toLowerCase(), isNot(contains('success')));
    }
  });

  testWidgets('FR-SYS-011: with location refused, the address is typed by hand',
      (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // The phone answers "denied" both when asked and when prompted.
    const geolocator = MethodChannel('flutter.baseflow.com/geolocator');
    final asked = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(geolocator,
        (call) async {
      asked.add(call.method);
      return call.method == 'isLocationServiceEnabled' ? true : 0;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(geolocator, null));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
          routerConfig: GoRouter(initialLocation: '/location', routes: [
        GoRoute(
            path: '/location',
            builder: (_, __) => const LocationPickerScreen(showTiles: false)),
        GoRoute(path: '/home', builder: (_, __) => const Text('Home')),
      ])),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Current location'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    // The refusal is explained and the manual way stays open.
    expect(asked, contains('requestPermission'));
    expect(
        find.text('Location permission is off. '
            'Search for a place or move the pin.'),
        findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Address (manual entry, optional)'),
        'House 5, Street 2');
    ScaffoldMessenger.of(tester.element(find.byType(LocationPickerScreen)))
        .removeCurrentSnackBar();
    await tester.pump();
    // The map's starting point is nobody's address: the pin must be
    // placed first (FR-CUS-013).
    await tester.tap(find.text('Confirm location'));
    await tester.pump();
    expect(container.read(selectedLocationProvider), isNull);
    ScaffoldMessenger.of(tester.element(find.byType(LocationPickerScreen)))
        .removeCurrentSnackBar();
    await tester.pump();
    await tester.drag(find.byType(FlutterMap), const Offset(60, 40));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Confirm location'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final chosen = container.read(selectedLocationProvider);
    expect(chosen?.address, 'House 5, Street 2');
    expect(chosen?.verified, isFalse);
    expect(find.text('Home'), findsOneWidget);
  });
}
