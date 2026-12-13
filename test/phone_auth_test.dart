import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/auth/auth_repository.dart';
import 'package:hunar_near_me/features/auth/phone_auth.dart';

/// Records every number handed to verifyPhoneNumber, so the test proves the
/// entered number (any valid Pakistani mobile) is normalised and passed
/// through unchanged in meaning — there is no allowed-numbers list.
class FakeGateway implements PhoneAuthGateway {
  final List<String> sentTo = [];
  final List<int?> resendTokens = [];
  String? failCode;
  String? failMessage;
  bool autoVerify = false;

  @override
  Future<void> verifyPhoneNumber({
    required String e164,
    int? forceResendingToken,
    required void Function(String, int?) onCodeSent,
    required void Function(Object) onAutoVerified,
    required void Function(String, String?) onFailed,
    required void Function(String) onAutoRetrievalTimeout,
  }) async {
    sentTo.add(e164);
    resendTokens.add(forceResendingToken);
    if (failCode != null) {
      onFailed(failCode!, failMessage);
    } else if (autoVerify) {
      onAutoVerified(Object());
    } else {
      onCodeSent('verification-id', 42);
    }
  }

  @override
  Future<String> signInWithSmsCode(
          String verificationId, String smsCode) async =>
      'uid-1';

  @override
  Future<String> signInWithAutoCredential(Object credential) async => 'uid-1';

  @override
  Object smsCredential(String verificationId, String smsCode) => Object();
}

void main() {
  group('PhoneNumbers.toE164 accepts any Pakistani mobile format', () {
    test('03XX, 3XX, 92, +92 and 0092 formats all normalise', () {
      const expected = '+923001234567';
      expect(PhoneNumbers.toE164('03001234567'), expected);
      expect(PhoneNumbers.toE164('0300 1234567'), expected);
      expect(PhoneNumbers.toE164('0300-1234567'), expected);
      expect(PhoneNumbers.toE164('3001234567'), expected);
      expect(PhoneNumbers.toE164('923001234567'), expected);
      expect(PhoneNumbers.toE164('+923001234567'), expected);
      expect(PhoneNumbers.toE164('+92 300 1234567'), expected);
      expect(PhoneNumbers.toE164('00923001234567'), expected);
    });

    test('different numbers stay different (no fixed list)', () {
      expect(PhoneNumbers.toE164('03219876543'), '+923219876543');
      expect(PhoneNumbers.toE164('03455550101'), '+923455550101');
      expect(PhoneNumbers.toE164('03123456789'), '+923123456789');
    });

    test('invalid numbers are rejected', () {
      expect(() => PhoneNumbers.toE164('12345'), throwsFormatException);
      expect(() => PhoneNumbers.toE164('04235781234'), throwsFormatException);
      expect(() => PhoneNumbers.toE164('+14155552671'), throwsFormatException);
      expect(PhoneNumbers.isValid('0300123456'), isFalse);
    });

    test('masked display hides the middle digits', () {
      expect(PhoneNumbers.masked('03001234567'), '+92 3•• ••• ••67');
    });
  });

  group('AuthRepository.sendOtp passes the entered number to Firebase', () {
    test('every format reaches verifyPhoneNumber as +92 E.164', () async {
      final fake = FakeGateway();
      final repo = AuthRepository(gateway: fake);
      for (final input in [
        '03001234567',
        '+92 321 9876543',
        '923455550101',
        '3123456789',
      ]) {
        var sent = false;
        await repo.sendOtp(input,
            onSent: () => sent = true, onError: (m) => fail(m));
        expect(sent, isTrue);
      }
      expect(fake.sentTo, [
        '+923001234567',
        '+923219876543',
        '+923455550101',
        '+923123456789',
      ]);
    });

    test('resend reuses the forceResendingToken', () async {
      final fake = FakeGateway();
      final repo = AuthRepository(gateway: fake);
      await repo.sendOtp('03001234567', onSent: () {}, onError: fail);
      await repo.sendOtp('03001234567', onSent: () {}, onError: fail);
      expect(fake.resendTokens, [null, 42]);
    });

    test('invalid number never reaches Firebase', () async {
      final fake = FakeGateway();
      final repo = AuthRepository(gateway: fake);
      String? error;
      await repo.sendOtp('12345', onSent: () {}, onError: (m) => error = m);
      expect(fake.sentTo, isEmpty);
      expect(error, contains('valid Pakistani mobile'));
    });

    test('auto-retrieval completes without code entry', () async {
      final fake = FakeGateway()..autoVerify = true;
      final repo = AuthRepository(gateway: fake);
      var auto = false;
      await repo.sendOtp('03001234567',
          onSent: () {}, onError: fail, onAutoVerified: () => auto = true);
      expect(auto, isTrue);
    });
  });

  group('Firebase errors surface as honest English messages', () {
    final cases = <String, String>{
      'invalid-phone-number': 'not valid',
      'invalid-verification-code': 'code you entered is wrong',
      'session-expired': 'expired',
      'quota-exceeded': 'SMS limit',
      'too-many-requests': 'Too many attempts',
      'operation-not-allowed': 'not set up yet',
      'app-not-authorized': 'not set up yet',
      'network-request-failed': 'No internet',
      'billing-not-enabled': 'not set up yet',
      'firebase-not-ready': 'not set up yet',
    };
    cases.forEach((code, needle) {
      test(code, () {
        final msg = mapAuthError(code);
        expect(msg, contains(needle));
        expect(msg, isNot(contains(RegExp(r'[\u0600-\u06FF]'))),
            reason: 'English only, no Urdu script');
      });
    });

    test('BILLING_NOT_ENABLED inside the message is recognised', () {
      expect(mapAuthError('unknown', 'BILLING_NOT_ENABLED'),
          contains('not set up yet'));
    });

    test('sendOtp failure reaches the UI as the mapped message', () async {
      final fake = FakeGateway()..failCode = 'quota-exceeded';
      final repo = AuthRepository(gateway: fake);
      String? error;
      await repo.sendOtp('03001234567',
          onSent: () {}, onError: (m) => error = m);
      expect(error, contains('SMS limit'));
    });
  });
}
