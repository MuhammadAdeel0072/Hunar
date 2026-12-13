import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shared three-state UI (v5.1.1): real data / friendly empty / demo fallback.
///
/// A backend that is empty or not set up yet must never dead-end a screen
/// with "Could not load X" on the user's phone. Errors are logged with their
/// real code in debug builds only; the user sees a plain English
/// explanation, a Retry button, and clearly-labelled demo content.

void logLoadError(String where, Object error) {
  if (kDebugMode) debugPrint('[$where] load failed: $error');
}

/// Small amber "Demo" pill shown on every demo item.
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: const Color(0xFFFFF3D6),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE8C877))),
        child: const Text('Demo',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF9A6B00))),
      );
}

/// Banner above demo content explaining what demo mode is.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key, this.onRetry});
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xFFFFF8E6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8C877))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline, size: 20, color: Color(0xFF9A6B00)),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Demo mode: sample data is shown until server setup is complete.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
          if (onRetry != null)
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 17),
              label: const Text('Retry'),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
        ]),
      );
}

/// Friendly empty state with a next action — never an error.
class FriendlyEmpty extends StatelessWidget {
  const FriendlyEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.demoLabel,
    this.onDemo,
  });
  final IconData icon;
  final String title, subtitle;
  final String? actionLabel, demoLabel;
  final VoidCallback? onAction, onDemo;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                  color: AppColors.tint, shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textSecondary, height: 1.4)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text(actionLabel!)),
            ],
            if (demoLabel != null && onDemo != null) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                  onPressed: onDemo,
                  icon: const Icon(Icons.play_circle_outline, size: 18),
                  label: Text(demoLabel!)),
            ],
          ]),
        ),
      );
}
