import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';

import 'package:hunar_near_me/main.dart';
import 'package:hunar_near_me/screens/scr_001_welcome.dart';
import 'package:hunar_near_me/features/location/location_picker.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_login_screen.dart';
import 'package:hunar_near_me/screens/scr_173_video_call.dart';

void main() {
  testWidgets('App opens on the Welcome screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HunarApp()));
    await tester.pumpAndSettle();
    expect(find.text('Find trusted skilled professionals near you'),
        findsOneWidget);
  });

  testWidgets('Welcome screen supports prototype negative margins',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scr001Welcome()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Welcome screen does not expose admin entry to regular users',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('Admin / Staff login'), findsNothing);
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
