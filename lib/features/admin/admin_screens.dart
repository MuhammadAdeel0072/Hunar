import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';
import 'admin_config.dart';
import 'admin_device.dart';

/// Blocks FLAG_SECURE on Admin screens (SRS FR-ADM-M8). See android_snippets/MainActivity.kt.
class SecureScreen extends StatefulWidget {
  const SecureScreen({super.key, required this.child});
  final Widget child;
  @override
  State<SecureScreen> createState() => _SecureState();
}

class _SecureState extends State<SecureScreen> {
  static const _ch = MethodChannel('hunar/secure');
  @override
  void initState() {
    super.initState();
    _ch.invokeMethod('enable').catchError((_) {});
  }

  @override
  void dispose() {
    _ch.invokeMethod('disable').catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Role gate. The real protection is on the server (Cloud Functions + Firestore rules);
/// this only hides screens that the account may not open (SRS FR-ADM-M1, M3).
class AdminGate extends ConsumerWidget {
  const AdminGate({super.key, required this.builder});
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(adminClaimsProvider)
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, _) => _AdminAccessScreen(
          message: 'Could not verify admin permissions: $error',
          onRetry: () => ref.invalidate(adminClaimsProvider),
        ),
        data: (c) {
          final role = c?['adminRole'] as String?;
          final user = FirebaseAuth.instance.currentUser;
          final ok = role == 'superAdmin' &&
              c?['primaryAdmin'] == true &&
              user?.email?.trim().toLowerCase() == primaryAdminEmail;
          if (!ok) {
            return _AdminAccessScreen(
              message: user == null
                  ? 'Sign in with an authorised admin account to continue.'
                  : 'Only the designated admin account can open this section.',
              showSignOut: user != null,
            );
          }
          if (user == null) {
            return const _AdminAccessScreen(
                message:
                    'Sign in with an authorised admin account to continue.');
          }
          return ref.watch(adminDeviceAccessProvider(user.uid)).when(
                loading: () => const Scaffold(
                    body: Center(child: CircularProgressIndicator())),
                error: (error, _) => _AdminAccessScreen(
                  message: adminDeviceAccessErrorMessage(error),
                  showTransfer: error is FirebaseFunctionsException &&
                      error.code == 'failed-precondition',
                  onRetry: () =>
                      ref.invalidate(adminDeviceAccessProvider(user.uid)),
                ),
                data: (_) => SecureScreen(child: Builder(builder: builder)),
              );
        },
      );
}

class _AdminAccessScreen extends StatelessWidget {
  const _AdminAccessScreen({
    required this.message,
    this.showSignOut = false,
    this.showTransfer = false,
    this.onRetry,
  });

  final String message;
  final bool showSignOut;
  final bool showTransfer;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.admin_panel_settings_outlined,
                      size: 56, color: AppColors.primary),
                  const SizedBox(height: 16),
                  const Text('Admin access required',
                      style:
                          TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  if (onRetry != null)
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    )
                  else ...[
                    if (showTransfer)
                      FilledButton.icon(
                        onPressed: () => context.go('/admin/device-transfer'),
                        icon: const Icon(Icons.phonelink_setup),
                        label: const Text('Transfer access to this device'),
                      )
                    else
                      FilledButton.icon(
                        onPressed: () => context.go('/login'),
                        icon: const Icon(Icons.login),
                        label: const Text('Sign in'),
                      ),
                    if (showSignOut)
                      TextButton(
                        onPressed: () async {
                          try {
                            await FirebaseAuth.instance.signOut();
                            if (context.mounted) context.go('/');
                          } on FirebaseAuthException catch (error) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(error.message ??
                                        'Could not sign out.')),
                              );
                            }
                          }
                        },
                        child: const Text('Sign out of this account'),
                      ),
                  ],
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Back to Hunar Near Me'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

PreferredSizeWidget _adminBar(BuildContext context, String title, String role,
        {VoidCallback? onRefresh}) =>
    PreferredSize(
      preferredSize: const Size.fromHeight(96),
      child: Container(
        color: AppColors.primaryPressed,
        padding: const EdgeInsets.fromLTRB(16, 44, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w700))),
            if (onRefresh != null)
              IconButton(
                tooltip: 'Refresh',
                visualDensity: VisualDensity.compact,
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            IconButton(
              tooltip: 'Sign out',
              visualDensity: VisualDensity.compact,
              onPressed: () async {
                try {
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) context.go('/');
                } on FirebaseAuthException catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text(error.message ?? 'Could not sign out.')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.logout, color: Colors.white),
            ),
          ]),
          Row(children: [
            _pill(Icons.shield_outlined, role),
            const SizedBox(width: 8),
            _pill(Icons.verified_user_outlined, 'Authorised session')
          ]),
        ]),
      ),
    );

Widget _pill(IconData i, String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
        color: Colors.white24, borderRadius: BorderRadius.circular(14)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(i, size: 14, color: Colors.white),
      const SizedBox(width: 6),
      Text(t, style: const TextStyle(color: Colors.white, fontSize: 12))
    ]));

/// Step-up confirmation: re-enter the admin password (SRS FR-SENS-02). TOTP can replace this later.
Future<bool> stepUp(BuildContext context) async {
  final c = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Confirm it is you'),
      content: TextField(
          controller: c,
          obscureText: true,
          decoration: const InputDecoration(hintText: 'Admin password')),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'))
      ],
    ),
  );
  if (ok != true) return false;
  try {
    final u = FirebaseAuth.instance.currentUser!;
    await u.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: u.email!, password: c.text));
    return true;
  } catch (_) {
    return false;
  }
}

Future<bool> _call(
    BuildContext context, String fn, Map<String, dynamic> data) async {
  try {
    await adminCallable(fn, data);
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Done')));
    return true;
  } on FirebaseFunctionsException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Refused by the server')));
    }
    return false;
  } on FirebaseAuthException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Admin sign-in has expired.')));
    }
    return false;
  } on PlatformException catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Could not identify this device.')),
      );
    }
    return false;
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.icon, this.label, this.value, {this.warn = false});
  final IconData icon;
  final String label;
  final int? value;
  final bool warn;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      color: warn ? const Color(0xFFFFF3D6) : AppColors.tint,
                      borderRadius: BorderRadius.circular(11)),
                  child: Icon(icon,
                      size: 20,
                      color:
                          warn ? const Color(0xFFB26A00) : AppColors.primary)),
              const SizedBox(height: 8),
              if (value == null)
                const Text('Restricted',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600))
              else
                Text('$value',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700)),
              Text(label,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ])),
      );
}

/// SCR-123 Admin dashboard
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claims = ref.watch(adminClaimsProvider).asData?.value;
    final role = claims?['adminRole'] as String?;
    return AdminGate(
        builder: (_) => _AdminDashboardContent(role: role ?? 'Admin'));
  }
}

class _AdminDashboardContent extends StatefulWidget {
  const _AdminDashboardContent({required this.role});

  final String role;

  @override
  State<_AdminDashboardContent> createState() => _AdminDashboardContentState();
}

class _AdminDashboardContentState extends State<_AdminDashboardContent> {
  late Future<Map<String, dynamic>> _dashboard;

  @override
  void initState() {
    super.initState();
    _dashboard = _loadDashboard();
  }

  Future<Map<String, dynamic>> _loadDashboard() async {
    final result = await adminCallable('getAdminDashboard');
    return Map<String, dynamic>.from(result as Map);
  }

  void _refresh() {
    setState(() => _dashboard = _loadDashboard());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            _adminBar(context, 'Dashboard', widget.role, onRefresh: _refresh),
        body: FutureBuilder<Map<String, dynamic>>(
          future: _dashboard,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.cloud_off_outlined,
                          size: 44, color: AppColors.danger),
                      const SizedBox(height: 12),
                      const Text('Dashboard data could not be loaded',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Text('${snapshot.error}',
                          textAlign: TextAlign.center,
                          style:
                              const TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again')),
                    ],
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!;
            int? count(String key) {
              final value = data[key];
              return value is int ? value : null;
            }

            final requests = (data['recentRequests'] as List?)
                    ?.whereType<Map>()
                    .map((item) => Map<String, dynamic>.from(item))
                    .toList() ??
                const <Map<String, dynamic>>[];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                  children: [
                    _Kpi(Icons.people_outline, 'Users', count('users')),
                    _Kpi(Icons.engineering_outlined, 'Approved workers',
                        count('approvedWorkers')),
                    _Kpi(Icons.pending_actions, 'Pending approvals',
                        count('pendingApprovals'),
                        warn: true),
                    _Kpi(Icons.payments_outlined, 'Payments to review',
                        count('pendingPayments'),
                        warn: true),
                  ],
                ),
                const SizedBox(height: 18),
                const Text('Recent service requests',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                if (data['recentRequests'] == null)
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.lock_outline),
                      title: Text('Bookings access is not assigned'),
                      subtitle: Text(
                          'Ask the project administrator to grant this module.'),
                    ),
                  )
                else if (requests.isEmpty)
                  const Card(
                    child: ListTile(
                      leading: Icon(Icons.inbox_outlined),
                      title: Text('No service requests yet'),
                    ),
                  )
                else
                  for (final request in requests)
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: AppColors.tint,
                          child: Icon(Icons.handyman_outlined,
                              color: AppColors.primary),
                        ),
                        title: Text(
                            '${request['category']} • ${pkr(request['proposedPrice'] ?? 0)}'),
                        subtitle: Text(
                            '${request['status']} • ${request['notifiedCount'] ?? 0} workers notified'),
                      ),
                    ),
                const SizedBox(height: 18),
                const Text('Management',
                    style:
                        TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 8),
                _AdminShortcut(
                  icon: Icons.how_to_reg_outlined,
                  title: 'Worker approvals',
                  subtitle: 'Review worker applications',
                  onTap: () => context.go('/admin/approvals'),
                ),
                _AdminShortcut(
                  icon: Icons.payments_outlined,
                  title: 'Payment review',
                  subtitle: 'Check pending worker fees',
                  onTap: () => context.go('/admin/payments'),
                ),
                _AdminShortcut(
                  icon: Icons.people_outline,
                  title: 'Customers',
                  subtitle: 'View registered customer accounts',
                  onTap: () => context.go('/admin/customers'),
                ),
                _AdminShortcut(
                  icon: Icons.assignment_outlined,
                  title: 'Requests',
                  subtitle: 'Review marketplace service requests',
                  onTap: () => context.go('/admin/requests'),
                ),
                _AdminShortcut(
                  icon: Icons.more_horiz,
                  title: 'More admin tools',
                  subtitle: 'Workers, analytics and activity history',
                  onTap: () => context.go('/admin/more'),
                ),
                _AdminShortcut(
                  icon: Icons.phonelink_setup,
                  title: 'Move admin to a new phone',
                  subtitle: 'Generate a one-time transfer code',
                  onTap: () => context.go('/admin/device-transfer'),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: const AdminNav(index: 0),
      );
}

class _AdminShortcut extends StatelessWidget {
  const _AdminShortcut({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.tint,
            child: Icon(icon, color: AppColors.primary),
          ),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      );
}

typedef _AdminRecordsBuilder = Widget Function(
  BuildContext context,
  List<Map<String, dynamic>> records,
  Future<void> Function() refresh,
);

class _AdminRecordsView extends StatefulWidget {
  const _AdminRecordsView({
    required this.functionName,
    required this.builder,
  });

  final String functionName;
  final _AdminRecordsBuilder builder;

  @override
  State<_AdminRecordsView> createState() => _AdminRecordsViewState();
}

class _AdminRecordsViewState extends State<_AdminRecordsView> {
  late Future<List<Map<String, dynamic>>> _records;

  @override
  void initState() {
    super.initState();
    _records = adminRecords(widget.functionName);
  }

  Future<void> _refresh() async {
    final next = adminRecords(widget.functionName);
    setState(() => _records = next);
    await next;
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _records,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 130),
                  const Icon(Icons.cloud_off_outlined,
                      size: 40, color: AppColors.danger),
                  const SizedBox(height: 12),
                  const Text('Could not load this admin section.',
                      textAlign: TextAlign.center),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('${snapshot.error}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary)),
                  ),
                  const Text('Pull down to retry.',
                      textAlign: TextAlign.center),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return widget.builder(context, snapshot.data!, _refresh);
        },
      );
}

class AdminNav extends StatelessWidget {
  const AdminNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go([
          '/admin',
          '/admin/approvals',
          '/admin/payments',
          '/admin/customers',
          '/admin/requests',
        ][i]),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.grid_view), label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.how_to_reg_outlined), label: 'Approvals'),
          NavigationDestination(
              icon: Icon(Icons.payments_outlined), label: 'Payments'),
          NavigationDestination(
              icon: Icon(Icons.people_outline), label: 'Customers'),
          NavigationDestination(
              icon: Icon(Icons.assignment_outlined), label: 'Requests'),
        ],
      );
}

/// SCR-125 Worker approvals queue
class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});
  @override
  Widget build(BuildContext context) => AdminGate(
      builder: (_) => Scaffold(
            appBar: _adminBar(context, 'Worker approvals', 'Operations'),
            body: _AdminRecordsView(
              functionName: 'listPendingWorkers',
              builder: (context, records, refresh) {
                if (records.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 100),
                      Center(child: Text('No applications to review')),
                    ],
                  );
                }
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final worker = records[i];
                      final id = worker['id'] as String;
                      final name = worker['displayName'] as String? ?? '';
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(children: [
                            Row(children: [
                              CircleAvatar(
                                backgroundColor: AppColors.tint,
                                child: Text(
                                    name.isEmpty ? '?' : name[0].toUpperCase()),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)),
                                    Text(
                                      '${worker['mainTrade'] ?? ''} • ${worker['areaLabel'] ?? ''}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ]),
                            const SizedBox(height: 10),
                            Row(children: [
                              Expanded(
                                child: FilledButton(
                                  onPressed: () async {
                                    if (!await stepUp(context) ||
                                        !context.mounted) {
                                      return;
                                    }
                                    if (await _call(context, 'approveWorker',
                                            {'workerId': id}) &&
                                        context.mounted) {
                                      await refresh();
                                    }
                                  },
                                  child: const Text('Approve'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.danger),
                                  onPressed: () async {
                                    if (!await stepUp(context) ||
                                        !context.mounted) {
                                      return;
                                    }
                                    if (await _call(context, 'rejectWorker', {
                                          'workerId': id,
                                          'reason':
                                              'Please check your details and resubmit',
                                        }) &&
                                        context.mounted) {
                                      await refresh();
                                    }
                                  },
                                  child: const Text('Reject'),
                                ),
                              ),
                            ]),
                          ]),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            bottomNavigationBar: const AdminNav(index: 1),
          ));
}

/// SCR-137 Payment review queue
class AdminPaymentsScreen extends StatelessWidget {
  const AdminPaymentsScreen({super.key});
  @override
  Widget build(BuildContext context) => AdminGate(
      builder: (_) => Scaffold(
            appBar: _adminBar(context, 'Payments', 'Payments Reviewer'),
            body: _AdminRecordsView(
              functionName: 'listPendingPayments',
              builder: (context, records, refresh) {
                if (records.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 100),
                      Center(child: Text('No payments to review')),
                    ],
                  );
                }
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final payment = records[i];
                      final id = payment['id'] as String;
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(payment['workerName'] as String? ?? '',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15)),
                                  Text(pkr(payment['amount'] ?? 0),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                          fontSize: 17)),
                                ],
                              ),
                              Text(
                                  '${payment['method'] ?? ''} • Ref ${payment['reference'] ?? ''}',
                                  style: const TextStyle(
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 6),
                              const Text(
                                  'Match it with the merchant statement before verifying. A screenshot alone is not proof.',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                              const SizedBox(height: 10),
                              Row(children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    icon: const Icon(Icons.check),
                                    onPressed: () async {
                                      if (!await stepUp(context) ||
                                          !context.mounted) {
                                        return;
                                      }
                                      if (await _call(context, 'verifyPayment',
                                              {'paymentId': id}) &&
                                          context.mounted) {
                                        await refresh();
                                      }
                                    },
                                    label: const Text('Verify'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    icon: const Icon(Icons.close),
                                    style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.danger),
                                    onPressed: () async {
                                      if (!await stepUp(context) ||
                                          !context.mounted) {
                                        return;
                                      }
                                      if (await _call(
                                              context, 'rejectPayment', {
                                            'paymentId': id,
                                            'reason': 'Reference did not match',
                                          }) &&
                                          context.mounted) {
                                        await refresh();
                                      }
                                    },
                                    label: const Text('Reject'),
                                  ),
                                ),
                              ]),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            bottomNavigationBar: const AdminNav(index: 2),
          ));
}

class AdminCustomersScreen extends StatelessWidget {
  const AdminCustomersScreen({super.key});

  @override
  Widget build(BuildContext context) => AdminGate(
      builder: (_) => Scaffold(
            appBar: _adminBar(context, 'Customers', 'Customer management'),
            body: _AdminRecordsView(
              functionName: 'listAdminCustomers',
              builder: (_, customers, refresh) => RefreshIndicator(
                onRefresh: refresh,
                child: customers.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 100),
                          Center(child: Text('No customer accounts found.')),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: customers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final data = customers[index];
                          final name = (data['name'] as String?)?.trim();
                          final displayName =
                              name == null || name.isEmpty ? 'Customer' : name;
                          final contactDetails = [
                            if ((data['email'] as String?)?.isNotEmpty == true)
                              data['email'] as String,
                            if ((data['mobile'] as String?)?.isNotEmpty == true)
                              data['mobile'] as String,
                          ].join(' • ');
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.tint,
                                child: Text(displayName[0].toUpperCase(),
                                    style: const TextStyle(
                                        color: AppColors.primary)),
                              ),
                              title: Text(displayName),
                              subtitle: Text(contactDetails.isEmpty
                                  ? 'Contact details unavailable'
                                  : contactDetails),
                              trailing: const Icon(Icons.verified_user_outlined,
                                  color: AppColors.primary),
                            ),
                          );
                        },
                      ),
              ),
            ),
            bottomNavigationBar: const AdminNav(index: 3),
          ));
}

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => AdminGate(
      builder: (_) => Scaffold(
            appBar: _adminBar(context, 'Service requests', 'Marketplace'),
            body: _AdminRecordsView(
              functionName: 'listAdminRequests',
              builder: (_, requests, refresh) => RefreshIndicator(
                onRefresh: refresh,
                child: requests.isEmpty
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(height: 100),
                          Center(child: Text('No service requests yet.')),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: requests.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final data = requests[index];
                          return Card(
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: AppColors.tint,
                                child: Icon(Icons.handyman_outlined,
                                    color: AppColors.primary),
                              ),
                              title: Text(
                                  data['category'] as String? ?? 'Service'),
                              subtitle: Text(
                                '${data['status'] ?? 'unknown'} • ${data['description'] ?? 'No details'}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                pkr(data['proposedPrice'] ?? 0),
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
            bottomNavigationBar: const AdminNav(index: 4),
          ));
}

class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});

  @override
  Widget build(BuildContext context) => AdminGate(
        builder: (_) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: 'Back to dashboard',
              onPressed: () => context.go('/admin'),
              icon: const Icon(Icons.arrow_back),
            ),
            title: const Text('More admin tools'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _AdminShortcut(
                icon: Icons.engineering_outlined,
                title: 'Worker management',
                subtitle: 'Review status and suspend or reactivate workers',
                onTap: () => context.go('/admin/workers'),
              ),
              _AdminShortcut(
                icon: Icons.insights_outlined,
                title: 'Marketplace analytics',
                subtitle: 'Live counts for users, workers, requests and chats',
                onTap: () => context.go('/admin/analytics'),
              ),
              _AdminShortcut(
                icon: Icons.receipt_long_outlined,
                title: 'Admin activity',
                subtitle: 'Review recent changes made through admin tools',
                onTap: () => context.go('/admin/audit'),
              ),
              _AdminShortcut(
                icon: Icons.phonelink_setup,
                title: 'Move admin to a new phone',
                subtitle: 'Generate a one-time transfer code',
                onTap: () => context.go('/admin/device-transfer'),
              ),
            ],
          ),
        ),
      );
}

class AdminWorkersScreen extends StatelessWidget {
  const AdminWorkersScreen({super.key});

  @override
  Widget build(BuildContext context) => AdminGate(
        builder: (_) => Scaffold(
          appBar: _adminBar(context, 'Worker management', 'Approvals'),
          body: _AdminRecordsView(
            functionName: 'listAdminWorkers',
            builder: (_, workers, refresh) => RefreshIndicator(
              onRefresh: refresh,
              child: workers.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('No worker accounts found.')),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: workers.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final worker = workers[index];
                        final id = worker['id'] as String;
                        final status = worker['status'] as String? ?? 'unknown';
                        final name = (worker['displayName'] as String?)?.trim();
                        final displayName =
                            name == null || name.isEmpty ? 'Worker' : name;
                        final canApprove = status == 'under_review';
                        final canSuspend = status == 'approved';
                        final canReactivate = status == 'suspended';
                        final action = canApprove
                            ? 'approveWorker'
                            : 'setAdminWorkerStatus';
                        final actionData = canApprove
                            ? <String, dynamic>{'workerId': id}
                            : <String, dynamic>{
                                'workerId': id,
                                'status': canSuspend ? 'suspended' : 'approved',
                              };
                        final actionLabel = canApprove
                            ? 'Approve'
                            : canSuspend
                                ? 'Suspend'
                                : 'Reactivate';
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.tint,
                              child: Text(displayName[0].toUpperCase()),
                            ),
                            title: Text(displayName),
                            subtitle: Text(
                              '${worker['mainTrade'] ?? 'No service'} • '
                              '${worker['areaLabel'] ?? 'Location not set'}\n'
                              'Status: $status • '
                              '${worker['available'] == true ? 'Available' : 'Unavailable'}'
                              '${worker['feeRequired'] == true ? ' • Fee: ${worker['feeStatus'] ?? 'unknown'}' : ''}',
                            ),
                            isThreeLine: true,
                            trailing: (canApprove ||
                                    canSuspend ||
                                    canReactivate)
                                ? TextButton(
                                    onPressed: () async {
                                      if (!await stepUp(context) ||
                                          !context.mounted) {
                                        return;
                                      }
                                      if (await _call(
                                              context, action, actionData) &&
                                          context.mounted) {
                                        await refresh();
                                      }
                                    },
                                    child: Text(actionLabel),
                                  )
                                : Text(status,
                                    style: const TextStyle(
                                        color: AppColors.textSecondary)),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      );
}

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  late Future<Map<String, dynamic>> _analytics;

  @override
  void initState() {
    super.initState();
    _analytics = _load();
  }

  Future<Map<String, dynamic>> _load() async {
    final result = await adminCallable('getAdminAnalytics');
    return Map<String, dynamic>.from(result as Map);
  }

  void _refresh() => setState(() => _analytics = _load());

  @override
  Widget build(BuildContext context) => AdminGate(
        builder: (_) => Scaffold(
          appBar: _adminBar(context, 'Marketplace analytics', 'Dashboard',
              onRefresh: _refresh),
          body: FutureBuilder<Map<String, dynamic>>(
            future: _analytics,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_outlined,
                            size: 40, color: AppColors.danger),
                        const SizedBox(height: 12),
                        const Text('Analytics could not be loaded'),
                        const SizedBox(height: 8),
                        Text('${snapshot.error}', textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data!;
              int count(String key) => data[key] is int ? data[key] as int : 0;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.35,
                    children: [
                      _Kpi(Icons.people_outline, 'Users', count('users')),
                      _Kpi(Icons.engineering_outlined, 'Workers',
                          count('workers')),
                      _Kpi(Icons.verified_outlined, 'Approved workers',
                          count('approvedWorkers')),
                      _Kpi(Icons.pending_actions, 'Pending approvals',
                          count('pendingWorkers'),
                          warn: true),
                      _Kpi(Icons.assignment_outlined, 'All requests',
                          count('requests')),
                      _Kpi(Icons.work_outline, 'Open requests',
                          count('openRequests'),
                          warn: true),
                      _Kpi(Icons.chat_bubble_outline, 'Chats', count('chats')),
                      _Kpi(Icons.payments_outlined, 'Pending payments',
                          count('pendingPayments'),
                          warn: true),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Counts reflect current Firestore records; they are not historical trends.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              );
            },
          ),
        ),
      );
}

class AdminAuditScreen extends StatelessWidget {
  const AdminAuditScreen({super.key});

  @override
  Widget build(BuildContext context) => AdminGate(
        builder: (_) => Scaffold(
          appBar: _adminBar(context, 'Admin activity', 'Audit'),
          body: _AdminRecordsView(
            functionName: 'listAdminAuditLog',
            builder: (_, entries, refresh) => RefreshIndicator(
              onRefresh: refresh,
              child: entries.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('No admin activity recorded yet.')),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, index) {
                        final entry = entries[index];
                        final rawDate = entry['at'] as String?;
                        final date = rawDate == null
                            ? 'Time unavailable'
                            : DateTime.tryParse(rawDate)
                                    ?.toLocal()
                                    .toString() ??
                                rawDate;
                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.receipt_long_outlined,
                                color: AppColors.primary),
                            title: Text(entry['action'] as String? ?? 'Action'),
                            subtitle: Text(
                              '$date\n${entry['actorRole'] ?? 'Admin'} • '
                              '${entry['actorId'] ?? 'Unknown account'}',
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      );
}
