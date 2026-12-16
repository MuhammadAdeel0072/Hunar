import 'dart:async';
import '../../core/branding.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:pinput/pinput.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/apk_download.dart';
import '../../core/data/categories.dart';
import '../../core/data/category_icons.dart';
import '../../core/data/journey_logic.dart' show profileNeedsRepair;
import '../../core/actor_navigation.dart';
import '../../core/data/providers.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../core/app_config.dart';
import '../../core/build_flags.dart';
import 'auth_repository.dart';
import 'auth_validators.dart';
import 'email_verification.dart';
import 'phone_auth.dart';
import 'profession_picker.dart';
import 'profile_sync.dart';
import 'verify_email_screen.dart';

export 'auth_repository.dart' show authRepoProvider;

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
                    color: AppColors.primaryPressed,
                    borderRadius: BorderRadius.circular(20)),
                child: const Column(children: [
                  BrandingLogo(size: 88),
                  SizedBox(height: 8),
                  Text('Hunar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 6),
                  Text('Find trusted skilled professionals near you',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                  Divider(color: Colors.white24, height: 28),
                  Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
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
                  const SizedBox(height: 6),
                  const Text(AppConfig.versionLabel,
                      style: TextStyle(
                          color: AppColors.textSecondary, fontSize: 11)),
                  // Private Admin build only: const-false in the public
                  // build, so this entry tree-shakes out (v5.1.2).
                  if (kAdminBuild) ...[
                    const SizedBox(height: 10),
                    TextButton.icon(
                        onPressed: () => context.push('/admin-login'),
                        icon: const Icon(Icons.admin_panel_settings_outlined,
                            size: 18),
                        label: const Text('Admin login')),
                  ],
                  // Web only: download the Android APK (latest release).
                  if (kIsWeb) ...[
                    const SizedBox(height: 12),
                    OutlineButtonX(
                        label: 'Install Hunar',
                        icon: Icons.download_outlined,
                        onPressed: () => launchUrl(Uri.parse(ApkDownload.url),
                            mode: LaunchMode.externalApplication)),
                  ],
                  if (!AppConfig.firebaseReady) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: AppColors.warningTint,
                          borderRadius: BorderRadius.circular(12)),
                      child: const Text(
                          'Firebase is not set up yet. You can look around, but sign-up is unavailable until setup is complete.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5)),
                    ),
                  ],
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

  Widget _categoryCard(Category category) {
    final selected = _picked.contains(category.name);
    final radius = BorderRadius.circular(16);
    return Semantics(
      button: true,
      selected: selected,
      label: category.name,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('service-category-${category.name}'),
          borderRadius: radius,
          onTap: () => setState(() => selected
              ? _picked.remove(category.name)
              : _picked.add(category.name)),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            decoration: BoxDecoration(
                color: selected ? AppColors.tint : Colors.white,
                borderRadius: radius,
                border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 2 : 1)),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Stack(children: [
                category.asset.isEmpty
                    ? Icon(categoryIcon(category.name),
                        size: 60, color: AppColors.primary)
                    : Image.asset(category.asset, width: 60, height: 60),
                if (selected)
                  const Positioned(
                    top: 0,
                    right: 0,
                    child: Icon(Icons.check_circle_rounded,
                        size: 20, color: AppColors.primary),
                  ),
              ]),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(category.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? AppColors.primaryPressed
                            : AppColors.text)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/'),
            title: const Row(mainAxisSize: MainAxisSize.min, children: [
              BrandingLogo(size: 28),
              SizedBox(width: 8),
              Flexible(
                  child: Text('Hunar',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700))),
            ]),
            centerTitle: true),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Choose Service Type',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryPressed)),
                    Text('Select the service you need',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ])),
              if (_picked.isNotEmpty)
                Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        color: AppColors.tint,
                        borderRadius: BorderRadius.circular(999)),
                    child: Text('${_picked.length} selected',
                        style: const TextStyle(
                            color: AppColors.primaryPressed,
                            fontSize: 12,
                            fontWeight: FontWeight.w700))),
            ]),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.extent(
                maxCrossAxisExtent: 150,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio:
                    MediaQuery.textScalerOf(context).scale(1) > 1.3 ? .7 : .92,
                children: [
                  for (final name
                      in ref.watch(categoriesProvider).valueOrNull ??
                          const <String>[])
                    _categoryCard(Category(name, '')),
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
                  if (_picked.isNotEmpty) {
                    ref.read(selectedCategoryProvider.notifier).state =
                        _picked.first;
                  }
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
      _pass = TextEditingController(),
      _confirmPass = TextEditingController();

  /// Phase 2: e-mail verification link is the only verification
  /// channel. Mobile is an optional contact field only.
  final int _method = 0;
  List<String> _trades = [];
  bool _loading = false;
  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _pass.dispose();
    _confirmPass.dispose();
    super.dispose();
  }

  bool get _worker => widget.role == 'worker';
  bool get _byEmail => _method == 0;
  String get _dest => _worker ? '/worker/profile' : '/location-picker';

  void _afterMobileSignup(SignupOutcome outcome, SignupData data) {
    if (outcome.result == SignupResult.alreadyRegistered) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('This number already has an account. Please log in.')));
      context.go('/login', extra: data.phone);
      return;
    }
    final email = (data.email ?? '').trim();
    if (email.isNotEmpty) {
      context.go('/verify-email',
          extra: VerifyEmailArgs(
              email: email,
              justSent: outcome.emailSent,
              errorCode: outcome.emailErrorCode,
              next: _dest,
              fromAuth: true));
    } else {
      context.go(_dest);
    }
  }

  Future<void> _next(WidgetRef ref) async {
    if (!_form.currentState!.validate()) return;
    if (_worker && _trades.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Choose at least one profession.')));
      return;
    }
    setState(() => _loading = true);
    final data = SignupData(
        role: widget.role,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        password: _pass.text,
        trade: _trades.isEmpty ? null : _trades.first,
        trades: _trades,
        email: _email.text.trim().isEmpty ? null : _email.text.trim());
    if (_byEmail) {
      // E-mail-first: create the account, mail the verification link,
      // and create the profile only after the link is tapped.
      try {
        await ref.read(authRepoProvider).registerWithEmail(data);
        if (!mounted) return;
        setState(() => _loading = false);
        context.go('/verify-email',
            extra: VerifyEmailArgs(
                email: data.email,
                justSent: true,
                next: _dest,
                signupData: data,
                fromAuth: true));
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        if (e.code == 'verification-send-failed') {
          // Account created but the mail did not send: go to the
          // verification screen where Resend is available; the
          // account cannot enter the app until verified.
          context.go('/verify-email',
              extra: VerifyEmailArgs(
                  email: data.email,
                  errorCode: e.message,
                  next: _dest,
                  signupData: data, fromAuth: true));
          return;
        }
        if (e.code == 'email-already-in-use') {
          // Same e-mail can hold BOTH roles: sign in to the existing
          // account and the other role is added to it.
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('This email already has an account. '
                  'Sign in and the ${_worker ? 'Worker' : 'Customer'} '
                  'role will be added to the same account.')));
          context.go('/login',
              extra: LoginArgs(
                  email: data.email ?? '',
                  addRole: widget.role,
                  phone: data.phone,
                  trade: data.trade,
                  trades: data.allTrades));
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${mapEmailError(e.code, e.message)}')));
      } catch (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(describeProfileError(e))));
      }
      return;
    }
    await ref.read(authRepoProvider).sendOtp(_phone.text, onSent: () {
      if (!mounted) return;
      setState(() => _loading = false);
      context.push('/otp', extra: data);
    }, onError: (m) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }, onAutoVerified: () async {
      // Android verified the number automatically; finish sign-up directly.
      try {
        final outcome = await ref
            .read(authRepoProvider)
            .completeSignupAfterAutoVerify(data);
        if (!mounted) return;
        setState(() => _loading = false);
        _afterMobileSignup(outcome, data);
      } catch (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(describeProfileError(e))));
      }
    });
  }

  @override
  Widget build(BuildContext context) => Consumer(
      builder: (context, ref, _) => Scaffold(
            appBar: AppBar(
                leading: const AppBackButton(fallback: '/'),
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
                                        ? 'Showcase your skills and get more work'
                                        : 'Find trusted skilled professionals near you',
                                    style: AppType.section.copyWith(
                                        color: AppColors.primaryPressed)),
                              ])),
                          Image.asset(
                              _worker
                                  ? 'assets/images/hero_worker.png'
                                  : 'assets/images/hero_customer.png',
                              height: 72),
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
                              fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      const Text('Verify with Email',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      Text(
                          _worker
                              ? 'We will mail you a verification link. '
                                  'Mobile number is required for workers '
                                  'and is kept private.'
                              : 'We will mail you a verification link. '
                                  'Mobile number is optional contact info only.',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      const Text('Full Name',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _name,
                          hint: 'Enter your full name',
                          icon: Icons.person_outline,
                          autofillHints: const [AutofillHints.name],
                          validator: AuthValidators.fullName),
                      const SizedBox(height: 12),
                      const Text('Email',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _email,
                          hint: 'you@example.com',
                          icon: Icons.email_outlined,
                          keyboard: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s'))
                          ],
                          validator: AuthValidators.email),
                      const SizedBox(height: 12),
                      Text(
                          _worker
                              ? 'Mobile Number (required)'
                              : 'Mobile Number (optional)',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _phone,
                          hint: '3XX XXXXXXX',
                          phone: true,
                          autofillHints: const [AutofillHints.telephoneNumber],
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9+\s\-()]'))
                          ],
                          validator: _worker
                              ? AuthValidators.requiredPhone
                              : AuthValidators.optionalPhone),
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
                          autofillHints: const [AutofillHints.newPassword],
                          onChanged: (_) {
                            // Live revalidation: the error clears as
                            // soon as the password is corrected.
                            _form.currentState?.validate();
                          },
                          validator: (v) => AuthValidators.newPassword(v,
                              email: _email.text, name: _name.text)),
                      const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                              '8 to 15 characters. Letters, numbers, or both '
                              '(for example abc12345). No spaces.',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary))),
                      const SizedBox(height: 12),
                      const Text('Confirm Password',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _confirmPass,
                          hint: 'Re-enter your password',
                          icon: Icons.lock_outline,
                          password: true,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: _worker
                              ? TextInputAction.next
                              : TextInputAction.done,
                          validator: (v) =>
                              AuthValidators.confirmPassword(v, _pass.text)),
                      if (_worker) ...[
                        const SizedBox(height: 12),
                        const Text('Select Your Professions',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 6),
                        // Live admin-managed list; pick one or more
                        // (first pick is the main profession).
                        ProfessionPicker(
                          options:
                              ref.watch(categoriesProvider).valueOrNull ??
                                  const <String>[],
                          selected: _trades,
                          onChanged: (v) => setState(() => _trades = v),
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
      final outcome = await ref
          .read(authRepoProvider)
          .verifyAndCreate(_code.text, widget.data);
      if (!mounted) return;
      if (outcome.result == SignupResult.alreadyRegistered) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('This number already has an account. Please log in.')));
        context.go('/login', extra: widget.data.phone);
        return;
      }
      final dest =
          widget.data.role == 'worker' ? '/worker/profile' : '/location-picker';
      final email = (widget.data.email ?? '').trim();
      if (email.isNotEmpty) {
        context.go('/verify-email',
            extra: VerifyEmailArgs(
                email: email,
                justSent: outcome.emailSent,
                errorCode: outcome.emailErrorCode,
                next: dest));
      } else {
        context.go(dest);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${mapAuthError(e.code, e.message)}')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(describeProfileError(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = PinTheme(
        width: 44,
        height: 58,
        textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD1D5DB), width: 1.5)));
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: '/'),
      ),
      body: SingleChildScrollView(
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
          Text(PhoneNumbers.masked(widget.data.phone),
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
              onChanged: (_) => setState(() {}),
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
          const SizedBox(height: 24),
          PrimaryButton(
              label: 'Verify',
              loading: _busy,
              onPressed: _code.text.length == 6 ? _verify : null),
        ]),
      ),
    );
  }
}

/// SCR-012 Login — e-mail + password only (Phase 2).
/// Login route arguments, incl. adding the other role to an
/// existing account with the same e-mail.
class LoginArgs {
  const LoginArgs(
      {this.email = '', this.addRole, this.phone, this.trade, this.trades = const []});
  final String email;
  final String? addRole; // customer | worker
  final String? phone;
  final String? trade;
  final List<String> trades;
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.initialPhone = '', this.args});

  /// Prefilled identifier (mobile number or e-mail) from other flows.
  final String initialPhone;
  final LoginArgs? args;
  @override
  ConsumerState<LoginScreen> createState() => _LoginState();
}

class _LoginState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController(), _pass = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _pass.dispose();
    super.dispose();
  }

  final int _method = 0; // e-mail + password only
  bool _busy = false;
  bool get _byEmail => _method == 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialPhone.contains('@')) _id.text = widget.initialPhone;
    if ((widget.args?.email ?? '').isNotEmpty) _id.text = widget.args!.email;
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final repo = ref.read(authRepoProvider);
      if (_byEmail) {
        await repo.loginWithEmail(_id.text, _pass.text);
      } else {
        await repo.loginWithMobile(_id.text, _pass.text);
      }
      if (!mounted) return;
      // Single login form: judge the account from its claims, not
      // from a Customer/Worker selector (there is none). An
      // admin-claim account goes to the Admin gate in Admin builds.
      var adminClaim = false;
      try {
        final claims = (await FirebaseAuth.instance.currentUser
                ?.getIdTokenResult()
                .timeout(const Duration(seconds: 3)))
            ?.claims;
        adminClaim = claims?['adminRole'] != null;
      } catch (_) {}
      if (!mounted) return;
      if (adminClaim && kAdminBuild && widget.args?.addRole == null) {
        context.go('/admin-login');
        return;
      }
      // Mandatory e-mail verification: an unverified customer/worker
      // never enters the system, even with an existing profile.
      // Reload first so a link tapped in the mail app is picked up.
      final loginService = ref.read(emailServiceProvider);
      if (loginService.realAccountEmail != null &&
          !loginService.accountEmailVerified) {
        try {
          await loginService.checkVerified();
        } catch (_) {}
        if (!mounted) return;
        if (!loginService.accountEmailVerified) {
          context.go('/verify-email',
              extra: VerifyEmailArgs(
                  email: loginService.realAccountEmail,
                  next: '/complete-profile',
                  signupData: const SignupData(
                      role: 'customer', name: '', phone: '', password: ''),
                  fromAuth: true));
          return;
        }
      }
      // Resumable registration (v5.1.3): refresh the token (claims
      // may be stale after a verification link tap) and retry any
      // queued profile before deciding where to route.
      try {
        await repo.emailService.refreshIdToken();
        await repo.retryPendingProfile();
      } catch (_) {
        // Banner on Home offers Retry sync; never block login.
      }
      if (!mounted) return;
      // Registration may be unfinished: no profile yet means the
      // e-mail still needs verifying, or the profile step is pending.
      Map<String, dynamic>? profile;
      var fetchFailed = false;
      try {
        // Repair an incomplete profile document in place when the
        // missing pieces need no user input (v5.1.8).
        profile = await repo.ensureProfileRepaired();
      } catch (_) {
        fetchFailed = true;
      }
      if (!mounted) return;
      if (profile != null && profileNeedsRepair(profile)) {
        // Name/role still missing: finish registration instead of
        // landing in the app half-registered.
        context.go('/complete-profile');
        return;
      }
      if (profile == null && !fetchFailed) {
        final service = ref.read(emailServiceProvider);
        if (service.realAccountEmail != null && !service.accountEmailVerified) {
          context.go('/verify-email',
              extra: VerifyEmailArgs(
                  email: service.realAccountEmail,
                  next: '/complete-profile',
                  signupData: const SignupData(
                      role: 'customer', name: '', phone: '', password: ''),
                  fromAuth: true));
          // Name/role are collected on Complete Profile instead.
        } else {
          context.go('/complete-profile');
        }
        return;
      }
      // Same e-mail, both roles: add the requested role to this
      // account, then land in that actor's home.
      final addRole = widget.args?.addRole;
      if (addRole != null && profile != null) {
        final existingRoles =
            ((profile['roles'] as List?) ?? const []).map((e) => '$e');
        if (!existingRoles.contains(addRole)) {
          await repo.addRoleToCurrentAccount(
              role: addRole,
              trade: widget.args?.trade,
              trades: widget.args?.trades ?? const [],
              phone: widget.args?.phone);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content:
                  Text('${addRole == 'worker' ? 'Worker' : 'Customer'} role '
                      'added to your account.')));
        }
        context.go(addRole == 'worker' ? '/worker/profile' : '/home');
        return;
      }
      // Role judged from the account: worker-only -> Worker
      // dashboard, customer/dual-role -> Customer Home.
      final roles = (profile?['roles'] as List?) ?? const [];
      context.go(loginRouteForAccount(
          roles: roles, adminClaim: adminClaim, adminBuild: kAdminBuild));
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(_byEmail
                ? mapEmailError(e.code, e.message)
                : mapAuthError(e.code, e.message))));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(describeProfileError(e))));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(fallback: '/'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
              key: _form,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                            // Taller on wide screens so faces are not cropped.
                            height: (MediaQuery.sizeOf(context).width * .3)
                                .clamp(110, 230),
                            width: double.infinity,
                            child: Image.asset('assets/images/hero_workers.png',
                                fit: BoxFit.cover,
                                alignment: const Alignment(0, -0.5)))),
                    const SizedBox(height: 16),
                    const Row(children: [
                      BrandingLogo(size: 56),
                      SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text('Welcome back',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryPressed)),
                            Text('Hunar',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary)),
                            Text('Login to find or offer skilled services',
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                          ])),
                    ]),
                    const SizedBox(height: 18),
                    const Text('Email',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    AppField(
                        controller: _id,
                        hint: 'you@example.com',
                        icon: Icons.email_outlined,
                        keyboard: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'\s'))
                        ],
                        validator: AuthValidators.email),
                    const SizedBox(height: 12),
                    const Text('Password',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    AppField(
                        controller: _pass,
                        hint: 'Enter your password',
                        icon: Icons.lock_outline,
                        password: true,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        validator: AuthValidators.loginPassword),
                    Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                            onPressed: () => context.push('/forgot-password'),
                            child: const Text('Forgot password?'))),
                    PrimaryButton(
                        label: 'Login',
                        trailing: Icons.arrow_forward,
                        loading: _busy,
                        onPressed: _login),
                    // One login form only: no Customer/Worker
                    // selector — the account's roles/claims decide
                    // the destination after sign-in. Registration
                    // lives on the welcome screen.
                    // Private Admin build only (const-guarded, v5.1.2).
                    if (kAdminBuild) ...[
                      const SizedBox(height: 18),
                      const Divider(),
                      Center(
                        child: TextButton.icon(
                            onPressed: () => context.push('/admin-login'),
                            icon: const Icon(
                                Icons.admin_panel_settings_outlined,
                                size: 18),
                            label: const Text('Admin login')),
                      ),
                    ],
                  ])),
        ),
      );
}

/// SCR-013/014 Forgot password — reset link by e-mail only (Phase 2).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotState();
}

class _ForgotState extends ConsumerState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  bool _emailSent = false;
  bool _busy = false;

  Future<void> _sendEmailReset() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(emailServiceProvider).sendPasswordReset(_email.text);
    } on FirebaseAuthException catch (e) {
      // Never reveal whether the e-mail is registered: only setup /
      // network / rate-limit problems are reported as themselves.
      if (!mounted) return;
      if (e.code == 'too-many-requests' ||
          e.code == 'network-request-failed' ||
          e.code == 'operation-not-allowed') {
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(mapEmailError(e.code, e.message))));
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _busy = false;
        _emailSent = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/'),
            title: const Text('Forgot password')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
              key: _form,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...[
                      const Text(
                          'We will mail a password reset link. This works if this '
                          'e-mail was added to your account and verified.',
                          style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 16),
                      const Text('Email',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13)),
                      const SizedBox(height: 6),
                      AppField(
                          controller: _email,
                          hint: 'you@example.com',
                          icon: Icons.email_outlined,
                          keyboard: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s'))
                          ],
                          textInputAction: TextInputAction.done,
                          validator: AuthValidators.email),
                      const SizedBox(height: 14),
                      if (!_emailSent)
                        PrimaryButton(
                            label: 'Send reset link',
                            trailing: Icons.send_outlined,
                            loading: _busy,
                            onPressed: _sendEmailReset)
                      else
                        const Text(
                            'If this e-mail is registered, a reset link has been '
                            'sent. Open the mail and tap the link to set a new '
                            'password.',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ])),
        ),
      );
}
