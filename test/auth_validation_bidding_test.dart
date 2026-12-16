import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/widgets/widgets.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';
import 'package:hunar_near_me/features/auth/auth_validators.dart';
import 'package:hunar_near_me/features/auth/email_verification.dart';
import 'package:hunar_near_me/features/auth/verify_email_screen.dart';

class _FakeGateway implements EmailAuthGateway {
  bool signedOut = false;
  @override
  String? get uid => 'uid-1';
  @override
  String? get accountEmail => 'user@example.com';
  @override
  bool get accountEmailVerified => false;
  @override
  String? get accountPhone => null;
  @override
  bool get hasPasswordProvider => true;
  @override
  Future<void> signOut() async => signedOut = true;
  @override
  Future<void> reloadAccount() async {}
  @override
  Future<void> refreshIdToken() async {}
  @override
  Future<bool> writeProfileEmail(String email,
          {required bool verified}) async =>
      true;
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  group('AuthValidators', () {
    test('validates name, email and optional phone', () {
      expect(AuthValidators.fullName(''), contains('required'));
      expect(AuthValidators.fullName('Al'), contains('at least 3'));
      expect(AuthValidators.fullName('Ali123'), contains('letters'));
      expect(AuthValidators.fullName('Ali Khan'), isNull);
      expect(AuthValidators.email(''), contains('required'));
      expect(AuthValidators.email('ali example.com'), contains('spaces'));
      expect(AuthValidators.email('ali@example'), contains('valid email'));
      expect(AuthValidators.email('ali..khan@example.com'),
          contains('valid email'));
      expect(AuthValidators.email('ali.khan@example.com'), isNull);
      expect(AuthValidators.optionalPhone(''), isNull);
      expect(AuthValidators.optionalPhone('12345'), contains('Pakistani'));
      expect(AuthValidators.optionalPhone('0300abc4567'), contains('digits'));
      expect(AuthValidators.optionalPhone('0300 1234567'), isNull);
    });

    test('validates password strength and confirmation', () {
      expect(AuthValidators.newPassword(''), contains('required'));
      expect(AuthValidators.newPassword('abc123'), contains('at least 8'));
      // Owner policy 2026-12-16: 8-15 chars, letters and/or numbers.
      expect(AuthValidators.newPassword('abcdefgh'), isNull);
      expect(AuthValidators.newPassword('12345678'), isNull);
      expect(AuthValidators.newPassword('abc12345'), isNull);
      expect(AuthValidators.newPassword('abcdefghijklmnop'),
          contains('15 characters or less'));
      expect(AuthValidators.newPassword('abcd 1234'), contains('spaces'));
      expect(AuthValidators.newPassword('ali12345', email: 'ali@example.com'),
          isNull);
      expect(AuthValidators.newPassword('secret123'), isNull);
      expect(
          AuthValidators.confirmPassword('', 'secret123'), contains('Confirm'));
      expect(AuthValidators.confirmPassword('secret124', 'secret123'),
          contains('do not match'));
      expect(AuthValidators.confirmPassword('secret123', 'secret123'), isNull);
      expect(AuthValidators.loginPassword(''), contains('required'));
      expect(AuthValidators.loginPassword('oldpass'), isNull);
    });
  });

  testWidgets('auth screens show only Hunar as the app title', (tester) async {
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: WelcomeScreen())));
    await tester.pump();
    expect(find.text('Hunar'), findsOneWidget);
    expect(find.text('Hunar Near Me'), findsNothing);

    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())));
    await tester.pump();
    expect(find.text('Hunar'), findsOneWidget);
    expect(find.text('Hunar Near Me'), findsNothing);
  });

  testWidgets('login shows inline email and password errors', (tester) async {
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: LoginScreen())));
    await tester.pump();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'not-an-email');
    await tester.ensureVisible(find.text('Login'));
    await tester.tap(find.text('Login'));
    await tester.pump();
    expect(find.textContaining('valid email address'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
  });

  testWidgets('customer signup confirm password must match', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        categoriesProvider
            .overrideWith((ref) => Stream.value(const ['Electrician'])),
      ],
      child: const MaterialApp(home: SignupScreen(role: 'customer')),
    ));
    await tester.pump();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test User');
    await tester.enterText(fields.at(1), 'user@example.com');
    await tester.enterText(fields.at(3), 'secret123');
    await tester.ensureVisible(fields.at(4));
    await tester.enterText(fields.at(4), 'secret124');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('verify back: different email returns, then back to login',
      (tester) async {
    final gateway = _FakeGateway();
    final router = GoRouter(initialLocation: '/verify-email', routes: [
      GoRoute(
          path: '/verify-email',
          builder: (_, __) => const VerifyEmailScreen(
              args: VerifyEmailArgs(
                  email: 'user@example.com',
                  next: '/complete-profile',
                  fromAuth: true))),
      GoRoute(
          path: '/login',
          builder: (_, __) => const Scaffold(body: Text('login-step'))),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        emailServiceProvider
            .overrideWithValue(EmailVerificationService(gateway: gateway)),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Use a different e-mail'), findsOneWidget);
    await tester.tap(find.text('Use a different e-mail'));
    await tester.pumpAndSettle();
    expect(find.text('Send verification link'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('verify-email-back')));
    await tester.pumpAndSettle();
    expect(find.text('Use a different e-mail'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('verify-email-back')));
    await tester.pumpAndSettle();
    expect(find.text('login-step'), findsOneWidget);
    expect(gateway.signedOut, isTrue);
  });

  testWidgets('price stepper supports manual entry, + and -, validation',
      (tester) async {
    final controller = TextEditingController(text: '400');
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Form(
          key: form,
          child: PriceStepperField(controller: controller),
        ),
      ),
    ));
    await tester.tap(find.byKey(const ValueKey('price-increment')));
    await tester.pump();
    expect(controller.text, '450');
    await tester.tap(find.byKey(const ValueKey('price-decrement')));
    await tester.pump();
    expect(controller.text, '400');

    await tester.enterText(find.byType(TextFormField), '1250');
    expect(controller.text, '1250');
    expect(form.currentState!.validate(), isTrue);

    await tester.enterText(find.byType(TextFormField), '0');
    await tester.pump();
    expect(form.currentState!.validate(), isFalse);
    expect(find.text('Price must be more than Rs. 0.'), findsOneWidget);
  });
}
