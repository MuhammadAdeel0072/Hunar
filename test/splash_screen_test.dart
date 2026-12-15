import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/splash/splash_screen.dart';

void main() {
  testWidgets('splash shows logo, name, tagline and animates in',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: MaterialApp(home: SplashScreen()),
    ));
    await tester.pump();
    expect(find.text('Skilled help near you'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    // Animation completes without error and stays put (router opens app).
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('splash is short and wired before router home/login', () {
    expect(SplashScreen.minDuration,
        lessThanOrEqualTo(const Duration(milliseconds: 1500)));
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('home: const SplashScreen()'));
    expect(main, contains('_firebaseReady != null && _splashElapsed'));
    final web = File('web/index.html').readAsStringSync();
    expect(web, contains('hunar-splash'));
    expect(web, contains('flutter-first-frame'));
  });
}
