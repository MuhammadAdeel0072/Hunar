import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/demo/demo_store.dart';
import 'package:hunar_near_me/features/admin/admin_demo.dart';
import 'package:hunar_near_me/features/admin/admin_ops2.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart';

/// v5.1.7: "jo request approve ho jaye wo dobara show nahi honi
/// chahiye" — approved/accepted/declined/resolved items disappear
/// immediately and never reappear on refresh, reopen or restart.
void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home) => ProviderScope(child: MaterialApp(home: home));

Future<void> _reopen(WidgetTester tester, Widget home) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(_app(home));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await DemoStore.instance.resetForTest();
  });

  group('persisted demo queue decisions (store level)', () {
    test('admin approval decision filtered, survives store reload', () async {
      expect(demoPendingWorkers().map((r) => r['id']),
          containsAll(['demo-w1', 'demo-w2', 'demo-w3']));
      DemoStore.instance
          .decideQueueItem(adminQueueApprovals, 'demo-w1', 'approved');
      DemoStore.instance
          .decideQueueItem(adminQueueApprovals, 'demo-w2', 'rejected');
      expect(demoPendingWorkers().map((r) => r['id']), ['demo-w3']);
      // Approved worker moves to All workers as approved, not pending.
      final all = demoAllWorkers();
      expect(all.firstWhere((r) => r['id'] == 'demo-w1')['status'], 'approved');
      await pumpEventQueue();
      await DemoStore.instance.reloadForTest();
      expect(demoPendingWorkers().map((r) => r['id']), ['demo-w3'],
          reason: 'decided demo approvals must not resurrect on restart');
      expect(AdminDashboardData.demoLive.pendingApprovals, 1);
    });

    test('fee review decision removed and survives reload', () async {
      DemoStore.instance
          .decideQueueItem(adminQueuePayments, 'demo-p1', 'verified');
      expect(demoPendingPayments().map((r) => r['id']), ['demo-p2']);
      await pumpEventQueue();
      await DemoStore.instance.reloadForTest();
      expect(demoPendingPayments().map((r) => r['id']), ['demo-p2']);
      expect(AdminDashboardData.demoLive.pendingPayments, 1);
    });

    test('support ticket + report resolve decisions filtered', () async {
      DemoStore.instance
          .decideQueueItem(adminQueueTickets, 'demo-t1', 'resolved');
      DemoStore.instance
          .decideQueueItem(adminQueueReports, 'demo-rep1', 'resolved');
      expect(demoTickets().map((r) => r['id']), ['demo-t2']);
      expect(demoReports(), isEmpty);
      await pumpEventQueue();
      await DemoStore.instance.reloadForTest();
      expect(demoTickets().map((r) => r['id']), ['demo-t2']);
      expect(demoReports(), isEmpty);
    });

    test('worker request accept and decline both leave the queue', () async {
      final pending = DemoStore.instance.workerRequests();
      expect(pending.map((r) => r.id),
          containsAll(['demo_request_1', 'demo_request_2']));
      final booking = DemoStore.instance.acceptWorkerRequest(pending.first);
      expect(booking.id, 'demo_booking_worker_demo_request_1');
      DemoStore.instance.declineWorkerRequest('demo_request_2');
      expect(DemoStore.instance.workerRequests(), isEmpty);
      await pumpEventQueue();
      await DemoStore.instance.reloadForTest();
      expect(DemoStore.instance.workerRequests(), isEmpty,
          reason: 'accepted/declined worker requests must not return');
    });

    test('customer offer accept removes accepted and other offers', () async {
      final pending = DemoStore.instance.pendingOffers();
      expect(pending, hasLength(3));
      DemoStore.instance.acceptOffer(pending.first);
      expect(DemoStore.instance.pendingOffers(), isEmpty,
          reason: 'accepted offer and the rest leave the pending list');
      await pumpEventQueue();
      await DemoStore.instance.reloadForTest();
      expect(DemoStore.instance.pendingOffers(), isEmpty);
    });

    test('customer offer decline removes only that offer, persisted', () async {
      final pending = DemoStore.instance.pendingOffers();
      DemoStore.instance.declineOffer(pending.first);
      final left = DemoStore.instance.pendingOffers();
      expect(left, hasLength(2));
      expect(left.map((o) => o.id), isNot(contains(pending.first.id)));
      await pumpEventQueue();
      await DemoStore.instance.reloadForTest();
      expect(DemoStore.instance.pendingOffers(), hasLength(2));
    });
  });

  group('queues in the UI (demo mode, 360x740)', () {
    testWidgets('admin approve disappears and stays gone on reopen',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const AdminApprovalsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Bilal Hussain'), findsOneWidget);
      // Fee pending: "Approve anyway" + confirmation (v5.1.10).
      await tester.scrollUntilVisible(find.text('Approve anyway').first, 120,
          scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.text('Approve anyway').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve anyway').first);
      await tester.pumpAndSettle();
      // Scope to the confirmation dialog: the underlying list also
      // has 'Approve anyway' FilledButtons, so an unscoped finder
      // is ambiguous.
      await tester.tap(find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Approve anyway')));
      await tester.pumpAndSettle();
      expect(find.text('Bilal Hussain'), findsNothing);
      await _reopen(tester, const AdminApprovalsScreen());
      expect(find.text('Bilal Hussain'), findsNothing,
          reason: 'approved demo application must not reappear');
      expect(find.text('Ahmed Raza'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fee verify disappears and stays gone on reopen',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const AdminPaymentsScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('EP-88231'), findsWidgets);
      await tester.scrollUntilVisible(find.text('Verify').first, 120,
          scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(find.text('Verify').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Verify').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('EP-88231'), findsNothing);
      await _reopen(tester, const AdminPaymentsScreen());
      expect(find.textContaining('EP-88231'), findsNothing);
      expect(find.textContaining('JC-44190'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('support resolve disappears and stays gone on reopen',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const AdminSupportScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Worker arrived late'), findsOneWidget);
      await tester.tap(find.text('Resolve').first);
      await tester.pumpAndSettle();
      expect(find.text('Worker arrived late'), findsNothing);
      await _reopen(tester, const AdminSupportScreen());
      expect(find.text('Worker arrived late'), findsNothing);
      expect(find.text('Payment not verified'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('report resolve empties the queue with empty state',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const AdminReportsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Resolve'), findsOneWidget);
      await tester.tap(find.text('Resolve'));
      await tester.pumpAndSettle();
      expect(find.text('Resolve'), findsNothing);
      expect(find.text('No open reports.'), findsOneWidget);
      await _reopen(tester, const AdminReportsScreen());
      expect(find.text('Resolve'), findsNothing);
      expect(find.text('No open reports.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('worker decline removes the incoming demo request',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const WorkerRequestsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View demo requests'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ceiling fan repair'), findsOneWidget);
      await tester.tap(find.text('Decline').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Ceiling fan repair'), findsNothing);
      expect(find.textContaining('Bathroom leakage'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('customer decline removes the demo offer for good',
        (tester) async {
      _phoneSize(tester);
      await tester
          .pumpWidget(_app(const OffersScreen(requestId: 'demo_request_1')));
      await tester.pumpAndSettle();
      // Cheapest offer first: Ahmed Raza.
      expect(find.text('Ahmed Raza'), findsOneWidget);
      await tester.tap(find.text('Decline offer').first);
      await tester.pumpAndSettle();
      expect(find.text('Ahmed Raza'), findsNothing);
      await _reopen(tester, const OffersScreen(requestId: 'demo_request_1'));
      expect(find.text('Ahmed Raza'), findsNothing,
          reason: 'declined demo offer must not reappear');
      expect(find.text('Bilal Hussain'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('real-data queues are pending-only (source guards)', () {
    String read(String path) => File(path).readAsStringSync();

    test('admin queues query/filter pending statuses only', () {
      final screens = read('lib/features/admin/admin_screens.dart');
      expect(screens, contains(".where('status', isEqualTo: 'under_review')"));
      expect(screens, contains(".where('status', isEqualTo: 'pending')"));
      expect(screens, contains(".where('status', isEqualTo: 'open')"));
      final ops2 = read('lib/features/admin/admin_ops2.dart');
      expect(ops2, contains(".where('status', isEqualTo: 'open')"),
          reason: 'reports must query open reports only');
    });

    test('customer offers filter pending/countered and booked request', () {
      final journey = read('lib/features/journey/journey_screens.dart');
      expect(journey, contains("{'pending', 'countered'}"));
      expect(journey, contains("'booked', 'cancelled', 'completed'"));
    });

    test('worker incoming filters decided requests', () {
      final worker = read('lib/features/worker/worker_screens.dart');
      expect(worker, contains('declinedRequestIds'));
      expect(worker, contains('offeredRequestIds'));
      expect(worker, contains('biddingOpen(')); // Phase 5: open + unexpired
    });

    test('optimistic removal rolls back on backend failure', () {
      final screens = read('lib/features/admin/admin_screens.dart');
      expect(screens, contains('_hidden.remove'));
      final worker = read('lib/features/worker/worker_screens.dart');
      expect(worker, contains('_hidden.remove(request.id)'));
      final journey = read('lib/features/journey/journey_screens.dart');
      expect(journey, contains('_accepted = false'));
    });
  });
}
