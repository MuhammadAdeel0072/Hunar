import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../screens/screen_registry.dart';
import '../data/screen_catalogue.dart';
import 'gallery.dart';
import '../models/models.dart';
import '../../features/admin/admin_screens.dart';
import '../../features/admin/admin_login_screen.dart';
import '../../features/admin/admin_device_transfer_screen.dart';
import '../../features/auth/auth_screens.dart';
import '../../features/chat/chat_screens.dart';
import '../../features/home/home_screens.dart';
import '../../features/location/location_picker.dart';
import '../../features/request/request_screens.dart';
import '../widgets/widgets.dart';

/// Built screens have real routes. Every other SCR id opens /screen/:id (placeholder)
/// so navigation never breaks while you build the remaining screens (docs/SCREEN_MAP.md).
/// true = app opens on a list of all 176 screens (for review). false = opens on Welcome.
const kBrowseAllScreens = false;

final appRouter = GoRouter(
  initialLocation: kBrowseAllScreens ? '/gallery' : '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: '/gallery', builder: (_, __) => const ScreenGallery()),
    GoRoute(
        path: '/choose-service',
        builder: (_, __) => const ChooseServiceScreen()),
    GoRoute(
        path: '/signup/:role',
        builder: (_, s) => SignupScreen(role: s.pathParameters['role']!)),
    GoRoute(
        path: '/otp',
        builder: (_, s) => OtpScreen(data: s.extra as SignupData)),
    GoRoute(
        path: '/email-verification',
        builder: (_, s) =>
            EmailVerificationScreen(data: s.extra as SignupData)),
    GoRoute(
        path: '/login',
        builder: (_, state) {
          final identifier = state.extra as String? ?? '';
          return LoginScreen(
            initialPhone: identifier.contains('@') ? '' : identifier,
            initialEmail: identifier.contains('@') ? identifier : '',
          );
        }),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/worker', builder: (_, __) => const WorkerChatHomeScreen()),
    GoRoute(
        path: '/chats',
        builder: (_, state) => ChatInboxScreen(
            workerMode: state.uri.queryParameters['mode'] == 'worker')),
    GoRoute(
        path: '/chats/:chatId',
        builder: (_, s) => ChatRoomScreen(chatId: s.pathParameters['chatId']!)),
    GoRoute(path: '/search', builder: (_, __) => const SearchScreen()),
    GoRoute(path: '/requests', builder: (_, __) => const MyRequestsScreen()),
    GoRoute(
        path: '/location-picker',
        builder: (_, s) => LocationPickerScreen(
              returnTo: s.uri.queryParameters['returnTo'],
              workerMode: s.uri.queryParameters['mode'] == 'worker',
              initialLocation: s.extra as LocationPoint?,
            )),
    GoRoute(
        path: '/request/new', builder: (_, __) => const CreateRequestScreen()),
    GoRoute(path: '/request/price', builder: (_, __) => const PriceScreen()),
    GoRoute(
        path: '/request/waiting/:id',
        builder: (_, s) => WaitingScreen(requestId: s.pathParameters['id']!)),
    GoRoute(path: '/admin/login', builder: (_, __) => const AdminLoginScreen()),
    GoRoute(path: '/admin', builder: (_, __) => const AdminDashboardScreen()),
    GoRoute(path: '/admin/more', builder: (_, __) => const AdminMoreScreen()),
    GoRoute(
        path: '/admin/workers', builder: (_, __) => const AdminWorkersScreen()),
    GoRoute(
        path: '/admin/analytics',
        builder: (_, __) => const AdminAnalyticsScreen()),
    GoRoute(path: '/admin/audit', builder: (_, __) => const AdminAuditScreen()),
    GoRoute(
        path: '/admin/device-transfer',
        builder: (_, __) => const AdminDeviceTransferScreen()),
    GoRoute(
        path: '/admin/approvals',
        builder: (_, __) => const AdminApprovalsScreen()),
    GoRoute(
        path: '/admin/payments',
        builder: (_, __) => const AdminPaymentsScreen()),
    GoRoute(
        path: '/admin/customers',
        builder: (_, __) => const AdminCustomersScreen()),
    GoRoute(
        path: '/admin/requests',
        builder: (_, __) => const AdminRequestsScreen()),
    GoRoute(
        path: '/screen/:id',
        builder: (c, s) {
          final id = int.parse(s.pathParameters['id']!);
          final b = screenBuilders[id];
          return b != null ? b(c) : PlaceholderScreen(id: id);
        }),
  ],
);

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          leading: const RouteBackButton(fallbackLocation: '/home'),
          title: Text('SCR-${id.toString().padLeft(3, '0')}'),
        ),
        body: Center(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(screenCatalogue[id] ?? 'Unknown screen',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  const Text(
                      'This screen is designed in the prototype but not built in code yet.',
                      textAlign: TextAlign.center),
                ]))),
      );
}
