import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';

/// Shared presentation components used by every role. They hold no data
/// access or business rules.

/// Small status label: icon + text, so colour is never the only signal.
class StatusBadge extends StatelessWidget {
  const StatusBadge(
      {super.key, required this.label, required this.tone, this.icon});
  final String label;
  final AppTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            color: tone.background, borderRadius: AppRadius.pillAll),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon ?? tone.icon, size: 14, color: tone.foreground),
          const SizedBox(width: AppSpace.xs),
          Flexible(
              child: Text(label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label.copyWith(color: tone.foreground))),
        ]),
      );
}

/// Section title with an optional "See all" style action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
      {super.key, required this.title, this.actionLabel, this.onAction});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(children: [
          Expanded(
              child: Semantics(
                  header: true, child: Text(title, style: AppType.section))),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ]),
      );
}

/// Headline number with a label; tappable when [onTap] is given.
class StatTile extends StatelessWidget {
  const StatTile(
      {super.key,
      required this.label,
      required this.value,
      required this.icon,
      this.caption,
      this.tone = AppTone.success,
      this.compact = false,
      this.onTap});
  final String label, value;
  final String? caption;
  final IconData icon;
  final AppTone tone;

  /// Half-width tile: leaves the chevron out so the label fits.
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: onTap != null,
        child: Card(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      Icon(icon, size: 20, color: tone.foreground),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(child: Text(label, style: AppType.caption)),
                      if (onTap != null && !compact)
                        const Icon(Icons.chevron_right,
                            size: 18, color: AppColors.textSecondary),
                    ]),
                    const SizedBox(height: AppSpace.sm),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(value, maxLines: 1, style: AppType.title)),
                    if (caption != null) ...[
                      const SizedBox(height: 2),
                      Text(caption!, style: AppType.caption),
                    ],
                  ]),
            ),
          ),
        ),
      );
}

/// Static placeholder cards shown while a list loads, so the layout does
/// not jump when the real rows arrive.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 3, this.padding = AppSpace.page});
  final int count;
  final EdgeInsets padding;

  Widget _bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
          color: AppColors.neutralTint,
          borderRadius: BorderRadius.circular(6)));

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading',
        child: ExcludeSemantics(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: padding,
            child: Column(children: [
              for (var i = 0; i < count; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpace.md),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: Row(children: [
                        Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                                color: AppColors.neutralTint,
                                shape: BoxShape.circle)),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              _bar(140, 14),
                              const SizedBox(height: AppSpace.sm),
                              _bar(90, 12),
                            ])),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      );
}

/// Keeps the app at a readable width on tablets and desktop browsers. The
/// child sees the reduced width, so its own layout stays correct; phones
/// are unaffected.
class WideScreenFrame extends StatelessWidget {
  const WideScreenFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    const max = AppSpace.maxContentWidth;
    // The same widget tree at every width keeps navigation state when a
    // browser window is resized.
    final width = media.size.width > max ? max : media.size.width;
    return ColoredBox(
      color: AppColors.neutralTint,
      child: Center(
        child: SizedBox(
          width: width,
          child: ClipRect(
            child: MediaQuery(
                data: media.copyWith(size: Size(width, media.size.height)),
                child: child),
          ),
        ),
      ),
    );
  }
}

/// Asks before an action that is hard to undo. The safe choice comes
/// first; true only when the person confirms.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: message == null ? null : Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(cancelLabel)),
          FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
                  : null,
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(confirmLabel)),
        ],
      ),
    ) ??
    false;

/// One look for feedback messages. A new message replaces the old one
/// instead of queueing behind it.
void showAppMessage(BuildContext context, String message,
    {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: error ? AppColors.dangerText : null,
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check_circle_outline,
            color: Colors.white, size: 20),
        const SizedBox(width: AppSpace.md),
        Expanded(child: Text(message)),
      ]),
    ));
}

/// Where a booking stands, from request to completion. Shown only while
/// the booking follows the normal path; a cancelled, declined or disputed
/// booking is described by its status badge instead.
class BookingProgress extends StatelessWidget {
  const BookingProgress({super.key, required this.status});
  final String status;

  static const _steps = [
    'Requested',
    'Accepted',
    'On the way',
    'In progress',
    'Completed'
  ];

  static int? stepOf(String status) => switch (status) {
        'awaiting_acceptance' => 0,
        'booked' => 1,
        'on_the_way' => 2,
        'in_progress' || 'done_by_worker' => 3,
        'completed' => 4,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final current = stepOf(status);
    if (current == null) return const SizedBox.shrink();
    final large = usesLargeText(context);
    return Semantics(
      label: 'Booking progress: step ${current + 1} of ${_steps.length}, '
          '${_steps[current]}',
      excludeSemantics: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.sm, vertical: AppSpace.lg),
          child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var i = 0; i < _steps.length; i++)
                Expanded(
                  child: Column(children: [
                    Row(children: [
                      _line(visible: i > 0, done: i <= current),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                            color: i <= current
                                ? AppColors.primary
                                : AppColors.neutralTint,
                            shape: BoxShape.circle),
                        child: Icon(
                            i < current || current == 4
                                ? Icons.check
                                : Icons.circle,
                            size: i < current || current == 4 ? 16 : 8,
                            color: i <= current
                                ? Colors.white
                                : AppColors.textSecondary),
                      ),
                      _line(visible: i < _steps.length - 1, done: i < current),
                    ]),
                    if (!large) const SizedBox(height: 6),
                    if (!large)
                      Text(_steps[i],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12,
                              height: 1.2,
                              fontWeight: i == current
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: i <= current
                                  ? AppColors.text
                                  : AppColors.textSecondary)),
                  ]),
                ),
            ]),
            if (large) ...[
              const SizedBox(height: AppSpace.sm),
              Text(
                  'Step ${current + 1} of ${_steps.length}: ${_steps[current]}',
                  textAlign: TextAlign.center,
                  style: AppType.bodyStrong),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _line({required bool visible, required bool done}) => Expanded(
      child: Container(
          height: 2,
          color: !visible
              ? Colors.transparent
              : done
                  ? AppColors.primary
                  : AppColors.border));
}

/// True when the reader's text size leaves too little room for side-by-side
/// content on a phone.
bool usesLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 12.5;

/// Equal-width actions in a row, stacked when text is large so button
/// labels never break in the middle of a word.
class ActionRow extends StatelessWidget {
  const ActionRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (usesLargeText(context)) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpace.sm),
          children[i],
        ],
      ]);
    }
    return Row(children: [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0) const SizedBox(width: AppSpace.md),
        Expanded(child: children[i]),
      ],
    ]);
  }
}

/// Bottom navigation labels have a fixed width, so their growth is capped.
/// Each destination keeps its tooltip and screen-reader label.
class NavLabelScale extends StatelessWidget {
  const NavLabelScale({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
      maxScaleFactor: MediaQuery.sizeOf(context).width < 360 ? 1 : 1.1,
      child: child);
}

/// Always-visible label above a field, so a filled-in value still says what
/// it is. Read together with the field by screen readers.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(label, style: AppType.label),
          const SizedBox(height: 6),
          child,
        ]),
      );
}
