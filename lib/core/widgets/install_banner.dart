import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../apk_download.dart';
import '../theme/app_colors.dart';

/// Dismissible "Install Hunar" banner shown on the Welcome screen
/// (web only). This is a message/banner with a cross (X) to dismiss,
/// NOT a button below Admin login. Tapping Install downloads the APK.
/// Dismissing hides it for [InstallBanner.dismissFor] (persisted), so
/// it does not nag on every visit but can reappear later.
class InstallBanner extends StatefulWidget {
  const InstallBanner({super.key, this.forceVisible = false, this.onInstall});

  /// Test hook: render even when not on web / previously dismissed.
  final bool forceVisible;

  /// Test hook: replaces the real APK download launch.
  final VoidCallback? onInstall;

  static const prefsKey = 'install_banner_dismissed_at_ms';
  static const dismissFor = Duration(days: 7);

  /// Pure visibility rule (unit-testable).
  static bool shouldShow({
    required bool isWeb,
    required int? dismissedAtMs,
    required int nowMs,
  }) {
    if (!isWeb) return false;
    if (dismissedAtMs == null) return true;
    return nowMs - dismissedAtMs >= dismissFor.inMilliseconds;
  }

  @override
  State<InstallBanner> createState() => _InstallBannerState();
}

class _InstallBannerState extends State<InstallBanner> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.forceVisible) {
      _visible = true;
    } else if (kIsWeb) {
      _loadDismissed();
    }
  }

  Future<void> _loadDismissed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dismissedAt = prefs.getInt(InstallBanner.prefsKey);
      if (!mounted) return;
      setState(() => _visible = InstallBanner.shouldShow(
            isWeb: kIsWeb,
            dismissedAtMs: dismissedAt,
            nowMs: DateTime.now().millisecondsSinceEpoch,
          ));
    } catch (_) {
      // Prefs unavailable: still offer the install once this session.
      if (mounted) setState(() => _visible = true);
    }
  }

  Future<void> _dismiss() async {
    setState(() => _visible = false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
          InstallBanner.prefsKey, DateTime.now().millisecondsSinceEpoch);
    } catch (_) {
      // Session-only dismissal is acceptable if prefs fail.
    }
  }

  Future<void> _install() async {
    if (widget.onInstall != null) {
      widget.onInstall!();
      return;
    }
    final ok = await launchUrl(Uri.parse(ApkDownload.url),
        mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not start the download. Please try again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('install-banner'),
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: .35)),
      ),
      child: Row(children: [
        const Icon(Icons.install_mobile_outlined,
            color: AppColors.primary, size: 26),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Install Hunar',
                    style:
                        TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
                Text('Get the Android app for a faster experience.',
                    style: TextStyle(
                        fontSize: 12.5, color: AppColors.textSecondary)),
              ]),
        ),
        TextButton(
          key: const ValueKey('install-banner-install'),
          onPressed: _install,
          child: const Text('Install',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        IconButton(
          key: const ValueKey('install-banner-dismiss'),
          tooltip: 'Dismiss',
          icon: const Icon(Icons.close, size: 20),
          onPressed: _dismiss,
        ),
      ]),
    );
  }
}
