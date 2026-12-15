import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/widgets/side_switch.dart';

void main() {
  Future<void> pump(WidgetTester tester, List<bool> results) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async =>
                results.add(await confirmSideSwitch(context, 'worker')),
            child: const Text('Switch to worker'),
          ),
        ),
      ),
    ));
  }

  testWidgets('asks first; Cancel does not switch', (tester) async {
    final results = <bool>[];
    await pump(tester, results);
    await tester.tap(find.text('Switch to worker'));
    await tester.pumpAndSettle();
    expect(find.text('Do you want to go to worker side?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(results, [false]);
  });

  testWidgets('Switch confirms', (tester) async {
    final results = <bool>[];
    await pump(tester, results);
    await tester.tap(find.text('Switch to worker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(results, [true]);
  });

  test('customer profile switch tile asks before switching', () {
    final s =
        File('lib/features/profile/profile_screen.dart').readAsStringSync();
    expect(s, contains("confirmSideSwitch(context, 'worker')"));
    expect(s.indexOf("confirmSideSwitch(context, 'worker')"),
        lessThan(s.indexOf("router.go('/worker')")));
  });

  testWidgets('convert asks first; Cancel does not convert', (tester) async {
    final results = <bool>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async =>
                results.add(await confirmConvertToWorker(context)),
            child: const Text('Become a worker'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Become a worker'));
    await tester.pumpAndSettle();
    expect(find.text('Convert into worker?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(results, [false]);
    await tester.tap(find.text('Become a worker'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Convert'));
    await tester.pumpAndSettle();
    expect(results, [false, true]);
  });

  test('convert paths ask before converting', () {
    final profile =
        File('lib/features/profile/profile_screen.dart').readAsStringSync();
    expect(profile, contains('confirmConvertToWorker(context)'));
    expect(profile.indexOf('confirmConvertToWorker(context)'),
        lessThan(profile.indexOf("arrayUnion(['worker'])")));
    for (final f in [
      'lib/features/home/home_screens.dart',
      'lib/features/home/map_search_screen.dart',
    ]) {
      final s = File(f).readAsStringSync();
      expect(s, contains('confirmConvertToWorker(context)'), reason: f);
      expect(s, isNot(contains("onBecomeWorker: () => context.push")),
          reason: f);
    }
  });
}
