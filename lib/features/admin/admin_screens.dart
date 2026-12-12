import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/data/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/widgets.dart';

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
  void initState() { super.initState(); _ch.invokeMethod('enable').catchError((_) {}); }
  @override
  void dispose() { _ch.invokeMethod('disable').catchError((_) {}); super.dispose(); }
  @override
  Widget build(BuildContext context) => widget.child;
}

/// Role gate. The real protection is on the server (Cloud Functions + Firestore rules);
/// this only hides screens that the account may not open (SRS FR-ADM-M1, M3).
class AdminGate extends ConsumerWidget {
  const AdminGate({super.key, required this.module, required this.builder});
  final String module; final WidgetBuilder builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(adminClaimsProvider).when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, __) => const Scaffold(body: Center(child: Text('Not available'))),
        data: (c) {
          final role = c?['adminRole'] as String?;
          final mods = List<String>.from(c?['adminModules'] ?? const []);
          final ok = role == 'superAdmin' || (role != null && mods.contains(module));
          if (!ok) return const Scaffold(body: Center(child: Text('Not available')));
          return SecureScreen(child: Builder(builder: builder));
        },
      );
}

PreferredSizeWidget _adminBar(String title, String role) => PreferredSize(
      preferredSize: const Size.fromHeight(96),
      child: Container(
        color: AppColors.primaryPressed, padding: const EdgeInsets.fromLTRB(16, 44, 16, 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(children: [_pill(Icons.shield_outlined, role), const SizedBox(width: 8), _pill(Icons.timer_outlined, 'Session 30:00')]),
        ]),
      ),
    );

Widget _pill(IconData i, String t) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(14)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(i, size: 14, color: Colors.white), const SizedBox(width: 6), Text(t, style: const TextStyle(color: Colors.white, fontSize: 12))]));

/// Step-up confirmation: re-enter the admin password (SRS FR-SENS-02). TOTP can replace this later.
Future<bool> stepUp(BuildContext context) async {
  final c = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Confirm it is you'),
      content: TextField(controller: c, obscureText: true, decoration: const InputDecoration(hintText: 'Admin password')),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm'))],
    ),
  );
  if (ok != true) return false;
  try {
    final u = FirebaseAuth.instance.currentUser!;
    await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: c.text));
    return true;
  } catch (_) { return false; }
}

Future<void> _call(BuildContext context, String fn, Map<String, dynamic> data) async {
  try {
    await FirebaseFunctions.instance.httpsCallable(fn).call(data);
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Done')));
  } on FirebaseFunctionsException catch (e) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Refused by the server')));
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.icon, this.label, this.query, {this.warn = false});
  final IconData icon; final String label; final Query<Map<String, dynamic>> query; final bool warn;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: warn ? const Color(0xFFFFF3D6) : AppColors.tint, borderRadius: BorderRadius.circular(11)), child: Icon(icon, size: 20, color: warn ? const Color(0xFFB26A00) : AppColors.primary)),
          const SizedBox(height: 8),
          FutureBuilder<AggregateQuerySnapshot>(future: query.count().get(), builder: (_, s) => Text('${s.data?.count ?? '…'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        ])),
      );
}

/// SCR-123 Admin dashboard
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instance;
    return AdminGate(module: 'dashboard', builder: (_) => Scaffold(
      appBar: _adminBar('Dashboard', 'Admin'),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GridView.count(crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.35, children: [
          _Kpi(Icons.people_outline, 'Users', db.collection('users')),
          _Kpi(Icons.engineering_outlined, 'Workers', db.collection('workers').where('status', isEqualTo: 'approved')),
          _Kpi(Icons.pending_actions, 'Pending approvals', db.collection('workers').where('status', isEqualTo: 'under_review'), warn: true),
          _Kpi(Icons.payments_outlined, 'Fee payments to review', db.collection('feePayments').where('status', isEqualTo: 'pending'), warn: true),
        ]),
        const SizedBox(height: 14),
        const Text('Live request feed', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: db.collection('requests').orderBy('createdAt', descending: true).limit(5).snapshots(),
          builder: (_, s) => Column(children: [for (final d in s.data?.docs ?? []) Card(child: ListTile(title: Text('${d['category']} • ${pkr(d['proposedPrice'] ?? 0)}'), subtitle: Text('${d['notifiedCount'] ?? 0} workers alerted')))]),
        ),
      ]),
      bottomNavigationBar: const AdminNav(index: 0),
    ));
  }
}

class AdminNav extends StatelessWidget {
  const AdminNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: index, backgroundColor: Colors.white, indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go(['/admin', '/admin/approvals', '/admin/payments', '/screen/149', '/screen/129'][i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Dashboard'), NavigationDestination(icon: Icon(Icons.how_to_reg_outlined), label: 'Approvals'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), label: 'Payments'), NavigationDestination(icon: Icon(Icons.support_agent), label: 'Support'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      );
}

/// SCR-125 Worker approvals queue
class AdminApprovalsScreen extends StatelessWidget {
  const AdminApprovalsScreen({super.key});
  @override
  Widget build(BuildContext context) => AdminGate(module: 'approvals', builder: (_) => Scaffold(
        appBar: _adminBar('Worker approvals', 'Operations'),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('workers').where('status', isEqualTo: 'under_review').snapshots(),
          builder: (c, s) {
            final docs = s.data?.docs ?? [];
            if (docs.isEmpty) return const Center(child: Text('No applications to review'));
            return ListView.separated(padding: const EdgeInsets.all(16), itemCount: docs.length, separatorBuilder: (_, __) => const SizedBox(height: 10), itemBuilder: (_, i) {
              final d = docs[i];
              return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
                Row(children: [CircleAvatar(backgroundColor: AppColors.tint, child: Text((d['displayName'] ?? '?')[0])), const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(d['displayName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700)), Text('${d['mainTrade']} • ${d['areaLabel'] ?? ''}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))]))]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: FilledButton(onPressed: () async { if (await stepUp(context)) await _call(context, 'approveWorker', {'workerId': d.id}); }, child: const Text('Approve'))),
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger), onPressed: () async { if (await stepUp(context)) await _call(context, 'rejectWorker', {'workerId': d.id, 'reason': 'Please check your details and resubmit'}); }, child: const Text('Reject'))),
                ]),
              ])));
            });
          },
        ),
        bottomNavigationBar: const AdminNav(index: 1),
      ));
}

/// SCR-137 Payment review queue
class AdminPaymentsScreen extends StatelessWidget {
  const AdminPaymentsScreen({super.key});
  @override
  Widget build(BuildContext context) => AdminGate(module: 'payments', builder: (_) => Scaffold(
        appBar: _adminBar('Payments', 'Payments Reviewer'),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('feePayments').where('status', isEqualTo: 'pending').snapshots(),
          builder: (c, s) {
            final docs = s.data?.docs ?? [];
            if (docs.isEmpty) return const Center(child: Text('No payments to review'));
            return ListView.separated(padding: const EdgeInsets.all(16), itemCount: docs.length, separatorBuilder: (_, __) => const SizedBox(height: 10), itemBuilder: (_, i) {
              final d = docs[i];
              return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(d['workerName'] ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)), Text(pkr(d['amount'] ?? 0), style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 17))]),
                Text('${d['method']} • Ref ${d['reference']}', style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 6),
                const Text('Match it with the merchant statement before verifying. A screenshot alone is not proof.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: FilledButton.icon(icon: const Icon(Icons.check), onPressed: () async { if (await stepUp(context)) await _call(context, 'verifyPayment', {'paymentId': d.id}); }, label: const Text('Verify'))),
                  const SizedBox(width: 10),
                  Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.close), style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger), onPressed: () async { if (await stepUp(context)) await _call(context, 'rejectPayment', {'paymentId': d.id, 'reason': 'Reference did not match'}); }, label: const Text('Reject'))),
                ]),
              ])));
            });
          },
        ),
        bottomNavigationBar: const AdminNav(index: 2),
      ));
}
