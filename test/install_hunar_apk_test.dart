import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/apk_download.dart';
import 'package:hunar_near_me/core/widgets/install_banner.dart';

void main() {
  group('ApkDownload', () {
    test('default URL is the GitHub latest-release APK asset', () {
      expect(
          ApkDownload.defaultUrl,
          'https://github.com/tcintern-007/Hunar/releases/latest/download/'
          'hunar.apk');
      expect(ApkDownload.isValidApkUrl(ApkDownload.defaultUrl), isTrue);
      expect(ApkDownload.url, ApkDownload.defaultUrl);
    });

    test('valid https APK override wins', () {
      expect(ApkDownload.resolveUrl('https://example.com/app/hunar.apk'),
          'https://example.com/app/hunar.apk');
    });

    test('empty, http, or non-APK overrides fall back to default', () {
      expect(ApkDownload.resolveUrl(''), ApkDownload.defaultUrl);
      expect(ApkDownload.resolveUrl('http://example.com/hunar.apk'),
          ApkDownload.defaultUrl);
      expect(ApkDownload.resolveUrl('https://example.com/hunar.zip'),
          ApkDownload.defaultUrl);
      expect(ApkDownload.resolveUrl('not a url'), ApkDownload.defaultUrl);
    });
  });

  test('welcome has dismissible install banner, not button below Admin', () {
    final source =
        File('lib/features/auth/auth_screens.dart').readAsStringSync();
    expect(source, contains('const InstallBanner()'));
    // Banner sits before the Admin login entry, not below it.
    expect(source.indexOf('InstallBanner()'),
        lessThan(source.indexOf("'Admin login'")));
    expect(source, contains("'Register as Customer'"));
    expect(source, contains("'Register as Worker'"));
    expect(source, contains("'Admin login'"));
    final banner =
        File('lib/core/widgets/install_banner.dart').readAsStringSync();
    expect(banner, contains('kIsWeb'));
    expect(banner, contains('Icons.close'));
    expect(banner, contains('ApkDownload.url'));
    expect(banner, contains('install_banner_dismissed_at_ms'));
  });

  test('banner visibility: web only, dismissal hides for 7 days', () {
    const now = 1000000000000;
    expect(
        InstallBanner.shouldShow(isWeb: false, dismissedAtMs: null, nowMs: now),
        isFalse);
    expect(
        InstallBanner.shouldShow(isWeb: true, dismissedAtMs: null, nowMs: now),
        isTrue);
    expect(
        InstallBanner.shouldShow(
            isWeb: true, dismissedAtMs: now - 1000, nowMs: now),
        isFalse);
    expect(
        InstallBanner.shouldShow(
            isWeb: true,
            dismissedAtMs: now - InstallBanner.dismissFor.inMilliseconds,
            nowMs: now),
        isTrue);
  });

  testWidgets('banner Install taps download, cross dismisses', (tester) async {
    var installs = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: InstallBanner(
                forceVisible: true, onInstall: () => installs++))));
    expect(find.text('Install Hunar'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('install-banner-install')));
    expect(installs, 1);
    await tester.tap(find.byKey(const ValueKey('install-banner-dismiss')));
    await tester.pump();
    expect(find.text('Install Hunar'), findsNothing);
  });
}
