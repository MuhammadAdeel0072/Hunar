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
}
