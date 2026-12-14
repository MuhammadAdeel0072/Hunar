import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/branding.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/features/admin/admin_branding.dart';

/// 1x1 transparent PNG, small enough for the on-device demo store.
const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8Xw8AAwMCAO+ip1sAAAAASUVORK5CYII=';

Uint8List get _pngBytes => base64Decode(_pngBase64);

Future<BrandingConfig> _readBranding(ProviderContainer container) =>
    container.read(brandingProvider.future);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('branding resolution (v5.1.7)', () {
    test('no config falls back to the default asset', () {
      final config = BrandingConfig.resolve();
      expect(config.source, BrandingLogoSource.defaultAsset);
      expect(config.isDefault, isTrue);
      expect(config.imageProvider, isA<AssetImage>());
      expect((config.imageProvider as AssetImage).assetName,
          'assets/logo/hunar_logo.png');
      expect(kDefaultLogoAsset, 'assets/logo/hunar_logo.png');
    });

    test('empty remote url (reset value) counts as not set', () {
      expect(BrandingConfig.resolve(remoteUrl: '').isDefault, isTrue);
      expect(BrandingConfig.resolve(remoteUrl: '   ').isDefault, isTrue);
    });

    test('remote logo wins over local demo logo', () {
      final config = BrandingConfig.resolve(
        remoteUrl: 'https://example.com/logo.jpg',
        localBase64: _pngBase64,
      );
      expect(config.source, BrandingLogoSource.remote);
      expect(config.imageProvider, isA<NetworkImage>());
    });

    test('local demo logo is used when no remote logo is set', () {
      final config = BrandingConfig.resolve(localBase64: _pngBase64);
      expect(config.source, BrandingLogoSource.localDemo);
      expect(config.sourceLabel, 'Demo / this device only');
      expect(config.imageProvider, isA<MemoryImage>());
      expect(config.localLogoBytes, _pngBytes);
    });

    test('corrupt local logo falls back to the default asset', () {
      final config = BrandingConfig.resolve(localBase64: 'not-base64!!');
      expect(config.isDefault, isTrue);
    });
  });

  group('branding provider (no Firebase in tests)', () {
    test('provider falls back to default asset when no config', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final config = await _readBranding(container);
      expect(config.isDefault, isTrue);
    });

    test('local demo logo is used when set on this device', () async {
      expect(await BrandingLocalStore.saveBytes(_pngBytes), isTrue);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final config = await _readBranding(container);
      expect(config.source, BrandingLogoSource.localDemo);
      expect(config.localLogoBytes, _pngBytes);
    });

    test('reset clears the local demo logo back to default', () async {
      await BrandingLocalStore.saveBytes(_pngBytes);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect((await _readBranding(container)).isLocalDemo, isTrue);

      await BrandingLocalStore.clear();
      container.read(brandingRefreshProvider.notifier).state++;

      // The stream re-reads SharedPreferences after the refresh bump.
      BrandingConfig? config;
      for (var i = 0; i < 50; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        config = container.read(brandingProvider).valueOrNull;
        if (config != null && config.isDefault) break;
      }
      expect(config?.isDefault, isTrue,
          reason: 'reset must clear the local demo logo');
      expect(await BrandingLocalStore.loadBase64(), isNull);
    });

    test('oversized image is refused by the on-device store', () async {
      final huge = Uint8List(BrandingLocalStore.maxBase64Length);
      expect(await BrandingLocalStore.saveBytes(huge), isFalse);
      expect(await BrandingLocalStore.loadBase64(), isNull);
    });
  });

  group('BrandingLogo widget', () {
    Widget app() => ProviderScope(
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

    testWidgets('shows the local demo logo when one is saved', (tester) async {
      SharedPreferences.setMockInitialValues(
          {BrandingLocalStore.prefsKey: _pngBase64});
      await tester.pumpWidget(app());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      final image = tester.widget<Image>(find.byType(Image).first);
      final provider = image.image;
      // BrandingLogo decodes near display size via ResizeImage.
      expect(provider is ResizeImage ? provider.imageProvider : provider,
          isA<MemoryImage>());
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

    testWidgets('demo screen at 360px: preview, pick, save, reset, note',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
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

      expect(find.text('App logo / Branding'), findsOneWidget);
      expect(find.text('Current app logo'), findsOneWidget);
      expect(find.text('Default app logo'), findsOneWidget);
      expect(find.textContaining('Demo / this device only'), findsWidgets);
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
      await tester.scrollUntilVisible(
          find.textContaining('launcher icon changes only'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(
          find.textContaining(
              'The in-app logo updates for all users immediately.'),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
