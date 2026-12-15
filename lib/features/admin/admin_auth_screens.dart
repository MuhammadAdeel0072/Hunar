import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import 'admin_core.dart';

/// Admin sign-in flow (private Admin build only):
///
/// AdminLoginScreen → (no admin claim) Owner setup option + denial
///                  → (admin claim) dashboard
///
/// Owner-approved 2026-12-15: Admin authentication is Firebase
/// e-mail/password plus custom claims (`adminRole`/`adminModules`)
/// only. There is no authenticator-code step, so sign-in works on
/// Firebase Spark without deployed Cloud Functions. The first
/// SuperAdmin is claimed once with an owner setup code checked on
/// the server (`claimSuperAdmin`) or provisioned by the owner with
/// the Admin SDK; no setup code or sample credential is ever
/// hardcoded or shown in the UI.

/// Seam so tests can drive the flow with a fake (no Firebase).
abstract class AdminAuthGateway {
  /// Signs in and returns the fresh ID-token claims.
  Future<Map<String, dynamic>?> signIn(String email, String password);

  /// Creates the account, or signs in when it already exists.
  Future<Map<String, dynamic>?> createOrSignIn(String email, String password);

  Future<Map<String, dynamic>?> refreshClaims();

  /// Reauthenticates with [currentPassword], then updates the
  /// signed-in Admin account password via Firebase Auth.
  Future<void> changePassword(String currentPassword, String newPassword);

  Future<void> signOut();

  Future<Map<String, dynamic>> call(String name, Map<String, dynamic> data);
}

class FirebaseAdminAuthGateway implements AdminAuthGateway {
  @override
  Future<Map<String, dynamic>?> signIn(String email, String password) async {
    final cred = await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email.trim(), password: password);
    return await cred.user?.getIdTokenResult(true).then((t) => t.claims);
  }

  @override
  Future<Map<String, dynamic>?> createOrSignIn(
      String email, String password) async {
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      return await cred.user?.getIdTokenResult(true).then((t) => t.claims);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        // Account exists: the password typed here must be its password.
        return await signIn(email, password);
      }
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> refreshClaims() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final token = await user.getIdTokenResult(true);
    return token.claims;
  }

  @override
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw FirebaseAuthException(
          code: 'user-not-found',
          message: 'Your Admin session has expired. Sign in again.');
    }
    await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword));
    await user.updatePassword(newPassword);
  }

  @override
  Future<void> signOut() => FirebaseAuth.instance.signOut();

  @override
  Future<Map<String, dynamic>> call(String name, Map<String, dynamic> data) =>
      adminCallable(name, data);
}

String plainAdminAuthError(Object e) {
  if (e is AdminCallException) return e.message;
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'Please enter a valid admin email.\nCode: invalid-email';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong admin email or password.\nCode: invalid-credential';
      case 'user-disabled':
        return 'This account has been disabled.\nCode: user-disabled';
      case 'weak-password':
        return 'Password is too weak. Use at least 10 characters with letters and numbers.\nCode: weak-password';
      case 'email-already-in-use':
        return 'An account already exists for this email. Enter its password, '
            'or sign in from Admin login.\nCode: email-already-in-use';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a while and try again.\nCode: too-many-requests';
      case 'network-request-failed':
        return 'No internet connection. Check your connection and try again.\nCode: network-request-failed';
      default:
        return '${e.message ?? 'Could not sign in. Please try again.'}\nCode: ${e.code}';
    }
  }
  return 'Something went wrong. Please try again.\nCode: internal';
}

/// Strong Admin password policy for password changes and first-time
/// owner setup. Returns a plain error, or null when acceptable.
/// Passwords are only passed to Firebase Auth; they are never
/// stored in Firestore or logged.
String? validateAdminPassword(String password) {
  if (password.length < 10) {
    return 'Use at least 10 characters.';
  }
  if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
      !RegExp(r'[0-9]').hasMatch(password)) {
    return 'Use both letters and numbers.';
  }
  return null;
}

String? validateAdminPasswordChange({
  required String currentPassword,
  required String newPassword,
  required String confirmPassword,
}) {
  if (currentPassword.isEmpty) return 'Enter your current password.';
  final strengthError = validateAdminPassword(newPassword);
  if (strengthError != null) return strengthError;
  if (newPassword == currentPassword) {
    return 'The new password must be different from the current password.';
  }
  if (newPassword != confirmPassword) {
    return 'The new passwords do not match.';
  }
  return null;
}

void _cacheClaims(Map<String, dynamic>? claims, String email) {
  AdminSession.role = claims?['adminRole'] as String?;
  final mods = claims?['adminModules'];
  AdminSession.modules =
      mods is List ? mods.map((e) => '$e').toList() : const [];
  AdminSession.email = email;
}

Widget _adminAuthHeader(String title, String subtitle) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
              color: AppColors.tint, borderRadius: BorderRadius.circular(16)),
          child: const Icon(Icons.admin_panel_settings_outlined,
              size: 30, color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        Text(title,
            style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryPressed)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 20),
      ],
    );

Widget _fieldLabel(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    );

/// SCR-122 Admin sign-in (e-mail + password + custom claims).
class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key, this.gateway});
  final AdminAuthGateway? gateway;
  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginState();
}

enum _LoginStep { form, denied }

class _AdminLoginState extends ConsumerState<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;
  _LoginStep _step = _LoginStep.form;

  AdminAuthGateway get _gw => widget.gateway ?? FirebaseAdminAuthGateway();

  Future<void> _login() async {
    final email = _email.text.trim();
    if (!email.contains('@') || _password.text.isEmpty) {
      setState(() => _error = 'Enter your admin email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final claims = await _gw.signIn(email, _password.text);
      _cacheClaims(claims, email);
      ref.invalidate(adminClaimsProvider);
      if (!mounted) return;
      if (claims?['adminRole'] == null) {
        setState(() => _step = _LoginStep.denied);
        return;
      }
      await _afterClaim();
    } catch (e) {
      if (mounted) setState(() => _error = plainAdminAuthError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _afterClaim() async {
    AdminSession.markUnlocked();
    await auditAdmin('admin_mode_open');
    if (mounted) context.go('/admin');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/admin-login'),
            title: const Text('Hunar Admin')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (_step == _LoginStep.form) ...[
              _adminAuthHeader('Admin login',
                  'For the owner only. Sign in with your separate admin email and password.'),
              if (!adminBackendReady && widget.gateway == null) ...[
                const InfoBanner(
                    margin: EdgeInsets.zero,
                    message: 'Firebase is not configured in this build, '
                        'so Admin sign-in is unavailable.'),
                const SizedBox(height: 14),
              ],
              _fieldLabel('Admin email'),
              AppField(
                  controller: _email,
                  hint: 'admin@example.com',
                  icon: Icons.email_outlined,
                  keyboard: TextInputType.emailAddress),
              const SizedBox(height: 14),
              _fieldLabel('Admin password'),
              AppField(
                  controller: _password,
                  hint: 'Your admin password',
                  icon: Icons.lock_outline,
                  password: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ],
              const SizedBox(height: 18),
              PrimaryButton(
                  label: 'Admin login',
                  trailing: Icons.arrow_forward,
                  loading: _busy,
                  onPressed:
                      (_busy || (!adminBackendReady && widget.gateway == null))
                          ? null
                          : _login),
              const SizedBox(height: 14),
              const Divider(),
              const Text('Setting up Admin for the first time?',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              OutlineButtonX(
                  label: 'Owner setup (first time)',
                  icon: Icons.key_outlined,
                  onPressed: () => context.push('/admin-setup')),
            ] else if (_step == _LoginStep.denied) ...[
              _adminAuthHeader('No Admin access',
                  'This account has no admin role, so the dashboard will not open.'),
              const Text(
                  'If you are the owner and are setting up for the first time, '
                  'claim your SuperAdmin account through Owner setup. '
                  'Only the owner has the setup code.',
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 18),
              PrimaryButton(
                  label: 'Run Owner setup',
                  trailing: Icons.arrow_forward,
                  onPressed: () => context.push('/admin-setup')),
              const SizedBox(height: 10),
              OutlineButtonX(
                  label: 'Sign in with a different email',
                  icon: Icons.swap_horiz,
                  onPressed: () => setState(() {
                        _step = _LoginStep.form;
                        _password.clear();
                      })),
              const SizedBox(height: 10),
              TextButton(
                  onPressed: () => context.go('/'),
                  child: const Text('Back to app')),
            ],
          ]),
        ),
      );
}

/// First-time SuperAdmin claim. One-time: the server closes setup
/// after the first successful claim.
class OwnerSetupScreen extends ConsumerStatefulWidget {
  const OwnerSetupScreen({super.key, this.gateway});
  final AdminAuthGateway? gateway;
  @override
  ConsumerState<OwnerSetupScreen> createState() => _OwnerSetupState();
}

class _OwnerSetupState extends ConsumerState<OwnerSetupScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _setupCode = TextEditingController();
  bool _busy = false;
  String? _error;

  AdminAuthGateway get _gw => widget.gateway ?? FirebaseAdminAuthGateway();

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (!email.contains('@')) {
      setState(() => _error = 'Enter a valid admin email.');
      return;
    }
    final passwordError = validateAdminPassword(_password.text);
    if (passwordError != null) {
      setState(() => _error = passwordError);
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = 'The two passwords do not match.');
      return;
    }
    if (_setupCode.text.trim().isEmpty) {
      setState(() => _error = 'Enter the owner setup code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _gw.createOrSignIn(email, _password.text);
      await _gw.call('claimSuperAdmin', {'setupCode': _setupCode.text.trim()});
      final claims = await _gw.refreshClaims();
      _cacheClaims(claims, email);
      ref.invalidate(adminClaimsProvider);
      if (!mounted) return;
      if (claims?['adminRole'] == null) {
        setState(() => _error =
            'The claim seems to have gone through, but the role is not visible yet. '
                'Close the app and sign in to Admin again.');
        return;
      }
      AdminSession.markUnlocked();
      adminSnack(context, 'SuperAdmin claimed.');
      context.go('/admin');
    } on AdminCallException catch (e) {
      if (!mounted) return;
      setState(() => _error = switch (e.code) {
            'permission-denied' =>
              'Wrong setup code, or setup is already closed.\nCode: permission-denied',
            'already-exists' ||
            'failed-precondition' =>
              'SuperAdmin has already been claimed and setup is closed. '
                  'Sign in from Admin login.\nCode: already-exists',
            'resource-exhausted' =>
              'Too many attempts. Please wait a while and try again.\nCode: resource-exhausted',
            _ => e.message,
          });
    } catch (e) {
      if (mounted) setState(() => _error = plainAdminAuthError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            leading: const AppBackButton(fallback: '/admin-login'),
            title: const Text('Owner setup')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _adminAuthHeader(
                'Owner setup (one-time)',
                'This happens only once. Enter your admin email, a new separate '
                    'admin password, and the owner setup code. After this, '
                    'setup is closed permanently.'),
            if (!adminBackendReady && widget.gateway == null) ...[
              const InfoBanner(
                  margin: EdgeInsets.zero,
                  message: 'Firebase is not configured in this build, '
                      'so Owner setup is unavailable.'),
              const SizedBox(height: 14),
            ],
            _fieldLabel('Admin email'),
            AppField(
                controller: _email,
                hint: 'admin@example.com',
                icon: Icons.email_outlined,
                keyboard: TextInputType.emailAddress),
            const SizedBox(height: 14),
            _fieldLabel('New admin password'),
            AppField(
                controller: _password,
                hint: 'At least 10 characters, letters and numbers',
                icon: Icons.lock_outline,
                password: true),
            const SizedBox(height: 14),
            _fieldLabel('Re-enter password'),
            AppField(
                controller: _confirm,
                hint: 'Enter the same password again',
                icon: Icons.lock_outline,
                password: true),
            const SizedBox(height: 14),
            _fieldLabel('Owner setup code'),
            AppField(
                controller: _setupCode,
                hint: 'Enter the setup code here',
                icon: Icons.key_outlined,
                password: true),
            const SizedBox(height: 8),
            const Text(
                'The setup code is not written anywhere in the app. Only the owner '
                'receives it during server setup.',
                style:
                    TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
            const SizedBox(height: 18),
            PrimaryButton(
                label: 'Claim SuperAdmin',
                trailing: Icons.arrow_forward,
                loading: _busy,
                onPressed:
                    (_busy || (!adminBackendReady && widget.gateway == null))
                        ? null
                        : _submit),
            const SizedBox(height: 10),
            TextButton(
                onPressed: () => context.go('/admin-login'),
                child: const Text('Back to Admin login')),
          ]),
        ),
      );
}

/// Admin Settings → Change password. Reauthenticates with the
/// current password, then calls Firebase Auth `updatePassword`.
/// Passwords are never stored in Firestore or logged.
class AdminChangePasswordScreen extends ConsumerStatefulWidget {
  const AdminChangePasswordScreen({super.key, this.gateway});
  final AdminAuthGateway? gateway;
  @override
  ConsumerState<AdminChangePasswordScreen> createState() =>
      _AdminChangePasswordState();
}

class _AdminChangePasswordState
    extends ConsumerState<AdminChangePasswordScreen> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _success;

  AdminAuthGateway get _gw => widget.gateway ?? FirebaseAdminAuthGateway();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final validationError = validateAdminPasswordChange(
      currentPassword: _current.text,
      newPassword: _new.text,
      confirmPassword: _confirm.text,
    );
    if (validationError != null) {
      setState(() {
        _error = validationError;
        _success = null;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _success = null;
    });
    try {
      await _gw.changePassword(_current.text, _new.text);
      if (!mounted) return;
      _current.clear();
      _new.clear();
      _confirm.clear();
      setState(() => _success = 'Admin password changed successfully.');
      adminSnack(context, 'Admin password changed successfully.');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = switch (e.code) {
            'wrong-password' ||
            'invalid-credential' =>
              'Current password is incorrect.\nCode: invalid-credential',
            'requires-recent-login' =>
              'Your session has expired. Sign in again, then retry.\nCode: requires-recent-login',
            'user-not-found' =>
              'Your Admin session has expired. Sign in again.\nCode: user-not-found',
            _ => plainAdminAuthError(e),
          });
    } catch (e) {
      if (mounted) setState(() => _error = plainAdminAuthError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'account',
        builder: (context) => Scaffold(
          appBar: AppBar(
              leading: const AppBackButton(fallback: '/admin/more'),
              title: const Text('Change Admin password')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _adminAuthHeader('Change password',
                  'Enter your current password, then choose a new password with at least 10 characters, including letters and numbers.'),
              _fieldLabel('Current password'),
              AppField(
                  controller: _current,
                  hint: 'Your current admin password',
                  icon: Icons.lock_outline,
                  password: true),
              const SizedBox(height: 14),
              _fieldLabel('New password'),
              AppField(
                  controller: _new,
                  hint: 'At least 10 characters, letters and numbers',
                  icon: Icons.lock_outline,
                  password: true),
              const SizedBox(height: 14),
              _fieldLabel('Confirm new password'),
              AppField(
                  controller: _confirm,
                  hint: 'Enter the new password again',
                  icon: Icons.lock_outline,
                  password: true),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ],
              if (_success != null) ...[
                const SizedBox(height: 12),
                Text(_success!,
                    style: const TextStyle(
                        color: AppColors.success, fontWeight: FontWeight.w600)),
              ],
              const SizedBox(height: 18),
              PrimaryButton(
                  label: 'Change password',
                  trailing: Icons.lock_reset_outlined,
                  loading: _busy,
                  onPressed: _busy ? null : _submit),
            ]),
          ),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}
