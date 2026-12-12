import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import '../../core/data/categories.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import 'auth_repository.dart';

final authRepoProvider = Provider((ref) => AuthRepository());

/// SCR-001 Welcome and roles
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(children: [
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                decoration: BoxDecoration(
                    color: const Color(0xFF0E6B3D),
                    borderRadius: BorderRadius.circular(20)),
                child: Column(children: [
                  const Icon(Icons.build_outlined,
                      color: Colors.white, size: 40),
                  const SizedBox(height: 8),
                  const Text('Hunar Near Me',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700)),
                  const Text('ہنر آپ کے قریب',
                      style: TextStyle(color: Colors.white, fontSize: 20)),
                  const SizedBox(height: 6),
                  const Text('Find trusted skilled professionals near you',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                  const Divider(color: Colors.white24, height: 28),
                  const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.place_outlined,
                            color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text('Local Experts',
                            style:
                                TextStyle(color: Colors.white, fontSize: 13)),
                        SizedBox(width: 22),
                        Icon(Icons.check_circle_outline,
                            color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text('Trusted Reviews',
                            style:
                                TextStyle(color: Colors.white, fontSize: 13)),
                      ]),
                ]),
              ),
              Image.asset('assets/images/hero_workers.png',
                  width: double.infinity, fit: BoxFit.fitWidth),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(children: [
                  const Text('Let’s Get Started',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                  const Text('Choose how you want to join',
                      style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  PrimaryButton(
                      label: 'Register as Customer',
                      trailing: Icons.arrow_forward,
                      onPressed: () => context.push('/choose-service')),
                  const SizedBox(height: 12),
                  OutlineButtonX(
                      label: 'Register as Worker',
                      icon: Icons.engineering_outlined,
                      onPressed: () => context.push('/signup/worker')),
                  const SizedBox(height: 14),
                  TextButton(
                      onPressed: () => context.push('/login'),
                      child: const Text.rich(TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(color: AppColors.textSecondary),
                          children: [
                            TextSpan(
                                text: 'Login',
                                style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700))
                          ]))),
                  const Text('English  |  اردو',
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 12)),
                ]),
              ),
            ]),
          ),
        ),
      );
}

/// SCR-002 Choose Service Type (loaded from the admin category list in production)
class ChooseServiceScreen extends ConsumerStatefulWidget {
  const ChooseServiceScreen({super.key});
  @override
  ConsumerState<ChooseServiceScreen> createState() => _ChooseServiceState();
}

class _ChooseServiceState extends ConsumerState<ChooseServiceScreen> {
  final _picked = <String>{};
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Hunar Near Me',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            centerTitle: true,
            actions: const [
              Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Center(
                      child: Text('English ⌄', style: TextStyle(fontSize: 13))))
            ]),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Choose Service Type',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryPressed)),
            const Text('Select the service you need',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.92,
                children: [
                  for (final c in fallbackCategories)
                    GestureDetector(
                      onTap: () => setState(() => _picked.contains(c.name)
                          ? _picked.remove(c.name)
                          : _picked.add(c.name)),
                      child: Container(
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: _picked.contains(c.name)
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: _picked.contains(c.name) ? 2 : 1)),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(c.asset, width: 60, height: 60),
                              const SizedBox(height: 6),
                              Text(c.name,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500)),
                            ]),
                      ),
                    ),
                ],
              ),
            ),
          ]),
        ),
        bottomNavigationBar: BottomBarButton(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            PrimaryButton(
                label: 'Continue',
                trailing: Icons.arrow_forward,
                onPressed: () {
                  if (_picked.isNotEmpty)
                    ref.read(selectedCategoryProvider.notifier).state =
                        _picked.first;
                  context.push('/signup/customer');
                }),
            TextButton(
                onPressed: () => context.push('/signup/customer'),
                child: const Text('Skip for now')),
          ]),
        ),
      );
}

/// SCR-003 Customer sign-up and SCR-006 Worker sign-up (step 1: Basic Info)
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, required this.role});
  final String role;
  @override
  State<SignupScreen> createState() => _SignupState();
}

class _SignupState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _phone = TextEditingController(),
      _pass = TextEditingController();
  String? _trade;
  bool _loading = false;
  bool get _worker => widget.role == 'worker';

  Future<void> _next(WidgetRef ref) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final data = SignupData(
        role: widget.role,
        name: _name.text.trim(),
        phone: _phone.text,
        password: _pass.text,
        trade: _trade);
    await ref.read(authRepoProvider).sendOtp(_phone.text, onSent: () {
      setState(() => _loading = false);
      context.push('/otp', extra: data);
    }, onError: (m) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    });
  }

  @override
  Widget build(BuildContext context) => Consumer(
      builder: (context, ref, _) => Scaffold(
            appBar: AppBar(
                title: Text(
                    _worker ? 'Register as Worker' : 'Register as Customer',
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _form,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                            color: AppColors.tint,
                            borderRadius: BorderRadius.circular(20)),
                        child: Row(children: [
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(
                                    _worker
                                        ? 'Register as Worker'
                                        : 'Register as Customer',
                                    style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryPressed)),
                                const SizedBox(height: 4),
                                Text(
                                    _worker
                                        ? 'Showcase your skills and get more work'
                                        : 'Find trusted skilled professionals near you',
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13)),
                              ])),
                          Image.asset(
                              _worker
                                  ? 'assets/images/hero_worker.png'
                                  : 'assets/images/hero_customer.png',
                              height: 100),
                        ]),
                      ),
                      const SizedBox(height: 14),
                      StepBar(current: 1, total: _worker ? 5 : 3),
                      const SizedBox(height: 4),
                      Text(
                          _worker
                              ? 'Basic Info · Skills · Location · Documents · Done'
                              : 'Basic Info · Location · Done',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      const Text('Full Name',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _name,
                          hint: 'Enter your full name',
                          icon: Icons.person_outline,
                          validator: (v) => (v ?? '').trim().length < 3
                              ? 'Enter your full name'
                              : null),
                      const SizedBox(height: 12),
                      const Text('Mobile Number',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _phone,
                          hint: '3XX XXXXXXX',
                          phone: true,
                          validator: (v) => RegExp(r'^(0|92|\+92)?3\d{9}$')
                                  .hasMatch((v ?? '')
                                      .replaceAll(RegExp(r'[\s-]'), ''))
                              ? null
                              : 'Enter a valid Pakistani mobile number'),
                      const SizedBox(height: 12),
                      const Text('Password',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _pass,
                          hint: 'Create a password',
                          icon: Icons.lock_outline,
                          password: true,
                          validator: (v) => RegExp(
                                      r'^(?=.*[A-Za-z])(?=.*\d).{8,}$')
                                  .hasMatch(v ?? '')
                              ? null
                              : 'At least 8 characters, one letter and one number'),
                      const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                              'At least 8 characters, one letter and one number',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary))),
                      if (_worker) ...[
                        const SizedBox(height: 12),
                        const Text('Select Your Main Profession',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _trade,
                          decoration: const InputDecoration(
                              prefixIcon: Icon(Icons.work_outline,
                                  color: AppColors.textSecondary),
                              hintText: 'Choose your profession'),
                          items: [
                            for (final c in fallbackCategories
                                .where((c) => c.name != 'More'))
                              DropdownMenuItem(
                                  value: c.name, child: Text(c.name))
                          ],
                          onChanged: (v) => setState(() => _trade = v),
                          validator: (v) =>
                              v == null ? 'Choose your profession' : null,
                        ),
                      ],
                    ]),
              ),
            ),
            bottomNavigationBar: BottomBarButton(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                PrimaryButton(
                    label: 'Continue',
                    trailing: Icons.arrow_forward,
                    loading: _loading,
                    onPressed: () => _next(ref)),
                const SizedBox(height: 6),
                const Text(
                    'By continuing, you agree to our Terms & Privacy Policy',
                    style: TextStyle(
                        fontSize: 11, color: AppColors.textSecondary)),
              ]),
            ),
          ));
}

/// SCR-011 OTP verification (6 digits, 5 min expiry, 60 s resend)
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.data});
  final SignupData data;
  @override
  ConsumerState<OtpScreen> createState() => _OtpState();
}

class _OtpState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();
  int _left = 60;
  Timer? _t;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _left = 60;
    _t?.cancel();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left == 0) {
        t.cancel();
      } else {
        setState(() => _left--);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(authRepoProvider)
          .verifyAndCreate(_code.text, widget.data);
      if (!mounted) return;
      if (result == SignupResult.alreadyRegistered) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('This number already has an account. Please log in.')));
        context.go('/login', extra: widget.data.phone);
        return;
      }
      context
          .go(widget.data.role == 'worker' ? '/screen/10' : '/location-picker');
    } on FirebaseAuthException catch (e) {
      final message = switch (e.code) {
        'invalid-verification-code' =>
          'Code did not match. Check the test number and code saved in Firebase.',
        'session-expired' =>
          'This verification session expired. Go back and request a fresh code.',
        _ => 'Sign-up failed (${e.code}): ${e.message ?? 'Please try again.'}',
      };
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Firebase error (${e.code}): ${e.message ?? ''}')));
      }
    } catch (e) {
      debugPrint('OTP sign-up failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not complete signup. Please try again.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = PinTheme(
        width: 48,
        height: 58,
        textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD1D5DB), width: 1.5)));
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          const CircleAvatar(
              radius: 48,
              backgroundColor: AppColors.tint,
              child: Icon(Icons.phone_android,
                  size: 40, color: AppColors.primary)),
          const SizedBox(height: 16),
          const Text('Verify your number',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryPressed)),
          const SizedBox(height: 6),
          const Text('We sent a 6-digit code by SMS to',
              style: TextStyle(color: AppColors.textSecondary)),
          Text('+${AuthRepository.normalize(widget.data.phone)}',
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 22),
          Pinput(
              length: 6,
              controller: _code,
              defaultPinTheme: box,
              focusedPinTheme: box.copyWith(
                  decoration: box.decoration!.copyWith(
                      border: Border.all(color: AppColors.primary, width: 2),
                      color: Colors.white)),
              onCompleted: (_) => _verify()),
          const SizedBox(height: 16),
          Text(
              _left > 0
                  ? 'Resend in 00:${_left.toString().padLeft(2, '0')}'
                  : 'Did not get the code?',
              style: const TextStyle(color: AppColors.textSecondary)),
          if (_left == 0)
            TextButton(
                onPressed: () async {
                  await ref.read(authRepoProvider).sendOtp(
                        widget.data.phone,
                        onSent: _start,
                        onError: (m) => ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(m))),
                      );
                },
                child: const Text('Resend code')),
          const Spacer(),
          PrimaryButton(
              label: 'Verify',
              loading: _busy,
              onPressed: _code.text.length == 6 ? _verify : null),
        ]),
      ),
    );
  }
}

/// SCR-012 Login (mobile + password)
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.initialPhone = ''});
  final String initialPhone;
  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController(), _pass = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _phone.text = widget.initialPhone;
  }

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await ref.read(authRepoProvider).login(_phone.text, _pass.text);
      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Wrong mobile number or password')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                    height: 132,
                    width: double.infinity,
                    child: Image.asset('assets/images/hero_workers.png',
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.5)))),
            const SizedBox(height: 16),
            const Text('Welcome back',
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryPressed)),
            const Text('Login to find or offer skilled services',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 18),
            const Text('Mobile Number',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            AppField(controller: _phone, hint: '3XX XXXXXXX', phone: true),
            const SizedBox(height: 12),
            const Text('Password',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            AppField(
                controller: _pass,
                hint: 'Enter your password',
                icon: Icons.lock_outline,
                password: true),
            Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: () => context.push('/screen/13'),
                    child: const Text('Forgot password?'))),
            PrimaryButton(
                label: 'Login',
                trailing: Icons.arrow_forward,
                loading: _busy,
                onPressed: _login),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: OutlineButtonX(
                      label: 'Customer',
                      icon: Icons.person_outline,
                      onPressed: () => context.push('/choose-service'))),
              const SizedBox(width: 10),
              Expanded(
                  child: OutlineButtonX(
                      label: 'Worker',
                      icon: Icons.engineering_outlined,
                      onPressed: () => context.push('/signup/worker'))),
            ]),
          ]),
        ),
      );
}
