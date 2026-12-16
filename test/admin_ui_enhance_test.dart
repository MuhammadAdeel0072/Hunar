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

    testWidgets('dashboard opens premium: header, attention, KPIs',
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
      expect(find.byType(AdminProfileHeader), findsOneWidget);
      expect(find.text('Needs attention'), findsOneWidget);
      expect(find.text('3 approvals waiting'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Live platform figures'), findsOneWidget);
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
