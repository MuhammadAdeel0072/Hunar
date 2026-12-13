import 'package:cloud_firestore/cloud_firestore.dart';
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

/// Short, honest label for a load failure, e.g. `Code: permission-denied`.
/// Shown on the error state so the real cause is never hidden behind one
/// generic message.
String describeLoadError(Object error) {
  if (error is FirebaseException) return 'Code: ${error.code}';
  final text = '$error';
  return text.length > 90 ? 'Code: ${text.substring(0, 90)}…' : 'Code: $text';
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

/// Amber notice banner with an optional Retry action.
class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.onRetry,
    this.icon = Icons.info_outline,
    this.margin = const EdgeInsets.fromLTRB(16, 12, 16, 8),
  });
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;
  final EdgeInsets margin;
  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xFFFFF8E6),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8C877))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: const Color(0xFF9A6B00)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message,
                style: const TextStyle(fontSize: 13, height: 1.4)),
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

/// Banner above demo content explaining what demo mode is. Pass [message]
/// when the reason is known (offline vs. no live workers yet) so the banner
/// never claims the server is unconfigured when it is actually live.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key, this.onRetry, this.message});
  final VoidCallback? onRetry;
  final String? message;
  @override
  Widget build(BuildContext context) => InfoBanner(
        onRetry: onRetry,
        message: message ??
            'Demo mode: sample data is shown until server setup is complete.',
      );
}

/// Heading for the clearly separated demo section that sits BELOW the real
/// section / real empty state. Demo rows are never mixed into the real list.
class DemoSectionHeader extends StatelessWidget {
  const DemoSectionHeader({super.key, this.compact = false});
  final bool compact;
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(compact ? 0 : 16, 14, compact ? 0 : 16, 8),
        child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text('Demo workers',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                SizedBox(width: 8),
                DemoBadge(),
              ]),
              SizedBox(height: 4),
              Text(
                'Sample workers so you can preview the app. They are not real '
                'people, and chats with them are demo chats.',
                style:
                    TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
              ),
            ]),
      );
}

/// The REAL section when there are no live workers to show (v5.1.8).
///
/// [connected] true means the server answered and simply has no approved
/// workers for this category/area yet; false means the server could not be
/// reached or the read failed ([errorLabel] carries the code). Either way
/// this card is shown first, with real next actions, and any demo workers
/// appear in their own labelled section below it.
class NoLiveWorkersCard extends StatelessWidget {
  const NoLiveWorkersCard({
    super.key,
    required this.connected,
    this.category = 'All',
    this.errorLabel,
    this.onPostRequest,
    this.onBecomeWorker,
    this.onRetry,
    this.compact = false,
  });
  final bool connected;
  final String category;
  final String? errorLabel;
  final VoidCallback? onPostRequest, onBecomeWorker, onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scope = category == 'All' ? '' : ' for $category';
    return Container(
      margin:
          compact ? EdgeInsets.zero : const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(connected ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
              size: 22, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
                connected
                    ? 'No live workers yet'
                    : 'Live workers could not be loaded',
                style: const TextStyle(
                    fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ]),
        const SizedBox(height: 8),
        Text(
          connected
              ? 'You are connected to the live server, but no approved '
                  'workers are listed$scope near you yet. Post a request '
                  'and workers can send you offers, or join as a worker '
                  'yourself.'
              : 'The live server could not be reached, so live workers '
                  'cannot be shown right now. Check your internet '
                  'connection and retry. Demo workers are shown below '
                  'only as a preview.',
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 13, height: 1.45),
        ),
        if (errorLabel != null) ...[
          const SizedBox(height: 6),
          Text(errorLabel!,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12)),
        ],
        const SizedBox(height: 14),
        Wrap(spacing: 10, runSpacing: 10, children: [
          if (onPostRequest != null)
            FilledButton.icon(
                onPressed: onPostRequest,
                icon: const Icon(Icons.post_add_outlined, size: 18),
                label: const Text('Post a request')),
          if (onBecomeWorker != null)
            OutlinedButton.icon(
                onPressed: onBecomeWorker,
                icon: const Icon(Icons.handyman_outlined, size: 18),
                label: const Text('Become a worker')),
          if (onRetry != null)
            TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Retry')),
        ]),
      ]),
    );
  }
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
