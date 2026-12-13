import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import 'auth_repository.dart';
import 'email_verification.dart';
import 'profile_sync.dart';

final emailServiceProvider = Provider((ref) => EmailVerificationService());

/// Arguments for `/verify-email`. [next] is where Skip / Continue goes
/// after registration; from Profile it is null and the screen just pops.
class VerifyEmailArgs {
  const VerifyEmailArgs({
    this.email,
    this.verified = false,
    this.justSent = false,
    this.errorCode,
    this.next,
    this.signupData,
  });
  final String? email;
  final bool verified;

  /// A verification mail was already sent (registration) — start the
  /// resend cooldown instead of offering an immediate re-send.
  final bool justSent;

  /// Sending failed during registration; show the reason and the
  /// change-e-mail form. Registration itself already succeeded.
  final String? errorCode;
  final String? next;

  /// Set on the e-mail-first registration path: the Firestore profile
  /// is created from this data only after the e-mail is verified, and
  /// there is no Skip into the app before that.
  final SignupData? signupData;
}

enum _Phase { addForm, pending, verified }

/// Optional e-mail verification. Never blocks app use: Skip / Later is
/// always available and the mobile number stays the main login.
class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key, this.args = const VerifyEmailArgs()});
  final VerifyEmailArgs args;
  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailState();
}

class _VerifyEmailState extends ConsumerState<VerifyEmailScreen>
    with WidgetsBindingObserver {
  final _email = TextEditingController();
  int _cooldownLeft = 0;
  _Phase _phase = _Phase.addForm;
  String? _pendingEmail;
  String? _error;
  String? _notice;
  bool _busy = false;
  Timer? _timer;

  EmailVerificationService get _service => ref.read(emailServiceProvider);
  bool get _registration => widget.args.signupData != null;
  bool _profileCreated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final a = widget.args;
    final known = a.email ?? _service.realAccountEmail;
    if (known != null) _email.text = known;
    if (a.verified ||
        (_service.realAccountEmail != null && _service.accountEmailVerified)) {
      _phase = _Phase.verified;
      _pendingEmail = known;
    } else if (a.errorCode != null) {
      _phase = _Phase.addForm;
      _error = mapEmailError(a.errorCode);
    } else if (known != null) {
      _phase = _Phase.pending;
      _pendingEmail = known;
      if (a.justSent) _startCooldown();
      // The link may already have been tapped in the mail app.
      WidgetsBinding.instance.addPostFrameCallback((_) => _check(silent: true));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // User tapped the link in the mail app and came back: check
    // automatically instead of waiting for the button (v5.1.3).
    if (state == AppLifecycleState.resumed &&
        _phase == _Phase.pending &&
        !_busy) {
      _check(silent: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _email.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownLeft = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_cooldownLeft == 0) {
        t.cancel();
      } else if (mounted) {
        setState(() => _cooldownLeft--);
      }
    });
  }

  void _leave() {
    final next = widget.args.next;
    if (next != null) {
      context.go(next);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/profile');
    }
  }

  Future<String?> _askPassword(String code) => showDialog<String>(
        context: context,
        builder: (_) => _PasswordDialog(setNew: code == 'password-required'),
      );

  /// Runs [action], collecting the account password first if Firebase
  /// asks for it (requires-recent-login / no password provider yet).
  Future<bool> _withPassword(
      Future<void> Function(String? password) action) async {
    try {
      await action(null);
      return true;
    } on EmailPasswordNeeded catch (e) {
      if (!mounted) return false;
      final password = await _askPassword(e.code);
      if (password == null || !mounted) return false;
      await action(password);
      return true;
    }
  }

  Future<void> _submitEmail() async {
    final email = Emails.normalize(_email.text);
    if (!Emails.isValid(email)) {
      setState(() => _error = Emails.optionalValidator(email));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final done = await _withPassword(
          (pw) => _service.addOrChangeEmail(email, password: pw));
      if (!mounted || !done) return;
      setState(() {
        _pendingEmail = email;
        _phase = _Phase.pending;
        _notice = 'Verification mail sent.';
      });
      _startCooldown();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() =>
            _error = '${mapEmailError(e.code, e.message)}\nCode: ${e.code}');
      }
    } catch (e) {
      if (mounted) setState(() => _error = describeProfileError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final email = _pendingEmail;
    if (email == null || _cooldownLeft > 0) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      final done = await _withPassword(
          (pw) => _service.resendVerification(email, password: pw));
      if (!mounted || !done) return;
      setState(() => _notice = 'Verification mail sent again.');
      _startCooldown();
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() =>
            _error = '${mapEmailError(e.code, e.message)}\nCode: ${e.code}');
      }
    } catch (e) {
      if (mounted) setState(() => _error = describeProfileError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _check({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _busy = true;
        _error = null;
        _notice = null;
      });
    }
    try {
      final result = await _service.checkVerified();
      if (!mounted) return;
      if (result != EmailCheckResult.notYet) {
        setState(() {
          _phase = _Phase.verified;
          _pendingEmail = _service.realAccountEmail ?? _pendingEmail;
          _notice = result == EmailCheckResult.verifiedSyncPending
              ? 'E-mail verified ✓ Profile sync is still pending; '
                  'tap Continue to enter the app.'
                  '${_service.lastSyncErrorCode == null ? '' : '\nCode: ${_service.lastSyncErrorCode}'}'
              : null;
        });
      } else if (!silent) {
        setState(() => _notice =
            'Not verified yet. Tap the link in the mail, then try again. '
                'Check the spam folder too.');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted && !silent) {
        setState(() =>
            _error = '${mapEmailError(e.code, e.message)}\nCode: ${e.code}');
      }
    } catch (e) {
      if (mounted && !silent) {
        setState(() => _error = describeProfileError(e));
      }
    } finally {
      if (mounted && !silent) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/profile'),
            title: const Text('Verify your email',
                style: TextStyle(fontWeight: FontWeight.w700))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.tint,
                child: Icon(Icons.mark_email_read_outlined,
                    size: 36, color: AppColors.primary)),
            const SizedBox(height: 14),
            const Text('Verify your email',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryPressed)),
            const Text('Confirm your e-mail address',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            if (_error != null) ...[
              _Banner(text: _error!, error: true),
              const SizedBox(height: 12),
            ],
            if (_notice != null) ...[
              _Banner(text: _notice!),
              const SizedBox(height: 12),
            ],
            switch (_phase) {
              _Phase.addForm => _addForm(),
              _Phase.pending => _pending(),
              _Phase.verified => _verified(),
            },
            const SizedBox(height: 18),
            Text(
                _registration
                    ? 'Verify your e-mail to finish creating your '
                        'account. You can also add your mobile number '
                        'later from Profile.'
                    : 'You can verify by e-mail or by mobile number — '
                        'both can be linked to this account from '
                        'Profile.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12.5, color: AppColors.textSecondary)),
          ]),
        ),
      );

  Widget _addForm() =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Email (optional)',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        const SizedBox(height: 6),
        AppField(
            controller: _email,
            hint: 'you@example.com',
            icon: Icons.email_outlined,
            keyboard: TextInputType.emailAddress),
        const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
                'For password reset by mail and backup notifications. '
                'After verification you can also log in with this '
                'e-mail + your password.',
                style:
                    TextStyle(fontSize: 12, color: AppColors.textSecondary))),
        const SizedBox(height: 16),
        PrimaryButton(
            label: 'Send verification mail',
            trailing: Icons.send_outlined,
            loading: _busy,
            onPressed: _submitEmail),
        const SizedBox(height: 8),
        if (_registration)
          TextButton(
              onPressed: _busy ? null : _verifyLater,
              child: const Text('Verify later — go to login'))
        else
          TextButton(
              onPressed: _busy ? null : _leave,
              child: const Text('Skip for now')),
      ]);

  Widget _pending() {
    final left = _cooldownLeft;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('We sent a verification link to',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary)),
      const SizedBox(height: 4),
      Text(Emails.masked(_pendingEmail ?? ''),
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
      const SizedBox(height: 12),
      const Text(
          'Open your mailbox and tap the verification link in the mail, '
          'then come back here and tap "I have verified".',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      const SizedBox(height: 18),
      PrimaryButton(
          label: 'I have verified',
          trailing: Icons.check_circle_outline,
          loading: _busy,
          onPressed: () => _check()),
      const SizedBox(height: 10),
      OutlineButtonX(
          label: left > 0
              ? 'Resend mail in 00:${left.toString().padLeft(2, '0')}'
              : 'Resend mail',
          icon: Icons.refresh,
          onPressed: (_busy || left > 0) ? null : _resend),
      const SizedBox(height: 4),
      TextButton(
          onPressed: _busy
              ? null
              : () => setState(() {
                    _phase = _Phase.addForm;
                    _notice = null;
                    _error = null;
                  }),
          child: const Text('Use a different e-mail')),
      if (_registration)
        TextButton(
            onPressed: _busy ? null : _verifyLater,
            child: const Text('Verify later — go to login')),
      if (!_registration)
        TextButton(
            onPressed: _busy ? null : _leave, child: const Text('Later')),
    ]);
  }

  Future<void> _continueVerified() async {
    final data = widget.args.signupData;
    // Empty name means name/role are collected on the next screen
    // (Complete Profile) instead of creating the profile here.
    if (data == null || _profileCreated || data.name.trim().length < 3) {
      _leave();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(authRepoProvider);
      final outcome = await repo.createOrQueueProfile(
          name: data.name, role: data.role, trade: data.trade);
      _profileCreated = true;
      if (!mounted) return;
      if (outcome == ProfileCreateOutcome.queued) {
        // Verified user enters the app; banner retries the sync.
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('E-mail verified ✓ Profile sync pending'
                '${repo.lastProfileErrorCode == null ? '' : ' (Code: ${repo.lastProfileErrorCode})'}'
                ' — Retry sync is on the home screen.')));
      }
      _leave();
    } catch (e) {
      if (mounted) setState(() => _error = describeProfileError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyLater() async {
    await _service.signOut();
    if (mounted) context.go('/login');
  }

  Widget _verified() =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.verified, size: 44, color: AppColors.primary),
        const SizedBox(height: 8),
        const Text('E-mail verified',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        const Text('Your e-mail is verified',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary)),
        if (_pendingEmail != null) ...[
          const SizedBox(height: 6),
          Text(_pendingEmail!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: 16),
        PrimaryButton(
            label: 'Continue',
            trailing: Icons.arrow_forward,
            loading: _busy,
            onPressed: _continueVerified),
        const SizedBox(height: 4),
        TextButton(
            onPressed: () => setState(() {
                  _phase = _Phase.addForm;
                  _notice = null;
                  _error = null;
                }),
            child: const Text('Change e-mail')),
      ]);
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, this.error = false});
  final String text;
  final bool error;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: error ? const Color(0xFFFDECEC) : AppColors.tint,
            borderRadius: BorderRadius.circular(12)),
        child: Text(text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5)),
      );
}

/// Collects the account password when Firebase needs a recent login, or
/// a new password when the account has no password provider yet.
class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({required this.setNew});
  final bool setNew;
  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _pass = TextEditingController();
  String? _error;

  void _submit() {
    final v = _pass.text;
    if (widget.setNew &&
        !RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{8,}$').hasMatch(v)) {
      setState(
          () => _error = 'At least 8 characters, one letter and one number.');
      return;
    }
    if (v.isEmpty) {
      setState(() => _error = 'Enter your password.');
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.setNew ? 'Set a password' : 'Enter your password'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
              widget.setNew
                  ? 'This password will work with your e-mail for login.'
                  : 'For your safety, confirm your password to continue.',
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          AppField(
              controller: _pass,
              hint: 'Password',
              icon: Icons.lock_outline,
              password: true),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style: const TextStyle(color: AppColors.danger, fontSize: 12)),
          ],
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')),
          FilledButton(onPressed: _submit, child: const Text('Continue')),
        ],
      );
}
