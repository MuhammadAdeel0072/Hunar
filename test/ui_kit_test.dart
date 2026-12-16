import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/theme/app_colors.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/core/theme/app_tokens.dart';
import 'package:hunar_near_me/core/widgets/ui_kit.dart';
import 'package:hunar_near_me/core/widgets/widgets.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
}

void main() {
  test('text colours meet 4.5:1 on every background they are used on', () {
    for (final tone in AppTone.values) {
      expect(_contrast(tone.foreground, tone.background),
          greaterThanOrEqualTo(4.5),
          reason: '$tone on its tint');
      expect(
          _contrast(tone.foreground, Colors.white), greaterThanOrEqualTo(4.5),
          reason: '$tone on white');
    }
    expect(_contrast(AppColors.textSecondary, AppColors.surface),
        greaterThanOrEqualTo(4.5));
    expect(_contrast(AppColors.hint, Colors.white), greaterThanOrEqualTo(4.5));
    expect(
        _contrast(Colors.white, AppColors.primary), greaterThanOrEqualTo(4.5));
  });

  testWidgets('components fit a 320 px screen with double text size',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1400);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Scaffold(
        body: ListView(padding: AppSpace.page, children: [
          SectionHeader(
              title: 'Top rated near you',
              actionLabel: 'See all',
              onAction: () {}),
          const StatusBadge(
              label: 'Waiting for professional', tone: AppTone.warning),
          StatTile(
              label: 'Wallet',
              value: 'Rs. 1,234,567.00',
              caption: 'Available',
              icon: Icons.wallet,
              onTap: () {}),
          PrimaryButton(label: 'Send request', onPressed: () {}),
          OutlineButtonX(label: 'Chat', onPressed: () {}),
        ]),
      ),
    ));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PrimaryButton)).height,
        greaterThanOrEqualTo(54));
  });

  testWidgets('confirmAction is true only when confirmed', (tester) async {
    bool? result;
    await tester.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: Builder(
            builder: (c) => TextButton(
                onPressed: () async => result = await confirmAction(c,
                    title: 'Cancel this booking?',
                    confirmLabel: 'Cancel booking',
                    cancelLabel: 'Keep booking',
                    destructive: true),
                child: const Text('open')))));
    for (final (button, expected) in [
      ('Keep booking', false),
      ('Cancel booking', true)
    ]) {
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(result, expected);
    }
  });

  test('requestOpenForWorker keeps the request list rules', () {
    final now = DateTime(2026, 1, 1, 12);
    final worker = <String, dynamic>{
      'status': 'approved',
      'mainTrade': 'Electrician',
      'categories': ['Electrician'],
      'declinedRequestIds': ['declined'],
      'offeredRequestIds': ['offered'],
    };
    final request = <String, dynamic>{
      'status': 'open',
      'customerId': 'c',
      'category': 'Electrician',
      'expiresAt': Timestamp.fromDate(now.add(const Duration(hours: 1))),
    };
    bool open(
            {Map<String, dynamic> w = const {},
            Map<String, dynamic> r = const {},
            String id = 'r'}) =>
        requestOpenForWorker(
            workerId: 'me',
            worker: {...worker, ...w},
            requestId: id,
            request: {...request, ...r},
            now: now);
    expect(open(), isTrue);
    expect(open(r: {'targetWorkerId': 'me'}), isTrue);
    expect(open(id: 'declined'), isFalse);
    expect(open(id: 'offered'), isFalse);
    expect(open(w: {'status': 'under_review'}), isFalse);
    expect(open(r: {'category': 'Painter'}), isFalse);
    expect(open(r: {'customerId': 'me'}), isFalse);
    expect(open(r: {'targetWorkerId': 'someone'}), isFalse);
    expect(
        open(r: {
          'expiresAt':
              Timestamp.fromDate(now.subtract(const Duration(minutes: 1)))
        }),
        isFalse);
  });
}
