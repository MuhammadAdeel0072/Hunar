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

/// Legacy on-device logo copy left by an earlier build. It must be
/// ignored (and cleared), never shown as applied branding.
const _legacyLogoBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=';

Future<BrandingConfig> _readBranding(ProviderContainer container) =>
    container.read(brandingProvider.future);

/// Admin screens require real admin claims; without Firebase the
/// claims are an isolated test fixture and the screen itself must
/// still report that the live backend is unavailable.
Widget _adminApp(Widget home) => ProviderScope(
      overrides: [
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: MaterialApp(theme: buildTheme(), home: home),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
  });

  group('branding resolution (v5.1.7)', () {
    test('no config falls back to the default asset', () {
      final config = BrandingConfig.resolve();
      expect(config.source, BrandingLogoSource.defaultAsset);
      expect(config.isDefault, isTrue);
      expect(config.sourceLabel, 'Default app logo');
      expect(config.imageProvider, isA<AssetImage>());
      expect((config.imageProvider as AssetImage).assetName,
          'assets/logo/hunar_logo.png');
      expect(kDefaultLogoAsset, 'assets/logo/hunar_logo.png');
    });

    test('empty remote url (reset value) counts as not set', () {
      expect(BrandingConfig.resolve(remoteUrl: '').isDefault, isTrue);
      expect(BrandingConfig.resolve(remoteUrl: '   ').isDefault, isTrue);
      expect(BrandingConfig.fromFirestore({'logoUrl': ''}).isDefault, isTrue);
      expect(BrandingConfig.fromFirestore(null).isDefault, isTrue);
      // Wrong-typed remote value counts as not set, not a crash.
      expect(
          BrandingConfig.fromFirestore({'logoUrl': 42}).isDefault, isTrue);
    });

    test('remote logo is the live logo for all users', () {
      final config = BrandingConfig.resolve(
        remoteUrl: 'https://example.com/logo.jpg',
      );
      expect(config.source, BrandingLogoSource.remote);
      expect(config.isRemote, isTrue);
      expect(config.sourceLabel, 'Live logo (all users)');
      expect(config.imageProvider, isA<NetworkImage>());
      expect((config.imageProvider as NetworkImage).url,
          'https://example.com/logo.jpg');
    });
  });

  group('branding provider (no Firebase in tests)', () {
    test('provider falls back to default asset when no config', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final config = await _readBranding(container);
      expect(config.isDefault, isTrue);
    });

    test('legacy on-device logo is ignored and cleared', () async {
      SharedPreferences.setMockInitialValues(
          {BrandingLocalStore.prefsKey: _legacyLogoBase64});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final config = await _readBranding(container);
      expect(config.isDefault, isTrue,
          reason: 'a stale on-device copy must never substitute for '
              'live branding');
      // Migration cleanup runs unawaited; poll until it lands.
      final prefs = await SharedPreferences.getInstance();
      for (var i = 0; i < 50 && prefs.getString(BrandingLocalStore.prefsKey) != null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(prefs.getString(BrandingLocalStore.prefsKey), isNull,
          reason: 'legacy on-device branding must be cleared');
    });

    test('clear removes only the legacy logo copy', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(BrandingLocalStore.prefsKey, _legacyLogoBase64);
      await prefs.setString(BrandingLocalStore.namePrefsKey, 'Legacy Name');
      await BrandingLocalStore.clear();
      expect(prefs.getString(BrandingLocalStore.prefsKey), isNull);
      expect(prefs.getString(BrandingLocalStore.namePrefsKey), 'Legacy Name');
    });
  });

  group('BrandingLogo widget', () {
    Widget app({BrandingConfig? live}) => ProviderScope(
          overrides: [
            if (live != null)
              brandingProvider.overrideWith((ref) => Stream.value(live)),
          ],
          child: MaterialApp(
            theme: buildTheme(),
            home: const Scaffold(body: Center(child: BrandingLogo(size: 96))),
          ),
        );

    testWidgets('shows the default asset when nothing is set', (tester) async {
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final image = tester.widget<Image>(find.byType(Image).first);
      expect(image.image, isA<AssetImage>());
      expect(
          (image.image as AssetImage).assetName, 'assets/logo/hunar_logo.png');
      expect(tester.takeException(), isNull);
    });

    testWidgets('legacy on-device logo is not shown', (tester) async {
      SharedPreferences.setMockInitialValues(
          {BrandingLocalStore.prefsKey: _legacyLogoBase64});
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image).first);
      final provider = image.image;
      expect(provider is ResizeImage ? provider.imageProvider : provider,
          isA<AssetImage>(),
          reason: 'the default asset shows, never the legacy local copy');
      expect(tester.takeException(), isNull);
    });
  });

  group('admin branding screen + route', () {
    test('/admin/branding is registered with the admin routes', () {
      // File-content gate (same style as the v5.1.6 English gate):
      // the route lives in adminRoutes(), which only exists behind
      // the const kAdminBuild branch, so the public build redirects
      // /admin/branding to '/' like every other admin path.
      final router = File('lib/core/router/app_router.dart').readAsStringSync();
      final adminRoutesAt = router.indexOf('List<RouteBase> adminRoutes()');
      final brandingAt = router.indexOf("path: '/admin/branding'");
      expect(adminRoutesAt, greaterThanOrEqualTo(0));
      expect(brandingAt, greaterThan(adminRoutesAt),
          reason: 'branding route must sit inside adminRoutes()');
      expect(router, contains('AdminBrandingScreen'));
      final more =
          File('lib/features/admin/admin_screens.dart').readAsStringSync();
      expect(more, contains("title: 'App logo / Branding'"));
      expect(more, contains("route: '/admin/branding'"));
    });

    testWidgets(
        'backend unavailable at 360px: defaults shown, '
        'save/reset disabled, nothing applied locally', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_adminApp(const AdminBrandingScreen()));
      await tester.pumpAndSettle();

      expect(find.text('App logo / Branding'), findsOneWidget);
      expect(
          find.textContaining('Admin backend is not configured'),
          findsWidgets);
      expect(find.text('Current app logo'), findsOneWidget);
      expect(find.text('Default app logo'), findsOneWidget);
      expect(find.text('Default app name'), findsWidgets);
      expect(find.textContaining('Demo'), findsNothing);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Choose from gallery'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Choose from gallery'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Take photo with camera'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Take photo with camera'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Save and apply logo'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Save and apply logo'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Reset to default logo'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Reset to default logo'), findsOneWidget);
      // With no live backend there is no local fallback: both the
      // save and reset actions are disabled rather than pretending
      // to apply on this device.
      final save = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Save and apply logo'));
      expect(save.onPressed, isNull);
      final reset = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Reset to default logo'));
      expect(reset.onPressed, isNull);
      await tester.scrollUntilVisible(
          find.textContaining('launcher icon changes only'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(
          find.textContaining(
              'The in-app logo updates for all users immediately.'),
          findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(BrandingLocalStore.prefsKey), isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no admin claims: branding screen is denied', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: buildTheme(),
          home: const AdminBrandingScreen(),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.textContaining('does not have Admin access'),
          findsOneWidget);
      expect(find.text('Current app logo'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
