import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hunar_near_me/features/admin/admin_ops.dart'
    show adminBookingCard;

void main() {
  Future<void> pump(WidgetTester tester, Widget card,
      {double width = 320}) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: card),
      ),
    ));
    expect(tester.takeException(), isNull, reason: 'no overflow');
  }

  Map<String, dynamic> booking() => const {
        'category': 'AC Repair',
        'agreedPrice': 3200,
        'workerName': 'Iqtedar hassan',
      };

  testWidgets('details only: status left, Details flush right with price',
      (tester) async {
    await pump(
        tester,
        adminBookingCard(
            booking: booking(), status: 'completed', onDetails: () {}));
    final price = tester.getRect(find.textContaining('3,200'));
    final details = tester.getRect(find.text('Details'));
    final status = tester.getRect(find.text('Completed'));
    final title = tester.getRect(find.text('AC Repair'));
    expect(tester.getRect(find.byType(OutlinedButton)).right,
        closeTo(price.right, 1));
    expect(status.left, closeTo(title.left + 8, 1)); // chip inner padding
    // Status and Details share the bottom row.
    expect((status.center.dy - details.center.dy).abs(), lessThan(12));
  });

  testWidgets('extra actions right-aligned on their own row, no overflow',
      (tester) async {
    await pump(
        tester,
        adminBookingCard(
          booking: booking(),
          status: 'booked',
          onDetails: () {},
          onForceComplete: () {},
          onCancel: () {},
        ));
    final price = tester.getRect(find.textContaining('3,200'));
    final details = tester.getRect(find.text('Details'));
    final force = tester.getRect(find.text('Force complete'));
    final cancel = tester.getRect(find.text('Cancel'));
    final status = tester.getRect(find.text('Booked'));
    // Every action ends on the same right edge as the price.
    expect(tester.getRect(find.byType(OutlinedButton)).right,
        closeTo(price.right, 1));
    expect(cancel.right, closeTo(price.right, 1));
    // Force complete is below Details, left of / above Cancel.
    expect(force.top, greaterThan(details.bottom - 4));
    expect(force.left, lessThan(cancel.right));
    expect(status.left, lessThan(details.left));
  });
}
