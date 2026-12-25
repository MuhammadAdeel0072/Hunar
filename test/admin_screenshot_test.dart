import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/features/admin/admin_auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Admin claims are an isolated fixture; with no Firebase the
/// screens must show the genuine backend-unavailable state, never
/// sample dashboard/queue data.
Widget _adminApp(Widget home) => ProviderScope(
      overrides: [
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: MaterialApp(home: home),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
  });

  testWidgets('golden: admin dashboard backend unavailable at 360x740',
      (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(_adminApp(const AdminDashboardScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Admin backend not configured'), findsOneWidget);
    expect(find.text('Total users'), findsNothing);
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

  testWidgets('golden: admin approvals backend unavailable at 360x740',
      (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(_adminApp(const AdminApprovalsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Admin backend not configured'), findsOneWidget);
    expect(find.text('Approve anyway'), findsNothing);
    await expectLater(find.byType(AdminApprovalsScreen),
        matchesGoldenFile('goldens/v512_admin_approvals_360.png'));
  });
}
