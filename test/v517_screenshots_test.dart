import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/features/admin/admin_branding.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';
import 'package:hunar_near_me/features/profile/profile_screen.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Future<void> _shot(WidgetTester tester, Widget home, String golden,
    {bool admin = false}) async {
  _phoneSize(tester);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      if (admin)
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
    ],
    child: MaterialApp(theme: buildTheme(), home: home),
  ));
  // Let the bundled logo asset decode so it is visible in the capture.
  await tester.runAsync(() async {
    await precacheImage(
        const AssetImage('assets/logo/hunar_logo.png'),
        tester.element(find.byType(MaterialApp)));
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await expectLater(
      find.byType(MaterialApp), matchesGoldenFile('goldens/$golden'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
  });

  group('v5.1.7 screenshots 360x740', () {
    testWidgets('welcome with new logo', (tester) async {
      await _shot(tester, const WelcomeScreen(), 'v517_welcome_360.png');
    });
    testWidgets('help and support number', (tester) async {
      await _shot(tester, const HelpScreen(), 'v517_support_360.png');
      expect(find.textContaining('0326 2630381'), findsWidgets);
    });
    testWidgets('admin branding backend unavailable', (tester) async {
      await _shot(tester, const AdminBrandingScreen(),
          'v517_admin_branding_360.png',
          admin: true);
    });
    testWidgets('admin approvals backend unavailable', (tester) async {
      await _shot(tester, const AdminApprovalsScreen(),
          'v517_admin_approvals_360.png',
          admin: true);
    });
  });
}
