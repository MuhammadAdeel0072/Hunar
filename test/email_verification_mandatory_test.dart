import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/router/app_router.dart';
import 'package:hunar_near_me/features/auth/auth_validators.dart';

/// Owner decision 2026-12-16: e-mail verification is mandatory for
/// Customer AND Worker sign-up; unverified users cannot enter the
/// system. Password: 8-15 characters, letters and/or numbers.
void main() {
  group('mandatory verification router gate', () {
    test('unverified signed-in user is kept out of every app route', () {
      for (final path in [
        '/home',
        '/worker',
        '/worker/profile',
        '/profile',
        '/requests',
        '/chats',
        '/categories',
        '/location-picker',
        '/complete-profile',
        '/support',
        '/notifications',
        '/booking/abc',
      ]) {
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

    test('unverified may reach verify-email and public auth screens', () {
      for (final path in [
        '/verify-email',
        '/login',
        '/signup/customer',
        '/signup/worker',
        '/forgot-password',
      ]) {
        expect(
            appRedirect(
                path: path,
                signedIn: true,
                firebaseReady: true,
                emailVerified: false),
            isNull,
            reason: path);
      }
    });

    test('verified user passes', () {
      expect(
          appRedirect(
              path: '/home',
              signedIn: true,
              firebaseReady: true,
              emailVerified: true),
          isNull);
    });
  });

  group('password policy 8-15 letters/numbers', () {
    test('letters only, numbers only and mixed are accepted', () {
      expect(AuthValidators.newPassword('abcdefgh'), isNull);
      expect(AuthValidators.newPassword('12345678'), isNull);
      expect(AuthValidators.newPassword('abc12345'), isNull);
      expect(AuthValidators.newPassword('abcdefghijklmno'), isNull);
    });

    test('bounds and spaces are enforced with clear errors', () {
      expect(AuthValidators.newPassword('abc123'), contains('at least 8'));
      expect(AuthValidators.newPassword('abcdefghijklmnop'),
          contains('15 characters or less'));
      expect(AuthValidators.newPassword('abcd 1234'), contains('spaces'));
      expect(AuthValidators.newPassword(''), contains('required'));
    });
  });

  group('source guards', () {
    final screens =
        File('lib/features/auth/auth_screens.dart').readAsStringSync();
    final verify =
        File('lib/features/auth/verify_email_screen.dart').readAsStringSync();
    final service =
        File('lib/features/auth/email_verification.dart').readAsStringSync();

    test('sign-up sends verification mail for both roles', () {
      expect(service, contains('createEmailAccount'));
      expect(service, contains('sendEmailVerification()'));
      expect(screens, contains('registerWithEmail(data)'));
      // Mail-send failure routes to verify screen (resend), not a
      // dead-end snackbar, and never into the app.
      expect(screens, contains("e.code == 'verification-send-failed'"));
    });

    test('login gates unverified accounts before profile routing', () {
      expect(screens, contains('Mandatory e-mail verification'));
      expect(screens, contains('!loginService.accountEmailVerified'));
    });

    test('no Skip/Later into the app while unverified; resend exists', () {
      expect(verify, isNot(contains('Skip for now')));
      expect(verify, contains('Resend mail'));
      expect(verify, contains('Verify later — go to login'));
    });
  });
}
