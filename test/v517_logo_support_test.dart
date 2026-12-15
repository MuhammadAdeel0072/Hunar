import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hunar_near_me/core/app_config.dart';
import 'package:hunar_near_me/features/profile/profile_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('v5.1.7 logo, support number and version', () {
    test('support number and version constants', () {
      expect(AppConfig.supportPhoneDisplay, '0326 2630381');
      expect(AppConfig.supportPhoneIntl, '+923262630381');
      expect(AppConfig.supportWhatsAppUrl, 'https://wa.me/923262630381');
      expect(AppConfig.appVersion, '5.1.11');
      expect(AppConfig.versionLabel, 'Version 5.1.11');
    });

    test('logo asset exists in the bundle', () async {
      final data = await rootBundle.load(AppConfig.logoAsset);
      expect(data.lengthInBytes, greaterThan(10000));
      // PNG signature.
      expect(data.getUint8(0), 0x89);
      expect(data.getUint8(1), 0x50); // P
      expect(data.getUint8(2), 0x4E); // N
      expect(data.getUint8(3), 0x47); // G
    });

    testWidgets('HelpScreen shows support number with Call and WhatsApp',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: HelpScreen())));
      await tester.pumpAndSettle();

      expect(find.text('0326 2630381'), findsOneWidget);
      expect(find.text('Call'), findsOneWidget);
      expect(find.text('WhatsApp'), findsOneWidget);
      expect(find.byIcon(Icons.call), findsOneWidget);
      expect(find.byType(Image), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Help screen shows logo, app name and support number',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: HelpScreen())));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsWidgets);
      // Live/default branding name with the support suffix; the
      // version label lives on Profile/Settings, not Help.
      expect(find.text('Hunar Near Me support'), findsOneWidget);
      expect(find.textContaining('0326 2630381'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
