import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/router/app_router.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/admin/admin_ops2.dart';

void main() {
  setUp(() {
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
    AdminSession.role = 'superAdmin';
    AdminSession.email = 'owner@example.com';
  });
  tearDown(AdminSession.signOutReset);

  testWidgets('accounts screen shows own claims, no callable error',
      (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        adminClaimsProvider.overrideWith((ref) async => {
              'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'},
              'adminModules': ['users', 'workers', 'payments'],
            }),
      ],
      child: const MaterialApp(home: AdminAccountsScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Your Admin account'), findsOneWidget);
    expect(find.text('owner@example.com'), findsOneWidget);
    expect(find.textContaining('Role: superAdmin'), findsOneWidget);
    // Profile header at the top pushes this below the fold.
    await tester.scrollUntilVisible(find.text('Adding another Admin'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Adding another Admin'), findsOneWidget);
    expect(find.textContaining('scripts/r1/admin_roles.mjs', skipOffstage: false),
        findsOneWidget);
    expect(find.textContaining('Something went wrong'), findsNothing);
    expect(find.text('New admin'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('accounts screen never calls undeployed admin callables', () {
    final src = File('lib/features/admin/admin_ops2.dart').readAsStringSync();
    expect(src, isNot(contains('adminListAccounts')));
    expect(src, isNot(contains('adminCreateAccount')));
    expect(src, isNot(contains("'setAdminRole'")));
  });

  test('leaving to customer view locks Admin session', () {
    expect(AdminSession.locked, isFalse);
    AdminSession.leaveToCustomerView();
    expect(AdminSession.locked, isTrue);
    expect(AdminSession.expired, isTrue);
  });

  test('locked Admin session redirects /admin to Admin login', () {
    expect(
        appRedirect(
            path: '/admin',
            signedIn: true,
            firebaseReady: true,
            adminSessionUnlocked: false),
        '/admin-login');
    expect(
        appRedirect(
            path: '/admin/approvals',
            signedIn: true,
            firebaseReady: true,
            adminSessionUnlocked: false),
        '/admin-login');
    // Normal navigation inside an unlocked Admin session is untouched.
    expect(
        appRedirect(
            path: '/admin/approvals',
            signedIn: true,
            firebaseReady: true,
            adminSessionUnlocked: true),
        isNull);
    // Login screen itself stays reachable while locked.
    expect(
        appRedirect(
            path: '/admin-login',
            signedIn: true,
            firebaseReady: true,
            adminSessionUnlocked: false),
        isNull);
  });

  test('back to customer view locks; locked screen needs password login', () {
    final screens =
        File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(screens, contains('AdminSession.leaveToCustomerView()'));
    final core = File('lib/features/admin/admin_core.dart').readAsStringSync();
    expect(core, isNot(contains('unlockAdmin')));
  });
}
