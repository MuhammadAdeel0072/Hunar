import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/branding.dart';
import 'package:hunar_near_me/core/build_flags.dart';

void main() {
  group('project name is only Hunar', () {
    test('default name and launcher label', () {
      expect(kDefaultAppName, 'Hunar');
      expect(appLabel, 'Hunar');
      expect(BrandingConfig.defaultConfig.appName, 'Hunar');
    });

    test('legacy remote "Hunar Near Me" resolves to Hunar', () {
      expect(
          BrandingConfig.resolve(remoteAppName: 'Hunar Near Me').appName,
          'Hunar');
      expect(
          BrandingConfig.fromFirestore({'appName': '  hunar near me '})
              .appName,
          'Hunar');
      expect(normalizeAppName('Hunar Near Me'), 'Hunar');
    });

    test('no visible Hunar Near Me in app/web/platform labels', () {
      const files = [
        'lib/core/branding.dart',
        'lib/core/build_flags.dart',
        'lib/features/profile/profile_screen.dart',
        'web/index.html',
        'web/manifest.json',
        'android/app/build.gradle.kts',
        'ios/Runner/Info.plist',
        'windows/runner/main.cpp',
        'linux/runner/my_application.cc',
      ];
      for (final f in files) {
        final s = File(f).readAsStringSync();
        expect(s.contains('Hunar Near Me'), isFalse, reason: f);
        expect(s.contains('Hunarnearme'), isFalse, reason: f);
      }
      // Package ids stay unchanged.
      expect(File('android/app/build.gradle.kts').readAsStringSync(),
          contains('pk.hunarnearme.hunar_near_me'));
    });
  });
}
