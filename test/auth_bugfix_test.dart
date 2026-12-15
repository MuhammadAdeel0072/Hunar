import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/build_flags.dart';
import 'package:hunar_near_me/core/router/app_router.dart';
import 'package:hunar_near_me/features/auth/email_verification.dart';
import 'package:hunar_near_me/features/auth/phone_auth.dart';
import 'package:hunar_near_me/features/auth/profile_sync.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/firebase_options.dart';

void main() {
  test('admin included by default with login route', () {
    expect(kAdminBuild, isTrue);
    final paths = buildAppRoutes()
        .whereType<GoRoute>()
        .map((r) => r.path)
        .toSet();
    expect(paths, contains('/admin-login'));
    expect(paths, contains('/admin'));
  });
  test('non-admin signed-out admin route redirects to admin login', () {
    expect(
        appRedirect(path: '/admin', signedIn: false, firebaseReady: true),
        '/admin-login');
  });
  test('setup and permission errors are meaningful', () {
    for (final code in [
      'core/no-app','api-key-not-valid','app-not-authorized',
      'operation-not-allowed','permission-denied','verification-send-failed'
    ]) {
      expect(mapEmailError(code), isNot(contains('Something went wrong')),
          reason: code);
    }
    expect(mapAuthError('core/no-app'), contains('not configured'));
    expect(mapProfileError('permission-denied'), contains('profile'));
  });
  test('web firebase options target hunar-near-me-2026', () {
    expect(webFirebaseOptions.projectId, 'hunar-near-me-2026');
    expect(webFirebaseOptions.appId,
        '1:666902856505:web:2a6e4a33a0172eb46fdee8');
    expect(webFirebaseOptions.authDomain,
        'hunar-near-me-2026.firebaseapp.com');
  });
}
