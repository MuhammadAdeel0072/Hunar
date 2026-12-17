import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/theme/app_colors.dart';
import 'package:hunar_near_me/features/admin/admin_ops.dart';

void main() {
  const filters = [
    ('all', 'All'),
    ('booked', 'Booked'),
    ('on_the_way', 'On the way'),
    ('in_progress', 'In progress'),
    ('completed', 'Completed'),
    ('cancelled', 'Cancelled'),
  ];

  testWidgets('booking filter tabs aligned, selected clear, no overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var selected = 'on_the_way';
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: StatefulBuilder(
            builder: (context, setState) => AdminFilterTabs(
              filters: filters,
              selected: selected,
              onSelected: (v) => setState(() => selected = v),
            ),
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    // Same height + same top edge for visible tabs.
    final all = tester.getRect(find.text('All'));
    final booked = tester.getRect(find.text('Booked'));
    final onWay = tester.getRect(find.text('On the way'));
    expect(all.top, booked.top);
    expect(booked.top, onWay.top);
    expect(all.height, onWay.height);
    // Selected tab: solid green, white bold label.
    final label = tester.widget<Text>(find.text('On the way'));
    expect(label.style?.color, Colors.white);
    expect(label.style?.fontWeight, FontWeight.w800);
    final materials = tester.widgetList<Material>(find.byType(Material));
    expect(materials.any((m) => m.color == AppColors.primary), isTrue);
    // Tap switches selection.
    await tester.tap(find.text('Booked'));
    await tester.pump();
    expect(selected, 'booked');
    expect(tester.takeException(), isNull);
  });

  test('bookings header stretches tabs full width', () {
    final src = File('lib/features/admin/admin_ops.dart').readAsStringSync();
    expect(src, contains('class AdminFilterTabs'));
    expect(
        'crossAxisAlignment: CrossAxisAlignment.stretch'.allMatches(src).length,
        greaterThanOrEqualTo(2));
    expect(src, contains("('on_the_way', 'On the way')"));
    expect(src, contains("('in_progress', 'In progress')"));
  });
}
