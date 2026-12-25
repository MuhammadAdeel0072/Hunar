import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/home/home_screens.dart';
import 'package:hunar_near_me/features/home/map_search_screen.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart';
import 'package:hunar_near_me/features/profile/profile_extras.dart';
import 'package:hunar_near_me/features/profile/profile_screen.dart';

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

Widget _app(Widget home, {bool admin = false}) => ProviderScope(
      overrides: [
        if (admin)
          adminClaimsProvider
              .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: MaterialApp(theme: buildTheme(), home: home),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
    await LocalProfile.instance.resetForTest();
  });

  group('English-only UI gate (v5.1.6)', () {
    test('no Arabic-script text anywhere in lib', () {
      final arabic = RegExp(
          r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]');
      final offenders = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('.dart')) {
          if (arabic.hasMatch(entity.readAsStringSync())) {
            offenders.add(entity.path);
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'Urdu/Arabic script must not return to the app: $offenders');
    });

    test('no Roman-Urdu UI strings in features/core/screens', () {
      const stopwords = [
        'karein',
        'dobara',
        'abhi',
        'dekhein',
        'bhejein',
        'ghalat',
        'masla',
        'koshish',
        'waghera',
        'chahiye',
        'zuban',
        'ho gayi',
        'ho gaya',
        'nahi',
        'chal raha',
        'chal rahi',
        'theek hai',
        'kar dein',
        'kar do',
        'de dein',
        'aa gaya',
        'aa gayi',
        'raha hai',
        'rahi hai',
        'hota hai',
        'hoti hai',
        'shukriya',
        'meharbani',
        'zaroor',
        'bilkul',
        'jaldi',
        'subah',
        'shaam',
      ];
      final pattern = RegExp(
        r'\b(' + stopwords.map(RegExp.escape).join('|') + r')\b',
        caseSensitive: false,
      );
      final offenders = <String>[];
      expect(Directory('lib/screens').existsSync(), isFalse,
          reason: 'prototype screens must stay removed');
      for (final dir in ['lib/features', 'lib/core']) {
        for (final entity in Directory(dir).listSync(recursive: true)) {
          if (entity is! File || !entity.path.endsWith('.dart')) continue;
          final lines = entity.readAsLinesSync();
          for (var i = 0; i < lines.length; i++) {
            final line = lines[i];
            // UI strings only: quoted text, not identifiers/comments.
            if ((line.contains("'") || line.contains('"')) &&
                pattern.hasMatch(line)) {
              offenders.add('${entity.path}:${i + 1}: ${line.trim()}');
            }
          }
        }
      }
      expect(offenders, isEmpty,
          reason: 'Roman-Urdu UI text must stay English:\n'
              '${offenders.join('\n')}');
    });

    test('stored Urdu language preference is ignored', () async {
      LocalProfile.instance.language = 'ur';
      await LocalProfile.instance.save();
      expect(LocalProfile.instance.language, 'en');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('hunar_local_profile_v1'),
          contains('"language":"en"'));
    });
  });

  group('polished screens 360x740 (v5.1.6)', () {
    testWidgets('home without backend', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await _precacheHomeAssets(tester);
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(HomeScreen),
          matchesGoldenFile('goldens/v516_home_360.png'));
    });

    testWidgets('map with no live workers', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(
          _app(const MapSearchScreen(showTiles: false, debugWorkers: [])));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(MapSearchScreen),
          matchesGoldenFile('goldens/v516_map_360.png'));
    });

    testWidgets('worker profile backend unavailable', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(
          _app(const WorkerProfileScreen(workerId: 'worker_fixture_1')));
      await tester.pumpAndSettle();
      expect(find.text('Profile could not be loaded'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(WorkerProfileScreen),
          matchesGoldenFile('goldens/v516_worker_profile_360.png'));
    });

    testWidgets('chat thread backend unavailable', (tester) async {
      _phoneSize(tester);
      await tester
          .pumpWidget(_app(const ChatRoomScreen(chatId: 'cust1_work9')));
      await tester.pumpAndSettle();
      expect(find.text('Chat could not be loaded'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(ChatRoomScreen),
          matchesGoldenFile('goldens/v516_chat_360.png'));
    });

    testWidgets('profile', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const ProfileScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(ProfileScreen),
          matchesGoldenFile('goldens/v516_profile_360.png'));
    });

    testWidgets('admin dashboard backend unavailable', (tester) async {
      _phoneSize(tester);
      await tester
          .pumpWidget(_app(const AdminDashboardScreen(), admin: true));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(AdminDashboardScreen),
          matchesGoldenFile('goldens/v516_admin_dashboard_360.png'));
    });
  });
}
