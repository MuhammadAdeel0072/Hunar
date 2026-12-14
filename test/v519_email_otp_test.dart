import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/auth/email_otp_service.dart';
import 'package:hunar_near_me/features/auth/email_verification.dart';
import 'package:hunar_near_me/features/auth/verify_email_screen.dart';

/// v5.1.9 email OTP: service parsing/error mapping with a fake
/// transport, and the verify-email screen states with injected fakes.
/// No real mail is sent and no backend is contacted.

class FakeTransport {
  final List<(Uri, Map<String, dynamic>, Duration)> calls = [];
  EmailOtpHttpResponse response =
      const EmailOtpHttpResponse(200, '{"ok":true,"token":"test-token"}');
  Object? throwError;
  Duration delay = Duration.zero;

  Future<EmailOtpHttpResponse> call(
      Uri uri, Map<String, dynamic> body, Duration timeout) async {
    calls.add((uri, body, timeout));
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (throwError != null) throw throwError!;
    return response;
  }
}

class FakeWriter implements EmailOtpProfileWriter {
  final List<String> marked = [];
  @override
  Future<void> markEmailOtpVerified(String uid) async => marked.add(uid);
}

class FakeEmailGateway implements EmailAuthGateway {
  @override
  String? get uid => 'uid-1';
  @override
  String? get accountEmail => 'muhammad@example.com';
  @override
  bool get accountEmailVerified => false;
  @override
  String? get accountPhone => null;
  @override
  bool get hasPasswordProvider => true;
  @override
  Future<void> createEmailAccount(String e, String p) async {}
  @override
  Future<void> signInWithEmailPassword(String e, String p) async {}
  @override
  Future<void> signOut() async {}
  @override
  Future<void> linkPhoneCredential(Object c) async {}
  @override
  Future<void> verifyBeforeUpdateEmail(String e) async {}
  @override
  Future<void> linkEmailCredential(String e, String p) async {}
  @override
  Future<void> sendEmailVerification() async {}
  @override
  Future<void> reloadAccount() async {}
  @override
  Future<void> refreshIdToken() async {}
  @override
  Future<void> reauthenticate(String p) async {}
  @override
  Future<void> sendPasswordResetEmail(String e) async {}
  @override
  Future<void> updatePassword(String p) async {}
  @override
  Future<bool> writeProfileEmail(String e, {required bool verified}) async =>
      true;
  @override
  Future<bool> writePendingEmail(String e) async => true;
  @override
  Future<bool> writeProfilePhone(String e164) async => true;
}

EmailOtpService serviceWith(FakeTransport t,
        {String base = 'https://otp.example.com/'}) =>
    EmailOtpService(baseUrl: base, transport: t.call);

void main() {
  group('EmailOtpService', () {
    test('send posts normalized email to /send-email-otp, 60s timeout',
        () async {
      final t = FakeTransport();
      await serviceWith(t).sendEmailOtp('  Muhammad@Example.com ');
      expect(t.calls.single.$1.toString(),
          'https://otp.example.com/send-email-otp');
      expect(t.calls.single.$2, {'email': 'muhammad@example.com'});
      expect(t.calls.single.$3, const Duration(seconds: 60));
    });

    test('verify posts email + code + signed token to /verify-email-otp',
        () async {
      final t = FakeTransport();
      final service = serviceWith(t);
      await service.sendEmailOtp('muhammad@example.com');
      await service.verifyEmailOtp('muhammad@example.com', '123456');
      expect(t.calls.last.$1.path, '/verify-email-otp');
      expect(t.calls.last.$2, {
        'email': 'muhammad@example.com',
        'code': '123456',
        'token': 'test-token',
      });
    });

    test('verify without a send token fails locally as no-active-code',
        () async {
      final t = FakeTransport();
      await expectLater(
          serviceWith(t).verifyEmailOtp('muhammad@example.com', '123456'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'no-active-code')));
      expect(t.calls, isEmpty);
    });

    test('send success without token is never treated as sent', () async {
      final t = FakeTransport()
        ..response = const EmailOtpHttpResponse(200, '{"ok":true}');
      await expectLater(
          serviceWith(t).sendEmailOtp('muhammad@example.com'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'invalid-token')));
    });

    test('unconfigured URL throws not-configured, no transport call', () async {
      final t = FakeTransport();
      final s = serviceWith(t, base: '');
      expect(s.isConfigured, isFalse);
      await expectLater(
          s.sendEmailOtp('muhammad@example.com'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'not-configured')
              .having((e) => e.message, 'message',
                  contains('verification link instead'))));
      expect(t.calls, isEmpty);
    });

    test('error string code maps to friendly message', () async {
      final t = FakeTransport();
      final service = serviceWith(t);
      await service.sendEmailOtp('muhammad@example.com');
      t.response = const EmailOtpHttpResponse(
          400, '{"ok":false,"error":"expired-code"}');
      await expectLater(
          service.verifyEmailOtp('muhammad@example.com', '123456'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'expired-code')
              .having((e) => e.message, 'message', contains('expired'))));
    });

    test('error object code and HTTP-only failures are mapped', () async {
      final t = FakeTransport();
      final service = serviceWith(t);
      await service.sendEmailOtp('muhammad@example.com');
      t.response = const EmailOtpHttpResponse(
          429, '{"ok":false,"error":{"code":"too-many-attempts"}}');
      await expectLater(
          service.verifyEmailOtp('muhammad@example.com', '123456'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'too-many-attempts')));
      t.response = const EmailOtpHttpResponse(429, 'slow down');
      await expectLater(
          serviceWith(t).sendEmailOtp('muhammad@example.com'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'too-many-requests')));
      t.response = const EmailOtpHttpResponse(500, 'oops');
      await expectLater(
          serviceWith(t).sendEmailOtp('muhammad@example.com'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'server-error')));
    });

    test('ok:false on HTTP 200 is still a failure, never fake success',
        () async {
      final t = FakeTransport();
      final service = serviceWith(t);
      await service.sendEmailOtp('muhammad@example.com');
      t.response =
          const EmailOtpHttpResponse(200, '{"ok":false,"error":"wrong-code"}');
      await expectLater(
          service.verifyEmailOtp('muhammad@example.com', '000000'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'wrong-code')));
    });

    test('network failure and timeout map to typed errors', () async {
      final t = FakeTransport()..throwError = Exception('socket closed');
      await expectLater(
          serviceWith(t).sendEmailOtp('muhammad@example.com'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'network')));
      t.throwError = TimeoutException('slow');
      await expectLater(
          serviceWith(t).sendEmailOtp('muhammad@example.com'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'timeout')));
    });

    test('invalid email / code rejected before any transport call', () async {
      final t = FakeTransport();
      await expectLater(
          serviceWith(t).sendEmailOtp('not-an-email'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'invalid-email')));
      await expectLater(
          serviceWith(t).verifyEmailOtp('muhammad@example.com', '123'),
          throwsA(isA<EmailOtpException>()
              .having((e) => e.code, 'code', 'invalid-code')));
      expect(t.calls, isEmpty);
    });

    test('onWaking fires when the send is slow (free-tier wake)', () async {
      final t = FakeTransport()..delay = const Duration(milliseconds: 60);
      var waking = false;
      final s = EmailOtpService(
          baseUrl: 'https://otp.example.com',
          transport: t.call,
          wakingAfter: const Duration(milliseconds: 10));
      await s.sendEmailOtp('muhammad@example.com',
          onWaking: () => waking = true);
      expect(waking, isTrue);
    });
  });

  group('VerifyEmailScreen email OTP', () {
    void phoneSize(WidgetTester tester) {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
    }

    Future<void> pumpScreen(
        WidgetTester tester, EmailOtpService otp, FakeWriter writer) async {
      phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
          overrides: [
            emailServiceProvider.overrideWithValue(
                EmailVerificationService(gateway: FakeEmailGateway())),
            emailOtpServiceProvider.overrideWithValue(otp),
            emailOtpProfileWriterProvider.overrideWithValue(writer),
          ],
          child: const MaterialApp(
              home: VerifyEmailScreen(
                  args: VerifyEmailArgs(email: 'muhammad@example.com')))));
      await tester.pump();
    }

    testWidgets(
        'send code, resend cooldown, wrong code error, fallback present, '
        'correct code verifies by code', (tester) async {
      final t = FakeTransport();
      final writer = FakeWriter();
      await pumpScreen(tester, serviceWith(t), writer);
      // Primary OTP path + labelled link fallback on the pending screen.
      expect(find.text('Send OTP code'), findsOneWidget);
      expect(find.textContaining('verification link instead'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      await tester.tap(find.text('Send OTP code'));
      await tester.pump();
      expect(find.textContaining('Enter the 6-digit code'), findsOneWidget);
      expect(find.text('Use verification link instead'), findsOneWidget);
      // Resend disabled during the 60s cooldown.
      expect(find.textContaining('Resend code in 00:'), findsOneWidget);
      final resend = tester.widget<OutlinedButton>(find.ancestor(
          of: find.textContaining('Resend code in'),
          matching: find.byType(OutlinedButton)));
      expect(resend.onPressed, isNull);
      expect(tester.takeException(), isNull);

      // Wrong code: backend says so, error shown, still on entry screen.
      t.response =
          const EmailOtpHttpResponse(400, '{"ok":false,"error":"wrong-code"}');
      await tester.enterText(find.byType(EditableText).first, '000000');
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('That code is not correct'), findsOneWidget);
      expect(find.text('Email verified by code'), findsNothing);
      expect(writer.marked, isEmpty);

      // Correct code: verified-by-code state, profile flag written.
      t.response =
          const EmailOtpHttpResponse(200, '{"ok":true,"token":"test-token"}');
      await tester.enterText(find.byType(EditableText).first, '123456');
      await tester.pump();
      await tester.pump();
      expect(find.text('Email verified by code'), findsOneWidget);
      expect(find.text('Your email is verified by code'), findsOneWidget);
      expect(writer.marked, ['uid-1']);
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 61));
    });

    testWidgets('unconfigured backend: honest error, fallback visible',
        (tester) async {
      final t = FakeTransport();
      await pumpScreen(tester, serviceWith(t, base: ''), FakeWriter());
      await tester.tap(find.text('Send OTP code'));
      await tester.pump();
      expect(find.textContaining('not set up yet'), findsOneWidget);
      expect(find.textContaining('verification link instead'), findsWidgets);
      expect(find.textContaining('Enter the 6-digit code'), findsNothing);
      expect(t.calls, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('golden: email OTP entry at 360x740', (tester) async {
      final t = FakeTransport();
      await pumpScreen(tester, serviceWith(t), FakeWriter());
      await tester.tap(find.text('Send OTP code'));
      await tester.pump();
      await expectLater(find.byType(VerifyEmailScreen),
          matchesGoldenFile('goldens/email_otp_360.png'));
      await tester.pump(const Duration(seconds: 61));
    });
  });
}
