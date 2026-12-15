import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:hunar_near_me/core/build_flags.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/router/app_router.dart';
import 'package:hunar_near_me/features/admin/admin_auth_screens.dart';
import 'package:hunar_near_me/features/admin/admin_core.dart';
import 'package:hunar_near_me/features/admin/admin_ops.dart';
import 'package:hunar_near_me/features/admin/admin_ops2.dart';
import 'package:hunar_near_me/features/admin/admin_people.dart';
import 'package:hunar_near_me/features/admin/admin_screens.dart';
import 'package:hunar_near_me/features/auth/auth_screens.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Admin modules require real admin claims. The claims are an
/// isolated fixture; with no Firebase the screens themselves must
/// still show the genuine backend-unavailable error state rather
/// than sample data.
Widget _adminApp(Widget home) => ProviderScope(
      overrides: [
        adminClaimsProvider
            .overrideWith((ref) async => {'adminRole': 'superAdmin'}),
      ],
      child: MaterialApp(home: home),
    );

List<String> _paths(List<RouteBase> routes) =>
    routes.whereType<GoRoute>().map((r) => r.path).toList();

class _FakeGateway implements AdminAuthGateway {
  _FakeGateway({
    this.claims,
    this.totpEnrolled = true,
    this.claimError,
  });

  Map<String, dynamic>? claims;
  final bool totpEnrolled;
  final AdminCallException? claimError;
  final List<String> calls = [];

  @override
  Future<Map<String, dynamic>?> signIn(String email, String password) async =>
      claims;

  @override
  Future<Map<String, dynamic>?> createOrSignIn(
          String email, String password) async =>
      claims;

  @override
  Future<Map<String, dynamic>?> refreshClaims() async => claims;

  @override
  Future<Map<String, dynamic>> call(
      String name, Map<String, dynamic> data) async {
    calls.add(name);
    switch (name) {
      case 'adminTotpStatus':
        return {'enrolled': totpEnrolled, 'backupCodesRemaining': 7};
      case 'adminTotpVerify':
        return data['code'] == '123456'
            ? {
                'ok': true,
                'stepUpToken': 'test-token',
                'expiresAt': DateTime.now()
                    .add(const Duration(minutes: 10))
                    .toIso8601String(),
              }
            : {'ok': false};
      case 'adminTotpEnrollStart':
        return {
          'secret': 'JBSWY3DPEHPK3PXP',
          'otpauthUri': 'otpauth://totp/Hunar:admin@example.com',
        };
      case 'adminTotpEnrollConfirm':
        return data['code'] == '123456'
            ? {
                'ok': true,
                'backupCodes': ['AAAA-1111', 'BBBB-2222'],
              }
            : {'ok': false};
      case 'claimSuperAdmin':
        if (claimError != null) throw claimError!;
        claims = {'adminRole': 'superAdmin', 'adminModules': <String>[]};
        return {'ok': true};
      default:
        return {'ok': true};
    }
  }
}

Widget _loginApp(_FakeGateway gateway) {
  final router = GoRouter(initialLocation: '/admin-login', routes: [
    GoRoute(
        path: '/admin-login',
        builder: (_, __) => AdminLoginScreen(gateway: gateway)),
    GoRoute(
        path: '/admin-setup',
        builder: (_, __) => const Scaffold(body: Text('setup stub'))),
    GoRoute(
        path: '/admin-totp-enroll',
        builder: (_, __) => const Scaffold(body: Text('enroll stub'))),
    GoRoute(
        path: '/admin',
        builder: (_, __) => const Scaffold(body: Text('dashboard stub'))),
    GoRoute(path: '/', builder: (_, __) => const Scaffold(body: Text('home'))),
  ]);
  return ProviderScope(child: MaterialApp.router(routerConfig: router));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AdminSession.signOutReset();
    AdminSession.markUnlocked();
  });

  group('build split (public has no admin)', () {
    test('default flags include accessible admin login', () {
      expect(kAdminBuild, isTrue);
      expect(kShowGallery, isFalse);
      expect(appLabel, 'Hunar Near Me');
    });

    test('public route table has no /admin or gallery routes', () {
      final paths = _paths(buildAppRoutes(adminBuild: false));
      expect(paths.where((p) => p.startsWith('/admin')), isEmpty);
      expect(paths, isNot(contains('/gallery')));
      expect(paths.where((p) => p.startsWith('/screen/')), isEmpty);
      expect(paths, contains('/home'));
      expect(paths, contains('/help'));
    });

    test('admin route table has the full dashboard', () {
      final paths = _paths(buildAppRoutes(adminBuild: true));
      for (final p in [
        '/admin-login',
        '/admin-setup',
        '/admin-totp',
        '/admin-totp-enroll',
        '/admin',
        '/admin/approvals',
        '/admin/payments',
        '/admin/support',
        '/admin/more',
        '/admin/users',
        '/admin/workers',
        '/admin/requests',
        '/admin/bookings',
        '/admin/categories',
        '/admin/locations',
        '/admin/announcements',
        '/admin/analytics',
        '/admin/reviews',
        '/admin/reports',
        '/admin/chats',
        '/admin/accounts',
        '/admin/settings',
        '/admin/system',
        '/admin/audit',
      ]) {
        expect(paths, contains(p), reason: 'missing $p');
      }
      // Gallery stays out of the admin release build too.
      expect(paths, isNot(contains('/gallery')));
    });

    test('prototype gallery is removed even with SHOW_GALLERY', () {
      // ignore: deprecated_member_use
      final paths = _paths(buildAppRoutes(adminBuild: true, showGallery: true));
      expect(paths, isNot(contains('/gallery')));
      expect(paths, isNot(contains('/screen/:id')));
      expect(paths.where((p) => p.startsWith('/screen/')), isEmpty);
    });

    test('redirects: public /admin and gallery go home', () {
      expect(
          appRedirect(
              path: '/admin',
              signedIn: true,
              firebaseReady: true,
              adminBuild: false),
          '/');
      expect(
          appRedirect(
              path: '/admin-login',
              signedIn: false,
              firebaseReady: true,
              adminBuild: false),
          '/');
      expect(
          appRedirect(
              path: '/gallery',
              signedIn: true,
              firebaseReady: true,
              adminBuild: true),
          '/');
      expect(
          appRedirect(
              path: '/screen/122',
              signedIn: true,
              firebaseReady: true,
              adminBuild: true),
          '/');
    });

    test('redirects: admin build sends signed-out dashboard to login', () {
      expect(
          appRedirect(
              path: '/admin',
              signedIn: false,
              firebaseReady: true,
              adminBuild: true),
          '/admin-login');
      expect(
          appRedirect(
              path: '/admin-login',
              signedIn: false,
              firebaseReady: true,
              adminBuild: true),
          isNull);
      expect(
          appRedirect(
              path: '/admin-setup',
              signedIn: false,
              firebaseReady: true,
              adminBuild: true),
          isNull);
      expect(
          appRedirect(
              path: '/home',
              signedIn: false,
              firebaseReady: true,
              adminBuild: false),
          '/login');
    });
  });

  group('admin gate logic', () {
    test('access matrix', () {
      expect(adminAccessAllowed(null, 'dashboard', false), isFalse);
      expect(adminAccessAllowed({}, 'dashboard', false), isFalse);
      expect(
          adminAccessAllowed({
            'adminRole': 'support',
            'adminModules': ['support']
          }, 'support', false),
          isTrue);
      expect(
          adminAccessAllowed({
            'adminRole': 'support',
            'adminModules': ['support']
          }, 'payments', false),
          isFalse);
      expect(
          adminAccessAllowed({
            'adminRole': 'support',
            'adminModules': ['settings']
          }, 'settings', true),
          isFalse);
      expect(adminAccessAllowed({'adminRole': 'superAdmin'}, 'settings', true),
          isTrue);
    });

    test('step-up token attaches to callable payloads only when held', () {
      expect(AdminSession.withStepUp({'a': 1}), {'a': 1});
      AdminSession.storeStepUp(
          'tok', DateTime.now().add(const Duration(minutes: 5)));
      expect(AdminSession.hasStepUp, isTrue);
      expect(AdminSession.withStepUp({'a': 1})['stepUpToken'], 'tok');
      AdminSession.lock();
      expect(AdminSession.hasStepUp, isFalse);
    });

    test('plain callable errors are English with a Code line', () {
      expect(plainCallableError('resource-exhausted', null),
          contains('Too many attempts'));
      expect(plainCallableError('permission-denied', null),
          contains('not allowed'));
      expect(plainCallableError('weird-code', null), isNot(contains('weird')));
    });

    testWidgets('gate denies an account without admin role', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          adminClaimsProvider.overrideWith((ref) async => <String, dynamic>{}),
        ],
        child: MaterialApp(
          home: AdminGate(
              module: 'dashboard',
              builder: (_) => const Scaffold(body: Text('secret'))),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('secret'), findsNothing);
      expect(find.textContaining('does not have Admin access'), findsOneWidget);
    });

    testWidgets('gate opens for SuperAdmin', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          adminClaimsProvider
              .overrideWith((ref) async => {'adminRole': 'superAdmin'}),
        ],
        child: MaterialApp(
          home: AdminGate(
              module: 'settings',
              superAdminOnly: true,
              builder: (_) => const Scaffold(body: Text('secret'))),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.text('secret'), findsOneWidget);
    });
  });

  group('admin auth screens', () {
    testWidgets('login renders; no claim shows denial + owner setup',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_loginApp(_FakeGateway(claims: {})));
      await tester.pumpAndSettle();
      expect(find.text('Admin login'), findsWidgets);
      await tester.enterText(
          find.byType(TextFormField).at(0), 'owner@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Admin login'));
      await tester.pumpAndSettle();
      expect(find.text('No Admin access'), findsOneWidget);
      expect(find.text('Run Owner setup'), findsOneWidget);
      expect(find.text('dashboard stub'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('claim + TOTP: code step, wrong code, then dashboard',
        (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(
          claims: {'adminRole': 'superAdmin', 'adminModules': <String>[]});
      await tester.pumpWidget(_loginApp(gateway));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byType(TextFormField).at(0), 'owner@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Admin login'));
      await tester.pumpAndSettle();
      expect(find.text('Authenticator code'), findsOneWidget);
      expect(find.textContaining('Backup codes remaining: 7'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '000000');
      await tester
          .tap(find.widgetWithText(FilledButton, 'Verify and open dashboard'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Incorrect code'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, '123456');
      await tester
          .tap(find.widgetWithText(FilledButton, 'Verify and open dashboard'));
      await tester.pumpAndSettle();
      expect(find.text('dashboard stub'), findsOneWidget);
      expect(AdminSession.hasStepUp, isTrue);
      expect(AdminSession.locked, isFalse);
    });

    testWidgets('claim without TOTP goes to enrollment', (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(
          claims: {'adminRole': 'superAdmin'}, totpEnrolled: false);
      await tester.pumpWidget(_loginApp(gateway));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byType(TextFormField).at(0), 'owner@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Admin login'));
      await tester.pumpAndSettle();
      expect(find.text('enroll stub'), findsOneWidget);
    });

    testWidgets('owner setup: wrong code is a plain error, no code shown',
        (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(
          claims: {},
          claimError:
              AdminCallException('permission-denied', 'server says no'));
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(home: OwnerSetupScreen(gateway: gateway))));
      await tester.pumpAndSettle();
      expect(find.textContaining('one-time'), findsWidgets);
      await tester.enterText(
          find.byType(TextFormField).at(0), 'owner@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.enterText(find.byType(TextFormField).at(2), 'password123');
      await tester.enterText(find.byType(TextFormField).at(3), 'wrong-code');
      await tester
          .ensureVisible(find.widgetWithText(FilledButton, 'Claim SuperAdmin'));
      await tester.tap(find.widgetWithText(FilledButton, 'Claim SuperAdmin'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Wrong setup code'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'TOTP enroll without backend: unavailable error, '
        'no setup key is invented', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: TotpEnrollScreen())));
      await tester.pumpAndSettle();
      expect(find.text('Authenticator setup unavailable'), findsOneWidget);
      expect(
          find.textContaining('Admin backend is not configured'),
          findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Set up your authenticator'), findsNothing);
      expect(find.textContaining('DEMO'), findsNothing);
      expect(find.text('Demo'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'TOTP enroll with a live gateway: issued key, confirm, '
        'backup codes', (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(claims: {'adminRole': 'superAdmin'});
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(home: TotpEnrollScreen(gateway: gateway))));
      await tester.pumpAndSettle();
      expect(find.text('Set up your authenticator'), findsOneWidget);
      expect(find.textContaining('JBSW Y3DP'), findsOneWidget);
      expect(gateway.calls, contains('adminTotpEnrollStart'));
      // Wrong code first: plain error, still on enrollment.
      await tester.enterText(find.byType(TextField).first, '000000');
      await tester.ensureVisible(find.text('Confirm authenticator'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm authenticator'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Incorrect code'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '123456');
      await tester.ensureVisible(find.text('Confirm authenticator'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm authenticator'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Save your backup codes'), findsOneWidget);
      expect(find.text('AAAA-1111'), findsOneWidget);
      expect(find.text('BBBB-2222'), findsOneWidget);
      expect(AdminSession.totpEnrolled, isTrue);
      // Dispose so the next-code countdown timer is cancelled.
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });

    testWidgets('Welcome has accessible Admin entry', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: WelcomeScreen())));
      await tester.pumpAndSettle();
      expect(find.text('Admin login'), findsOneWidget);
    });
  });

  group('dashboard + modules at 360x740 (live data only)', () {
    // Isolated fixture standing in for one live Firestore aggregate;
    // production has no sample dashboard instance.
    const fixture = AdminDashboardData(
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
      requestsLast7Days: [
        ('Mon', 2),
        ('Tue', 3),
        ('Wed', 1),
        ('Thu', 4),
        ('Fri', 5),
        ('Sat', 2),
        ('Sun', 3),
      ],
      requestsByCategory: [('Electrician', 9), ('Plumber', 6)],
      activity: [('Worker approved', 'admin@example.com')],
    );

    testWidgets('dashboard KPIs, charts, fees render, no overflow',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: AdminDashboardBody(data: fixture)),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Total users'), findsOneWidget);
      expect(find.text('128'), findsOneWidget);
      expect(find.text('Pending approvals'), findsOneWidget);
      expect(find.text('Demo'), findsNothing);
      await tester.scrollUntilVisible(
          find.text('Registration fees collected'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Rs. 16,000'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Requests — last 7 days'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Requests by category'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Recent activity'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('Worker approved'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty live backend: real zeros and empty states',
        (tester) async {
      _phoneSize(tester);
      const empty = AdminDashboardData(
        totalUsers: 0,
        customers: 0,
        workers: 0,
        pendingApprovals: 0,
        pendingPayments: 0,
        openRequests: 0,
        activeBookings: 0,
        completedJobs: 0,
        feesCollected: 0,
        requestsLast7Days: [
          ('Mon', 0),
          ('Tue', 0),
          ('Wed', 0),
          ('Thu', 0),
          ('Fri', 0),
          ('Sat', 0),
          ('Sun', 0),
        ],
        requestsByCategory: [],
        activity: [],
      );
      await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: AdminDashboardBody(data: empty)),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Total users'), findsOneWidget);
      expect(find.text('0'), findsWidgets);
      expect(find.text('128'), findsNothing);
      await tester.scrollUntilVisible(find.text('No category data yet.'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('No category data yet.'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('No activity yet.'), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('No activity yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'approvals without backend: unavailable error, '
        'no sample queue', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_adminApp(const AdminApprovalsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(find.text('Approve anyway'), findsNothing);
      expect(find.text('Demo'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'payments without backend: unavailable error, '
        'no sample queue', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_adminApp(const AdminPaymentsScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.textContaining('EP-88231'), findsNothing);
      expect(find.text('Verify'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('approvals without admin claims are denied', (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(const ProviderScope(
          child: MaterialApp(home: AdminApprovalsScreen())));
      await tester.pumpAndSettle();
      expect(find.textContaining('does not have Admin access'),
          findsOneWidget);
      expect(find.text('Bilal Hussain'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'every admin module renders its genuine state at 360x740, '
        'no overflow', (tester) async {
      _phoneSize(tester);
      const screens = <String, Widget>{
        'dashboard': AdminDashboardScreen(),
        'more': AdminMoreScreen(),
        'users': AdminUsersScreen(),
        'workers': AdminWorkersScreen(),
        'requests': AdminRequestsScreen(),
        'bookings': AdminBookingsScreen(),
        'categories': AdminCategoriesScreen(),
        'locations': AdminLocationsScreen(),
        'announcements': AdminAnnouncementsScreen(),
        'analytics': AdminAnalyticsScreen(),
        'reviews': AdminReviewsScreen(),
        'reports': AdminReportsScreen(),
        'chats': AdminReportedChatsScreen(),
        'accounts': AdminAccountsScreen(),
        'audit': AdminAuditScreen(),
        'system': AdminSystemSettingsScreen(),
        'fee settings': AdminSettingsScreen(),
      };
      for (final entry in screens.entries) {
        await tester.pumpWidget(_adminApp(entry.value));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: '${entry.key} overflowed or crashed at 360x740');
        expect(find.text('Demo'), findsNothing,
            reason: '${entry.key} must not show sample data');
        // Scroll a little: lazy rows below the fold must also fit.
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          await tester.drag(scrollable.first, const Offset(0, -320));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull,
              reason: '${entry.key} overflowed after scroll');
        }
      }
    });

    testWidgets('support without backend: unavailable error, no tickets',
        (tester) async {
      _phoneSize(tester);
      await tester.pumpWidget(_adminApp(const AdminSupportScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Admin backend not configured'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Worker arrived late'), findsNothing);
      expect(find.text('Resolve'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
