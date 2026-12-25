import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_auth_screens.dart';
import '../../features/admin/admin_branding.dart';
import '../../features/admin/admin_ops.dart';
import '../../features/admin/admin_ops2.dart';
import '../../features/admin/admin_people.dart';
import '../../features/admin/admin_screens.dart';
import '../../features/auth/auth_screens.dart';
import '../../features/auth/complete_profile_screen.dart';
import '../../features/auth/session_restore.dart';
import '../../features/auth/verify_email_screen.dart';
import '../../features/home/home_screens.dart';
import '../../features/journey/journey_screens.dart';
import '../../features/location/location_picker.dart';
import '../../features/profile/profile_extras.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/profile/support_tickets_screen.dart';
import '../../features/request/request_screens.dart';
import '../../features/worker/worker_screens.dart';
import '../../features/worker/wallet_screen.dart';
import '../../features/admin/admin_wallet.dart';
import '../../features/admin/admin_worker_reports.dart';
import '../build_flags.dart';

/// Real routes for the wired journeys.
///
/// v5.1.2 build split (see lib/core/build_flags.dart):
/// * Admin routes exist only in the private Admin build
///   (`--dart-define=ADMIN_BUILD=true`). In the public build
///   [kAdminBuild] is const-false, so the admin screens tree-shake
///   out of the binary and any /admin path redirects to '/'.
/// * The generated prototype gallery (/gallery, /screen/:id) is
///   removed: no route references the `lib/screens` registry or
///   catalogue, in any build, and those paths redirect to '/'.

const _protectedPrefixes = [
  '/home',
  '/search',
  '/requests',
  '/chats',
  '/chat/',
  '/profile',
  '/settings',
  '/favourites',
  '/saved-addresses',
  '/edit-profile',
  '/verify-email',
  '/complete-profile',
  '/worker',
  '/booking/',
  '/notifications',
  '/announcement/',
  '/notification-detail',
  '/request/',
];

/// Pure redirect logic (unit-testable). Returns the path to redirect
/// to, or null to stay.
String? appRedirect({
  required String path,
  required bool signedIn,
  required bool firebaseReady,
  bool emailVerified = true,
  bool adminBuild = kAdminBuild,
  bool adminSessionUnlocked = true,
  @Deprecated('Prototype gallery removed; ignored') bool showGallery = false,
}) {
  // Public build: admin does not exist. Admin build: the login and
  // setup screens are reachable signed-out; the dashboard itself is
  // custom-claim-gated inside AdminGate.
  if (path == '/admin' ||
      path.startsWith('/admin/') ||
      path.startsWith('/admin-')) {
    if (!adminBuild) return '/';
    // Legacy authenticator routes no longer exist.
    if (path == '/admin-totp' || path == '/admin-totp-enroll') {
      return '/admin-login';
    }
    final isAuthScreen = path == '/admin-login' || path == '/admin-setup';
    if (!isAuthScreen && firebaseReady && !signedIn) return '/admin-login';
    // A locked/expired Admin session (e.g. after Back to customer
    // view) must sign in with the Admin password again; a signed-in
    // Firebase account with claims is not enough on its own.
    if (!isAuthScreen && firebaseReady && !adminSessionUnlocked) {
      return '/admin-login';
    }
    return null;
  }
  // Prototype gallery paths never resolve, in any build.
  if (path == '/gallery' || path.startsWith('/screen/')) return '/';
  if (!firebaseReady) return null;
  final isProtected =
      _protectedPrefixes.any((p) => path == p || path.startsWith(p));
  if (!signedIn && isProtected) return '/login';
  // E-mail verification is mandatory (owner decision 2026-12-16):
  // a signed-in but unverified customer/worker cannot enter the
  // system at all. Only the verification screen and the public
  // auth screens are reachable; browsing, location, profile
  // completion and every protected route wait until verified.
  const unverifiedAllowed = [
    '/verify-email',
    '/login',
    '/signup',
    '/forgot-password',
    '/choose-service',
    '/welcome',
  ];
  if (signedIn &&
      !emailVerified &&
      path != '/' &&
      !unverifiedAllowed.any((a) => path == a || path.startsWith('$a/'))) {
    return '/verify-email';
  }
  return null;
}

/// Admin routes — referenced only behind the const [kAdminBuild]
/// branch in [buildAppRoutes] (the parameter defaults to the const,
/// so the public build's single call site constant-folds and this
/// whole list, with every admin screen, tree-shakes out).
List<RouteBase> adminRoutes() => [
      GoRoute(
          path: '/admin-login', builder: (_, __) => const AdminLoginScreen()),
      // Legacy Owner Setup path: removed; Admin claims are
      // provisioned owner-side via Admin SDK only.
      GoRoute(path: '/admin-setup', redirect: (_, __) => '/admin-login'),
      GoRoute(
          path: '/admin/change-password',
          builder: (_, __) => const AdminChangePasswordScreen()),
      GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(
          path: '/admin/approvals',
          builder: (_, __) => const AdminApprovalsScreen()),
      GoRoute(
          path: '/admin/payments',
          builder: (_, __) => const AdminPaymentsScreen()),
      GoRoute(
          path: '/admin/support',
          builder: (_, __) => const AdminSupportScreen()),
      GoRoute(path: '/admin/more', builder: (_, __) => const AdminMoreScreen()),
      GoRoute(
          path: '/admin/users', builder: (_, __) => const AdminUsersScreen()),
      GoRoute(
          path: '/admin/workers',
          builder: (_, __) => const AdminWorkersScreen()),
      GoRoute(
          path: '/admin/requests',
          builder: (_, __) => const AdminRequestsScreen()),
      GoRoute(
          path: '/admin/bookings',
          builder: (_, __) => const AdminBookingsScreen()),
      GoRoute(
          path: '/admin/categories',
          builder: (_, __) => const AdminCategoriesScreen()),
      GoRoute(
          path: '/admin/locations',
          builder: (_, __) => const AdminLocationsScreen()),
      GoRoute(
          path: '/admin/announcements',
          builder: (_, __) => const AdminAnnouncementsScreen()),
      GoRoute(
          path: '/admin/analytics',
          builder: (_, __) => const AdminAnalyticsScreen()),
      GoRoute(
          path: '/admin/disputes',
          builder: (_, __) => const AdminDisputesScreen()),
      GoRoute(
          path: '/admin/reviews',
          builder: (_, __) => const AdminReviewsScreen()),
      GoRoute(
          path: '/admin/reports',
          builder: (_, __) => const AdminReportsScreen()),
      GoRoute(
          path: '/admin/chats',
          builder: (_, __) => const AdminReportedChatsScreen()),
      GoRoute(
          path: '/admin/accounts',
          builder: (_, __) => const AdminAccountsScreen()),
      GoRoute(
          path: '/admin/settings',
          builder: (_, __) => const AdminSettingsScreen()),
      GoRoute(
          path: '/admin/system',
          builder: (_, __) => const AdminSystemSettingsScreen()),
      GoRoute(
          path: '/admin/branding',
          builder: (_, __) => const AdminBrandingScreen()),
      GoRoute(
          path: '/admin/audit', builder: (_, __) => const AdminAuditScreen()),
      GoRoute(
          path: '/admin/worker-reports',
          builder: (_, __) => const AdminWorkerReportsScreen()),
      GoRoute(
          path: '/admin/wallet', builder: (_, __) => const AdminWalletScreen()),
    ];

/// The full route table. [adminBuild] exists for tests; production
/// selects between the const-guarded variants below so the public
/// binary cannot retain admin code. There is no gallery variant.
List<RouteBase> buildAppRoutes({
  bool adminBuild = kAdminBuild,
  bool adminSessionUnlocked = true,
  @Deprecated('Prototype gallery removed; ignored') bool showGallery = false,
}) =>
    adminBuild ? adminAppRoutes() : publicAppRoutes();

/// Public build routes: no admin, no prototype gallery.
List<RouteBase> publicAppRoutes() => _baseRoutes();

/// Private Admin build routes.
List<RouteBase> adminAppRoutes() => [..._baseRoutes(), ...adminRoutes()];

List<RouteBase> _baseRoutes() => [
      // Cold start: signed-in accounts restore straight to their
      // role home (or verify/complete-profile/Admin login);
      // Welcome is only for signed-out users.
      GoRoute(path: '/', builder: (_, __) => const SessionRestoreScreen()),
      // Direct Welcome/authentication screen (Admin logout and
      // Admin-login back arrow land here without session restore
      // bouncing a cached Admin session to Admin login).
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(
          path: '/choose-service',
          builder: (_, __) => const ChooseServiceScreen()),
      GoRoute(
          path: '/signup/:role',
          builder: (_, s) => SignupScreen(role: s.pathParameters['role']!)),
      GoRoute(
          path: '/login',
          builder: (_, state) => LoginScreen(
              initialPhone: state.extra is String ? state.extra as String : '',
              args:
                  state.extra is LoginArgs ? state.extra as LoginArgs : null)),
      GoRoute(
          path: '/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen()),
      // E-mail verification link only (Phase 2).
      GoRoute(
          path: '/verify-email',
          builder: (_, s) => VerifyEmailScreen(
              args: s.extra as VerifyEmailArgs? ?? const VerifyEmailArgs())),
      GoRoute(
          path: '/complete-profile',
          builder: (_, __) => const CompleteProfileScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
      GoRoute(
          path: '/categories', builder: (_, __) => const AllCategoriesScreen()),
      GoRoute(path: '/requests', builder: (_, __) => const MyRequestsScreen()),
      GoRoute(path: '/chats', builder: (_, __) => const ChatInboxScreen()),
      GoRoute(
          path: '/chat/:id',
          builder: (_, s) => ChatRoomScreen(chatId: s.pathParameters['id']!)),
      GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
      GoRoute(
          path: '/edit-profile',
          builder: (_, s) => EditProfileScreen(
              worker: s.uri.queryParameters['actor'] == 'worker')),
      GoRoute(
          path: '/saved-addresses',
          builder: (_, __) => const SavedAddressesScreen()),
      GoRoute(
          path: '/favourites', builder: (_, __) => const FavouritesScreen()),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/help', builder: (_, __) => const HelpScreen()),
      GoRoute(
          path: '/support', builder: (_, __) => const SupportTicketsScreen()),
      GoRoute(path: '/terms', builder: (_, __) => const TermsScreen()),
      GoRoute(
          path: '/notifications',
          builder: (_, __) => const NotificationsScreen()),
      GoRoute(
          path: '/announcement/:id',
          builder: (_, s) => NotificationDetailScreen(
              announcementId: s.pathParameters['id'],
              extra: s.extra is Map
                  ? Map<String, dynamic>.from(s.extra as Map)
                  : null)),
      GoRoute(
          path: '/notification-detail',
          builder: (_, s) => NotificationDetailScreen(
              extra: s.extra is Map
                  ? Map<String, dynamic>.from(s.extra as Map)
                  : null)),
      GoRoute(
          path: '/worker-profile/:id',
          builder: (_, s) =>
              WorkerProfileScreen(workerId: s.pathParameters['id']!)),
      GoRoute(
          path: '/location-picker',
          builder: (_, s) => LocationPickerScreen(
              returnTo: s.uri.queryParameters['returnTo'],
              purpose: s.uri.queryParameters['purpose'])),
      GoRoute(
          path: '/request/new',
          builder: (_, s) => CreateRequestScreen(
              targeted: s.uri.queryParameters['targeted'] == '1')),
      GoRoute(path: '/request/price', builder: (_, __) => const PriceScreen()),
      GoRoute(
          path: '/request/review',
          builder: (_, __) => const ReviewRequestScreen()),
      GoRoute(
          path: '/request/waiting/:id',
          builder: (_, s) => WaitingScreen(requestId: s.pathParameters['id']!)),
      GoRoute(
          path: '/request/:id/offers',
          builder: (_, s) => OffersScreen(requestId: s.pathParameters['id']!)),
      GoRoute(
          path: '/booking/:id',
          builder: (_, s) =>
              BookingDetailScreen(bookingId: s.pathParameters['id']!)),
      GoRoute(
          path: '/booking/:id/review',
          builder: (_, s) => ReviewScreen(bookingId: s.pathParameters['id']!)),
      // Worker mode
      GoRoute(
          path: '/worker', builder: (_, __) => const WorkerDashboardScreen()),
      GoRoute(
          path: '/worker/profile',
          builder: (_, __) => const WorkerProfileEditScreen()),
      GoRoute(
          path: '/worker/requests',
          builder: (_, __) => const WorkerRequestsScreen()),
      GoRoute(path: '/worker/bids', builder: (_, __) => const MyBidsScreen()),
      GoRoute(path: '/worker/wallet', builder: (_, __) => const WalletScreen()),
      GoRoute(
          path: '/worker/jobs', builder: (_, __) => const WorkerJobsScreen()),
      GoRoute(
          path: '/worker/history',
          builder: (_, __) => const WorkerJobsScreen(historyOnly: true)),
      // Shared screens mounted inside the Worker section so their
      // navigation never resolves to Customer Home/Profile.
      GoRoute(
          path: '/worker/chats',
          builder: (_, __) => const ChatInboxScreen(workerMode: true)),
      GoRoute(
          path: '/worker/notifications',
          builder: (_, __) => const NotificationsScreen(workerMode: true)),
    ];

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) => appRedirect(
    path: state.uri.path,
    signedIn:
        Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null,
    emailVerified: Firebase.apps.isEmpty ||
        (FirebaseAuth.instance.currentUser?.emailVerified ?? true),
    firebaseReady: Firebase.apps.isNotEmpty,
    adminSessionUnlocked: !AdminSession.locked && !AdminSession.expired,
  ),
  // Const selection: admin screens tree-shake out of the public build.
  // The prototype registry is not imported at all.
  routes: kAdminBuild ? adminAppRoutes() : publicAppRoutes(),
);
