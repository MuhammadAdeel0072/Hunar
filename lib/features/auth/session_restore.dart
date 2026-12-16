import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/actor_navigation.dart';
import '../../core/build_flags.dart';
import '../../core/data/journey_logic.dart' show profileNeedsRepair;
import '../../core/data/providers.dart' show firebaseReady;
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import 'auth_screens.dart' show WelcomeScreen;

/// Cold-start session restore (Stage 3): a signed-in account never
/// lands on Welcome. The route is decided once from the restored
/// Firebase session + profile roles:
/// * signed out -> Welcome (null)
/// * e-mail not verified -> /verify-email (legacy phone/synthetic
///   accounts included; the verify screen's Later exit goes to
///   Welcome/login, never back into a protected route, so there
///   is no verify loop)
/// * verified, no profile / incomplete profile -> /complete-profile
/// * admin-claim account with no marketplace profile -> Admin
///   login in the Admin build (Admin session still starts locked;
///   claims alone never unlock it), Welcome in the public build
/// * suspended/deleted profile -> 'suspended' (screen below)
/// * otherwise -> the role home (worker-only -> /worker,
///   customer/dual -> /home, matching login behaviour)
String? sessionRestoreRoute({
  required bool signedIn,
  required bool emailVerified,
  required Map<String, dynamic>? profile,
  bool adminClaim = false,
  bool adminBuild = kAdminBuild,
}) {
  if (!signedIn) return null;
  final status = profile?['status'];
  if (status == 'suspended' || status == 'deleted') return 'suspended';
  if (!emailVerified) {
    // An admin-only account has no marketplace profile to verify;
    // send it to the Admin gate instead of a verify dead end.
    if (profile == null && adminClaim) {
      return adminBuild ? '/admin-login' : null;
    }
    return '/verify-email';
  }
  if (profile == null) {
    if (adminClaim) return adminBuild ? '/admin-login' : null;
    return '/complete-profile';
  }
  if (profileNeedsRepair(profile)) return '/complete-profile';
  final roles = (profile['roles'] as List?) ?? const [];
  return homeRouteForRoles(roles);
}

/// Entry route '/': Welcome when signed out, otherwise a brief
/// restoring state while the session/profile resolve, then a
/// single go() to the restored destination. A profile fetch
/// failure shows Retry / Sign out instead of guessing a route
/// (guessing Welcome or Home is what created restore loops).
/// Bounded fallback if restore cannot finish quickly: never an
/// infinite splash. Verified cached session -> Home (role streams
/// there re-resolve worker/customer); unverified -> verify screen.
String sessionRestoreFallbackRoute({required bool emailVerified}) =>
    emailVerified ? '/home' : '/verify-email';

class SessionRestoreScreen extends StatefulWidget {
  const SessionRestoreScreen({super.key});
  @override
  State<SessionRestoreScreen> createState() => _SessionRestoreState();
}

class _SessionRestoreState extends State<SessionRestoreScreen> {
  bool _failed = false;
  bool _suspended = false;
  int _attempt = 0;
  Timer? _deadline;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolve());
    // Hard deadline: splash can never hang (slow network / rules /
    // token refresh). Fall back to a usable route after 7 seconds.
    _deadline = Timer(const Duration(seconds: 7), () {
      if (!mounted || _failed || _suspended) return;
      final u = firebaseReady ? FirebaseAuth.instance.currentUser : null;
      if (u == null) return;
      context.go(sessionRestoreFallbackRoute(emailVerified: u.emailVerified));
    });
  }

  @override
  void dispose() {
    _deadline?.cancel();
    super.dispose();
  }

  Future<void> _resolve() async {
    if (!firebaseReady) return; // Welcome shows the setup banner.
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return; // Signed out: Welcome.
    final attempt = _attempt;
    try {
      // Pick up a verification link tapped outside the app and
      // refresh the token so rules see email_verified correctly.
      try {
        if (!user.emailVerified) {
          await user.reload().timeout(const Duration(seconds: 4));
        }
      } catch (_) {
        // Offline restore: fall through with the cached session;
        // the profile fetch below decides if we can route.
      }
      final current = FirebaseAuth.instance.currentUser;
      if (current == null) return;
      Map<String, dynamic>? profile;
      var adminClaim = false;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(current.uid)
          .get()
          .timeout(const Duration(seconds: 5));
      profile = doc.data();
      if (profile == null) {
        try {
          final claims =
              (await current.getIdTokenResult().timeout(const Duration(seconds: 3))).claims ?? const {};
          adminClaim = claims['adminRole'] != null;
        } catch (_) {}
      }
      if (!mounted || attempt != _attempt) return;
      final route = sessionRestoreRoute(
        signedIn: true,
        emailVerified: current.emailVerified,
        profile: profile,
        adminClaim: adminClaim,
      );
      if (route == null) return; // Public build, admin-only: Welcome.
      if (route == 'suspended') {
        setState(() => _suspended = true);
        return;
      }
      context.go(route);
    } catch (_) {
      if (mounted && attempt == _attempt) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = firebaseReady ? FirebaseAuth.instance.currentUser : null;
    if (user == null) return const WelcomeScreen();
    if (_suspended) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.block_outlined,
                      size: 52, color: AppColors.danger),
                  const SizedBox(height: 14),
                  const Text('Account suspended',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text(
                      'This account has been suspended. Please contact '
                      'support if you think this is a mistake.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  PrimaryButton(
                      label: 'Sign out',
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) context.go('/');
                      }),
                ]),
          ),
        ),
      );
    }
    if (_failed) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off_outlined,
                      size: 52, color: AppColors.primary),
                  const SizedBox(height: 14),
                  const Text('Could not restore your session',
                      style:
                          TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text(
                      'Check your internet connection, then retry. '
                      'You are still signed in.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 20),
                  PrimaryButton(
                      label: 'Retry',
                      onPressed: () {
                        setState(() {
                          _failed = false;
                          _attempt++;
                        });
                        _resolve();
                      }),
                  const SizedBox(height: 10),
                  OutlineButtonX(
                      label: 'Sign out',
                      icon: Icons.logout,
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) context.go('/');
                      }),
                ]),
          ),
        ),
      );
    }
    return const Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(),
          SizedBox(height: 14),
          Text('Restoring your session…',
              style: TextStyle(color: AppColors.textSecondary)),
        ]),
      ),
    );
  }
}
