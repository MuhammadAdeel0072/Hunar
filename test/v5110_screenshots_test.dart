import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/theme/app_colors.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/profile/profile_screen.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
  });

  // Golden render of the profile role chip (the live Profile screen
  // needs a signed-in Firebase account, so the chip is rendered in a
  // profile-header composition and labelled as a golden render).
  testWidgets('v5.1.10 screenshots 360x740 admin profile role chip',
      (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(20)),
            child: const Column(children: [
              CircleAvatar(radius: 38, child: Icon(Icons.person, size: 40)),
              SizedBox(height: 10),
              Text('Muhammad Yasir',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700)),
              SizedBox(height: 8),
              ProfileRoleChip(label: 'Admin'),
            ]),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Admin'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(Scaffold),
        matchesGoldenFile('goldens/v5110_admin_profile_chip_360.png'));
  });

  testWidgets(
      'v5.1.10 screenshots 360x740 admin approvals backend unavailable',
      (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: const MaterialApp(home: AdminApprovalsScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Admin backend not configured'), findsOneWidget);
    expect(find.text('Registration fee:'), findsNothing);
    expect(find.text('Approve anyway'), findsNothing);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(AdminApprovalsScreen),
        matchesGoldenFile('goldens/v5110_admin_approvals_fee_360.png'));
  });

  testWidgets(
      'v5.1.10 screenshots 360x740 admin fee review backend unavailable',
      (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: const MaterialApp(home: AdminPaymentsScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Admin backend not configured'), findsOneWidget);
    expect(find.text('Registration fee:'), findsNothing);
    expect(find.text('Pending'), findsNothing);
    expect(tester.takeException(), isNull);
    await expectLater(find.byType(AdminPaymentsScreen),
        matchesGoldenFile('goldens/v5110_admin_fee_review_360.png'));
  });
}
