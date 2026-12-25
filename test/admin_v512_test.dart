import 'package:firebase_auth/firebase_auth.dart';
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
            .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
      ],
      child: MaterialApp(home: home),
    );

List<String> _paths(List<RouteBase> routes) =>
    routes.whereType<GoRoute>().map((r) => r.path).toList();

class _FakeGateway implements AdminAuthGateway {
  _FakeGateway({
    this.claims,
    this.changePasswordError,
  });

  Map<String, dynamic>? claims;
  final Object? changePasswordError;
  final List<String> calls = [];
  String? changedFrom;
  String? changedTo;

  @override
  Future<Map<String, dynamic>?> signIn(String email, String password) async =>
      claims;

  @override
  Future<Map<String, dynamic>?> refreshClaims() async => claims;

  @override
  Future<void> changePassword(
      String currentPassword, String newPassword) async {
    calls.add('changePassword');
    if (changePasswordError != null) throw changePasswordError!;
    changedFrom = currentPassword;
    changedTo = newPassword;
  }

  @override
  Future<SecondFactorSetup> startSecondFactor() => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>?> finishSecondFactor(String code) =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    claims = null;
  }
}

Widget _loginApp(_FakeGateway gateway) {
  final router = GoRouter(initialLocation: '/admin-login', routes: [
    GoRoute(
        path: '/admin-login',
        builder: (_, __) => AdminLoginScreen(gateway: gateway)),
    GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const Scaffold(body: Text('reset stub'))),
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
    test('default flags include admin (owner decision)', () {
      // Owner 2026-12-16: ADMIN_BUILD defaults true so Pages/APK
      // show Admin login; claims still gate access.
      expect(kAdminBuild, isTrue);
      expect(kShowGallery, isFalse);
      expect(appLabel, 'Hunar');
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
        '/admin/change-password',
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
      // Gallery and legacy authenticator routes stay out.
      expect(paths, isNot(contains('/gallery')));
      expect(paths, isNot(contains('/admin-totp')));
      expect(paths, isNot(contains('/admin-totp-enroll')));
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
              path: '/admin-totp',
              signedIn: true,
              firebaseReady: true,
              adminBuild: true),
          '/admin-login');
      expect(
          appRedirect(
              path: '/admin/change-password',
              signedIn: false,
              firebaseReady: true,
              adminBuild: true),
          '/admin-login');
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
            'adminRole': 'support', 'firebase': {'sign_in_second_factor': 'totp'},
            'adminModules': ['support']
          }, 'support', false),
          isTrue);
      expect(
          adminAccessAllowed({
            'adminRole': 'support', 'firebase': {'sign_in_second_factor': 'totp'},
            'adminModules': ['support']
          }, 'payments', false),
          isFalse);
      expect(
          adminAccessAllowed({
            'adminRole': 'support', 'firebase': {'sign_in_second_factor': 'totp'},
            'adminModules': ['settings']
          }, 'settings', true),
          isFalse);
      expect(adminAccessAllowed({'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}, 'settings', true),
          isTrue);
      expect(adminAccessAllowed({'adminRole': 'support'}, 'account', false),
          isTrue);
      expect(adminAccessAllowed({}, 'account', false), isFalse);
    });

    test('session lock, expiry and sign-out reset clear Admin state', () {
      AdminSession.role = 'superAdmin';
      AdminSession.modules = ['settings'];
      AdminSession.email = 'owner@example.com';
      AdminSession.markUnlocked();
      expect(AdminSession.locked, isFalse);
      expect(AdminSession.expired, isFalse);
      AdminSession.lock();
      expect(AdminSession.locked, isTrue);
      AdminSession.signOutReset();
      expect(AdminSession.role, isNull);
      expect(AdminSession.modules, isEmpty);
      expect(AdminSession.email, isNull);
      expect(AdminSession.expired, isTrue);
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
              .overrideWith((ref) async => {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}}),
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
    testWidgets('login renders; no claim shows access denied, no owner setup',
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
      expect(find.textContaining('Access denied'), findsOneWidget);
      expect(find.textContaining('Owner setup'), findsNothing);
      expect(find.text('dashboard stub'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('claim opens dashboard with password only, no code step',
        (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(claims: {
        'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'},
        'adminModules': ['users', 'settings']
      });
      await tester.pumpWidget(_loginApp(gateway));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byType(TextFormField).at(0), 'owner@example.com');
      await tester.enterText(find.byType(TextFormField).at(1), 'password123');
      await tester.tap(find.widgetWithText(FilledButton, 'Admin login'));
      await tester.pumpAndSettle();
      expect(find.text('dashboard stub'), findsOneWidget);
      expect(find.text('Authenticator code'), findsNothing);
      expect(gateway.calls, isEmpty);
      expect(AdminSession.locked, isFalse);
      expect(AdminSession.role, 'superAdmin');
      expect(AdminSession.modules, ['users', 'settings']);
    });

    test('password change validation is strong and exact', () {
      expect(
          validateAdminPasswordChange(
              currentPassword: '',
              newPassword: 'newpass123',
              confirmPassword: 'newpass123'),
          contains('current'));
      expect(
          validateAdminPasswordChange(
              currentPassword: 'oldpass123',
              newPassword: 'short1',
              confirmPassword: 'short1'),
          contains('8'));
      expect(
          validateAdminPasswordChange(
              currentPassword: 'oldpass123',
              newPassword: 'onlyletters',
              confirmPassword: 'onlyletters'),
          isNull);
      expect(
          validateAdminPasswordChange(
              currentPassword: 'oldpass123',
              newPassword: 'abcdefghijklmnop',
              confirmPassword: 'abcdefghijklmnop'),
          contains('15'));
      expect(
          validateAdminPasswordChange(
              currentPassword: 'oldpass123',
              newPassword: 'oldpass123',
              confirmPassword: 'oldpass123'),
          contains('different'));
      expect(
          validateAdminPasswordChange(
              currentPassword: 'oldpass123',
              newPassword: 'newpass123',
              confirmPassword: 'newpass124'),
          contains('do not match'));
      expect(
          validateAdminPasswordChange(
              currentPassword: 'oldpass123',
              newPassword: 'newpass123',
              confirmPassword: 'newpass123'),
          isNull);
    });

    Widget changePasswordApp(_FakeGateway gateway,
            {Map<String, dynamic>? claims = const {
              'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}
            }}) =>
        ProviderScope(
          overrides: [
            adminClaimsProvider.overrideWith((ref) async => claims),
          ],
          child: MaterialApp(home: AdminChangePasswordScreen(gateway: gateway)),
        );

    testWidgets('change password reauthenticates and updates', (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(claims: {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}});
      await tester.pumpWidget(changePasswordApp(gateway));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'oldpass123');
      await tester.enterText(find.byType(TextFormField).at(1), 'newpass123');
      await tester.enterText(find.byType(TextFormField).at(2), 'newpass123');
      await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
      await tester.pumpAndSettle();
      expect(gateway.calls, ['changePassword']);
      expect(gateway.changedFrom, 'oldpass123');
      expect(gateway.changedTo, 'newpass123');
      expect(find.text('Admin password changed successfully.'), findsWidgets);
    });

    testWidgets('change password wrong current password shows error',
        (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(
        claims: {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}},
        changePasswordError: FirebaseAuthException(code: 'invalid-credential'),
      );
      await tester.pumpWidget(changePasswordApp(gateway));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'wrongpass123');
      await tester.enterText(find.byType(TextFormField).at(1), 'newpass123');
      await tester.enterText(find.byType(TextFormField).at(2), 'newpass123');
      await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
      await tester.pumpAndSettle();
      expect(find.text('Admin password changed successfully.'), findsNothing);
      expect(
          find.textContaining('Current password is incorrect'), findsOneWidget);
    });

    testWidgets('change password expired session asks sign-in again',
        (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(
        claims: {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}},
        changePasswordError:
            FirebaseAuthException(code: 'requires-recent-login'),
      );
      await tester.pumpWidget(changePasswordApp(gateway));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).at(0), 'oldpass123');
      await tester.enterText(find.byType(TextFormField).at(1), 'newpass123');
      await tester.enterText(find.byType(TextFormField).at(2), 'newpass123');
      await tester.tap(find.widgetWithText(FilledButton, 'Change password'));
      await tester.pumpAndSettle();
      expect(find.textContaining('session has expired'), findsOneWidget);
    });

    testWidgets('change password denied without Admin claims', (tester) async {
      _phoneSize(tester);
      final gateway = _FakeGateway(claims: {});
      await tester.pumpWidget(changePasswordApp(gateway, claims: {}));
      await tester.pumpAndSettle();
      expect(find.textContaining('does not have Admin access'), findsOneWidget);
      expect(find.text('Change password'), findsNothing);
    });

    testWidgets('logout clears gateway session and Admin state',
        (tester) async {
      final gateway = _FakeGateway(claims: {'adminRole': 'superAdmin', 'firebase': {'sign_in_second_factor': 'totp'}});
      AdminSession.role = 'superAdmin';
      AdminSession.markUnlocked();
      await gateway.signOut();
      AdminSession.signOutReset();
      expect(gateway.calls, ['signOut']);
      expect(gateway.claims, isNull);
      expect(AdminSession.locked, isTrue);
      expect(AdminSession.role, isNull);
    });

    test('module aliases map claim modules to gated screens', () {
      final claims = {
        'adminRole': 'operations', 'firebase': {'sign_in_second_factor': 'totp'},
        'adminModules': ['analytics', 'workers', 'requests', 'moderation']
      };
      expect(adminAccessAllowed(claims, 'dashboard', false), isTrue);
      expect(adminAccessAllowed(claims, 'approvals', false), isTrue);
      expect(adminAccessAllowed(claims, 'bookings', false), isTrue);
      expect(adminAccessAllowed(claims, 'payments', false), isFalse);
      expect(
          adminAccessAllowed({
            'adminModules': ['users']
          }, 'users', false),
          isFalse);
    });

    testWidgets('Welcome admin entry renders by default', (tester) async {
      // Owner 2026-12-16: default build includes Admin login.
      _phoneSize(tester);
      await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: WelcomeScreen())));
      await tester.pumpAndSettle();
      expect(kAdminBuild, isTrue);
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
      expect(find.textContaining('does not have Admin access'), findsOneWidget);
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
