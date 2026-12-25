// Administrator second factor, audit log, reviews and minimum version
// (FR-ADM-001, FR-ADM-029, FR-ADM-035, FR-ADM-036, FR-SYS-038,
// NFR-SEC-004, FR-CUS-038).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/core/app_version.dart';
import 'package:hunar_near_me/core/data/audit.dart';
import 'package:hunar_near_me/core/data/dispute_logic.dart';
import 'package:hunar_near_me/core/data/verification_repository.dart';
import 'package:hunar_near_me/features/admin/admin_auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/admin/admin_ops2.dart' show auditMatches;
import 'package:hunar_near_me/features/auth/email_verification.dart' show mapEmailError;
import 'package:hunar_near_me/features/auth/phone_auth.dart' show mapAuthError;
import 'package:hunar_near_me/features/journey/journey_screens.dart';

const withFactor = {
  'adminRole': 'superAdmin',
  'firebase': {'sign_in_second_factor': 'totp'},
};

class _Gateway implements AdminAuthGateway {
  _Gateway(this.claims);
  Map<String, dynamic>? claims;
  String? entered;

  @override
  Future<Map<String, dynamic>?> signIn(String email, String password) async =>
      claims;
  @override
  Future<Map<String, dynamic>?> refreshClaims() async => claims;
  @override
  Future<void> changePassword(String currentPassword, String newPassword) =>
      throw UnimplementedError();
  @override
  Future<SecondFactorSetup> startSecondFactor() async =>
      (secretKey: 'JBSWY3DPEHPK3PXP', openInApp: () async {});
  @override
  Future<Map<String, dynamic>?> finishSecondFactor(String code) async {
    entered = code;
    return claims = {...?claims, ...withFactor};
  }

  @override
  Future<void> signOut() async => claims = null;
}

Future<void> _login(WidgetTester tester, _Gateway gateway) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(initialLocation: '/admin-login', routes: [
    GoRoute(
        path: '/admin-login',
        builder: (_, __) => AdminLoginScreen(gateway: gateway)),
    GoRoute(
        path: '/admin',
        builder: (_, __) => const Scaffold(body: Text('dashboard stub'))),
  ]);
  await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(0), 'a@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
  await tester.tap(find.widgetWithText(FilledButton, 'Admin login'));
  await tester.pumpAndSettle();
}

void main() {
  group('second factor', () {
    test('a password alone opens no administrator screen', () {
      expect(adminAccessAllowed({'adminRole': 'superAdmin'}, 'dashboard', false),
          isFalse);
      expect(adminAccessAllowed(withFactor, 'dashboard', false), isTrue);
    });

    test('only the owner can exempt an account, by claim', () {
      expect(
          adminAccessAllowed({
            'adminRole': 'superAdmin',
            'adminPasswordOnly': true,
          }, 'settings', true),
          isTrue);
      expect(
          adminAccessAllowed({
            'adminRole': 'superAdmin',
            'adminPasswordOnly': 'yes',
          }, 'settings', true),
          isFalse);
    });

    testWidgets('sign-in without one leads to setup, not to the dashboard',
        (tester) async {
      final gateway = _Gateway({'adminRole': 'superAdmin'});
      await _login(tester, gateway);
      expect(find.text('dashboard stub'), findsNothing);
      expect(find.text('JBSWY3DPEHPK3PXP'), findsOneWidget);
      await tester.enterText(
          find.byKey(const ValueKey('authenticator-code')), '123456');
      await tester.tap(find.widgetWithText(FilledButton, 'Turn on'));
      await tester.pumpAndSettle();
      expect(gateway.entered, '123456');
      expect(find.text('dashboard stub'), findsOneWidget);
    });

    testWidgets('sign-in with one opens the dashboard', (tester) async {
      await _login(tester, _Gateway(withFactor));
      expect(find.text('dashboard stub'), findsOneWidget);
    });

    test('the normal login sends an administrator to Admin login', () {
      for (final code in ['second-factor-required', 'multi-factor-auth-required']) {
        expect(mapAuthError(code), contains('Use Admin login'));
        expect(mapEmailError(code), contains('Use Admin login'));
      }
    });

    test('functions and storage ask for it as well', () {
      for (final f in ['functions/src/shared/auth.ts', 'storage.rules']) {
        final src = File(f).readAsStringSync();
        expect(src, contains('sign_in_second_factor'), reason: f);
        expect(src, contains('adminPasswordOnly'), reason: f);
      }
    });
  });

  group('audit log', () {
    final entry = {
      'action': 'trade_approved',
      'actorEmail': 'boss@example.com',
      'actorId': 'admin1',
      'target': 'tradeApplications/w1_painter',
      'workerId': 'w1',
      'reason': 'Known for years',
    };

    test('is searched by person, action, target and reason', () {
      for (final q in ['boss', 'Trade approved', 'w1_painter', 'known FOR', '']) {
        expect(auditMatches(entry, q), isTrue, reason: q);
      }
      expect(auditMatches(entry, 'plumber'), isFalse);
      expect(auditMatches(entry, 'boss painter'), isTrue);
    });

    test('an entry names the action, person, target and reason', () {
      final e = auditEntry(
          action: 'category_toggle',
          target: 'categories/painter',
          actorId: 'admin1',
          reason: ' closed ',
          details: {'active': false});
      expect(e['reason'], 'closed');
      expect(e['target'], 'categories/painter');
      expect(e['active'], false);
      expect(e.keys, containsAll(['actorId', 'createdAt', 'appVersion']));
      // Details can never replace who did what.
      expect(
          auditEntry(
              action: 'a', target: 't', actorId: 'admin1',
              details: {'actorId': 'other'})['actorId'],
          'admin1');
    });

    test('no change is written apart from its entry', () {
      for (final f in Directory('lib/features/admin')
          .listSync()
          .whereType<File>()) {
        expect(f.readAsStringSync(), isNot(contains('auditAdmin(')),
            reason: f.path);
      }
    });
  });

  group('reviews', () {
    test('hiding a review takes its rating out of the average', () {
      final start = {'ratingSum': 13, 'reviewCount': 3, 'ratingAvg': 4.3};
      final hidden = ratingAfterModeration(start, rating: 4, hidden: true);
      expect(hidden, (ratingAvg: 4.5, reviewCount: 2, ratingSum: 9));
      final back = ratingAfterModeration(
          {'ratingSum': 9, 'reviewCount': 2, 'ratingAvg': 4.5},
          rating: 4, hidden: false);
      expect(back, (ratingAvg: 4.3, reviewCount: 3, ratingSum: 13));
    });

    test('hiding the only review leaves no rating', () {
      expect(
          ratingAfterModeration(
              {'ratingSum': 5, 'reviewCount': 1, 'ratingAvg': 5},
              rating: 5, hidden: true),
          (ratingAvg: 0, reviewCount: 0, ratingSum: 0));
    });

    test('a disputed job can be reviewed only after the decision', () {
      bool can(bool decided) => reviewEligible(
          status: 'disputed', isCustomer: true,
          alreadyReviewed: false, disputeDecided: decided);
      expect(can(false), isFalse);
      expect(can(true), isTrue);
    });

    testWidgets('no rating is chosen for the customer', (tester) async {
      await tester.pumpWidget(
          const MaterialApp(home: ReviewScreen(bookingId: 'b1')));
      expect(find.byIcon(Icons.star), findsNothing);
      FilledButton submit() => tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, 'Submit review'));
      expect(submit().onPressed, isNull);
      await tester.tap(find.byTooltip('4 stars'));
      await tester.pump();
      expect(find.byIcon(Icons.star), findsNWidgets(4));
      expect(submit().onPressed, isNotNull);
    });
  });

  group('minimum app version', () {
    test('compares numbers, not text', () {
      expect(versionBelow('5.1.9', '5.1.11'), isTrue);
      expect(versionBelow('5.1.11', '5.1.9'), isFalse);
      expect(versionBelow('5.1.11', '5.1.11'), isFalse);
      expect(versionBelow('5.1.11', '6'), isTrue);
      expect(versionBelow('5.1.11+4', '5.1.11'), isFalse);
    });

    test('a missing or broken setting never locks anyone out', () {
      for (final v in [null, '', 'latest', '5.x']) {
        expect(versionBelow('5.1.11', v), isFalse, reason: '$v');
      }
    });

    testWidgets('an old version is asked to update', (tester) async {
      Widget app(String minimum) => ProviderScope(
            key: UniqueKey(),
            overrides: [
              minAppVersionProvider.overrideWith((ref) => Stream.value(minimum))
            ],
            child: const MaterialApp(home: UpdateGate(child: Text('app'))),
          );
      await tester.pumpWidget(app('99.0.0'));
      await tester.pumpAndSettle();
      expect(find.text('Please update Hunar'), findsOneWidget);
      expect(find.text('app'), findsNothing);
      await tester.pumpWidget(app('5.0.0'));
      await tester.pumpAndSettle();
      expect(find.text('app'), findsOneWidget);
    });
  });
}
