import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';

import 'package:hunar_near_me/main.dart';
import 'package:hunar_near_me/screens/scr_001_welcome.dart';
import 'package:hunar_near_me/features/location/location_picker.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_login_screen.dart';
import 'package:hunar_near_me/features/home/home_screens.dart';
import 'package:hunar_near_me/screens/scr_173_video_call.dart';
import 'package:hunar_near_me/screens/scr_069_customer_profile.dart';
import 'package:hunar_near_me/screens/scr_074_chat_inbox.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/router/app_router.dart';

void main() {
  testWidgets('App opens on the Welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HunarApp()));
    await tester.pumpAndSettle();
    expect(find.text('Find trusted skilled professionals near you'),
        findsOneWidget);
  });

  testWidgets('Home screen renders when location is selected',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider('Electrician').overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Services'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Location selection continues through search and request',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workersProvider('Electrician').overrideWith((ref) async => []),
        ],
        child: const HunarApp(),
      ),
    );
    appRouter.go('/home');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose your location'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm location'), findsOneWidget);
    await tester.tap(find.text('Confirm location'));
    await tester.pumpAndSettle();
    expect(find.text('Services'), findsOneWidget);

    await tester.tap(find.text('Search service or place'));
    await tester.pumpAndSettle();
    expect(find.text('No workers found in your area'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Post a request'));
    await tester.pumpAndSettle();
    expect(find.text('New request'), findsOneWidget);
    await tester.enterText(
        find.byType(TextField).first, 'Please fix my ceiling fan');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('What price do you offer?'), findsOneWidget);
    expect(tester.takeException(), isNull);

    appRouter.go('/home');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.pumpAndSettle();
    expect(find.text('Chats'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Customer profile tab renders without a blank screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scr069CustomerProfile()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Chat inbox tab renders without a blank screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scr074ChatInbox()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chats'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Welcome screen supports prototype negative margins',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scr001Welcome()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Welcome screen exposes the protected admin sign-in entry',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('Admin sign in'), findsOneWidget);
  });

  testWidgets('Admin login screen explains role-based access',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AdminLoginScreen()),
      ),
    );
    expect(find.text('Admin email'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining('regular customer account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin login rejects any other email before authentication',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AdminLoginScreen()),
      ),
    );
    await tester.enterText(
        find.byType(TextFormField).at(0), 'other@example.com');
    await tester.enterText(
        find.byType(TextFormField).at(1), 'test-only-invalid-password');
    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Only the designated admin email can sign in here.'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Location picker stays open when Maps key is not configured',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LocationPickerScreen())),
    );
    await tester.pump();
    expect(
      find.textContaining(
          'Google map is unavailable until its Android Maps key is configured.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Location search shows results that can be selected',
      (WidgetTester tester) async {
    final previousPlatform = GeocodingPlatform.instance;
    GeocodingPlatform.instance = _FakeGeocodingPlatform();
    if (previousPlatform != null) {
      addTearDown(() => GeocodingPlatform.instance = previousPlatform);
    }

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LocationPickerScreen())),
    );
    await tester.enterText(find.byType(TextField).first, 'F-7');
    await tester.tap(find.byTooltip('Search places'));
    await tester.pumpAndSettle();

    expect(find.textContaining('F-7 Markaz'), findsOneWidget);
    expect(find.textContaining('Blue Area'), findsOneWidget);

    await tester.tap(find.textContaining('F-7 Markaz'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      contains('F-7 Markaz'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Signup can switch to email verification with optional phone',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SignupScreen(role: 'customer')),
      ),
    );

    await tester.tap(find.text('Email + password'));
    await tester.pumpAndSettle();

    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Mobile Number (optional)'), findsOneWidget);
    expect(find.text('Send verification link'), findsOneWidget);
  });

  testWidgets('Video call prototype renders without an exception',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scr173VideoCall()));
    await tester.pumpAndSettle();

    expect(find.text('Ali Raza'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}

class _FakeGeocodingPlatform extends GeocodingPlatform {
  @override
  Future<List<Location>> locationFromAddress(String address) async => [
        Location(
          latitude: 33.7215,
          longitude: 73.054,
          timestamp: DateTime.utc(2025),
        ),
        Location(
          latitude: 33.7,
          longitude: 73.1,
          timestamp: DateTime.utc(2025),
        ),
      ];

  @override
  Future<List<Placemark>> placemarkFromCoordinates(
    double latitude,
    double longitude,
  ) async =>
      [
        Placemark(
          name: latitude > 33.71 ? 'F-7 Markaz' : 'Blue Area',
          street: 'Main Road',
          subLocality: latitude > 33.71 ? 'F-7' : 'G-7',
          locality: 'Islamabad',
        ),
      ];
}
