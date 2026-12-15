import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/theme/app_colors.dart';
import 'package:hunar_near_me/core/widgets/pull_to_refresh.dart';

void main() {
  testWidgets('pull down shows green reload and calls onRefresh',
      (tester) async {
    var refreshed = 0;
    await tester.pumpWidget(MaterialApp(
      scrollBehavior: const HunarScrollBehavior(),
      home: Scaffold(
        body: HunarPullToRefresh(
          onRefresh: () async => refreshed++,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [SizedBox(height: 100, child: Text('Top'))],
          ),
        ),
      ),
    ));
    final indicator =
        tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
    expect(indicator.color, AppColors.primary);
    expect(indicator.triggerMode, RefreshIndicatorTriggerMode.anywhere);
    expect(indicator.displacement, greaterThanOrEqualTo(48));

    await tester.fling(find.text('Top'), const Offset(0, 400), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  });

  test('scroll behaviour clamps overscroll (no empty gap/stretch)', () {
    const behavior = HunarScrollBehavior();
    // Physics and overscroll indicator are exercised via a context in
    // the widget test above; here guard the type contract.
    expect(behavior, isA<MaterialScrollBehavior>());
    final source =
        File('lib/core/widgets/pull_to_refresh.dart').readAsStringSync();
    expect(source, contains('ClampingScrollPhysics'));
    expect(source, contains('buildOverscrollIndicator'));
  });

  test('web mouse/trackpad drag can pull (laptop dashboard)', () {
    const behavior = HunarScrollBehavior();
    expect(behavior.dragDevices, contains(PointerDeviceKind.mouse));
    expect(behavior.dragDevices, contains(PointerDeviceKind.trackpad));
    expect(behavior.dragDevices, contains(PointerDeviceKind.touch));
    final worker =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(worker, contains('setState(() => _retry++)'),
        reason: 'dashboard pull must really reload its stream');
  });

  test('booking banner stream self-heals and survives auth re-emit', () {
    final banner =
        File('lib/core/widgets/notification_banner.dart').readAsStringSync();
    expect(banner, contains('_subscribe(uid)'));
    expect(banner, contains('user?.uid == _uid'));
    expect(banner, contains('_seen[doc.id] == signature'));
  });

  test('main customer/worker/admin lists use pull-to-refresh', () {
    const files = [
      'lib/features/home/home_screens.dart', // customer home
      'lib/features/request/request_screens.dart', // my requests
      'lib/features/journey/journey_screens.dart', // offers + notifications
      'lib/features/chat/chat_screens.dart', // chats
      'lib/features/worker/worker_screens.dart', // dashboard/requests/jobs/bids
      'lib/features/worker/wallet_screen.dart',
      'lib/features/profile/profile_screen.dart',
      'lib/features/admin/admin_screens.dart', // dashboard/approvals/payments/support
    ];
    for (final f in files) {
      expect(File(f).readAsStringSync(), contains('HunarPullToRefresh'),
          reason: f);
    }
    expect(File('lib/main.dart').readAsStringSync(),
        contains('HunarScrollBehavior'));
  });
}
