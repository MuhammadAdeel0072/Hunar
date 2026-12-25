// The screens for approval by trade (FR-PRO-004, 007 to 010, 022;
// FR-ADM-004 to 007; FR-CUS-007).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/admin/admin_verification.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart';
import 'package:hunar_near_me/features/worker/trade_applications.dart';

final now = DateTime(2026, 12, 25, 12);

Future<void> show(WidgetTester tester, Widget child, {double text = 1}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(text)),
        child: app!),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ));
  await tester.pumpAndSettle();
}

/// A button that opens [open] and keeps its answer.
Widget opener<T>(Future<T?> Function(BuildContext) open, void Function(T?) got) =>
    Builder(
        builder: (context) => TextButton(
            onPressed: () async => got(await open(context)),
            child: const Text('open')));

void main() {
  group('professional', () {
    final applications = [
      {'trade': 'Painter', 'status': 'approved'},
      {'trade': 'Plumber', 'status': 'submitted'},
      {
        'trade': 'Electrician',
        'status': 'rejected',
        'decision': 'rejected',
        'reason': 'The certificate could not be confirmed',
        'decidedBy': 'a1',
        'decidedAt': now,
      },
    ];

    testWidgets('each trade has its own status, reason and next step',
        (tester) async {
      final opened = <String>[];
      await show(
          tester,
          VerificationCard(
            trades: const ['Painter', 'Plumber', 'Electrician', 'Cook'],
            applications: applications,
            approvedTrades: const ['Painter'],
            identity: null,
            onApply: opened.add,
          ));
      expect(find.text('Approved'), findsOneWidget);
      expect(find.text('Waiting for review'), findsOneWidget);
      expect(find.text('Not approved'), findsOneWidget);
      expect(find.text('Not applied yet'), findsOneWidget);
      expect(find.text('The certificate could not be confirmed'), findsOneWidget);
      expect(find.text('Waiting for check'), findsOneWidget);
      await tester.tap(find.text('Apply'));
      await tester.tap(find.text('Correct and send again'));
      expect(opened, ['Cook', 'Electrician']);
    });

    testWidgets('a suspended trade cannot be sent again', (tester) async {
      await show(
          tester,
          VerificationCard(
            trades: const ['Painter'],
            applications: const [
              {'trade': 'Painter', 'status': 'suspended', 'reason': 'Complaint'}
            ],
            approvedTrades: const [],
            identity: const {'decision': 'passed'},
            onApply: (_) {},
          ));
      expect(find.byType(TextButton), findsNothing);
      expect(find.textContaining('Complaint'), findsOneWidget);
      expect(find.text('Checked'), findsOneWidget);
    });

    testWidgets('no overflow with large text on a small phone', (tester) async {
      await show(
          tester,
          VerificationCard(
            trades: const ['Painter', 'Plumber', 'Electrician', 'Cook'],
            applications: applications,
            approvedTrades: const ['Painter'],
            identity: const {'decision': 'failed', 'reason': 'Name differs'},
            onApply: (_) {},
          ),
          text: 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('missing references keep the form open', (tester) async {
      Map<String, String>? sent;
      await show(
          tester,
          opener((c) => showTradeApplicationSheet(c, trade: 'Cook'),
              (v) => sent = v));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send for review'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Add two references'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('evidence-references')),
          'Ali 0300, Sara 0301');
      await tester.tap(find.text('Send for review'));
      await tester.pumpAndSettle();
      expect(sent, {'references': 'Ali 0300, Sara 0301'});
    });
  });

  group('administrator', () {
    const application = {
      'id': 'w1_painter',
      'workerId': 'w1',
      'trade': 'Painter',
      'status': 'submitted',
      'evidence': {'references': 'Ali 0300, Sara 0301'},
    };
    TradeApplicationCard card(Map<String, dynamic>? worker,
            {bool own = false, Map<String, dynamic> a = application,
            VoidCallback? onApprove}) =>
        TradeApplicationCard(
            application: {...a, 'submittedAt': now.subtract(const Duration(days: 3))},
            worker: worker, riskLevel: 'standard', now: now,
            ownCase: own, onApprove: onApprove ?? () {}, onRefuse: (_) {});
    bool canApprove(WidgetTester tester, String label) =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, label))
            .onPressed != null;

    testWidgets('the queue shows evidence, gaps and waiting time',
        (tester) async {
      await show(tester, card({'displayName': 'Ali', 'status': 'approved', 'identityCheck': {}}));
      expect(find.text('Waiting 3 days'), findsOneWidget);
      expect(find.textContaining('Ali 0300, Sara 0301'), findsOneWidget);
      expect(find.textContaining('Not given: Certificate'), findsOneWidget);
      expect(canApprove(tester, 'Approve trade'), isTrue);
    });

    testWidgets('identity and profile come first', (tester) async {
      await show(tester, card({'status': 'under_review'}));
      expect(find.text('Record the identity check first.'), findsOneWidget);
      expect(find.text('Record identity check'), findsOneWidget);
      expect(canApprove(tester, 'Approve trade'), isFalse);
      await show(tester, card({'status': 'under_review', 'identityCheck': {}}));
      expect(find.text('Approve the profile first.'), findsOneWidget);
      expect(canApprove(tester, 'Approve trade'), isFalse);
    });

    testWidgets('nobody decides their own application', (tester) async {
      await show(tester, card({'status': 'approved', 'identityCheck': {}}, own: true));
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(OutlinedButton), findsNothing);
    });

    testWidgets('approval records only ticked checks; gaps need a reason',
        (tester) async {
      Map<String, dynamic>? saved;
      await show(
          tester,
          opener<Map<String, dynamic>>(
              (c) => showModalBottomSheet(
                  context: c,
                  isScrollControlled: true,
                  builder: (_) => const TradeApprovalSheet(
                      application: application, riskLevel: 'standard')),
              (v) => saved = v));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.text('Address checked'));
      await tester.enterText(find.byKey(const ValueKey('assessor')), 'Office');
      await tap(find.text('Approve this trade'));
      expect(saved, isNull);
      expect(find.textContaining('or explain the exception'), findsOneWidget);
      await tap(find.text('Two references checked'));
      await tap(find.text('Trial job'));
      await tap(find.text('Approve this trade'));
      expect(saved!['checks'], ['address', 'references', 'trial_job']);
      expect(saved!['assessor'], 'Office');
    });

    testWidgets('a failed identity check needs a reason', (tester) async {
      IdentityAnswer? saved;
      await show(tester,
          opener((c) => showIdentityCheckDialog(c, 'Ali'), (v) => saved = v));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save result'));
      await tester.pumpAndSettle();
      expect(find.text('Choose the result.'), findsOneWidget);
      await tester.tap(find.text('Not passed'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save result'));
      await tester.pumpAndSettle();
      expect(find.text('A reason is required.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Name differs');
      await tester.tap(find.text('Save result'));
      await tester.pumpAndSettle();
      expect(saved!.passed, isFalse);
      expect(saved!.reason, 'Name differs');
      expect(saved!.checkedOn.isBefore(DateTime.now()), isTrue);
    });
  });

  testWidgets('customers see each check with its date and no promise',
      (tester) async {
    await show(
        tester,
        WorkerChecks(worker: {
          'status': 'approved',
          'mainTrade': 'Painter',
          'approvedTrades': ['Painter', 'Plumber'],
          'identityCheck': {'method': 'in_person', 'checkedOn': Timestamp.fromDate(now)},
          'tradeChecks': {
            'Painter': {
              'checks': ['address', 'references'],
              'checkedOn': Timestamp.fromDate(now),
            }
          },
        }));
    expect(find.text('CNIC checked in person'), findsOneWidget);
    expect(find.text('By our staff on 25 Dec 2026'), findsOneWidget);
    expect(find.text('Address checked, Two references checked on 25 Dec 2026'),
        findsOneWidget);
    expect(find.text('Approved before separate trade checks began'),
        findsOneWidget);
    expect(find.textContaining('not a guarantee'), findsOneWidget);
    expect(find.textContaining('Electrician'), findsNothing);
  });

  testWidgets('nothing is claimed for an unchecked professional',
      (tester) async {
    await show(tester, const WorkerChecks(worker: {'status': 'under_review', 'mainTrade': 'Painter'}));
    expect(find.byType(Card), findsNothing);
  });
}
