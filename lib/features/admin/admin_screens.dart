import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/audit.dart';
import '../../core/data/registration_fee.dart' show registrationFeeInputError;
import '../../core/data/trade_approval.dart';
import '../../core/data/category_icons.dart';
import '../../core/data/request_options.dart';
import '../../core/data/worker_report.dart' show buildSimplePdf;
import '../../core/download/download.dart' show saveExportFile;
import '../../core/data/support_logic.dart';
import '../../core/data/journey_logic.dart'
    show approvalNeedsFeeOverride, feeStatusInfo, paymentStatusInfo;
import '../../core/profile_photo.dart';
import '../../core/data/journey_logic.dart' show statusLabel;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/registration_fee_gate.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import 'admin_core.dart';
import 'admin_wallet.dart' show WalletFundingList;
import '../../core/widgets/pull_to_refresh.dart';
import '../../core/data/request_details.dart';
import 'admin_price_guides.dart';
import 'admin_verification.dart';

export 'admin_core.dart'
    show AdminGate, AdminNav, AdminSession, SecureScreen, stepUp;

/// Proper admin dashboard (v5.1.2, private Admin build only).
/// Bottom nav: Dashboard, Approvals, Payments, Support, More.
/// Every module reads real Firestore data only: friendly empty
/// states when there is no data, and genuine error states with
/// retry when a stream/query fails or the backend is not
/// configured.

// ------------------------------------------------------------ dashboard

/// Live dashboard figures, aggregated from Firestore in
/// [_loadDashboard]. There is no sample instance: when the backend
/// cannot be read the screen shows an error state instead.
class AdminDashboardData {
  const AdminDashboardData({
    required this.totalUsers,
    required this.customers,
    required this.workers,
    required this.pendingApprovals,
    required this.pendingPayments,
    required this.openRequests,
    required this.activeBookings,
    required this.completedJobs,
    required this.feesCollected,
    required this.requestsLast7Days,
    required this.requestsByCategory,
    required this.activity,
    this.openDisputes = 0,
    this.openTickets = 0,
    this.partialNote = '',
  });

  final int totalUsers;
  final int customers;
  final int workers;
  final int pendingApprovals;
  final int pendingPayments;
  final int openRequests;
  final int activeBookings;
  final int completedJobs;
  final num feesCollected;
  final int openDisputes;
  final int openTickets;

  /// (day label, count) oldest → today.
  final List<(String, num)> requestsLast7Days;

  /// (category, count) largest first.
  final List<(String, num)> requestsByCategory;

  /// (title, subtitle) recent activity rows.
  final List<(String, String)> activity;

  /// Set when some real counts could not be read (module not
  /// granted / rules not deployed): shown plainly above the KPIs so
  /// a partial real dashboard is never mistaken for complete data.
  final String partialNote;
}

Future<AdminDashboardData> _loadDashboard() async {
  final db = FirebaseFirestore.instance;
  // Each count is read independently: one refused query (a module
  // this admin was not granted, rules not deployed yet) must not
  // throw the whole dashboard away. Only when Firestore is
  // unreachable for every count does the screen show its error
  // state.
  var failures = 0;
  final failedLabels = <String>[];
  Future<int> count(String label, Query<Map<String, dynamic>> q) async {
    try {
      return (await q.count().get()).count ?? 0;
    } catch (e) {
      failures++;
      failedLabels.add(label);
      logLoadError('admin dashboard count: $label', e);
      return 0;
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>?> docs(
      String label, Query<Map<String, dynamic>> q) async {
    try {
      return await q.get();
    } catch (e) {
      failures++;
      failedLabels.add(label);
      logLoadError('admin dashboard docs: $label', e);
      return null;
    }
  }

  final since = DateTime.now().subtract(const Duration(days: 6));
  final sinceDay = DateTime(since.year, since.month, since.day);
  final results = await Future.wait<dynamic>([
    count('total users', db.collection('users')),
    count('customers',
        db.collection('users').where('roles', arrayContains: 'customer')),
    count('approved workers',
        db.collection('workers').where('status', isEqualTo: 'approved')),
    count('pending approvals',
        db.collection('workers').where('status', isEqualTo: 'under_review')),
    count('pending fee payments',
        db.collection('feePayments').where('status', isEqualTo: 'pending')),
    count('open requests',
        db.collection('requests').where('status', isEqualTo: 'open')),
    count(
        'active bookings',
        db
            .collection('bookings')
            .where('status', whereIn: ['booked', 'on_the_way', 'in_progress'])),
    count('completed jobs',
        db.collection('bookings').where('status', isEqualTo: 'completed')),
    count('open disputes',
        db.collection('disputes').where('status', isEqualTo: 'open')),
    count(
        'open tickets',
        db
            .collection('supportTickets')
            .where('status', whereIn: ['open', 'pending', 'in_progress'])),
    // Exact total via server aggregate (Stage 4): the old
    // limit(500) document fold silently under-reported fees once
    // more than 500 payments were verified. The sum aggregate
    // needs a composite index (status + amount) that is not
    // deployed in every project, so on failure fall back to an
    // exact paginated document sum (status uses the automatic
    // single-field index) instead of showing fees as 0.
    (() async {
      try {
        final snap = await db
            .collection('feePayments')
            .where('status', whereIn: ['verified', 'approved'])
            .aggregate(sum('amount'))
            .get();
        return snap.getSum('amount') ?? 0;
      } catch (e) {
        logLoadError('admin dashboard fees sum aggregate', e);
        try {
          num total = 0;
          Query<Map<String, dynamic>> page = db
              .collection('feePayments')
              .where('status', whereIn: ['verified', 'approved'])
              .orderBy(FieldPath.documentId)
              .limit(500);
          while (true) {
            final snap = await page.get();
            for (final d in snap.docs) {
              final amount = d.data()['amount'];
              if (amount is num) total += amount;
            }
            if (snap.docs.length < 500) break;
            page = db
                .collection('feePayments')
                .where('status', whereIn: ['verified', 'approved'])
                .orderBy(FieldPath.documentId)
                .startAfterDocument(snap.docs.last)
                .limit(500);
          }
          return total;
        } catch (e2) {
          failures++;
          failedLabels.add('fees collected');
          logLoadError('admin dashboard fees sum fallback', e2);
          return 0;
        }
      }
    })(),
    docs(
        'recent requests',
        db
            .collection('requests')
            .where('createdAt',
                isGreaterThanOrEqualTo: Timestamp.fromDate(sinceDay))
            .orderBy('createdAt', descending: true)
            .limit(500)),
    docs(
        'recent activity',
        db
            .collection('auditLog')
            .orderBy('createdAt', descending: true)
            .limit(5)),
    count(
        'pending wallet top-ups',
        db
            .collection('walletFundingRequests')
            .where('status', isEqualTo: 'pending')),
    // Exact per-day request counts (Stage 4): the 7-day chart no
    // longer depends on the 500-document sample below.
    for (var i = 0; i < 7; i++)
      count(
          'requests per day',
          db
              .collection('requests')
              .where('createdAt',
                  isGreaterThanOrEqualTo:
                      Timestamp.fromDate(sinceDay.add(Duration(days: i))))
              .where('createdAt',
                  isLessThan:
                      Timestamp.fromDate(sinceDay.add(Duration(days: i + 1))))),
  ]);
  const totalQueries = 21;
  if (failures >= totalQueries) {
    // Firestore unreachable / rules refusing everything: surface a
    // real error with retry, never silent zeros.
    throw StateError('dashboard unreachable');
  }

  final fees = results[10] as num;
  final recentRequests =
      (results[11] as QuerySnapshot<Map<String, dynamic>>?)?.docs ?? const [];

  const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final perDay = <(String, num)>[];
  for (var i = 0; i < 7; i++) {
    final day = sinceDay.add(Duration(days: i));
    perDay.add((dayNames[day.weekday - 1], results[14 + i] as int));
  }
  final catCounts = <String, int>{};
  for (final d in recentRequests) {
    final c = adminStr(d.data(), 'category', 'Other');
    catCounts[c] = (catCounts[c] ?? 0) + 1;
  }
  final byCategory = (catCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)))
      .take(6)
      .map((e) => (e.key, e.value as num))
      .toList();

  final auditDocs =
      (results[12] as QuerySnapshot<Map<String, dynamic>>?)?.docs ?? const [];
  final activity = auditDocs.isNotEmpty
      ? auditDocs
          .map((d) => (
                statusLabel(adminStr(d.data(), 'action', 'Admin action')),
                [
                  adminStr(d.data(), 'actorEmail'),
                  fmtAdminDate(d.data()['createdAt']),
                ].where((s) => s.isNotEmpty).join(' \u2022 ')
              ))
          .toList()
      : recentRequests
          .take(5)
          .map((d) => (
                'New request \u2014 ${adminStr(d.data(), 'category')}',
                budgetLabel(d.data())
              ))
          .toList();

  // An empty real backend shows real zeros and empty states.
  return AdminDashboardData(
    totalUsers: results[0] as int,
    customers: results[1] as int,
    workers: results[2] as int,
    pendingApprovals: results[3] as int,
    pendingPayments: (results[4] as int) + (results[13] as int),
    openRequests: results[5] as int,
    activeBookings: results[6] as int,
    completedJobs: results[7] as int,
    openDisputes: results[8] as int,
    openTickets: results[9] as int,
    feesCollected: fees,
    requestsLast7Days: perDay,
    requestsByCategory: byCategory,
    activity: activity,
    partialNote: [
      if (failures > 0)
        'Some counts could not be read ($failures of $totalQueries: '
            '${failedLabels.join(', ')}) and show as 0. Check the '
            'admin modules on this account and that the latest '
            'Firestore rules are deployed.',
      if (recentRequests.length >= 500)
        'Category breakdown is based on the newest 500 requests '
            'from the last 7 days; totals and the daily chart are exact.',
    ].join(' '),
  );
}

/// Pure dashboard body (unit-testable at 360×740 without Firebase).
class AdminDashboardBody extends StatelessWidget {
  const AdminDashboardBody({super.key, required this.data, this.onRetry});
  final AdminDashboardData data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final maxCat =
        data.requestsByCategory.fold<num>(1, (m, r) => r.$2 > m ? r.$2 : m);
    return HunarPullToRefresh(
        onRefresh: () async => onRetry?.call(),
        child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 20),
            children: [
              if (data.partialNote.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Card(
                    color: AppColors.warningTint,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        const Icon(Icons.warning_amber_outlined,
                            color: AppColors.warningText),
                        const SizedBox(width: 10),
                        Expanded(child: Text(data.partialNote)),
                        if (onRetry != null)
                          TextButton.icon(
                            onPressed: onRetry,
                            icon: const Icon(Icons.refresh, size: 17),
                            label: const Text('Retry'),
                          ),
                      ]),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AdminSectionTitle('Overview',
                          icon: Icons.grid_view_outlined,
                          trailing: onRetry == null
                              ? null
                              : IconButton(
                                  tooltip: 'Refresh',
                                  icon: const Icon(Icons.refresh,
                                      color: AppColors.primary),
                                  onPressed: onRetry,
                                )),
                      const Text(
                          'Platform figures — pull to refresh; auto-refreshes every 2 minutes',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 12.5)),
                      const SizedBox(height: 12),
                      GridView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        // Two columns on phones, more on wide screens.
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 230,
                            mainAxisExtent:
                                84 + MediaQuery.textScalerOf(context).scale(74),
                            mainAxisSpacing: AppSpace.md,
                            crossAxisSpacing: AppSpace.md),
                        children: [
                          AdminKpiCard(
                              icon: Icons.people_outline,
                              label: 'Total users',
                              value: '${data.totalUsers}',
                              onTap: () => context.push('/admin/users')),
                          AdminKpiCard(
                              icon: Icons.person_outline,
                              label: 'Customers',
                              value: '${data.customers}',
                              onTap: () => context.push('/admin/users')),
                          AdminKpiCard(
                              icon: Icons.engineering_outlined,
                              label: 'Approved workers',
                              value: '${data.workers}',
                              onTap: () => context.push('/admin/workers')),
                          AdminKpiCard(
                              icon: Icons.pending_actions,
                              label: 'Pending approvals',
                              value: '${data.pendingApprovals}',
                              warn: data.pendingApprovals > 0,
                              onTap: () => context.go('/admin/approvals')),
                          AdminKpiCard(
                              icon: Icons.payments_outlined,
                              label: 'Payments to review',
                              value: '${data.pendingPayments}',
                              warn: data.pendingPayments > 0,
                              onTap: () => context.go('/admin/payments')),
                          AdminKpiCard(
                              icon: Icons.assignment_outlined,
                              label: 'Open requests',
                              value: '${data.openRequests}',
                              onTap: () => context.push('/admin/requests')),
                          AdminKpiCard(
                              icon: Icons.event_available_outlined,
                              label: 'Active bookings',
                              value: '${data.activeBookings}',
                              onTap: () => context.push('/admin/bookings')),
                          AdminKpiCard(
                              icon: Icons.gavel_outlined,
                              label: 'Open disputes',
                              value: '${data.openDisputes}',
                              warn: data.openDisputes > 0,
                              onTap: () => context.push('/admin/disputes')),
                          AdminKpiCard(
                              icon: Icons.confirmation_number_outlined,
                              label: 'Open tickets',
                              value: '${data.openTickets}',
                              warn: data.openTickets > 0,
                              onTap: () => context.go('/admin/support')),
                          AdminKpiCard(
                              icon: Icons.task_alt_outlined,
                              label: 'Completed jobs',
                              value: '${data.completedJobs}',
                              onTap: () => context.push('/admin/bookings')),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [
                            AppColors.primary,
                            AppColors.primaryPressed
                          ]),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x2E0A5C35),
                                blurRadius: 14,
                                offset: Offset(0, 6)),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            leading: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(13)),
                              child: const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.white),
                            ),
                            title: const Text('Registration fees collected',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600)),
                            subtitle: const Text(
                                'Tap to view collected payments',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                            trailing:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Flexible(
                                child: Text(pkr(data.feesCollected),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white)),
                              ),
                              const Icon(Icons.chevron_right,
                                  color: Colors.white),
                            ]),
                            // Collected-fees history (same verified/
                            // approved feePayments the total sums),
                            // not the pending-review queue.
                            onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const AdminCollectedFeesScreen())),
                          ),
                        ),
                      ),
                      const AdminSectionTitle('Requests — last 7 days',
                          icon: Icons.bar_chart_outlined),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
                          child: AdminBarChart(bars: data.requestsLast7Days),
                        ),
                      ),
                      const AdminSectionTitle('Requests by category',
                          icon: Icons.category_outlined),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: data.requestsByCategory.isEmpty
                              ? const Text('No category data yet.',
                                  style:
                                      TextStyle(color: AppColors.textSecondary))
                              : Column(children: [
                                  for (final (label, value)
                                      in data.requestsByCategory)
                                    AdminHBar(
                                        label: label,
                                        value: value,
                                        max: maxCat),
                                ]),
                        ),
                      ),
                      const AdminSectionTitle('Quick actions',
                          icon: Icons.bolt_outlined),
                      if (adminCan('approvals'))
                        const AdminModuleTile(
                            icon: Icons.how_to_reg_outlined,
                            title: 'Worker approvals',
                            route: '/admin/approvals'),
                      if (adminCan('payments'))
                        const AdminModuleTile(
                            icon: Icons.payments_outlined,
                            title: 'Fee payments review',
                            route: '/admin/payments'),
                      if (adminCan('announcements'))
                        const AdminModuleTile(
                            icon: Icons.campaign_outlined,
                            title: 'Send announcement',
                            route: '/admin/announcements'),
                      if (adminCan('support'))
                        const AdminModuleTile(
                            icon: Icons.support_agent,
                            title: 'Support tickets',
                            route: '/admin/support'),
                      const AdminSectionTitle('Recent activity',
                          icon: Icons.history_outlined),
                      if (data.activity.isEmpty)
                        const Text('No activity yet.',
                            style: TextStyle(color: AppColors.textSecondary))
                      else
                        Card(
                          child: Column(children: [
                            for (var i = 0; i < data.activity.length; i++) ...[
                              if (i > 0) const Divider(height: 1, indent: 70),
                              ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: const BoxDecoration(
                                      color: AppColors.tint,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.history_outlined,
                                      color: AppColors.primary, size: 20),
                                ),
                                title: Text(data.activity[i].$1,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                subtitle: data.activity[i].$2.isEmpty
                                    ? null
                                    : Text(data.activity[i].$2),
                              ),
                            ],
                          ]),
                        ),
                    ]),
              ),
            ]));
  }
}

/// SCR-123 Admin dashboard.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboardScreen> {
  int _retry = 0;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Stage 4: the dashboard used to hold SEVEN whole-collection
    // snapshots() listeners (every fee/worker/request/booking/...
    // document) just to trigger a reload — unbounded reads on
    // Spark. Figures now refresh on pull-to-refresh, the refresh
    // button, and every 2 minutes while the dashboard is open.
    if (adminBackendReady) {
      _refreshTimer = Timer.periodic(const Duration(minutes: 2), (_) {
        if (mounted) setState(() => _retry++);
      });
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'dashboard',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Dashboard',
              actions: const [AdminNeedsAttentionBell()]),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : FutureBuilder<AdminDashboardData>(
                  key: ValueKey(_retry),
                  future: _loadDashboard(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin dashboard', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load the dashboard',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    return AdminDashboardBody(
                        data: snap.data!,
                        onRetry: () => setState(() => _retry++));
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 0),
        ),
      );
}

/// One collected registration-fee payment, newest first. Pure
/// sorting/summing/lines so the history and its PDF export are
/// unit-testable without Firebase.
List<Map<String, dynamic>> sortedCollectedFees(
    List<Map<String, dynamic>> rows) {
  DateTime when(Map<String, dynamic> m) =>
      parseAdminDate(m['reviewedAt']) ??
      parseAdminDate(m['createdAt']) ??
      DateTime.fromMillisecondsSinceEpoch(0);
  return [...rows]..sort((a, b) => when(b).compareTo(when(a)));
}

num collectedFeesTotal(List<Map<String, dynamic>> rows) =>
    rows.fold<num>(0, (total, m) => total + adminNum(m, 'amount'));

/// PDF lines for the collected-fees history (buildSimplePdf is
/// ASCII-only, so separators stay plain).
List<String> collectedFeePdfLines(List<Map<String, dynamic>> rows,
    {DateTime? generatedAt}) {
  final sorted = sortedCollectedFees(rows);
  final stamp = (generatedAt ?? DateTime.now()).toIso8601String();
  return [
    'Hunar - Registration Fees Collected',
    'Generated: ${stamp.substring(0, 10)}',
    'Payments: ${sorted.length}   Total: ${pkr(collectedFeesTotal(sorted))}',
    '',
    'Date | Worker | Amount | Method | Reference | Status',
    for (final m in sorted)
      '${fmtAdminDate(m['reviewedAt'] ?? m['createdAt'])} | '
          '${adminStr(m, 'workerName', 'Worker')} | '
          '${pkr(adminNum(m, 'amount'))} | '
          '${adminStr(m, 'method', '-')} | '
          '${adminStr(m, 'reference', '-')} | '
          '${statusLabel(adminStr(m, 'status'))}',
    if (sorted.isEmpty) 'No collected registration fees yet.',
  ];
}

/// Pure collected-fees history body (unit-testable without Firebase).
class AdminCollectedFeesBody extends StatelessWidget {
  const AdminCollectedFeesBody(
      {super.key, required this.rows, this.onExportPdf, this.capped = false});
  final List<Map<String, dynamic>> rows;
  final VoidCallback? onExportPdf;

  /// True when the bounded query hit its cap: say so, never truncate
  /// silently.
  final bool capped;

  @override
  Widget build(BuildContext context) {
    final sorted = sortedCollectedFees(rows);
    return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Total collected',
                            style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5)),
                      ]),
                ),
                Flexible(
                  child: Text(pkr(collectedFeesTotal(sorted)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 6),
          Text(
              '${sorted.length} collected '
              '${sorted.length == 1 ? 'payment' : 'payments'}'
              '${capped ? ' (showing the first ${sorted.length}; older payments are not listed here)' : ''}',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12.5)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Export PDF'),
              onPressed: onExportPdf,
            ),
          ),
          const SizedBox(height: 12),
          if (sorted.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No collected registration fees yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            for (final m in sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                      adminStr(m, 'workerName', 'Worker'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15)),
                                ),
                                const SizedBox(width: 8),
                                Text(pkr(adminNum(m, 'amount')),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                        fontSize: 16)),
                              ]),
                          const SizedBox(height: 4),
                          Text(
                              [
                                adminStr(m, 'method'),
                                if (adminStr(m, 'reference').isNotEmpty)
                                  'Ref ${adminStr(m, 'reference')}',
                                statusLabel(adminStr(m, 'status')),
                              ].where((v) => v.isNotEmpty).join(' • '),
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5)),
                          if (fmtAdminDate(m['reviewedAt'] ?? m['createdAt'])
                              .isNotEmpty)
                            Text(
                                fmtAdminDate(m['reviewedAt'] ?? m['createdAt']),
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                        ]),
                  ),
                ),
              ),
        ]);
  }
}

/// Registration fees collected: history of the verified/approved
/// feePayments behind the dashboard total, with PDF export reusing
/// the worker-report helpers (buildSimplePdf + saveExportFile).
class AdminCollectedFeesScreen extends StatefulWidget {
  const AdminCollectedFeesScreen({super.key});
  @override
  State<AdminCollectedFeesScreen> createState() => _AdminCollectedFeesState();
}

class _AdminCollectedFeesState extends State<AdminCollectedFeesScreen> {
  int _retry = 0;
  bool _exporting = false;

  Future<void> _exportPdf(List<Map<String, dynamic>> rows) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final saved = await saveExportFile('hunar-registration-fees-$stamp.pdf',
          buildSimplePdf(collectedFeePdfLines(rows)), 'application/pdf');
      if (mounted) adminSnack(context, 'Fees history exported: $saved');
    } catch (e) {
      logLoadError('admin collected fees export', e);
      if (mounted) {
        adminSnack(context, 'Could not export the PDF. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'payments',
        builder: (context) => Scaffold(
          appBar:
              adminBar(context, 'Registration fees collected', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  // Same statuses the dashboard total sums. Unordered
                  // (no composite-index dependency); sorted client-side.
                  stream: FirebaseFirestore.instance
                      .collection('feePayments')
                      .where('status', whereIn: ['verified', 'approved'])
                      .limit(500)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin collected fees', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load collected fees',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .toList();
                    return HunarPullToRefresh(
                        onRefresh: () async {
                          if (mounted) setState(() {});
                        },
                        child: AdminCollectedFeesBody(
                          rows: rows,
                          capped: rows.length >= 500,
                          onExportPdf:
                              _exporting ? null : () => _exportPdf(rows),
                        ));
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 2),
        ),
      );
}

// ------------------------------------------------------------ approvals

/// SCR-125 Worker approvals queue.
class AdminApprovalsScreen extends StatefulWidget {
  const AdminApprovalsScreen({super.key});
  @override
  State<AdminApprovalsScreen> createState() => _AdminApprovalsState();
}

class _AdminApprovalsState extends State<AdminApprovalsScreen> {
  String _q = '';
  int _retry = 0;

  /// Real items decided in this session: hidden immediately
  /// (optimistic), restored if the backend call fails (v5.1.7).
  final Set<String> _hidden = {};
  final Set<String> _busy = {};

  bool _matches(Map<String, dynamic> m) =>
      _q.isEmpty ||
      '${m['displayName']} ${m['mainTrade']} ${m['areaLabel']}'
          .toLowerCase()
          .contains(_q.toLowerCase());

  Future<void> _approve(Map<String, dynamic> m, {required bool feeOn}) async {
    // Nothing is asked while the fee is switched off, but the fee
    // state is still recorded, so older and newer builds agree.
    // v5.1.10: payment never blocks approval. An unverified fee
    // needs an explicit "Approve anyway" confirmation, and the
    // override is audit-logged with the fee state.
    final fee = feeStatusInfo(m);
    final override = approvalNeedsFeeOverride(m);
    if (override && feeOn) {
      final ok = await confirmAdminAction(context,
          title: 'Approve anyway?',
          body: '${adminStr(m, 'displayName', 'This worker')} has not '
              'paid the verified registration fee yet '
              '(fee: ${fee.label.toLowerCase()}). You can approve the '
              'profile now; the fee stays ${fee.label.toLowerCase()} '
              'until it is verified, and this override is recorded '
              'in the audit log.',
          confirmLabel: 'Approve anyway');
      if (!ok || !mounted) return;
    }
    if (!await ensureStepUp(context) || !mounted) return;
    setState(() {
      _hidden.add('${m['id']}');
      _busy.add('${m['id']}');
    });
    final ok = await adminCall(context, 'approveWorker', {'workerId': m['id']},
        doneMessage:
            override && feeOn ? 'Worker approved anyway.' : 'Worker approved.');
    if (mounted)
      setState(() {
        _busy.remove('${m['id']}');
        if (!ok) _hidden.remove('${m['id']}');
      });
  }

  Future<void> _requestInfo(Map<String, dynamic> m) async {
    if (!await ensureStepUp(context) || !mounted) return;
    setState(() {
      _hidden.add('${m['id']}');
      _busy.add('${m['id']}');
    });
    final ok = await adminCall(
        context, 'requestWorkerInfo', {'workerId': m['id']},
        doneMessage: 'Missing-information request sent to the worker.');
    if (mounted)
      setState(() {
        _busy.remove('${m['id']}');
        if (!ok) _hidden.remove('${m['id']}');
      });
  }

  Future<void> _reject(Map<String, dynamic> m) async {
    final reason = await promptReason(context,
        title: 'Reject ${adminStr(m, 'displayName')}?',
        hint: 'The worker will see this reason');
    if (reason == null || !mounted) return;
    if (!await ensureStepUp(context) || !mounted) return;
    setState(() {
      _hidden.add('${m['id']}');
      _busy.add('${m['id']}');
    });
    final ok = await adminCall(
        context, 'rejectWorker', {'workerId': m['id'], 'reason': reason},
        doneMessage: 'Application rejected.');
    if (mounted)
      setState(() {
        _busy.remove('${m['id']}');
        if (!ok) _hidden.remove('${m['id']}');
      });
  }

  Widget _detail(IconData icon, String label, String value) {
    final labelText = Text(label, style: AppType.caption);
    final valueText = Text(value,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 17, color: AppColors.primaryPressed),
        const SizedBox(width: 10),
        if (usesLargeText(context))
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [labelText, valueText]))
        else ...[
          SizedBox(width: 92, child: labelText),
          Expanded(child: valueText),
        ],
      ]),
    );
  }

  Widget _card(Map<String, dynamic> m) {
    final name = adminStr(m, 'displayName', 'Worker');
    final busy = _busy.contains('${m['id']}');
    final identityOk = m['identityCheck'] != null;
    final categories = (m['categories'] as List?)
            ?.map((e) => '$e')
            .where((e) => e.isNotEmpty)
            .join(', ') ??
        '';
    final trade = adminStr(m, 'mainTrade', 'Trade not set');
    final area = adminStr(m, 'areaLabel');
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PhotoAvatar(
                name: name,
                photoData: m['photoData'] as String?,
                photoUrl: m['photoUrl'] as String?,
                backgroundColor: AppColors.tint,
                foregroundColor: AppColors.primaryPressed),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(area.isEmpty ? trade : '$trade  •  $area',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                  if (usesLargeText(context)) ...[
                    const SizedBox(height: 6),
                    const AdminStatusChip('under_review'),
                  ],
                ])),
            if (!usesLargeText(context)) ...[
              const SizedBox(width: 8),
              const AdminStatusChip('under_review'),
            ],
          ]),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          _detail(Icons.work_outline, 'Trade', trade),
          if (categories.isNotEmpty)
            _detail(Icons.handyman_outlined, 'Services', categories),
          if (area.isNotEmpty) _detail(Icons.place_outlined, 'Area', area),
          if (m['experienceYears'] != null)
            _detail(Icons.timeline_outlined, 'Experience',
                '${m['experienceYears']} years'),
          if (m['ratingAvg'] != null)
            _detail(Icons.star_outline, 'Rating',
                '${adminNum(m, 'ratingAvg')} (${adminNum(m, 'reviewCount').toInt()} reviews)'),
          _detail(
              Icons.notes_outlined,
              'About work',
              adminStr(m, 'bio').isEmpty
                  ? 'Not added yet'
                  : adminStr(m, 'bio')),
          if (adminStr(m, 'bio').trim().length < 20)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: Text(
                  'Cannot approve yet: About your work description is '
                  '${adminStr(m, 'bio').trim().length} of 20 characters. '
                  'Tap Request info — the worker adds it in Worker '
                  'Profile, About your work field.',
                  style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600)),
            ),
          AdminWorkerFeeLine(worker: m),
          AdminContactLine(uid: '${m['id']}'),
          _detail(
              Icons.schedule_outlined,
              'Queue',
              waitingLabel(
                  parseAdminDate(m['submittedAt'] ?? m['updatedAt']),
                  DateTime.now())),
          _detail(Icons.badge_outlined, 'Identity',
              identityOk ? 'Checked in person' : 'Not checked yet'),
          const SizedBox(height: 16),
          if (!identityOk) ...[
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                  icon: const Icon(Icons.badge_outlined, size: 19),
                  onPressed: busy
                      ? null
                      : () => recordIdentityCheck(context, '${m['id']}', name),
                  label: const Text('Record identity check')),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: RegistrationFeeGate(
                builder: (context, feeOn) => FilledButton.icon(
                    icon: busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.check_circle_outline, size: 19),
                    onPressed: busy || !identityOk
                        ? null
                        : () => _approve(m, feeOn: feeOn),
                    label: Text(feeOn && approvalNeedsFeeOverride(m)
                        ? 'Approve anyway'
                        : 'Approve worker'))),
          ),
          const SizedBox(height: 10),
          ActionRow(children: [
            OutlinedButton.icon(
                icon: const Icon(Icons.info_outline, size: 18),
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 12)),
                onPressed: busy ? null : () => _requestInfo(m),
                label: const Text('Request info')),
            OutlinedButton.icon(
                icon: const Icon(Icons.close, size: 18),
                style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger)),
                onPressed: busy ? null : () => _reject(m),
                label: const Text('Reject')),
          ]),
        ]),
      ),
    );
  }

  Widget _list(List<Map<String, dynamic>> rows, int total) =>
      HunarPullToRefresh(
          onRefresh: () async {
            if (mounted) setState(() {});
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('Pending worker applications',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                          total == 1
                              ? '1 worker waiting for review'
                              : '$total workers waiting for review',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                    ])),
                TextButton.icon(
                    onPressed: () => context.push('/admin/workers'),
                    icon: const Icon(Icons.groups_outlined, size: 18),
                    label: const Text('All workers')),
              ]),
              const SizedBox(height: 14),
              AdminSearchField(
                  hint: 'Search by name, trade or area',
                  onChanged: (v) => setState(() => _q = v)),
              const SizedBox(height: 8),
              if (rows.isEmpty)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(children: [
                      const Icon(Icons.search_off_outlined,
                          size: 44, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      const Text('No applications match your search.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      if (_q.isNotEmpty)
                        TextButton(
                            onPressed: () => setState(() => _q = ''),
                            child: const Text('Clear search')),
                    ])),
              for (final m in rows)
                Padding(
                    padding: const EdgeInsets.only(top: 12), child: _card(m)),
            ],
          ));

  late final _waitingTrades = pendingTradeApplicationsCount();

  Widget _profiles() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('workers')
                      .where('status', isEqualTo: 'under_review')
                      .limit(100) // bounded (Stage 4) queue page
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin approvals', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load worker approvals',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) {
                      return const Center(
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 14),
                        Text('Loading worker applications…',
                            style: TextStyle(color: AppColors.textSecondary)),
                      ]));
                    }
                    if (snap.data!.docs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.how_to_reg_outlined,
                        title: 'No applications to review',
                        subtitle:
                            'Worker applications will appear here as soon as they arrive.',
                      );
                    }
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where((m) =>
                            m['status'] == 'under_review' &&
                            !_hidden.contains('${m['id']}'))
                        .where(_matches)
                        .toList();
                    return _list(rows, snap.data!.docs.length);
                  },
      );

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'approvals',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Worker approvals'),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : DefaultTabController(
                  length: 2,
                  child: Column(children: [
                    TabBar(tabs: [
                      const Tab(text: 'Profiles'),
                      Tab(
                          child: StreamBuilder<int>(
                              stream: _waitingTrades,
                              builder: (_, n) => Text((n.data ?? 0) == 0
                                  ? 'Trades'
                                  : 'Trades (${n.data})'))),
                    ]),
                    Expanded(
                        child: TabBarView(children: [
                      _profiles(),
                      const AdminTradeApplications(),
                    ])),
                  ]),
                ),
          bottomNavigationBar: const AdminNav(index: 1),
        ),
      );
}

// ------------------------------------------------------------ payments

/// SCR-137 Payment review queue.
class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});
  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsState();
}

class _AdminPaymentsState extends State<AdminPaymentsScreen> {
  String _q = '';
  int _retry = 0;
  final Set<String> _hidden = {};
  final Set<String> _busy = {};

  bool _matches(Map<String, dynamic> m) =>
      _q.isEmpty ||
      '${m['workerName']} ${m['method']} ${m['reference']}'
          .toLowerCase()
          .contains(_q.toLowerCase());

  Future<void> _verify(Map<String, dynamic> m) async {
    if (!await ensureStepUp(context) || !mounted) return;
    setState(() {
      _hidden.add('${m['id']}');
      _busy.add('${m['id']}');
    });
    final ok = await adminCall(context, 'verifyPayment', {'paymentId': m['id']},
        doneMessage: 'Payment verified.');
    if (mounted)
      setState(() {
        _busy.remove('${m['id']}');
        if (!ok) _hidden.remove('${m['id']}');
      });
  }

  Future<void> _reject(Map<String, dynamic> m) async {
    final reason = await promptReason(context,
        title: 'Reject payment?', hint: 'The worker will see this reason');
    if (reason == null || !mounted) return;
    if (!await ensureStepUp(context) || !mounted) return;
    setState(() {
      _hidden.add('${m['id']}');
      _busy.add('${m['id']}');
    });
    final ok = await adminCall(
        context, 'rejectPayment', {'paymentId': m['id'], 'reason': reason},
        doneMessage: 'Payment rejected.');
    if (mounted)
      setState(() {
        _busy.remove('${m['id']}');
        if (!ok) _hidden.remove('${m['id']}');
      });
  }

  Widget _card(Map<String, dynamic> m) {
    final evidence = adminStr(m, 'screenshotUrl', adminStr(m, 'evidenceUrl'));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(adminStr(m, 'workerName', 'Worker'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15))),
            Text(pkr(adminNum(m, 'amount')),
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: 17)),
          ]),
          const SizedBox(height: 4),
          Text('${adminStr(m, 'method')} • Ref ${adminStr(m, 'reference')}',
              style: const TextStyle(color: AppColors.textSecondary)),
          if (fmtAdminDate(m['createdAt']).isNotEmpty)
            Text(fmtAdminDate(m['createdAt']),
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          AdminPaymentStatusLine(info: paymentStatusInfo(m)),
          if (m['simulated'] == true)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('Simulated payment — no real money moved.',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
          if (evidence.isNotEmpty) ...[
            const SizedBox(height: 6),
            const Text('Payment evidence:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            SelectableText(evidence,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.primaryPressed)),
          ],
          const SizedBox(height: 6),
          const Text(
              'Verify by matching against the merchant statement. '
              'A screenshot alone is not proof.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 10),
          ActionRow(children: [
            OutlinedButton.icon(
                icon: const Icon(Icons.close, size: 18),
                style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger)),
                onPressed:
                    _busy.contains('${m['id']}') ? null : () => _reject(m),
                label: const Text('Reject')),
            FilledButton.icon(
                icon: const Icon(Icons.check, size: 18),
                onPressed: () => _verify(m),
                label: const Text('Verify')),
          ]),
        ]),
      ),
    );
  }

  Widget _list(List<Map<String, dynamic>> rows, {bool shrinkWrap = false}) =>
      ListView(
          shrinkWrap: shrinkWrap,
          physics: shrinkWrap ? const NeverScrollableScrollPhysics() : null,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(children: [
                Expanded(
                    child: AdminSearchField(
                        hint: 'Search by worker or reference',
                        onChanged: (v) => setState(() => _q = v))),
                TextButton(
                    onPressed: () => context.push('/admin/settings'),
                    child: const Text('Fee settings')),
              ]),
            ),
            if (rows.isEmpty)
              Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(children: [
                    const Text('No payments to review.',
                        textAlign: TextAlign.center),
                    if (_q.isNotEmpty)
                      TextButton(
                          onPressed: () => setState(() => _q = ''),
                          child: const Text('Clear search')),
                  ])),
            for (final m in rows)
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _card(m)),
          ]);

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'payments',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Payments'),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('feePayments')
                      .where('status', isEqualTo: 'pending')
                      .limit(100) // bounded (Stage 4) queue page
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin payments', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load payments',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where((m) =>
                            m['status'] == 'pending' &&
                            !_hidden.contains('${m['id']}'))
                        .where(_matches)
                        .toList();
                    // Unified realtime queue: fee payments AND wallet
                    // top-ups (registration fee is paid via wallet),
                    // so worker-sent money always shows here.
                    return HunarPullToRefresh(
                        onRefresh: () async {
                          if (mounted) setState(() {});
                        },
                        child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: [
                              const Padding(
                                padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
                                child: Text('Wallet top-ups',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ),
                              const WalletFundingList(shrinkWrap: true),
                              const Padding(
                                padding: EdgeInsets.fromLTRB(16, 14, 16, 4),
                                child: Text('Fee payments',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ),
                              if (rows.isEmpty)
                                const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Text('No fee payments waiting.'))
                              else
                                _list(rows, shrinkWrap: true),
                            ]));
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 2),
        ),
      );
}

// ------------------------------------------------------------ categories

/// Category editor sheet: name, pricing mode, runtime icon picker and
/// "What do you need?" options. Professional single-field options UI:
/// ONE input + an "Add option" (+) button below it; added options show
/// as removable chips — never a stack of option fields. Scrollable
/// bottom sheet, keyboard-inset padded, Cancel/Save pinned above the
/// keyboard. Pops with (name, pricingMode, subOptions, iconKey),
/// iconKey '' = automatic keyword icon; null when cancelled.
class AdminCategoryEditorSheet extends StatefulWidget {
  const AdminCategoryEditorSheet({
    super.key,
    required this.isNew,
    required this.initialName,
    required this.initialPricing,
    required this.initialOptions,
    this.initialIcon = '',
    this.initialRisk = 'high',
  });
  final bool isNew;
  final String initialName;
  final String initialPricing;
  final List<String> initialOptions;
  final String initialIcon;

  /// Decides which checks a professional needs for this trade.
  final String initialRisk;

  @override
  State<AdminCategoryEditorSheet> createState() =>
      _AdminCategoryEditorSheetState();
}

class _AdminCategoryEditorSheetState extends State<AdminCategoryEditorSheet> {
  late final TextEditingController _name =
      TextEditingController(text: widget.initialName);
  final _newOption = TextEditingController();
  late String _pricing = widget.initialPricing;
  late String _risk = widget.initialRisk;
  late String _icon =
      isValidCategoryIconKey(widget.initialIcon) ? widget.initialIcon : '';
  late final List<String> _options = [...widget.initialOptions];
  final _nameFocus = FocusNode();
  final _optionFocus = FocusNode();
  final _scroll = ScrollController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(() => _reveal(_nameFocus));
    _optionFocus.addListener(() => _reveal(_optionFocus));
  }

  @override
  void dispose() {
    _name.dispose();
    _newOption.dispose();
    _nameFocus.dispose();
    _optionFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _reveal(FocusNode node) {
    if (!node.hasFocus) return;
    void show() {
      final ctx = node.context;
      if (mounted && node.hasFocus && ctx != null) {
        Scrollable.ensureVisible(ctx,
            alignment: 0.15,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => show());
    Future<void>.delayed(const Duration(milliseconds: 350), show);
  }

  void _addOption() {
    final value = _newOption.text.trim();
    if (_options.length >= 20) {
      setState(() => _error = 'Maximum 20 options.');
      return;
    }
    if (value.length < 2) {
      setState(() => _error = 'Type an option of at least 2 characters.');
      _optionFocus.requestFocus();
      return;
    }
    if (_options.any((o) => o.toLowerCase() == value.toLowerCase())) {
      setState(() => _error = 'This option is already added.');
      return;
    }
    setState(() {
      _options.add(value);
      _newOption.clear();
      _error = null;
    });
    _optionFocus.requestFocus();
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      setState(() => _error = 'Category name is required.');
      _nameFocus.requestFocus();
      return;
    }
    // Unsaved text in the single field counts as an option too, so
    // Admin never loses a typed option by tapping Save directly.
    final pending = _newOption.text.trim();
    final all = [..._options];
    if (pending.length >= 2 &&
        !all.any((o) => o.toLowerCase() == pending.toLowerCase()) &&
        all.length < 20) {
      all.add(pending);
    }
    Navigator.pop(context, (
      _name.text.trim(),
      _pricing,
      sanitizeSubOptions(all),
      _icon,
      _risk,
    ));
  }

  Widget _iconTile(String key, String label, IconData icon) {
    final selected = _icon == key;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label icon',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _icon = key),
        child: Container(
          width: 64,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            color: selected ? AppColors.tint : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 2 : 1),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon,
                size: 24,
                color: selected
                    ? AppColors.primaryPressed
                    : AppColors.textSecondary),
            const SizedBox(height: 4),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final keyboard = mq.viewInsets.bottom;
    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: keyboard),
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: (mq.size.height - keyboard - 16)
              .clamp(300.0, mq.size.height * 0.94)
              .toDouble(),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 10),
          Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(999))),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(children: [
              Expanded(
                child: Text(widget.isNew ? 'New category' : 'Edit category',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Cancel',
                  onPressed: () => Navigator.pop(context)),
            ]),
          ),
          Flexible(
            child: SingleChildScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                        controller: _name,
                        focusNode: _nameFocus,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                            labelText: 'Category name', isDense: true)),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _pricing,
                      isDense: true,
                      decoration:
                          const InputDecoration(labelText: 'Pricing mode'),
                      items: const [
                        DropdownMenuItem(
                            value: 'negotiable',
                            child: Text('Negotiable price')),
                        DropdownMenuItem(
                            value: 'fixed', child: Text('Fixed price')),
                      ],
                      onChanged: (v) =>
                          setState(() => _pricing = v ?? _pricing),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: const ValueKey('risk-level'),
                      initialValue: _risk,
                      isDense: true,
                      isExpanded: true,
                      decoration: InputDecoration(
                          labelText: 'Risk level',
                          helperMaxLines: 4,
                          helperText: 'Needs: '
                              '${requiredTradeChecks[_risk]!.map((c) => tradeCheckLabels[c]).join(', ')}.'),
                      items: [
                        for (final e in riskLevelLabels.entries)
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                      ],
                      onChanged: (v) => setState(() => _risk = v ?? _risk),
                    ),
                    const SizedBox(height: 16),
                    const Text('Category icon',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const Text(
                        'Shown to customers and workers. Auto picks by name.',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      _iconTile('', 'Auto', Icons.auto_awesome_outlined),
                      for (final c in categoryIconChoices)
                        _iconTile(c.key, c.label, c.icon),
                    ]),
                    const SizedBox(height: 16),
                    const Text('What do you need? options',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const Text(
                        'Customers pick one of these in the New Request dropdown. Leave empty to show only "Other".',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    if (_options.isNotEmpty) ...[
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        for (var i = 0; i < _options.length; i++)
                          InputChip(
                            label: Text(_options[i]),
                            deleteIcon: const Icon(Icons.close, size: 16),
                            onDeleted: () => setState(() {
                              _options.removeAt(i);
                              _error = null;
                            }),
                          ),
                      ]),
                      const SizedBox(height: 10),
                    ],
                    TextField(
                      controller: _newOption,
                      focusNode: _optionFocus,
                      maxLength: 60,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addOption(),
                      decoration: const InputDecoration(
                        labelText: 'Add an option',
                        hintText: 'e.g. Door / lock fitting',
                        counterText: '',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.add),
                        label: Text(_options.length >= 20
                            ? 'Add option (max 20)'
                            : 'Add option'),
                        onPressed: _options.length >= 20 ? null : _addOption,
                      ),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_error!,
                            style: const TextStyle(color: Colors.red)),
                      ),
                  ]),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(children: [
                Expanded(
                  child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child:
                      FilledButton(onPressed: _save, child: const Text('Save')),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// SCR-129/130 Categories: add, edit, enable/disable (soft delete),
/// reorder, pricing mode. Step-up required for real changes.
class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({super.key});
  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesState();
}

class _AdminCategoriesState extends State<AdminCategoriesScreen> {
  String _q = '';
  int _retry = 0;

  Future<void> _edit({Map<String, dynamic>? existing}) async {
    var pricing = adminStr(existing, 'pricingMode', 'negotiable');
    if (pricing != 'fixed' && pricing != 'negotiable') pricing = 'negotiable';
    // "What do you need?" sub-options: stored list wins; a seeded
    // category without the field starts from its hardcoded defaults
    // so Admin edits the real list; a new category starts empty
    // (customers then see generic "Other" until options are added).
    final initialOptions = existing == null
        ? const <String>[]
        : existing.containsKey('subOptions')
            ? sanitizeSubOptions(existing['subOptions'])
            : requestOptionsForCategory(adminStr(existing, 'name'));
    final result =
        await showModalBottomSheet<(String, String, List<String>, String, String)>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => AdminCategoryEditorSheet(
        isNew: existing == null,
        initialName: adminStr(existing, 'name'),
        initialPricing: pricing,
        initialOptions: initialOptions,
        initialIcon: adminStr(existing, 'icon'),
        initialRisk: riskLevelOf(existing),
      ),
    );
    if (result == null || !mounted) return;
    final (name, pricingMode, subOptions, icon, riskLevel) = result;
    if (!adminBackendReady) {
      adminSnack(context,
          'Admin backend is not configured, so the category was not saved.');
      return;
    }
    if (!await ensureStepUp(context) || !mounted) return;
    try {
      final col = FirebaseFirestore.instance.collection('categories');
      if (existing == null) {
        await auditedWrite(col.doc(), {
          'name': name,
          'active': true,
          'pricingMode': pricingMode,
          'subOptions': subOptions,
          'icon': icon,
          'riskLevel': riskLevel,
          'sortOrder': 999,
          'createdAt': FieldValue.serverTimestamp(),
        }, action: 'category_change', details: {'name': name});
      } else {
        await auditedWrite(
            col.doc('${existing['id']}'),
            {
              'name': name,
              'pricingMode': pricingMode,
              'subOptions': subOptions,
              'icon': icon,
              'riskLevel': riskLevel,
            },
            action: 'category_change',
            details: {'name': name, 'riskLevel': riskLevel},
            update: true);
      }
      if (mounted) adminSnack(context, 'Category saved.');
    } catch (e) {
      logLoadError('admin category save', e);
      if (mounted) {
        adminSnack(context, 'Could not save. Check permissions.');
      }
    }
  }

  Future<void> _toggle(Map<String, dynamic> m, bool value) async {
    if (!adminBackendReady) {
      adminSnack(context,
          'Admin backend is not configured, so the category was not changed.');
      return;
    }
    if (!await ensureStepUp(context) || !mounted) return;
    try {
      await auditedWrite(
          FirebaseFirestore.instance
              .collection('categories')
              .doc('${m['id']}'),
          {'active': value},
          action: 'category_toggle',
          details: {'name': adminStr(m, 'name'), 'active': value},
          update: true);
    } catch (e) {
      logLoadError('admin category toggle', e);
      if (mounted) adminSnack(context, friendlyAdminError(e));
    }
  }

  Future<void> _move(
      List<Map<String, dynamic>> rows, int index, int delta) async {
    final other = index + delta;
    if (other < 0 || other >= rows.length) return;
    if (!adminBackendReady) {
      adminSnack(context,
          'Admin backend is not configured, so categories were not reordered.');
      return;
    }
    if (!await ensureStepUp(context) || !mounted) return;
    try {
      final batch = FirebaseFirestore.instance.batch();
      final col = FirebaseFirestore.instance.collection('categories');
      for (final (row, order) in [
        (rows[index], adminNum(rows[other], 'sortOrder', other + 1)),
        (rows[other], adminNum(rows[index], 'sortOrder', index + 1)),
      ]) {
        addAuditedWrite(
            batch, col.doc('${row['id']}'), {'sortOrder': order},
            action: 'category_reorder', update: true);
      }
      await batch.commit();
    } catch (e) {
      logLoadError('admin category reorder', e);
      if (mounted) adminSnack(context, friendlyAdminError(e));
    }
  }

  Widget _list(List<Map<String, dynamic>> rows) {
    final sorted = [...rows]..sort((a, b) =>
        adminNum(a, 'sortOrder', 999).compareTo(adminNum(b, 'sortOrder', 999)));
    final visible = sorted
        .where((m) =>
            _q.isEmpty ||
            adminStr(m, 'name').toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return ListView(padding: const EdgeInsets.only(bottom: 80), children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: AdminSearchField(
            hint: 'Search categories',
            onChanged: (v) => setState(() => _q = v)),
      ),
      if (visible.isEmpty)
        const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No category found.', textAlign: TextAlign.center)),
      for (var i = 0; i < visible.length; i++)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, right: 4),
                  child: Icon(
                      categoryIconFor(adminStr(visible[i], 'name'),
                          adminStr(visible[i], 'icon')),
                      color: AppColors.primary),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                      icon: const Icon(Icons.arrow_upward, size: 18),
                      visualDensity: VisualDensity.compact,
                      onPressed: i == 0
                          ? null
                          : () =>
                              _move(sorted, sorted.indexOf(visible[i]), -1)),
                  IconButton(
                      icon: const Icon(Icons.arrow_downward, size: 18),
                      visualDensity: VisualDensity.compact,
                      onPressed: i == visible.length - 1
                          ? null
                          : () => _move(sorted, sorted.indexOf(visible[i]), 1)),
                ]),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(adminStr(visible[i], 'name'),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                            '${visible[i]['active'] != false ? 'Visible to customers' : 'Disabled'}'
                            ' • ${adminStr(visible[i], 'pricingMode', 'negotiable')} price'
                            ' • ${sanitizeSubOptions(visible[i]['subOptions']).length} options',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary)),
                      ]),
                ),
                IconButton(
                    tooltip: 'Price guide',
                    icon: const Icon(Icons.sell_outlined, size: 20),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => AdminPriceGuidesScreen(
                                categoryId: '${visible[i]['id']}',
                                category: visible[i])))),
                IconButton(
                    tooltip: 'Edit category',
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _edit(existing: visible[i])),
                Switch(
                  value: visible[i]['active'] != false,
                  onChanged: (v) => _toggle(visible[i], v),
                ),
              ]),
            ),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'categories',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Categories', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('categories')
                      .limit(200) // bounded (Stage 4)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin categories', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load categories',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    if (snap.data!.docs.isEmpty) {
                      // Genuine empty state: no live categories yet.
                      // The + button adds the first real one.
                      return _list(const []);
                    }
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .toList();
                    return _list(rows);
                  },
                ),
          floatingActionButton: adminBackendReady
              ? FloatingActionButton(
                  onPressed: () => _edit(), child: const Icon(Icons.add))
              : null,
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ fee settings

/// SCR-136 Fee settings. SuperAdmin only; password reauthentication on save.
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsState();
}

class _AdminSettingsState extends State<AdminSettingsScreen> {
  final _fee = TextEditingController();
  bool _feeOn = false;
  final _easypaisa = TextEditingController();
  final _jazzcash = TextEditingController();
  final _merchant = TextEditingController();
  bool _loaded = false;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loaded = false;
      _loadError = null;
    });
    if (!adminBackendReady) {
      setState(() => _loaded = true);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('fees')
          .get();
      final m = doc.data() ?? const <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        final fee = m['registrationFee'];
        _fee.text = fee is num ? '${fee.toInt()}' : '';
        _feeOn = m['registrationFeeEnabled'] == true;
        _easypaisa.text = adminStr(m, 'easypaisaNumber');
        _jazzcash.text = adminStr(m, 'jazzcashNumber');
        _merchant.text = adminStr(m, 'merchantAccount');
        _loaded = true;
      });
    } catch (e) {
      logLoadError('admin fee settings', e);
      if (mounted) {
        setState(() {
          _loaded = true;
          _loadError = e;
        });
      }
    }
  }

  Future<void> _save() async {
    if (!adminBackendReady) {
      adminSnack(context,
          'Admin backend is not configured, so fee settings cannot be saved.');
      return;
    }
    final fee = int.tryParse(_fee.text.trim());
    final feeError = registrationFeeInputError(_fee.text, enabled: _feeOn);
    if (feeError != null) {
      adminSnack(context, feeError);
      return;
    }
    if (!await ensureStepUp(context) || !mounted) return;
    try {
      await auditedWrite(
          FirebaseFirestore.instance.collection('settings').doc('fees'), {
        'registrationFeeEnabled': _feeOn,
        if (fee != null) 'registrationFee': fee,
        'easypaisaNumber': _easypaisa.text.trim(),
        'jazzcashNumber': _jazzcash.text.trim(),
        'merchantAccount': _merchant.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, action: 'fee_settings_change', details: {
        'registrationFeeEnabled': _feeOn,
        if (fee != null) 'registrationFee': fee,
      });
      if (mounted) {
        adminSnack(context, 'Fee settings saved.');
      }
    } catch (e) {
      logLoadError('admin fee save', e);
      if (mounted) {
        adminSnack(
            context, 'Could not save. Check the server setup and permissions.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'settings',
        superAdminOnly: true,
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Fee settings',
              subtitle: 'SuperAdmin', showBack: true),
          body: !_loaded
              ? const Center(child: CircularProgressIndicator())
              : !adminBackendReady
                  ? AdminBackendUnavailable(onRetry: _load)
                  : _loadError != null
                      ? AdminLoadError(
                          title: 'Could not load fee settings',
                          error: _loadError,
                          onRetry: _load)
                      : ListView(padding: const EdgeInsets.all(16), children: [
                          const AdminProfileHeader(compact: true),
                          const AdminSectionTitle('Fee settings',
                              icon: Icons.payments_outlined),
                          SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Charge a registration fee'),
                              subtitle: Text(_feeOn
                                  ? 'Professionals see the fee and can pay it from their wallet.'
                                  : 'Off. Professionals do not see a fee and cannot pay one.'),
                              value: _feeOn,
                              onChanged: (v) => setState(() => _feeOn = v)),
                          const SizedBox(height: 12),
                          LabeledField(
                              label: 'Worker registration fee (Rs.)',
                              child: AppField(
                                  controller: _fee,
                                  hint: 'Enter an amount',
                                  icon: Icons.payments_outlined,
                                  keyboard: TextInputType.number)),
                          const SizedBox(height: 12),
                          LabeledField(
                              label:
                                  'EasyPaisa number (workers send payments here)',
                              child: AppField(
                                  controller: _easypaisa,
                                  hint: '03XX XXXXXXX',
                                  icon: Icons.phone_android,
                                  keyboard: TextInputType.phone)),
                          const SizedBox(height: 12),
                          LabeledField(
                              label:
                                  'JazzCash number (workers send payments here)',
                              child: AppField(
                                  controller: _jazzcash,
                                  hint: '03XX XXXXXXX',
                                  icon: Icons.phone_android,
                                  keyboard: TextInputType.phone)),
                          const SizedBox(height: 12),
                          LabeledField(
                              label: 'Merchant account (if any)',
                              child: AppField(
                                  controller: _merchant,
                                  hint: 'Account number',
                                  icon: Icons.account_balance_outlined)),
                          const SizedBox(height: 16),
                          PrimaryButton(
                              label: 'Save fee settings', onPressed: _save),
                          const SizedBox(height: 12),
                          const Text(
                              'Provider keys and admin passwords stay on the server; '
                              'they are never stored in the app.',
                              style: TextStyle(color: AppColors.textSecondary)),
                        ]),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ support

/// SCR-149 Support tickets + moderation shortcuts.
class AdminSupportScreen extends StatefulWidget {
  const AdminSupportScreen({super.key});
  @override
  State<AdminSupportScreen> createState() => _AdminSupportState();
}

class _AdminSupportState extends State<AdminSupportScreen> {
  String _q = '';
  String _filter = 'all';
  int _retry = 0;
  final Set<String> _hidden = {};

  Future<void> _act(
      Map<String, dynamic> m,
      DocumentReference<Map<String, dynamic>> ref,
      String status,
      {String? reply}) async {
    if (!ticketTransitionAllowed(adminStr(m, 'status', 'open'), status) &&
        status != adminStr(m, 'status', 'open')) {
      adminSnack(context, 'That ticket transition is not allowed.');
      return;
    }
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    try {
      await auditedWrite(ref, {
        'status': status,
        if (reply != null) 'reply': reply,
        'assignedTo': uid,
        'updatedAt': FieldValue.serverTimestamp(),
        if (status == 'resolved' || status == 'closed') 'resolvedBy': uid,
        if (status == 'resolved' || status == 'closed')
          'resolvedAt': FieldValue.serverTimestamp(),
      }, action: 'support_$status', update: true);
      await ref.collection('history').add({
        ...ticketHistoryEntry(action: status, actorId: uid, note: reply ?? ''),
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) adminSnack(context, 'Ticket updated.');
    } catch (_) {
      if (mounted) adminSnack(context, 'Could not update ticket.');
    }
  }

  Future<void> _respond(Map<String, dynamic> m,
      DocumentReference<Map<String, dynamic>> ref) async {
    final reply = await promptReason(context,
        title: 'Reply to ticket', hint: 'Response to user', required: true);
    if (reply == null || !mounted) return;
    await _act(m, ref, 'pending', reply: reply);
  }

  bool _matches(Map<String, dynamic> m) =>
      _q.isEmpty ||
      '${m['subject']} ${m['message']}'
          .toLowerCase()
          .contains(_q.toLowerCase());

  Widget _moderationLinks() => const Column(children: [
        AdminSectionTitle('Moderation'),
        AdminModuleTile(
            icon: Icons.gavel_outlined,
            title: 'Disputes',
            subtitle: 'Review and decide disputes',
            route: '/admin/disputes'),
        AdminModuleTile(
            icon: Icons.rate_review_outlined,
            title: 'Review moderation',
            subtitle: 'Hide or unhide reviews',
            route: '/admin/reviews'),
        AdminModuleTile(
            icon: Icons.flag_outlined,
            title: 'Reports',
            subtitle: 'View user reports',
            route: '/admin/reports'),
        AdminModuleTile(
            icon: Icons.forum_outlined,
            title: 'Reported chats',
            subtitle: 'Read-only chat view',
            route: '/admin/chats'),
      ]);

  Widget _ticketCard(Map<String, dynamic> m,
      {DocumentReference<Map<String, dynamic>>? ref}) {
    final status = adminStr(m, 'status', 'open');
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        title:
            Text(adminStr(m, 'subject', 'Ticket'), style: AppType.bodyStrong),
        subtitle:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (adminStr(m, 'message').isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            Text(adminStr(m, 'message')),
          ],
          const SizedBox(height: AppSpace.sm),
          Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AdminStatusChip(status),
                Text([
                  statusLabel(adminStr(m, 'category', 'other')),
                  '${statusLabel(adminStr(m, 'priority', 'normal'))} priority',
                  if (fmtAdminDate(m['createdAt']).isNotEmpty)
                    fmtAdminDate(m['createdAt']),
                ].join(' • ')),
              ]),
        ]),
        trailing: ref == null
            ? null
            : PopupMenuButton<String>(
                tooltip: 'Ticket actions',
                onSelected: (v) {
                  if (v == 'assign') _act(m, ref, 'in_progress');
                  if (v == 'respond') _respond(m, ref);
                  if (v == 'resolve') _act(m, ref, 'resolved');
                  if (v == 'close') _act(m, ref, 'closed');
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'assign', child: Text('Assign to me')),
                  PopupMenuItem(value: 'respond', child: Text('Respond')),
                  PopupMenuItem(value: 'resolve', child: Text('Resolve')),
                  PopupMenuItem(value: 'close', child: Text('Close')),
                ],
              ),
      ),
    );
  }

  Widget _list(List<Widget> tickets) => HunarPullToRefresh(
      onRefresh: () async {
        if (mounted) setState(() {});
      },
      child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: AdminSearchField(
                  hint: 'Search tickets',
                  onChanged: (v) => setState(() => _q = v)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(spacing: 8, runSpacing: 4, children: [
                for (final f in [
                  'all',
                  'open',
                  'pending',
                  'resolved',
                  'closed'
                ])
                  ChoiceChip(
                      label: Text(statusLabel(f)),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f)),
              ]),
            ),
            if (tickets.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No support tickets in this filter.',
                      textAlign: TextAlign.center)),
            for (final t in tickets)
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0), child: t),
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _moderationLinks()),
          ]));

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'support',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Support tickets'),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('supportTickets')
                      .limit(100)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin support', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load support tickets',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    final tickets = snap.data!.docs
                        .where((d) =>
                            ticketMatchesFilter(d.data(), _filter) &&
                            !_hidden.contains(d.id))
                        .where((d) => _matches(d.data()))
                        .map((d) => _ticketCard({...d.data(), 'id': d.id},
                            ref: d.reference))
                        .toList();
                    return _list(tickets);
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 3),
        ),
      );
}

// ------------------------------------------------------------ more

/// Admin "More" menu: only modules the account may open are listed.
class AdminMoreScreen extends StatelessWidget {
  const AdminMoreScreen({super.key});

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'dashboard',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Admin modules'),
          body: ListView(padding: const EdgeInsets.all(16), children: [
            const AdminProfileHeader(),
            const AdminNeedsAttentionSection(),
            const AdminSectionTitle('People'),
            if (adminCan('users'))
              const AdminModuleTile(
                  icon: Icons.people_outline,
                  title: 'Users & customers',
                  route: '/admin/users'),
            if (adminCan('workers'))
              const AdminModuleTile(
                  icon: Icons.engineering_outlined,
                  title: 'All workers',
                  route: '/admin/workers'),
            if (adminCan('approvals'))
              AdminModuleTile(
                  icon: Icons.how_to_reg_outlined,
                  title: 'Worker approvals',
                  subtitle: 'New workers waiting for review',
                  badgeCount: pendingWorkerApprovalsCount(),
                  route: '/admin/approvals'),
            const AdminSectionTitle('Operations'),
            if (adminCan('requests'))
              const AdminModuleTile(
                  icon: Icons.assignment_outlined,
                  title: 'Requests',
                  route: '/admin/requests'),
            if (adminCan('bookings'))
              const AdminModuleTile(
                  icon: Icons.event_available_outlined,
                  title: 'Bookings',
                  route: '/admin/bookings'),
            if (adminCan('payments'))
              const AdminModuleTile(
                  icon: Icons.payments_outlined,
                  title: 'Fee payments',
                  route: '/admin/payments'),
            if (adminCan('categories'))
              const AdminModuleTile(
                  icon: Icons.category_outlined,
                  title: 'Categories',
                  route: '/admin/categories'),
            if (adminCan('locations'))
              const AdminModuleTile(
                  icon: Icons.place_outlined,
                  title: 'Popular areas',
                  route: '/admin/locations'),
            if (adminCan('announcements'))
              const AdminModuleTile(
                  icon: Icons.campaign_outlined,
                  title: 'Announcements',
                  route: '/admin/announcements'),
            if (adminCan('analytics'))
              const AdminModuleTile(
                  icon: Icons.bar_chart_outlined,
                  title: 'Analytics',
                  route: '/admin/analytics'),
            const AdminSectionTitle('Support & moderation'),
            if (adminCan('support')) ...[
              const AdminModuleTile(
                  icon: Icons.support_agent,
                  title: 'Support tickets',
                  route: '/admin/support'),
              const AdminModuleTile(
                  icon: Icons.rate_review_outlined,
                  title: 'Review moderation',
                  route: '/admin/reviews'),
              const AdminModuleTile(
                  icon: Icons.flag_outlined,
                  title: 'Reports',
                  route: '/admin/reports'),
              const AdminModuleTile(
                  icon: Icons.forum_outlined,
                  title: 'Reported chats',
                  route: '/admin/chats'),
            ],
            if (adminCan('settings', superOnly: true)) ...[
              const AdminSectionTitle('SuperAdmin'),
              const AdminModuleTile(
                  icon: Icons.group_outlined,
                  title: 'Admin accounts & roles',
                  route: '/admin/accounts',
                  superOnly: true),
              const AdminModuleTile(
                  icon: Icons.payments_outlined,
                  title: 'Fee settings',
                  route: '/admin/settings',
                  superOnly: true),
              const AdminModuleTile(
                  icon: Icons.lock_reset_outlined,
                  title: 'Change Admin password',
                  route: '/admin/change-password'),
              const AdminModuleTile(
                  icon: Icons.settings_outlined,
                  title: 'System settings',
                  route: '/admin/system',
                  superOnly: true),
              const AdminModuleTile(
                  icon: Icons.image_outlined,
                  title: 'App logo / Branding',
                  route: '/admin/branding',
                  superOnly: true),
              const AdminModuleTile(
                  icon: Icons.history_outlined,
                  title: 'Audit log',
                  route: '/admin/audit',
                  superOnly: true),
            ],
            const SizedBox(height: 18),
            OutlineButtonX(
                label: 'Lock Admin mode',
                icon: Icons.lock_outline,
                onPressed: () {
                  AdminSession.lock();
                  context.go('/admin-login');
                }),
            const SizedBox(height: 10),
            OutlineButtonX(
                label: 'Back to customer view',
                icon: Icons.home_outlined,
                onPressed: () {
                  // Ends the Admin session: coming back to Admin
                  // requires Admin login (password) again.
                  AdminSession.leaveToCustomerView();
                  context.go('/home');
                }),
            const SizedBox(height: 10),
            OutlineButtonX(
                label: 'Admin logout',
                icon: Icons.logout,
                onPressed: () async {
                  // Capture the router before the await (same pattern
                  // as customer/worker logout): the Admin screen may
                  // unmount while Firebase signs out.
                  final router = GoRouter.of(context);
                  // Lock/reset the Admin session first, so Admin
                  // cannot reopen without the Admin password even
                  // if Firebase sign-out fails.
                  AdminSession.signOutReset();
                  try {
                    if (adminBackendReady) {
                      await FirebaseAuth.instance.signOut();
                    }
                  } catch (e) {
                    logLoadError('admin logout', e);
                  } finally {
                    // First welcome/authentication screen directly:
                    // '/welcome' bypasses session restore, which
                    // sent a still-cached Admin session back to
                    // Admin login after logout.
                    router.go('/welcome');
                  }
                }),
          ]),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}
