import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Consistent pull-to-refresh for Hunar's main lists.
///
/// Pulling down at the top shows the green reload spinner instead of
/// an empty overscroll gap. Lists using this should use
/// [AlwaysScrollableScrollPhysics] so the pull works even when the
/// content is shorter than the screen. The underlying data is mostly
/// realtime Firestore streams, so [onRefresh] re-subscribes /
/// invalidates providers / reloads, and the indicator stays until it
/// completes (with a short minimum so the reload is visible).
class HunarPullToRefresh extends StatelessWidget {
  const HunarPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  Future<void> _refresh() async {
    final started = DateTime.now();
    await onRefresh();
    final elapsed = DateTime.now().difference(started);
    const minimum = Duration(milliseconds: 600);
    if (elapsed < minimum) {
      await Future<void>.delayed(minimum - elapsed);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: Colors.white,
        // Visible below the app bar, thick enough to notice, and
        // triggerable from anywhere in the list (short dashboard
        // content included), not only a perfect edge drag.
        displacement: 56,
        edgeOffset: 0,
        strokeWidth: 3,
        triggerMode: RefreshIndicatorTriggerMode.anywhere,
        onRefresh: _refresh,
        child: child,
      );
}

/// App-wide scroll behaviour: no stretch/bounce empty gap at the top
/// when a list is pulled and held. Pull-to-refresh lists show the
/// reload spinner instead; other lists simply stop at the edge.
class HunarScrollBehavior extends MaterialScrollBehavior {
  const HunarScrollBehavior();

  // Web/laptop: Material's default drag devices are touch/stylus
  // only, so a mouse or trackpad drag on the worker dashboard did
  // nothing (or dragged the page, showing white space) and the
  // reload icon never appeared. Allow mouse/trackpad drags too.
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(
          BuildContext context, Widget child, ScrollableDetails details) =>
      child;
}
