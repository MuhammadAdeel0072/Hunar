import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';

void main() {
  group('no repeated password prompt', () {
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
    test('step-up has no password dialog or reauthentication', () {
      final core =
          File('lib/features/admin/admin_core.dart').readAsStringSync();
      expect(core, isNot(contains('reauthenticateWithCredential')));
      expect(core, isNot(contains('Confirm it is you')));
      // Change-password is the only reauthentication left.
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
