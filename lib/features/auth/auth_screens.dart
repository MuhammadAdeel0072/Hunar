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
import '../admin/admin_config.dart';
import 'auth_repository.dart';

final authRepoProvider = Provider((ref) => AuthRepository());

String authErrorMessage(FirebaseAuthException error) => switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'email-already-in-use' => 'This email already has an account. Log in.',
      'weak-password' => 'Choose a stronger password.',
      'wrong-password' ||
      'invalid-credential' =>
        'The email or password is incorrect.',
      'too-many-requests' => 'Too many attempts. Please wait and try again.',
      'network-request-failed' =>
        'Could not connect. Check your internet connection and try again.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };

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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.asset(
                      'assets/logo/hunar_icon_1024.png',
                      key: const Key('hunar-brand-logo'),
                      width: 72,
                      height: 72,
                      semanticLabel: 'Hunar Near Me logo',
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Hunar Near Me',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700)),
                  const Text('Trusted workers near you',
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
                  TextButton.icon(
                    onPressed: () => context.push('/admin/login'),
                    icon: const Icon(Icons.admin_panel_settings_outlined,
                        size: 18),
                    label: const Text('Admin sign in'),
                  ),
                  const Text('English',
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
      _email = TextEditingController(),
      _pass = TextEditingController();
  String? _trade;
  bool _loading = false;
  bool _emailMode = false;
  bool get _worker => widget.role == 'worker';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  void _continueAfterSignup(SignupData data) {
    context.go(data.role == 'worker' ? '/worker' : '/location-picker');
  }

  Future<void> _next(WidgetRef ref) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final data = SignupData(
        role: widget.role,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        password: _pass.text,
        email: _email.text.trim(),
        method: _emailMode ? SignupMethod.email : SignupMethod.phone,
        trade: _trade);
    try {
      if (_emailMode) {
        final result = await ref.read(authRepoProvider).beginEmailSignup(data);
        if (!mounted) return;
        switch (result) {
          case EmailSignupResult.verificationSent:
            context.push('/email-verification', extra: data);
            break;
          case EmailSignupResult.created:
            _continueAfterSignup(data);
            break;
          case EmailSignupResult.alreadyRegistered:
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content:
                    Text('This email already has an account. Please log in.')));
            context.go('/login', extra: data.email);
            break;
        }
      } else {
        await ref.read(authRepoProvider).sendOtp(
          data.phone,
          onSent: () {
            if (!mounted) return;
            context.push('/otp', extra: data);
          },
          onError: (message) {
            if (!mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(message)));
          },
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authErrorMessage(error))),
        );
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Firebase error (${error.code}): ${error.message ?? ''}')),
        );
      }
    } catch (error) {
      debugPrint('Sign-up failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not start sign-up. Please try again.')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                      const Text('Choose sign-up method',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      Wrap(spacing: 8, children: [
                        ChoiceChip(
                          label: const Text('Phone OTP'),
                          selected: !_emailMode,
                          onSelected: _loading
                              ? null
                              : (_) => setState(() => _emailMode = false),
                        ),
                        ChoiceChip(
                          label: const Text('Email + password'),
                          selected: _emailMode,
                          onSelected: _loading
                              ? null
                              : (_) => setState(() => _emailMode = true),
                        ),
                      ]),
                      if (_emailMode) ...[
                        const SizedBox(height: 4),
                        const Text(
                            'We will send a verification link. Your profile is created after you verify.',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ],
                      const SizedBox(height: 14),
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
                      if (_emailMode) ...[
                        const SizedBox(height: 12),
                        const Text('Email Address',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        AppField(
                          controller: _email,
                          hint: 'you@example.com',
                          icon: Icons.email_outlined,
                          keyboard: TextInputType.emailAddress,
                          validator: (value) =>
                              RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                      .hasMatch((value ?? '').trim())
                                  ? null
                                  : 'Enter a valid email address',
                        ),
                        const SizedBox(height: 12),
                        const Text('Mobile Number (optional)',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        AppField(
                          controller: _phone,
                          hint: '3XX XXXXXXX',
                          phone: true,
                          validator: (value) {
                            final phone =
                                (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
                            if (phone.isEmpty ||
                                RegExp(r'^(0|92|\+92)?3\d{9}$')
                                    .hasMatch(phone)) {
                              return null;
                            }
                            return 'Enter a valid Pakistani mobile number';
                          },
                        ),
                      ] else ...[
                        const SizedBox(height: 12),
                        const Text('Mobile Number',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        AppField(
                          controller: _phone,
                          hint: '3XX XXXXXXX',
                          phone: true,
                          validator: (value) => RegExp(r'^(0|92|\+92)?3\d{9}$')
                                  .hasMatch((value ?? '')
                                      .replaceAll(RegExp(r'[\s-]'), ''))
                              ? null
                              : 'Enter a valid Pakistani mobile number',
                        ),
                      ],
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
                    label: _emailMode ? 'Send verification link' : 'Continue',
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

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key, required this.data});

  final SignupData data;

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationState();
}

class _EmailVerificationState extends ConsumerState<EmailVerificationScreen>
    with WidgetsBindingObserver {
  bool _busy = false;
  bool _resending = false;
  bool _leftApp = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _leftApp = true;
    } else if (state == AppLifecycleState.resumed && _leftApp) {
      _leftApp = false;
      unawaited(_complete(automatic: true));
    }
  }

  void _continueAfterSignup() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email verified. Your account is ready.')),
    );
    context.go(widget.data.role == 'worker' ? '/worker' : '/location-picker');
  }

  Future<void> _complete({bool automatic = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result =
          await ref.read(authRepoProvider).completeEmailSignup(widget.data);
      if (!mounted) return;
      if (result == SignupResult.created) {
        _continueAfterSignup();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('This email already has an account. Please log in.')));
        context.go('/login', extra: widget.data.email);
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      if (error.code == 'email-not-verified' && automatic) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.code == 'email-not-verified'
              ? 'Open the link in your email, then tap this button again.'
              : authErrorMessage(error)),
        ),
      );
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Firebase error (${error.code}): ${error.message ?? ''}')),
        );
      }
    } catch (error) {
      debugPrint('Email sign-up completion failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not finish sign-up. Please try again.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await ref
          .read(authRepoProvider)
          .resendEmailVerification(widget.data.email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('A new verification link has been sent.')));
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authErrorMessage(error))),
        );
      }
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Verify your email')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              const Icon(Icons.mark_email_read_outlined,
                  size: 64, color: AppColors.primary),
              const SizedBox(height: 20),
              const Text(
                'Check your inbox',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Text(
                'We sent a verification link to ${widget.data.email}. No code or OTP is needed. Open the link and verify your address; when you return, your account will be completed automatically.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const Spacer(),
              PrimaryButton(
                label: "I've verified my email",
                loading: _busy,
                onPressed: () => _complete(),
              ),
              TextButton(
                onPressed: _resending ? null : _resend,
                child: Text(_resending ? 'Sending link...' : 'Resend link'),
              ),
            ],
          ),
        ),
      );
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
      context.go(widget.data.role == 'worker' ? '/worker' : '/location-picker');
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

/// SCR-012 Login (mobile or email + password)
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    super.key,
    this.initialPhone = '',
    this.initialEmail = '',
  });

  final String initialPhone;
  final String initialEmail;

  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _emailMode = false;

  @override
  void initState() {
    super.initState();
    _phone.text = widget.initialPhone;
    _email.text = widget.initialEmail;
    _emailMode = widget.initialEmail.isNotEmpty;
  }

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      final repository = ref.read(authRepoProvider);
      if (_emailMode) {
        final credential =
            await repository.loginWithEmail(_email.text, _pass.text);
        final user = credential.user!;
        await user.reload();
        final refreshedUser = FirebaseAuth.instance.currentUser!;
        if (!refreshedUser.emailVerified) {
          await repository.resendEmailVerification(_email.text);
          await repository.logout();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text(
                    'Email is not verified. A new link was sent; verify it and log in again.')));
          }
          return;
        }
        if (!await repository.hasProfile(refreshedUser.uid)) {
          await repository.logout();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text(
                    'Email verified, but sign-up is unfinished. Choose sign-up again with the same details to complete it.')));
          }
          return;
        }
      } else {
        await repository.login(_phone.text, _pass.text);
      }
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw const AuthProfileException(
            'Could not load the signed-in account. Please log in again.');
      }
      final token = await user.getIdTokenResult(true);
      final claims = token.claims;
      final role = claims?['adminRole'] as String?;
      final hasAdminDashboard = role == 'superAdmin' &&
          claims?['primaryAdmin'] == true &&
          user.email?.trim().toLowerCase() == primaryAdminEmail;
      if (hasAdminDashboard) ref.invalidate(adminClaimsProvider);
      final destination = hasAdminDashboard
          ? '/admin'
          : await repository.destinationForRole(user.uid);
      if (mounted) context.go(destination);
    } on AuthProfileException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(authErrorMessage(error))),
        );
      }
    } on FirebaseException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Firebase error (${error.code}): ${error.message ?? ''}')),
        );
      }
    } catch (error) {
      debugPrint('Login failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not log in. Please try again.')));
      }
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
            Wrap(spacing: 8, children: [
              ChoiceChip(
                label: const Text('Phone'),
                selected: !_emailMode,
                onSelected:
                    _busy ? null : (_) => setState(() => _emailMode = false),
              ),
              ChoiceChip(
                label: const Text('Email'),
                selected: _emailMode,
                onSelected:
                    _busy ? null : (_) => setState(() => _emailMode = true),
              ),
            ]),
            const SizedBox(height: 8),
            Text(_emailMode ? 'Email Address' : 'Mobile Number',
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            if (_emailMode)
              AppField(
                controller: _email,
                hint: 'you@example.com',
                icon: Icons.email_outlined,
                keyboard: TextInputType.emailAddress,
              )
            else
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
