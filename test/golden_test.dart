import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hunar_near_me/core/models/models.dart';

import 'package:hunar_near_me/features/auth/auth_screens.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // Branding clears legacy on-device copies via SharedPreferences.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('golden: welcome, register and OTP at 360x740', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(home: const WelcomeScreen())));
    await tester.pumpAndSettle();
    await expectLater(
        find.byType(WelcomeScreen), matchesGoldenFile('goldens/welcome_360.png'));

    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
            home: const SignupScreen(role: 'customer'))));
    await tester.pumpAndSettle();
    await expectLater(find.byType(SignupScreen),
        matchesGoldenFile('goldens/register_360.png'));

    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
            home: OtpScreen(
                data: SignupData(
                    role: 'customer',
                    name: 'Test User',
                    phone: '03001234567',
                    password: 'secret123')))));
    await tester.pump();
    await expectLater(
        find.byType(OtpScreen), matchesGoldenFile('goldens/otp_360.png'));
    await tester.pump(const Duration(seconds: 61));
  });
}
