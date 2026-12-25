import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';

void main() {
  group('admin session and password step-up', () {
    test('one login + claims allows actions', () {
      expect(
          adminSessionActionAllowed(
              signedIn: true, role: 'superAdmin', expired: false),
          isTrue);
    });
    test('expired or claimless session is refused', () {
      expect(
          adminSessionActionAllowed(
              signedIn: true, role: 'superAdmin', expired: true),
          isFalse);
      expect(
          adminSessionActionAllowed(signedIn: true, role: null, expired: false),
          isFalse);
      expect(
          adminSessionActionAllowed(
              signedIn: false, role: 'superAdmin', expired: false),
          isFalse);
    });
    test('step-up asks again only after the freshness window', () {
      final now = DateTime(2026, 12, 16, 12);
      bool freshAfter(Duration age) =>
          AdminSession.stepUpFreshAt(now, now.subtract(age));
      expect(freshAfter(const Duration(minutes: 5)), isTrue);
      expect(freshAfter(const Duration(minutes: 5, seconds: 1)), isFalse);
      expect(AdminSession.stepUpFreshAt(now, null), isFalse);

      final core =
          File('lib/features/admin/admin_core.dart').readAsStringSync();
      final skip = core.indexOf('if (AdminSession.stepUpFresh) return true;');
      final ask = core.indexOf('reauthenticateWithCredential');
      expect(skip, greaterThanOrEqualTo(0));
      expect(ask, greaterThan(skip),
          reason: 'a fresh proof must be checked before asking again');
      final auth =
          File('lib/features/admin/admin_auth_screens.dart').readAsStringSync();
      expect(auth, contains('reauthenticateWithCredential'));
    });
  });

  group('friendly errors', () {
    test('no raw codes or internal wording', () {
      for (final code in [
        'permission-denied',
        'unauthenticated',
        'unavailable',
        'not-found',
        'internal',
        null,
      ]) {
        final msg = plainCallableError(code, null);
        expect(msg, isNot(contains('Code:')));
        expect(msg.toLowerCase(), isNot(contains('internal')));
      }
      expect(friendlyAdminError(StateError('x')),
          'Something went wrong. Please try again.');
    });
    test('permission error is explained', () {
      expect(plainCallableError('permission-denied', null),
          contains('not allowed'));
    });
  });

  test('wallet ledger type matches published rules whitelist', () {
    final wallet =
        File('lib/features/admin/admin_wallet.dart').readAsStringSync();
    expect(wallet, contains("'type': 'bank_topup'"));
    expect(wallet, isNot(contains('bank_transfer_credit')));
    expect(wallet, isNot(contains('Failed: \$e')));
  });

  test('duplicate admin calls are guarded', () {
    final core = File('lib/features/admin/admin_core.dart').readAsStringSync();
    expect(core, contains('_adminCallsInFlight'));
    expect(core, contains('duplicate tap'));
  });
  test('direct actions never call undeployed functions first', () {
    final src = File('lib/features/admin/admin_core.dart').readAsStringSync();
    expect(src.contains('if (adminDirectActions.contains(fn))'), isTrue);
    expect(plainCallableError('internal', 'internal'),
        'Something went wrong. Please try again.');
  });
}
