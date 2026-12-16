import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';

void main() {
  group('Admin UI enhance', () {
    test('adminDisplayName prefers name, else readable email prefix', () {
      expect(adminDisplayName(displayName: 'Anti Khan', email: 'a@b.com'),
          'Anti Khan');
      expect(adminDisplayName(email: 'madeel.khan072@gmail.com'),
          'Madeel Khan072');
      expect(adminDisplayName(), 'Admin');
    });

    testWidgets('profile header: circle avatar, name, email, role chips',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: AdminProfileHeader(
              name: 'Anti Khan',
              email: 'admin@example.com',
              role: 'superAdmin',
              modulesCount: 12,
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(CircleAvatar), findsWidgets);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('Anti Khan'), findsOneWidget);
      expect(find.text('admin@example.com'), findsOneWidget);
      // Owner role reads plain "Admin", never the raw claim value.
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('superAdmin'), findsNothing);
      expect(find.text('12 modules'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dashboard: no profile box, no needs-attention, KPIs',
        (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const data = AdminDashboardData(
        totalUsers: 128,
        customers: 90,
        workers: 38,
        pendingApprovals: 3,
        pendingPayments: 2,
        openRequests: 7,
        activeBookings: 4,
        completedJobs: 51,
        feesCollected: 16000,
        openDisputes: 1,
        openTickets: 2,
        requestsLast7Days: [('Mon', 2), ('Tue', 3)],
        requestsByCategory: [('Electrician', 9)],
        activity: [('Worker approved', 'admin@example.com')],
      );
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: AdminDashboardBody(data: data)),
      ));
      await tester.pumpAndSettle();
      // Owner: green profile box and Needs attention are off the
      // dashboard (profile stays in More; attention moved there,
      // surfaced on the dashboard only as the bell badge).
      expect(find.byType(AdminProfileHeader), findsNothing);
      expect(find.text('Needs attention'), findsNothing);
      expect(find.text('3 approvals waiting'), findsNothing);
      expect(find.text('Overview'), findsOneWidget);
      expect(
          find.text(
              'Platform figures — pull to refresh; auto-refreshes every 2 minutes'),
          findsOneWidget);
      expect(find.text('Total users'), findsOneWidget);
      expect(find.text('128'), findsOneWidget);
      await tester.scrollUntilVisible(
          find.text('Registration fees collected'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Rs. 16,000'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Recent activity'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Worker approved'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('needs-attention total and bell tap route', () {
      expect(const AdminNeedsAttention().total, 0);
      expect(const AdminNeedsAttention().tapRoute, '/admin/more');
      expect(
          const AdminNeedsAttention(disputes: 1).tapRoute, '/admin/disputes');
      expect(
          const AdminNeedsAttention(payments: 2).tapRoute, '/admin/payments');
      const many = AdminNeedsAttention(
          approvals: 3, payments: 2, disputes: 1, tickets: 2);
      expect(many.total, 8);
      expect(many.tapRoute, '/admin/more');
    });

    testWidgets('bell: realtime badge 9+, tap reports counts', (tester) async {
      AdminNeedsAttention? tapped;
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          appBar: AppBar(actions: [
            AdminNeedsAttentionBell(
              counts: Stream.value(const AdminNeedsAttention(
                  approvals: 5, payments: 4, disputes: 1, tickets: 2)),
              onTap: (c) => tapped = c,
            ),
          ]),
        ),
      ));
      await tester.pump();
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
      expect(find.text('9+'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.notifications_outlined));
      expect(tapped?.total, 12);
      expect(tester.takeException(), isNull);
    });

    testWidgets('bell: zero count shows no badge', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          appBar: AppBar(actions: [
            AdminNeedsAttentionBell(
                counts: Stream.value(const AdminNeedsAttention())),
          ]),
        ),
      ));
      await tester.pump();
      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('needs-attention section (More): chips per open queue',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AdminNeedsAttentionSection(
              counts: Stream.value(const AdminNeedsAttention(
                  approvals: 3, payments: 1, disputes: 1, tickets: 2)),
            ),
          ),
        ),
      ));
      await tester.pump();
      expect(find.text('Needs attention'), findsOneWidget);
      expect(find.text('3 approvals waiting'), findsOneWidget);
      expect(find.text('1 payments to review'), findsOneWidget);
      expect(find.text('1 open disputes'), findsOneWidget);
      expect(find.text('2 open tickets'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('needs-attention section: empty state at zero', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: AdminNeedsAttentionSection(
              counts: Stream.value(const AdminNeedsAttention())),
        ),
      ));
      await tester.pump();
      expect(find.text('Needs attention'), findsOneWidget);
      expect(find.text('Nothing needs attention right now.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('gating preserved: quick actions and modules still adminCan-gated',
        () {
      final screens =
          File('lib/features/admin/admin_screens.dart').readAsStringSync();
      for (final m in ['approvals', 'payments', 'announcements', 'support']) {
        expect(screens, contains("adminCan('$m')"), reason: m);
      }
      expect(screens, contains('AdminGate('));
      final core =
          File('lib/features/admin/admin_core.dart').readAsStringSync();
      expect(core, contains('class AdminProfileHeader'));
      expect(core, contains('LinearGradient'));
    });
  });
}
