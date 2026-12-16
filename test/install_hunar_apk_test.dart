import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/apk_download.dart';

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

  test('welcome page wires Install Hunar button to download dialog', () {
    final source =
        File('lib/features/auth/auth_screens.dart').readAsStringSync();
    expect(source, contains("label: 'Install Hunar'"));
    expect(source, contains('showInstallHunarDialog(context)'));
    expect(source, contains("label: const Text('Download APK')"));
    expect(source, contains('launchUrl(uri'));
    expect(source, contains('ApkDownload.url'));
    // Button sits below the login/register/admin options on the first page.
    final installAt = source.indexOf("label: 'Install Hunar'");
    expect(installAt, greaterThan(source.indexOf("'Register as Customer'")));
    expect(installAt, greaterThan(source.indexOf("'Register as Worker'")));
    expect(installAt, greaterThan(source.indexOf("'Admin login'")));
  });
}
