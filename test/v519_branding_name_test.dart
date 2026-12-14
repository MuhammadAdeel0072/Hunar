import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/branding.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/features/admin/admin_branding.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('app name resolution (v5.1.9)', () {
    test('default name when nothing is set', () {
      final config = BrandingConfig.resolve();
      expect(kDefaultAppName, 'Hunar Near Me');
      expect(config.appName, 'Hunar Near Me');
      expect(config.isNameDefault, isTrue);
      expect(config.appNameSourceLabel, 'Default app name');
      expect(BrandingConfig.defaultConfig.appName, 'Hunar Near Me');
    });

    test('remote appName from Firestore config wins and is trimmed', () {
      final config = BrandingConfig.fromFirestore(
        {'logoUrl': '', 'appName': '  Karigar Near Me  '},
        localAppName: 'Local Name',
      );
      expect(config.appName, 'Karigar Near Me');
      expect(config.isNameRemote, isTrue);
      expect(config.appNameSourceLabel, 'Live name (all users)');
    });

    test('local demo name is used when no remote name is set', () {
      final config = BrandingConfig.fromFirestore(
        {'appName': ''},
        localAppName: 'Demo Name',
      );
      expect(config.appName, 'Demo Name');
      expect(config.isNameLocalDemo, isTrue);
      expect(config.appNameSourceLabel, 'Demo / this device only');
    });

    test('invalid names fall back instead of breaking the UI', () {
      // Too short, too long, wrong type, missing document.
      expect(
          BrandingConfig.resolve(remoteAppName: 'A').appName, 'Hunar Near Me');
      expect(BrandingConfig.resolve(remoteAppName: 'x' * 41).appName,
          'Hunar Near Me');
      expect(BrandingConfig.fromFirestore({'appName': 42}).appName,
          'Hunar Near Me');
      expect(BrandingConfig.fromFirestore(null).appName, 'Hunar Near Me');
      // Invalid remote still allows a valid local demo name.
      expect(
          BrandingConfig.resolve(remoteAppName: 'A', localAppName: 'Okay Name')
              .appName,
          'Okay Name');
    });

    test('validation limits are 2 to 40 characters after trimming', () {
      expect(normalizeAppName(' Ab '), 'Ab');
      expect(normalizeAppName('x' * 40), 'x' * 40);
      expect(normalizeAppName(' A '), isNull);
      expect(normalizeAppName('x' * 41), isNull);
      expect(normalizeAppName(''), isNull);
      expect(normalizeAppName(null), isNull);
      expect(appNameError('A'), contains('2 to 40'));
      expect(appNameError('Good Name'), isNull);
    });
  });

  group('save / reset logic with fakes', () {
    test('live save writes the trimmed name and clears the demo copy',
        () async {
      await BrandingLocalStore.saveAppName('Old Demo');
      final written = <String>[];
      final result = await saveBrandingAppName(
        rawName: '  New Name  ',
        writeRemote: (name) async => written.add(name),
      );
      expect(result.isLive, isTrue);
      expect(result.appName, 'New Name');
      expect(written, ['New Name']);
      expect(await BrandingLocalStore.loadAppName(), isNull);
    });

    test('demo save (no backend) keeps the name on this device only', () async {
      final result = await saveBrandingAppName(rawName: 'Demo Name');
      expect(result.isLocalDemo, isTrue);
      expect(result.error, isNull);
      expect(await BrandingLocalStore.loadAppName(), 'Demo Name');
    });

    test('failed live save falls back to this device with the error', () async {
      final result = await saveBrandingAppName(
        rawName: 'Fallback Name',
        writeRemote: (_) async => throw StateError('rules not deployed'),
      );
      expect(result.isLocalDemo, isTrue);
      expect(result.error, isA<StateError>());
      expect(await BrandingLocalStore.loadAppName(), 'Fallback Name');
    });

    test('invalid name saves nothing anywhere', () async {
      var writes = 0;
      final result = await saveBrandingAppName(
        rawName: 'A',
        writeRemote: (_) async => writes++,
      );
      expect(result.isInvalid, isTrue);
      expect(writes, 0);
      expect(await BrandingLocalStore.loadAppName(), isNull);
    });

    test('live reset writes empty appName and clears the demo copy', () async {
      await BrandingLocalStore.saveAppName('Demo Name');
      final written = <String>[];
      final result = await resetBrandingAppName(
        writeRemote: (name) async => written.add(name),
      );
      expect(result.isLive, isTrue);
      expect(result.appName, 'Hunar Near Me');
      expect(written, ['']);
      expect(await BrandingLocalStore.loadAppName(), isNull);
    });

    test('demo reset clears this device back to the default', () async {
      await BrandingLocalStore.saveAppName('Demo Name');
      final result = await resetBrandingAppName();
      expect(result.isLocalDemo, isTrue);
      expect(result.appName, 'Hunar Near Me');
      expect(await BrandingLocalStore.loadAppName(), isNull);
    });

    test('failed live reset still clears this device, with the error',
        () async {
      await BrandingLocalStore.saveAppName('Demo Name');
      final result = await resetBrandingAppName(
        writeRemote: (_) async => throw StateError('offline'),
      );
      expect(result.isLocalDemo, isTrue);
      expect(result.error, isA<StateError>());
      expect(await BrandingLocalStore.loadAppName(), isNull);
    });

    test('resetting the name does not clear the demo logo, or vice versa',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(BrandingLocalStore.prefsKey, 'aGVsbG8=');
      await BrandingLocalStore.saveAppName('Demo Name');
      await resetBrandingAppName();
      expect(await BrandingLocalStore.loadBase64(), 'aGVsbG8=');
      await BrandingLocalStore.saveAppName('Demo Name');
      await BrandingLocalStore.clear();
      expect(await BrandingLocalStore.loadAppName(), 'Demo Name');
    });
  });

  group('appNameProvider (no Firebase in tests)', () {
    test('defaults, then follows the on-device demo name', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(brandingProvider.future);
      expect(container.read(appNameProvider), 'Hunar Near Me');

      await BrandingLocalStore.saveAppName('Demo Name');
      container.read(brandingRefreshProvider.notifier).state++;
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        if (container.read(appNameProvider) == 'Demo Name') break;
      }
      expect(container.read(appNameProvider), 'Demo Name');
    });
  });

  group('name shown in consumer widgets', () {
    testWidgets('welcome screen shows the saved demo name', (tester) async {
      SharedPreferences.setMockInitialValues(
          {BrandingLocalStore.namePrefsKey: 'Karigar Near Me'});
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(theme: buildTheme(), home: const WelcomeScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Karigar Near Me'), findsOneWidget);
      expect(find.text('Hunar Near Me'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('BrandingAppName wraps the name with prefix/suffix',
        (tester) async {
      SharedPreferences.setMockInitialValues(
          {BrandingLocalStore.namePrefsKey: 'Karigar Near Me'});
      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: BrandingAppName(suffix: ' support'),
          ),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Karigar Near Me support'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('admin branding screen: app name', () {
    Future<void> pumpAdmin(WidgetTester tester) async {
      // 360px wide (phone) and tall enough that the lazy list keeps
      // the name field built while scrolling to the buttons below it.
      tester.view.physicalSize = const Size(360, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: buildTheme(),
          home: const AdminBrandingScreen(),
        ),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('field, live preview, save, reset and honest note present',
        (tester) async {
      await pumpAdmin(tester);
      await tester.scrollUntilVisible(
          find.byKey(const Key('brandingAppNameField')), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.byType(TextField), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Live preview'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Live preview'), findsOneWidget);
      // Current card, field and preview all show the default name.
      expect(find.text('Hunar Near Me'), findsWidgets);
      expect(find.text('Default app name'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'Karigar Near Me');
      await tester.pump();
      expect(find.text('Karigar Near Me'), findsWidgets,
          reason: 'live preview must follow typing');
      expect(find.text('Preview only. This is not saved yet.'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Save app name'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Save app name'), findsOneWidget);
      await tester.scrollUntilVisible(
          find.byKey(const Key('brandingResetAppName')), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Reset to default app name'), findsOneWidget);
      await tester.scrollUntilVisible(
          find.textContaining('home-screen label changes only'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(
          find.textContaining(
              'The in-app name changes instantly for all users'),
          findsOneWidget);
      expect(find.textContaining('new APK build'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('invalid name shows the validation message, saves nothing',
        (tester) async {
      await pumpAdmin(tester);
      await tester.scrollUntilVisible(
          find.byKey(const Key('brandingAppNameField')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.enterText(find.byType(TextField), 'A');
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Save app name'), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Save app name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining('2 to 40 characters'), findsWidgets);
      expect(await BrandingLocalStore.loadAppName(), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('demo save applies the name on this device, reset restores',
        (tester) async {
      await pumpAdmin(tester);
      await tester.scrollUntilVisible(
          find.byKey(const Key('brandingAppNameField')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.enterText(find.byType(TextField), 'Karigar Near Me');
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Save app name'), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Save app name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(await BrandingLocalStore.loadAppName(), 'Karigar Near Me');
      expect(find.textContaining('Demo: app name saved on this device only'),
          findsOneWidget);

      await tester.pump(const Duration(seconds: 5)); // snack bar leaves
      await tester.scrollUntilVisible(
          find.byKey(const Key('brandingResetAppName')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Reset to default app name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Reset to default app name?'), findsOneWidget);
      await tester.tap(find.text('Reset name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(await BrandingLocalStore.loadAppName(), isNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('firestore rules cover appName', () {
    test('appConfig/branding whitelist allows a validated appName', () {
      final rules = File('firestore.rules').readAsStringSync();
      final start = rules.indexOf('match /appConfig/branding');
      expect(start, greaterThanOrEqualTo(0));
      final block =
          rules.substring(start, rules.indexOf('match /appConfig/{id}', start));
      expect(block, contains('allow read: if true;'));
      expect(block, contains('isSuper()'));
      expect(block, contains("'appName'"));
      expect(block, contains("get('appName', '') is string"));
      expect(block, contains("get('appName', '').size() <= 40"));
      expect(block, contains('allow delete: if false;'));
    });
  });
}
