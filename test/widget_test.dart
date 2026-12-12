import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hunar_near_me/main.dart';
import 'package:hunar_near_me/screens/scr_001_welcome.dart';
import 'package:hunar_near_me/features/location/location_picker.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';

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

  testWidgets('Location picker stays open when Maps key is not configured',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LocationPickerScreen())),
    );
    await tester.pump();
    expect(
      find.text(
          'Map is not configured yet. Search for a place or choose a saved area below.'),
      findsOneWidget,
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
}
