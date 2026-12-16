import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/actor_navigation.dart';
import 'package:hunar_near_me/features/auth/session_restore.dart';

void main() {
  group('single login form routing (account judges role)', () {
    test('admin claim -> admin gate in admin build', () {
      expect(
          loginRouteForAccount(
              roles: const ['customer'], adminClaim: true, adminBuild: true),
          '/admin-login');
    });
    test('worker-only -> worker, customer/dual -> home', () {
      expect(loginRouteForAccount(roles: const ['worker']), '/worker');
      expect(loginRouteForAccount(roles: const ['customer']), '/home');
      expect(
          loginRouteForAccount(roles: const ['customer', 'worker']), '/home');
    });
    test('admin claim ignored in public build', () {
      expect(loginRouteForAccount(roles: const ['customer'], adminClaim: true),
          '/home');
    });
    test('session restore: admin with profile -> admin gate', () {
      expect(
          sessionRestoreRoute(
              signedIn: true,
              emailVerified: true,
              profile: const {
                'roles': ['customer'],
                'name': 'Admin',
                'createdAt': 1,
                'status': 'active'
              },
              adminClaim: true,
              adminBuild: true),
          '/admin-login');
    });
  });

  test('login screen has no Customer/Worker selector buttons', () {
    final src = File('lib/features/auth/auth_screens.dart').readAsStringSync();
    final login = src.substring(src.indexOf('class LoginScreen'));
    final loginOnly =
        login.substring(0, login.indexOf('class ForgotPasswordScreen'));
    expect(loginOnly, isNot(contains("label: 'Customer'")));
    expect(loginOnly, isNot(contains("label: 'Worker'")));
    expect(loginOnly, contains("label: 'Login'"));
    // Welcome order unchanged.
    final welcome = src.substring(0, src.indexOf('class ChooseServiceScreen'));
    expect(welcome.indexOf('Register as Customer'),
        lessThan(welcome.indexOf('Register as Worker')));
    expect(welcome.indexOf('Register as Worker'),
        lessThan(welcome.indexOf('Already have an account?')));
  });
}
