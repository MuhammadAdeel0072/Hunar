import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/providers.dart' show firebaseReady;
import '../../core/theme/app_colors.dart';
import 'auth_repository.dart';
import 'profile_sync.dart';
import 'verify_email_screen.dart' show emailServiceProvider;

/// "Account verified, profile sync pending" banner (v5.1.3).
///
/// Shown on Home when a verified user is inside the app but the
/// Firestore profile could not be written yet (rules not deployed,
/// offline, stale token). Auto-retries on show and on app resume;
/// the Retry sync button retries manually. Disappears once synced.
/// If there is no queued profile and no profile document at all, the
/// button routes to Complete Profile instead of dead-ending.
class ProfileSyncBanner extends ConsumerStatefulWidget {
  const ProfileSyncBanner({super.key});
  @override
  ConsumerState<ProfileSyncBanner> createState() => _ProfileSyncBannerState();
}

class _ProfileSyncBannerState extends ConsumerState<ProfileSyncBanner>
    with WidgetsBindingObserver {
  bool _show = false;
  bool _busy = false;
  bool _needsCompleteProfile = false;
  String? _code;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _attempt());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _attempt();
  }

  Future<void> _attempt() async {
    if (!firebaseReady) return;
    final repo = ref.read(authRepoProvider);
    final service = ref.read(emailServiceProvider);
    if (service.uid == null) return;
    final pending = await repo.pendingProfile();
    if (pending == null) {
      // No queue: check the profile document itself. Missing profile
      // for a verified account -> offer Complete Profile; fetch
      // failure (rules/offline) -> offer Retry.
      try {
        final profile = await repo.fetchMyProfile();
        if (!mounted) return;
        if (profile == null &&
            (service.accountEmailVerified || service.accountPhone != null)) {
          setState(() {
            _show = true;
            _needsCompleteProfile = true;
            _code = null;
          });
        } else if (_show) {
          setState(() => _show = false);
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _show = true;
            _needsCompleteProfile = false;
            _code = errorCodeOf(e);
          });
        }
      }
      return;
    }
    if (mounted) {
      setState(() {
        _show = true;
        _needsCompleteProfile = false;
        _code = pending.errorCode;
      });
    }
    final done = await repo.retryPendingProfile();
    if (mounted && done) setState(() => _show = false);
  }

  Future<void> _retry() async {
    if (_needsCompleteProfile) {
      context.go('/complete-profile');
      return;
    }
    setState(() => _busy = true);
    await _attempt();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF0C36D)),
      ),
      child: Row(children: [
        const Icon(Icons.sync_problem_outlined, color: Color(0xFF9A6B00)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Your account is verified. Profile sync is still pending — '
            'you can use the app, sync will retry automatically.'
            '${_code == null ? '' : '\nCode: $_code'}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.text),
          ),
        ),
        TextButton(
          onPressed: _busy ? null : _retry,
          child: Text(_busy
              ? '…'
              : _needsCompleteProfile
                  ? 'Complete profile'
                  : 'Retry sync'),
        ),
      ]),
    );
  }
}
