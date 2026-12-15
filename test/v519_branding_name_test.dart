import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/branding.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/features/admin/admin_branding.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';

Future<String?> _legacyName() async =>
    (await SharedPreferences.getInstance())
        .getString(BrandingLocalStore.namePrefsKey);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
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
      );
      expect(config.appName, 'Karigar Near Me');
      expect(config.isNameRemote, isTrue);
      expect(config.appNameSourceLabel, 'Live name (all users)');
    });

    test('empty remote name (reset value) returns to the default', () {
      final config = BrandingConfig.fromFirestore({'appName': ''});
      expect(config.appName, 'Hunar Near Me');
      expect(config.isNameDefault, isTrue);
      expect(config.appNameSourceLabel, 'Default app name');
    });

    test('invalid names fall back to the default instead of breaking UI', () {
      // Too short, too long, wrong type, missing document: there is
      // no on-device substitute, so every invalid value resolves to
      // the bundled default name.
      expect(
          BrandingConfig.resolve(remoteAppName: 'A').appName, 'Hunar Near Me');
      expect(BrandingConfig.resolve(remoteAppName: 'x' * 41).appName,
          'Hunar Near Me');
      expect(BrandingConfig.fromFirestore({'appName': 42}).appName,
          'Hunar Near Me');
      expect(BrandingConfig.fromFirestore(null).appName, 'Hunar Near Me');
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
    test('live save writes the trimmed name and clears the legacy copy',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(BrandingLocalStore.namePrefsKey, 'Legacy Name');
      final written = <String>[];
      final result = await saveBrandingAppName(
        rawName: '  New Name  ',
        writeRemote: (name) async => written.add(name),
      );
      expect(result.isLive, isTrue);
      expect(result.isFailed, isFalse);
      expect(result.appName, 'New Name');
      expect(written, ['New Name']);
      expect(await _legacyName(), isNull);
    });

    test('save with no live writer fails and saves nothing anywhere',
        () async {
      final result = await saveBrandingAppName(rawName: 'New Name');
      expect(result.isFailed, isTrue);
      expect(result.isLive, isFalse);
      expect(result.error, isA<StateError>());
      expect(await _legacyName(), isNull,
          reason: 'no on-device fallback copy may be written');
    });

    test('failed live save reports the error and saves nothing locally',
        () async {
      final result = await saveBrandingAppName(
        rawName: 'New Name',
        writeRemote: (_) async => throw StateError('rules not deployed'),
      );
      expect(result.isFailed, isTrue);
      expect(result.error, isA<StateError>());
      expect(await _legacyName(), isNull,
          reason: 'a failed live write must not fall back to this device');
    });

    test('invalid name saves nothing anywhere', () async {
      var writes = 0;
      final result = await saveBrandingAppName(
        rawName: 'A',
        writeRemote: (_) async => writes++,
      );
      expect(result.isInvalid, isTrue);
      expect(writes, 0);
      expect(await _legacyName(), isNull);
    });

    test('live reset writes empty appName and clears the legacy copy',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(BrandingLocalStore.namePrefsKey, 'Legacy Name');
      final written = <String>[];
      final result = await resetBrandingAppName(
        writeRemote: (name) async => written.add(name),
      );
      expect(result.isLive, isTrue);
      expect(result.appName, 'Hunar Near Me');
      expect(written, ['']);
      expect(await _legacyName(), isNull);
    });

    test('reset with no live writer fails but clears the legacy copy',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(BrandingLocalStore.namePrefsKey, 'Legacy Name');
      final result = await resetBrandingAppName();
      expect(result.isFailed, isTrue);
      expect(result.appName, 'Hunar Near Me');
      expect(result.error, isA<StateError>());
      expect(await _legacyName(), isNull,
          reason: 'this device must not keep showing a stale name');
    });

    test('failed live reset reports the error and clears the legacy copy',
        () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(BrandingLocalStore.namePrefsKey, 'Legacy Name');
      final result = await resetBrandingAppName(
        writeRemote: (_) async => throw StateError('offline'),
      );
      expect(result.isFailed, isTrue);
      expect(result.error, isA<StateError>());
      expect(await _legacyName(), isNull);
    });

    test('clearing the legacy name does not clear the legacy logo, '
        'or vice versa', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(BrandingLocalStore.prefsKey, 'aGVsbG8=');
      await prefs.setString(BrandingLocalStore.namePrefsKey, 'Legacy Name');
      await resetBrandingAppName();
      expect(prefs.getString(BrandingLocalStore.prefsKey), 'aGVsbG8=');
      await prefs.setString(BrandingLocalStore.namePrefsKey, 'Legacy Name');
      await BrandingLocalStore.clear();
      expect(await _legacyName(), 'Legacy Name');
    });
  });

  group('appNameProvider (no Firebase in tests)', () {
    test('defaults, and a legacy on-device name is ignored and cleared',
        () async {
      SharedPreferences.setMockInitialValues(
          {BrandingLocalStore.namePrefsKey: 'Legacy Name'});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(brandingProvider.future);
      expect(container.read(appNameProvider), 'Hunar Near Me');
      container.read(brandingRefreshProvider.notifier).state++;
      await container.read(brandingProvider.future);
      expect(container.read(appNameProvider), 'Hunar Near Me',
          reason: 'a stale on-device copy must never substitute for '
              'live branding');
      for (var i = 0; i < 50 && await _legacyName() != null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(await _legacyName(), isNull);
    });
  });

  group('name shown in consumer widgets', () {
    testWidgets('welcome screen shows only Hunar, not remote name', (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          brandingProvider.overrideWith((ref) => Stream.value(
              BrandingConfig.resolve(remoteAppName: 'Karigar Near Me'))),
        ],
        child: MaterialApp(theme: buildTheme(), home: const WelcomeScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Hunar'), findsOneWidget);
      expect(find.text('Karigar Near Me'), findsNothing);
      expect(find.text('Hunar Near Me'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('welcome screen ignores a legacy on-device name',
        (tester) async {
      SharedPreferences.setMockInitialValues(
          {BrandingLocalStore.namePrefsKey: 'Karigar Near Me'});
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(theme: buildTheme(), home: const WelcomeScreen()),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Hunar'), findsOneWidget);
      expect(find.text('Hunar Near Me'), findsNothing);
      expect(find.text('Karigar Near Me'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('BrandingAppName wraps the live name with prefix/suffix',
        (tester) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          brandingProvider.overrideWith((ref) => Stream.value(
              BrandingConfig.resolve(remoteAppName: 'Karigar Near Me'))),
        ],
        child: const MaterialApp(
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
        overrides: [
          adminClaimsProvider
              .overrideWith((ref) async => {'adminRole': 'superAdmin'}),
        ],
        child: MaterialApp(
          theme: buildTheme(),
          home: const AdminBrandingScreen(),
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('field, live preview, save, reset and honest note present',
        (tester) async {
      await pumpAdmin(tester);
      expect(
          find.textContaining('Admin backend is not configured'),
          findsWidgets);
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

    testWidgets(
        'backend unavailable: save and reset are disabled and '
        'nothing is saved on this device', (tester) async {
      await pumpAdmin(tester);
      await tester.scrollUntilVisible(
          find.byKey(const Key('brandingAppNameField')), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.enterText(find.byType(TextField), 'Karigar Near Me');
      await tester.pump();
      await tester.scrollUntilVisible(find.text('Save app name'), 200,
          scrollable: find.byType(Scrollable).first);
      final save = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Save app name'));
      expect(save.onPressed, isNull,
          reason: 'no live backend means no save, not a local save');
      await tester.tap(find.text('Save app name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(await _legacyName(), isNull);
      expect(find.textContaining('Demo'), findsNothing);
      expect(find.text('Preview only. This is not saved yet.'),
          findsOneWidget);

      await tester.scrollUntilVisible(
          find.byKey(const Key('brandingResetAppName')), 200,
          scrollable: find.byType(Scrollable).first);
      final reset = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Reset to default app name'));
      expect(reset.onPressed, isNull);
      await tester.tap(find.text('Reset to default app name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Reset to default app name?'), findsNothing,
          reason: 'a disabled reset must not open the confirm dialog');
      expect(await _legacyName(), isNull);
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
      // The field helper states the limits; with the backend
      // unavailable the save action itself is disabled, so the
      // invalid name cannot be saved anywhere.
      expect(find.textContaining('2 to 40 characters'), findsWidgets);
      await tester.scrollUntilVisible(find.text('Save app name'), 200,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Save app name'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(await _legacyName(), isNull);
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
