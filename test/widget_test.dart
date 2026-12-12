// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hunar_near_me/main.dart';
import 'package:hunar_near_me/screens/scr_001_welcome.dart';
import 'package:hunar_near_me/features/location/location_picker.dart';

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
}
