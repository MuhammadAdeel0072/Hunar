import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/features/admin/admin_auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';

/// Area C: Admin change password (repeatable, clear errors), worker
/// approval / fee-payment / wallet-funding decision logic, and the
/// dispute-decision logic owned by admin_core.dart.
class _FakeGateway implements AdminAuthGateway {
  _FakeGateway(this.password);
  String password;
  int changes = 0;

  @override
  Future<Map<String, dynamic>?> signIn(String email, String password) async =>
      {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}};

  @override
  Future<Map<String, dynamic>?> refreshClaims() async =>
      {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}};

  @override
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    if (currentPassword != password) {
      throw FirebaseAuthException(code: 'invalid-credential');
    }
    password = newPassword;
    changes++;
  }

  @override
  Future<SecondFactorSetup> startSecondFactor() => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>?> finishSecondFactor(String code) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}
}

Widget _app(_FakeGateway gateway) => ProviderScope(
      overrides: [
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: MaterialApp(home: AdminChangePasswordScreen(gateway: gateway)),
    );

Future<void> _fillAndSubmit(
    WidgetTester tester, String current, String next, String confirm) async {
  await tester.enterText(find.byType(TextFormField).at(0), current);
  await tester.enterText(find.byType(TextFormField).at(1), next);
  await tester.enterText(find.byType(TextFormField).at(2), confirm);
  await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
  });

  group('change password validation', () {
    test('empty confirm has its own clear error', () {
      expect(
          validateAdminPasswordChange(
              currentPassword: 'oldpass123',
              newPassword: 'newpass123',
              confirmPassword: ''),
          'Confirm your new password.');
    });
  });

  group('change password screen', () {
    testWidgets('works repeatedly: second change uses the new password',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final gateway = _FakeGateway('oldpass123');
      await tester.pumpWidget(_app(gateway));
      await tester.pumpAndSettle();

      await _fillAndSubmit(tester, 'oldpass123', 'newpass123', 'newpass123');
      expect(gateway.password, 'newpass123');
      expect(find.text('Admin password changed successfully.'), findsWidgets);

      // Fields were cleared; changing again straight away works with
      // the new password as the current one.
      await _fillAndSubmit(tester, 'newpass123', 'thirdpass1', 'thirdpass1');
      expect(gateway.password, 'thirdpass1');
      expect(gateway.changes, 2);
      expect(AdminSession.stepUpFresh, isTrue);
    });

    testWidgets('wrong current shows error, then correct retry works',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final gateway = _FakeGateway('oldpass123');
      await tester.pumpWidget(_app(gateway));
      await tester.pumpAndSettle();

      await _fillAndSubmit(tester, 'wrongpass1', 'newpass123', 'newpass123');
      expect(gateway.changes, 0);
      expect(
          find.textContaining('Current password is incorrect'), findsOneWidget);

      await _fillAndSubmit(tester, 'oldpass123', 'newpass123', 'newpass123');
      expect(gateway.password, 'newpass123');
      expect(
          find.textContaining('Current password is incorrect'), findsNothing);
    });
  });

  group('dispute decision logic (admin_core)', () {
    test('outcome whitelist and required, capped reason', () {
      expect(adminDisputeDecisionError('customer_upheld', 'Evidence seen'),
          isNull);
      expect(adminDisputeDecisionError('professional_upheld', '  '),
          contains('reason is required'));
      expect(
          adminDisputeDecisionError('refund', 'reason'), contains('outcome'));
      expect(
          adminDisputeDecisionError('no_action', 'x' * 1001), contains('1000'));
      expect(adminDirectActions, contains('adminDecideDispute'));
    });
  });

  group('fee payment audit amount', () {
    test('exact paisa only', () {
      expect(feePaymentAuditAmountPaisa(500), 50000);
      expect(feePaymentAuditAmountPaisa(499.5), 49950);
      expect(feePaymentAuditAmountPaisa(0), isNull);
      expect(feePaymentAuditAmountPaisa(-5), isNull);
      expect(feePaymentAuditAmountPaisa(null), isNull);
      expect(feePaymentAuditAmountPaisa('500'), isNull);
      expect(feePaymentAuditAmountPaisa(10.001), isNull);
    });
  });

  group('decision-path source guards', () {
    final core = File('lib/features/admin/admin_core.dart').readAsStringSync();
    final wallet =
        File('lib/features/admin/admin_wallet.dart').readAsStringSync();

    test('approval re-checks status and writes its audit atomically', () {
      final start = core.indexOf("case 'approveWorker':");
      final end = core.indexOf("case 'requestWorkerInfo':");
      expect(start, greaterThanOrEqualTo(0));
      expect(end, greaterThan(start));
      final segment = core.substring(start, end);
      final tx = segment.indexOf('await db.runTransaction');
      final notify = segment.indexOf('await sendNotification(');
      expect(tx, greaterThanOrEqualTo(0));
      expect(notify, greaterThan(tx));
      final body = segment.substring(tx, notify);
      expect(body, contains('!workerApprovable(current)'));
      // The entry is part of the transaction and the profile names it.
      expect(body, contains('addAudit((r, d) => tx.set(r, d)'));
      expect(body, contains("action: 'approveWorker'"));
      expect(body, contains("tx.update(ref, {...fields, 'lastAudit': audit})"));
      // No second, non-transactional approval path.
      expect(segment, isNot(contains('db.batch()')));
    });

    test('payment decision notification is outside the transaction', () {
      final txStart = core.indexOf("case 'verifyPayment':");
      final txEnd = core.indexOf("case 'adminSetUserStatus':");
      final segment = core.substring(txStart, txEnd);
      expect(segment, contains('await db.runTransaction'));
      expect(segment, contains('await sendNotification('));
      expect(segment, isNot(contains("collection('notifications')")));
    });

    test('wallet funding decision requires step-up', () {
      expect(wallet, contains('ensureStepUp'));
    });
  });
}
