import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/worker_report.dart' show buildSimplePdf;
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart'
    show bookingOfferCard;

void main() {
  group('admin category sub-options editor sheet', () {
    testWidgets('20 options scroll, Save stays visible above keyboard',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      // Simulated keyboard: the sheet must pad by viewInsets and
      // keep its pinned actions above it.
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: AdminCategoryEditorSheet(
              isNew: false,
              initialName: 'Plumber',
              initialPricing: 'negotiable',
              initialOptions: [for (var i = 1; i <= 20; i++) 'Option text $i'],
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Pinned Save is on screen and above the 300px keyboard.
      final save = find.widgetWithText(FilledButton, 'Save');
      expect(save, findsOneWidget);
      expect(tester.getRect(save).bottom, lessThanOrEqualTo(740 - 300 + 1));
      // Options are chips, not 20 fields: exactly one option input.
      expect(find.byType(InputChip), findsNWidgets(20));
      expect(find.text('Option text 20'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Add an option'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // Cap: Add option disabled at 20.
      final add = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'Add option (max 20)'));
      expect(add.onPressed, isNull);
    });

    testWidgets('chips plus single add field appends option', (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: AdminCategoryEditorSheet(
            isNew: false,
            initialName: 'Plumber',
            initialPricing: 'fixed',
            initialOptions: ['Leak repair', 'Tap fitting', 'Drain cleaning'],
          ),
        ),
      ));
      await tester.pumpAndSettle();
      // Chips removable; single field + Add button appends a chip.
      expect(find.byType(InputChip), findsNWidgets(3));
      final field = find.widgetWithText(TextField, 'Add an option');
      await tester.scrollUntilVisible(field, 120,
          scrollable: find.byType(Scrollable).first);
      await tester.enterText(field, 'Bathroom fitting');
      await tester.tap(find.widgetWithText(OutlinedButton, 'Add option'));
      await tester.pumpAndSettle();
      expect(find.byType(InputChip), findsNWidgets(4));
      expect(find.text('Bathroom fitting'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('editor is a keyboard-aware sheet, not the old dialog', () {
      final src =
          File('lib/features/admin/admin_screens.dart').readAsStringSync();
      expect(src, contains('showModalBottomSheet'));
      expect(src, contains('viewInsets.bottom'));
      expect(src, contains('Scrollable.ensureVisible'));
      expect(src, contains('ScrollViewKeyboardDismissBehavior.manual'));
      expect(src, contains('InputChip'));
      expect(src, contains("'Add an option'"));
    });
  });

  group('registration fees collected history', () {
    final rows = <Map<String, dynamic>>[
      {
        'workerName': 'Ali',
        'amount': 500,
        'method': 'Easypaisa',
        'reference': 'REF1',
        'status': 'verified',
        'reviewedAt': DateTime(2026, 12, 10, 10),
      },
      {
        'workerName': 'Bilal',
        'amount': 500,
        'method': 'JazzCash',
        'reference': 'REF2',
        'status': 'approved',
        'reviewedAt': DateTime(2026, 12, 15, 10),
      },
    ];

    test('sorted newest first, total sums collected amounts', () {
      expect(sortedCollectedFees(rows).first['workerName'], 'Bilal');
      expect(collectedFeesTotal(rows), 1000);
      final lines =
          collectedFeePdfLines(rows, generatedAt: DateTime(2026, 12, 17));
      expect(lines.first, contains('Registration Fees Collected'));
      expect(lines.join('\n'), contains('Total: Rs. 1,000'));
      expect(lines.join('\n'), contains('Bilal'));
      final pdf = utf8.decode(buildSimplePdf(lines));
      expect(pdf, startsWith('%PDF-1.4'));
      expect(pdf, contains('%%EOF'));
    });

    testWidgets('history body lists payments and exports', (tester) async {
      var exported = false;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: AdminCollectedFeesBody(
              rows: rows, onExportPdf: () => exported = true),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Total collected'), findsOneWidget);
      expect(find.text('Rs. 1,000'), findsOneWidget);
      expect(find.text('Ali'), findsOneWidget);
      expect(find.text('Bilal'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Export PDF'));
      expect(exported, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty history is a friendly empty state', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: AdminCollectedFeesBody(rows: [])),
      ));
      await tester.pumpAndSettle();
      expect(find.text('No collected registration fees yet.'), findsOneWidget);
    });

    test('dashboard fees card opens history, not pending queue', () {
      final src =
          File('lib/features/admin/admin_screens.dart').readAsStringSync();
      expect(src, contains('AdminCollectedFeesScreen'));
      expect(src, contains("'Registration fees collected'"));
      expect(src, contains("whereIn: ['verified', 'approved']"));
      expect(src, contains('buildSimplePdf(collectedFeePdfLines(rows))'));
    });
  });

  group('booking/offer list card corners', () {
    testWidgets('Completed label bottom-left, price top-right, no overflow',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(12),
            child: bookingOfferCard(
              workerName: 'A very long professional name that must fit',
              price: 125000,
              etaMinutes: 45,
              status: 'completed',
              lowest: true,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final price = tester.getRect(find.text('Rs. 125,000'));
      final status = tester.getRect(find.text('Completed'));
      // Opposite corners: price right + above, status left + below.
      expect(price.right, greaterThan(320 / 2));
      expect(status.left, lessThan(320 / 2));
      expect(status.top, greaterThan(price.bottom));
    });
  });
}
