import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart'
    show foldCompletedEarnings;

void main() {
  test('admin logout and admin-login back go to welcome', () {
    final admin = File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(admin, contains("router.go('/welcome')"));
    final auth =
        File('lib/features/admin/admin_auth_screens.dart').readAsStringSync();
    expect(auth, contains("AppBackButton(fallback: '/welcome')"));
    expect(auth, isNot(contains("fallback: '/admin-login'")));
    final router = File('lib/core/router/app_router.dart').readAsStringSync();
    expect(router, contains("path: '/welcome'"));
    expect(router, contains('WelcomeScreen'));
  });

  test('earnings fold counts only completed bookings', () {
    final r = foldCompletedEarnings([
      {'status': 'completed', 'agreedPrice': 1500},
      {'status': 'booked', 'agreedPrice': 9999},
      {'status': 'completed', 'agreedPrice': 500},
      {'status': 'completed'},
    ]);
    expect(r.total, 2000);
    expect(r.jobs, 3);
  });

  test('earnings has aggregate fallback and declared index', () {
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(worker, contains('loadWorkerEarnings'));
    expect(worker, contains('foldCompletedEarnings(all)'));
    expect(worker, contains('startAfterDocument'));
    final indexes = File('firestore.indexes.json').readAsStringSync();
    expect(indexes, contains('"agreedPrice"'));
  });
}
