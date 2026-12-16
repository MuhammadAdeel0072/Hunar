import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/core/router/app_router.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';

/// Phase 2: e-mail verification is the only verification channel.
/// Router gating, e-mail-only auth UI, and admin fail-closed guards.
void main() {
  group('router verification gating', () {
    test('signed-out protected route goes to login', () {
      expect(appRedirect(path: '/home', signedIn: false, firebaseReady: true),
          '/login');
      expect(appRedirect(path: '/worker', signedIn: false, firebaseReady: true),
          '/login');
    });

    test('signed-in unverified is redirected to verify-email', () {
      for (final path in ['/home', '/worker', '/profile', '/requests', '/categories', '/location-picker', '/complete-profile', '/support', '/worker-profile/abc']) {
        expect(
            appRedirect(
                path: path,
                signedIn: true,
                firebaseReady: true,
                emailVerified: false),
            '/verify-email',
            reason: path);
      }
    });

    test('unverified may reach only verify-email and auth screens', () {
      expect(
          appRedirect(
              path: '/verify-email',
              signedIn: true,
              firebaseReady: true,
              emailVerified: false),
          isNull);
      expect(
          appRedirect(
              path: '/login',
              signedIn: true,
              firebaseReady: true,
              emailVerified: false),
          isNull);
    });

    test('verified user is not redirected from protected routes', () {
      expect(
          appRedirect(
              path: '/home',
              signedIn: true,
              firebaseReady: true,
              emailVerified: true),
          isNull);
    });

    test('no otp or add-mobile routes exist', () {
      final paths =
          publicAppRoutes().whereType<GoRoute>().map((r) => r.path).toList();
      expect(paths, isNot(contains('/otp')));
      expect(paths, isNot(contains('/add-mobile')));
    });
  });

  group('email-only UI', () {
    Future<void> pump(WidgetTester tester, Widget child) async {
      await tester.pumpWidget(ProviderScope(child: MaterialApp(home: child)));
      await tester.pump();
    }

    testWidgets('signup offers email verification, no mobile method',
        (tester) async {
      await pump(tester, const SignupScreen(role: 'customer'));
      expect(find.text('Verify with Email'), findsOneWidget);
      expect(find.text('Verify with Mobile'), findsNothing);
      expect(find.textContaining('SMS'), findsNothing);
      expect(find.text('Mobile Number (optional)'), findsOneWidget);
    });

    testWidgets('login is email only', (tester) async {
      await pump(tester, const LoginScreen());
      expect(find.text('Email'), findsWidgets);
      expect(find.text('Mobile Number'), findsNothing);
      expect(find.textContaining('Mobile + password'), findsNothing);
    });

    testWidgets('forgot password is email reset link only', (tester) async {
      await pump(tester, const ForgotPasswordScreen());
      expect(find.text('Send reset link'), findsOneWidget);
      expect(find.textContaining('SMS'), findsNothing);
    });
  });

  group('admin password+claims and rules (source guards)', () {
    test('admin login is password + claims with no authenticator step', () {
      final core =
          File('lib/features/admin/admin_core.dart').readAsStringSync();
      final screens =
          File('lib/features/admin/admin_auth_screens.dart').readAsStringSync();
      final router = File('lib/core/router/app_router.dart').readAsStringSync();
      for (final source in [core, screens]) {
        expect(source, isNot(contains('adminTotpStatus')));
        expect(source, isNot(contains('adminTotpVerify')));
        expect(source, isNot(contains('TotpEnrollScreen')));
        expect(source, isNot(contains('TotpVerifyScreen')));
      }
      expect(screens, contains('reauthenticateWithCredential'));
      expect(screens, contains('updatePassword(newPassword)'));
      expect(router, contains("path: '/admin/change-password'"));
      expect(router, isNot(contains("path: '/admin-totp'")));
    });

    test('firestore rules: contactVerified is email-only', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules,
          contains('function contactVerified() { return emailVerified(); }'));
      expect(rules, isNot(contains('phoneVerified() || emailVerified()')));
      // Deny-by-default and deferred financial collections stay denied.
      expect(rules, contains('match /{document=**}'));
      expect(rules, contains('match /wallets/{id}'));
    });
  });
}
