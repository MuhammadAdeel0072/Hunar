// What people see and must enter around a decline or cancellation
// (FR-CUS-024, 025, 034; FR-PRO-020, 027).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/lifecycle.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/core/widgets/reason_dialog.dart';
import 'package:hunar_near_me/features/request/request_recovery.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: Scaffold(body: SingleChildScrollView(child: child))));
  }

  const declined = {
    'status': 'declined',
    'workerName': 'Bilal',
    'declineReason': 'Too far away',
  };

  RequestRecoveryCard card(int standby, {Future<void> Function()? reopen}) =>
      RequestRecoveryCard(
        requestId: 'r1',
        request: const {'status': 'action_needed'},
        booking: declined,
        standby: standby,
        onCancelRequest: () async {},
        onReopen: reopen,
      );

  testWidgets('a decline shows its reason and all three options',
      (tester) async {
    await pump(tester, card(2));
    expect(find.text('Bilal declined this booking. Reason: Too far away.'),
        findsOneWidget);
    expect(find.text('Choose another professional (2)'), findsOneWidget);
    expect(find.text('Reopen for new quotations'), findsOneWidget);
    expect(find.text('Cancel request'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with no standby quotation, choosing another is not offered',
      (tester) async {
    await pump(tester, card(0));
    expect(find.textContaining('Choose another'), findsNothing);
    expect(find.text('Reopen for new quotations'), findsOneWidget);
  });

  testWidgets('a failed reopen says so and can be tried again', (tester) async {
    var calls = 0;
    await pump(
        tester,
        card(1, reopen: () async {
          calls++;
          throw Exception('offline');
        }));
    await tester.tap(find.text('Reopen for new quotations'));
    await tester.pump();
    expect(find.textContaining('could not be reopened'), findsOneWidget);
    await tester.tap(find.text('Reopen for new quotations'));
    await tester.pump();
    expect(calls, 2);
  });

  test('messages name who ended the booking', () {
    expect(
        recoveryMessage({
          'status': 'cancelled',
          'cancelledBy': 'professional',
          'workerName': 'Bilal',
          'cancelReason': 'Emergency or illness'
        }),
        'Bilal cancelled this booking. Reason: Emergency or illness.');
    expect(recoveryMessage({'status': 'cancelled', 'cancelledBy': 'customer'}),
        'You cancelled the booking with the professional.');
    expect(recoveryMessage(null), 'This booking was cancelled.');
  });

  testWidgets('a reason is required, and "Other" needs words', (tester) async {
    ReasonAnswer? answer;
    await pump(
        tester,
        Builder(
            builder: (context) => TextButton(
                onPressed: () async => answer = await askReason(context,
                    title: 'Cancel this booking?',
                    reasons: customerCancelReasons,
                    optionLabel: 'I still need this work done',
                    confirmLabel: 'Cancel booking',
                    cancelLabel: 'Keep booking'),
                child: const Text('Open'))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    FilledButton confirm() =>
        tester.widget(find.widgetWithText(FilledButton, 'Cancel booking'));
    expect(confirm().onPressed, isNull);
    await tester.tap(find.text('Other'));
    await tester.pumpAndSettle();
    expect(confirm().onPressed, isNull);
    await tester.enterText(find.byType(TextField), '  Moving house  ');
    await tester.pump();
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel booking'));
    await tester.pumpAndSettle();
    expect(answer, (reason: 'Moving house', option: true));
    expect(tester.takeException(), isNull);
  });
}
