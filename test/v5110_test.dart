import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/app_config.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/profile/profile_screen.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('v5.1.10 fee status display', () {
    test('paid, pending, unpaid, rejected and waived labels', () {
      expect(feeStatusInfo({'feeStatus': 'verified'}).label, 'Paid');
      expect(feeStatusInfo({'feeStatus': 'pending'}).label, 'Pending');
      expect(feeStatusInfo({'feeStatus': 'unpaid'}).label, 'Unpaid');
      expect(feeStatusInfo(const {}).label, 'Unpaid');
      expect(
          feeStatusInfo({'feeStatus': 'rejected'}).label, 'Payment rejected');
      expect(feeStatusInfo({'feeStatus': 'unpaid', 'feeRequired': false}).label,
          'Fee waived');
    });

    test('amount, method, reference and date come from the payment', () {
      final fee = feeStatusInfo(
        {'feeStatus': 'pending'},
        payment: {
          'status': 'pending',
          'amount': 500,
          'method': 'EasyPaisa',
          'reference': 'EP-1',
          'createdAt': DateTime(2026, 12, 14),
        },
      );
      expect(fee.amount, 500);
      expect(fee.method, 'EasyPaisa');
      expect(fee.reference, 'EP-1');
      expect(fee.date, DateTime(2026, 12, 14));
      expect(fee.simulated, isFalse);
    });

    test('simulated payments are labelled simulated', () {
      expect(
          feeStatusInfo({'feeStatus': 'pending'},
              payment: {'status': 'pending', 'simulated': true}).simulated,
          isTrue);
      expect(
          paymentStatusInfo({'status': 'pending', 'method': 'Demo transfer'})
              .simulated,
          isTrue);
    });

    test('a verified payment settles a stale worker row', () {
      expect(
          feeStatusInfo({'feeStatus': 'pending'},
              payment: {'status': 'verified'}).label,
          'Paid');
    });
  });

  group('v5.1.10 approve anyway (payment never blocks approval)', () {
    test('unpaid and pending workers are approvable, with override', () {
      for (final fee in ['unpaid', 'pending', 'rejected']) {
        final w = {'status': 'under_review', 'feeStatus': fee};
        expect(workerApprovable(w), isTrue, reason: fee);
        expect(approvalNeedsFeeOverride(w), isTrue, reason: fee);
      }
      final paid = {'status': 'under_review', 'feeStatus': 'verified'};
      expect(workerApprovable(paid), isTrue);
      expect(approvalNeedsFeeOverride(paid), isFalse);
      final waived = {'status': 'pending', 'feeRequired': false};
      expect(workerApprovable(waived), isTrue);
      expect(approvalNeedsFeeOverride(waived), isFalse);
      // Not awaiting review: still not approvable.
      expect(workerApprovable({'status': 'draft', 'feeStatus': 'unpaid'}),
          isFalse);
      expect(workerApprovable({'status': 'approved'}), isFalse);
    });

    test('approval fields record the override, never fake a paid fee', () {
      final fields = approveWorkerFields(
        {'status': 'under_review', 'feeStatus': 'unpaid'},
        approvedAt: 't1',
        updatedAt: 't2',
        approvedBy: 'admin-uid',
      );
      expect(fields['status'], 'approved');
      expect(fields['feeOverride'], isTrue);
      expect(fields['feeStatusAtApproval'], 'unpaid');
      expect(fields['approvedBy'], 'admin-uid');
      expect(fields.containsKey('feeStatus'), isFalse);

      final paidFields = approveWorkerFields(
        {'status': 'under_review', 'feeStatus': 'verified'},
        approvedAt: 't1',
        updatedAt: 't2',
      );
      expect(paidFields['feeOverride'], isFalse);
      expect(paidFields['feeStatusAtApproval'], 'verified');
    });
  });

  group('v5.1.10 profile role label', () {
    test('admin-claim account reads Admin, not customer', () {
      expect(
          profileRoleLabel(
            roles: ['customer'],
            mode: 'customer',
            isPrivilegedAccount: true,
            privilegedLabel: 'Admin',
          ),
          'Admin');
      expect(adminRoleLabel('superAdmin'), 'Admin');
    });

    test('worker mode and worker-only accounts read Worker', () {
      expect(profileRoleLabel(roles: ['customer', 'worker'], mode: 'worker'),
          'Worker');
      expect(profileRoleLabel(roles: ['worker'], mode: 'customer'), 'Worker');
      expect(profileRoleLabel(roles: ['worker']), 'Worker');
    });

    test('customer mode and customer accounts read Customer', () {
      expect(profileRoleLabel(roles: ['customer', 'worker'], mode: 'customer'),
          'Customer');
      expect(profileRoleLabel(roles: ['customer']), 'Customer');
      expect(profileRoleLabel(roles: const []), 'Customer');
    });

    test('no privileged label leaks without the private build label', () {
      // Public build passes privilegedLabel: null, so the public
      // role is shown and no admin wording is compiled in.
      expect(
          profileRoleLabel(
              roles: ['customer'], mode: 'customer', isPrivilegedAccount: true),
          'Customer');
    });

    testWidgets('role chip renders the derived label at 360px', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(const MaterialApp(
          home:
              Scaffold(body: Center(child: ProfileRoleChip(label: 'Admin')))));
      expect(find.text('Admin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('v5.1.10 admin fee visibility at 360px', () {
    setUp(() {
      AdminSession.signOutReset();
      AdminSession.markUnlocked();
    });

    Widget adminApp(Widget home) => ProviderScope(
          overrides: [
            adminClaimsProvider
                .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
          ],
          child: MaterialApp(home: home),
        );

    testWidgets(
        'fee line shows pending/unpaid/paid state and simulated label',
        (tester) async {
      _phoneSize(tester);
      // Isolated fixtures for live worker/payment rows: the fee
      // state must always be visible to the admin, and a payment
      // the server flags simulated is labelled as such.
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
          body: Column(children: [
            AdminFeeStatusLine(
              worker: {'status': 'under_review', 'feeStatus': 'pending'},
              payment: {
                'status': 'pending',
                'amount': 500,
                'method': 'EasyPaisa',
                'reference': 'EP-88231',
                'simulated': true,
              },
            ),
            AdminFeeStatusLine(
              worker: {'status': 'under_review', 'feeStatus': 'unpaid'},
            ),
            AdminFeeStatusLine(
              worker: {'status': 'under_review', 'feeStatus': 'verified'},
            ),
          ]),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Registration fee:'), findsNWidgets(3));
      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Unpaid'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.textContaining('Simulated payment'), findsOneWidget);
      expect(find.textContaining('EP-88231'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'approvals without backend: unavailable error, '
        'no sample queue or Approve anyway', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(adminApp(const AdminApprovalsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Registration fee:'), findsNothing);
      expect(find.text('Approve anyway'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'payments without backend: unavailable error, '
        'no sample queue', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(adminApp(const AdminPaymentsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Registration fee:'), findsNothing);
      expect(find.textContaining('Simulated'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  test('version is 5.1.11', () {
    expect(AppConfig.appVersion, '5.1.11');
    expect(AppConfig.versionLabel, 'Version 5.1.11');
  });
}
