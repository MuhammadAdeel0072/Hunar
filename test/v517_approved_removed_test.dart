import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/lifecycle.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/data/support_logic.dart';
import 'package:hunar_near_me/features/admin/admin_ops2.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/journey/journey_screens.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart';

/// v5.1.7: "jo request approve ho jaye wo dobara show nahi honi
/// chahiye" — approved/accepted/declined/resolved items disappear
/// immediately and never reappear on refresh, reopen or restart.
///
/// After demo removal there is no local queue to decide in: the
/// queues are live Firestore queries filtered to pending/open
/// statuses, so a decided item leaves the queue because its stored
/// status changed. These tests pin that lifecycle with isolated
/// fixtures through the production pure logic, assert the screens
/// show a genuine backend-unavailable error (never a sample queue)
/// when the live backend cannot be read, and keep the source
/// guards on the pending-only queries / rollback paths.
void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Admin claims are an isolated fixture; the screens themselves
/// must still report the unavailable live backend.
Widget _adminApp(Widget home) => ProviderScope(
      overrides: [
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: MaterialApp(home: home),
    );

Widget _app(Widget home) => ProviderScope(child: MaterialApp(home: home));

Future<void> _reopen(WidgetTester tester, Widget home,
    {bool admin = false}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(admin ? _adminApp(home) : _app(home));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
  });

  group('decided items leave the live queues (pure logic)', () {
    test('admin approval: approved/rejected workers leave pending queue',
        () {
      // Isolated fixtures for live worker rows.
      final rows = <Map<String, dynamic>>[
        {'id': 'w1', 'status': 'under_review', 'feeStatus': 'pending'},
        {'id': 'w2', 'status': 'under_review', 'feeStatus': 'unpaid'},
        {'id': 'w3', 'status': 'under_review', 'feeStatus': 'verified'},
      ];
      List<String> pending() => rows
          .where(workerApprovable)
          .map((r) => r['id'] as String)
          .toList();
      expect(pending(), ['w1', 'w2', 'w3']);

      // Approve w1 (fee pending: override recorded, fee not faked)
      // and reject w2, exactly as the live writes change status.
      rows[0] = {
        ...rows[0],
        ...approveWorkerFields(rows[0], approvedAt: 't1', updatedAt: 't1'),
      };
      rows[1] = {...rows[1], 'status': 'rejected'};
      expect(rows[0]['status'], 'approved');
      expect(rows[0]['feeOverride'], isTrue);
      expect(pending(), ['w3'],
          reason: 'decided applications must not reappear as pending');
      // The approved worker is discoverable as approved, not pending.
      expect(workerVisibleToCustomers({...rows[0], 'available': true}),
          isTrue);
      expect(workerApprovable(rows[0]), isFalse);
      expect(workerApprovable(rows[1]), isFalse);
    });

    test('fee review: verified payment leaves the pending queue', () {
      final payments = <Map<String, dynamic>>[
        {'id': 'p1', 'status': 'pending', 'amount': 500},
        {'id': 'p2', 'status': 'pending', 'amount': 500},
      ];
      List<String> pending() => payments
          .where((p) => paymentStatusInfo(p).kind == 'pending')
          .map((p) => p['id'] as String)
          .toList();
      expect(pending(), ['p1', 'p2']);
      payments[0] = {...payments[0], 'status': 'verified'};
      expect(paymentStatusInfo(payments[0]).label, 'Paid');
      expect(pending(), ['p2']);
      payments[1] = {...payments[1], 'status': 'rejected'};
      expect(pending(), isEmpty);
    });

    test('support ticket + report resolve transitions leave open queues',
        () {
      final tickets = <Map<String, dynamic>>[
        {'id': 't1', 'status': 'open'},
        {'id': 't2', 'status': 'open'},
      ];
      expect(ticketTransitionAllowed('open', 'resolved'), isTrue);
      expect(ticketTransitionAllowed('resolved', 'pending'), isFalse);
      tickets[0] = {...tickets[0], 'status': 'resolved'};
      expect(
          tickets
              .where((t) => ticketMatchesFilter(t, 'open'))
              .map((t) => t['id']),
          ['t2']);
      expect(
          tickets
              .where((t) => ticketMatchesFilter(t, 'resolved'))
              .map((t) => t['id']),
          ['t1']);

      final reports = <Map<String, dynamic>>[
        {'id': 'rep1', 'status': 'open'},
      ];
      reports[0] = {...reports[0], 'status': 'resolved'};
      expect(reports.where((r) => r['status'] == 'open'), isEmpty,
          reason: 'resolved reports leave the open queue for good');
    });

    test('worker incoming: decided requests are excluded, open ones stay',
        () {
      final now = DateTime(2026, 12, 15, 12);
      final requests = <Map<String, dynamic>>[
        {
          'id': 'req1',
          'status': 'open',
          'category': 'Electrician',
          'customerId': 'cust1',
          'expiresAt': now.add(const Duration(hours: 20)),
        },
        {
          'id': 'req2',
          'status': 'open',
          'category': 'Electrician',
          'customerId': 'cust2',
          'expiresAt': now.add(const Duration(hours: 20)),
        },
        {
          'id': 'req3',
          'status': 'open',
          'category': 'Electrician',
          'customerId': 'cust3',
          'expiresAt': now.subtract(const Duration(hours: 1)),
        },
      ];
      // The worker declined req1 and already bid on req2; those ids
      // persist on the worker document (declined/offered lists).
      const decided = {'req1', 'req2'};
      final incoming = requests
          .where((r) => biddingOpen(r, now) && !decided.contains(r['id']))
          .map((r) => r['id'])
          .toList();
      expect(incoming, isEmpty,
          reason: 'declined/offered/expired requests must not return');
      // A fresh open request still arrives.
      final fresh = {
        'id': 'req4',
        'status': 'open',
        'category': 'Electrician',
        'customerId': 'cust4',
        'expiresAt': now.add(const Duration(hours: 23)),
      };
      expect(biddingOpen(fresh, now), isTrue);
      expect(
          canBid(
            worker: {
              'status': 'approved',
              'mainTrade': 'Electrician',
              'categories': ['Electrician'],
            },
            request: fresh,
            workerId: 'worker1',
            now: now,
          ),
          isTrue);
    });

    test('customer offer accept removes accepted and other offers', () {
      final offers = <({String id, Map<String, dynamic> data})>[
        (id: 'req1_w1', data: {'status': 'pending', 'price': 500}),
        (id: 'req1_w2', data: {'status': 'pending', 'price': 600}),
        (id: 'req1_w3', data: {'status': 'countered', 'price': 650}),
      ];
      // After selection the others wait on standby; after acceptance
      // they are not selected. Neither is on the customer's list.
      for (final status in ['awaiting_professional', 'booked']) {
        final request = {'status': status, 'selectedOfferId': 'req1_w1'};
        expect(offers.where((o) => quoteSelectable(o.data, request)), isEmpty,
            reason: status);
      }
    });

    test('customer offer decline removes only that offer', () {
      final offers = <Map<String, dynamic>>[
        {'id': 'req1_w1', 'status': 'pending'},
        {'id': 'req1_w2', 'status': 'pending'},
        {'id': 'req1_w3', 'status': 'countered'},
      ];
      offers[0] = {...offers[0], 'status': 'declined'};
      final left = offers.where(bidActive).map((o) => o['id']).toList();
      expect(left, ['req1_w2', 'req1_w3']);
      expect(left, isNot(contains('req1_w1')));
    });
  });

  group('queues in the UI without a live backend (360x740)', () {
    testWidgets(
        'admin approvals: backend unavailable, no sample queue, '
        'still gone on reopen', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_adminApp(const AdminApprovalsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(find.text('Approve anyway'), findsNothing);
      await _reopen(tester, const AdminApprovalsScreen(), admin: true);
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('fee payments: backend unavailable, no sample queue',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_adminApp(const AdminPaymentsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.textContaining('EP-88231'), findsNothing);
      expect(find.text('Verify'), findsNothing);
      await _reopen(tester, const AdminPaymentsScreen(), admin: true);
      expect(find.textContaining('EP-88231'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('support: backend unavailable, no sample tickets',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_adminApp(const AdminSupportScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Worker arrived late'), findsNothing);
      expect(find.text('Resolve'), findsNothing);
      await _reopen(tester, const AdminSupportScreen(), admin: true);
      expect(find.text('Worker arrived late'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reports: backend unavailable, no sample reports',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_adminApp(const AdminReportsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Resolve'), findsNothing);
      await _reopen(tester, const AdminReportsScreen(), admin: true);
      expect(find.text('Resolve'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('worker requests signed out: sign-in state, no samples',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_app(const WorkerRequestsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Sign in as a worker'), findsWidgets);
      expect(find.text('View demo requests'), findsNothing);
      expect(find.textContaining('Ceiling fan repair'), findsNothing);
      expect(find.text('Decline'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'customer offers without backend: genuine error, '
        'no sample offers on reopen', (tester) async {
      _phoneSize(tester);
      await tester
          .pumpWidget(_app(const OffersScreen(requestId: 'req_fixture_1')));
      await tester.pumpAndSettle();
      expect(find.text('Offers could not be loaded'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Ahmed Raza'), findsNothing);
      expect(find.text('Decline offer'), findsNothing);
      await _reopen(tester, const OffersScreen(requestId: 'req_fixture_1'));
      expect(find.text('Offers could not be loaded'), findsOneWidget);
      expect(find.text('Ahmed Raza'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('real-data queues are pending-only (source guards)', () {
    String read(String path) => File(path).readAsStringSync();

    test('admin queues show pending statuses only by default', () {
      final screens = read('lib/features/admin/admin_screens.dart');
      expect(screens, contains(".where('status', isEqualTo: 'under_review')"));
      expect(screens, contains(".where('status', isEqualTo: 'pending')"));
      expect(screens, contains(".where('status', isEqualTo: 'open')"));
      final ops2 = read('lib/features/admin/admin_ops2.dart');
      // Reports and disputes load all statuses and filter on screen, so
      // staff can also open decided ones; both start on Open.
      expect("String _filter = 'open';".allMatches(ops2).length, 2);
      expect(ops2,
          contains("if (_filter != 'all' && m['status'] != _filter)"));
      expect(ops2,
          contains("_filter == 'all' || d.data()['status'] == _filter"));
    });

    test('customer offers filter pending/countered and booked request', () {
      final journey = read('lib/features/journey/journey_screens.dart');
      expect(journey, contains('quoteSelectable(d.data(), request)'));
      expect(journey, contains("{'open', 'offered', 'action_needed'}"));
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

    test('no demo queue source remains in lib', () {
      for (final path in [
        'lib/core/demo/demo_store.dart',
        'lib/features/admin/admin_demo.dart',
      ]) {
        expect(File(path).existsSync(), isFalse, reason: path);
      }
      final lib = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .map((f) => f.readAsStringSync())
          .join('\n');
      expect(lib, isNot(contains('DemoStore')));
      expect(lib, isNot(contains('demoPendingWorkers')));
      expect(lib, isNot(contains('AdminDashboardData.demo')));
    });
  });
}
