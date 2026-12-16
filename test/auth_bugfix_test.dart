import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/build_flags.dart';
import 'package:hunar_near_me/core/router/app_router.dart';
import 'package:hunar_near_me/features/auth/email_verification.dart';
import 'package:hunar_near_me/features/auth/phone_auth.dart';
import 'package:hunar_near_me/features/auth/profile_sync.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/firebase_options.dart';

void main() {
  test('admin included by default; explicit public build excludes it', () {
    // Owner 2026-12-16: no define = Admin included (claims-gated).
    expect(kAdminBuild, isTrue);
    final defaultPaths =
        buildAppRoutes().whereType<GoRoute>().map((r) => r.path).toSet();
    expect(defaultPaths, contains('/admin-login'));
    final publicPaths = buildAppRoutes(adminBuild: false)
        .whereType<GoRoute>()
        .map((r) => r.path)
        .toSet();
    expect(publicPaths, isNot(contains('/admin-login')));
    final paths = buildAppRoutes(adminBuild: true)
        .whereType<GoRoute>()
        .map((r) => r.path)
        .toSet();
    expect(paths, contains('/admin-login'));
    expect(paths, contains('/admin'));
  });
  test('non-admin signed-out admin route redirects to admin login', () {
    // Admin build: signed-out /admin goes to admin login.
    expect(
        appRedirect(
            path: '/admin',
            signedIn: false,
            firebaseReady: true,
            adminBuild: true),
        '/admin-login');
    // Explicit public build: admin routes do not exist.
    expect(
        appRedirect(
            path: '/admin',
            signedIn: false,
            firebaseReady: true,
            adminBuild: false),
        '/');
  });
  test('setup and permission errors are meaningful', () {
    for (final code in [
      'core/no-app',
      'api-key-not-valid',
      'app-not-authorized',
      'operation-not-allowed',
      'permission-denied',
      'verification-send-failed'
    ]) {
      expect(mapEmailError(code), isNot(contains('Something went wrong')),
          reason: code);
    }
    expect(mapAuthError('core/no-app'), contains('not configured'));
    expect(mapProfileError('permission-denied'), contains('profile'));
  });
  test('web firebase options target hunar-near-me-2026', () {
    expect(webFirebaseOptions.projectId, 'hunar-near-me-2026');
    expect(
        webFirebaseOptions.appId, '1:666902856505:web:2a6e4a33a0172eb46fdee8');
    expect(webFirebaseOptions.authDomain, 'hunar-near-me-2026.firebaseapp.com');
  });
}
