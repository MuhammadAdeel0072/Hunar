import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hunar_near_me/features/admin/admin_auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AdminSession.signOutReset();
    AdminSession.locked = false;
  });

  testWidgets('golden: admin dashboard demo at 360x740', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: AdminDashboardScreen())));
    await tester.pumpAndSettle();
    await expectLater(find.byType(AdminDashboardScreen),
        matchesGoldenFile('goldens/v512_admin_dashboard_360.png'));
  });

  testWidgets('golden: admin login at 360x740', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: AdminLoginScreen())));
    await tester.pumpAndSettle();
    await expectLater(find.byType(AdminLoginScreen),
        matchesGoldenFile('goldens/v512_admin_login_360.png'));
  });

  testWidgets('golden: admin approvals demo at 360x740', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: AdminApprovalsScreen())));
    await tester.pumpAndSettle();
    await expectLater(find.byType(AdminApprovalsScreen),
        matchesGoldenFile('goldens/v512_admin_approvals_360.png'));
  });
}
