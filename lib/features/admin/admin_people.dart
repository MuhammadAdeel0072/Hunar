import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/profile_photo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/data/trade_approval.dart' show approvedTradesOf;
import 'admin_verification.dart' show AdminWorkerTradesScreen;
import 'admin_core.dart';
import '../../core/widgets/pull_to_refresh.dart';

/// Users/Customers and all-workers admin modules (v5.1.2).
/// Real Firestore streams only: friendly empty state when there is
/// no data, and a genuine error state with retry when a stream
/// fails or the backend is not configured.

Future<bool> _setUserStatus(
    BuildContext context, String uid, String status, String name,
    {void Function()? onConfirmed}) async {
  final suspending = status == 'suspended';
  final reason = await promptReason(context,
      title: suspending ? 'Suspend $name?' : 'Restore $name?',
      hint: suspending ? 'Reason for suspending' : 'Reason for restoring',
      required: suspending);
  if (reason == null || !context.mounted) return false;
  if (!await ensureStepUp(context) || !context.mounted) return false;
  // Only now may the caller flip the card optimistically: flipping
  // before the reason/step-up prompts showed the account as already
  // suspended/restored while the Admin was still deciding (and
  // after a cancel, until the override was rolled back).
  onConfirmed?.call();
  return adminCall(context, 'adminSetUserStatus',
      {'uid': uid, 'status': status, 'reason': reason},
      doneMessage: suspending ? 'Account suspended.' : 'Account restored.');
}

/// SCR-127 Customers / users list.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersState();
}

class _AdminUsersState extends State<AdminUsersScreen> {
  String _q = '';
  int _retry = 0;
  final Map<String, String> _statusOverride = {};

  bool _matches(Map<String, dynamic> m) {
    if (_q.isEmpty) return true;
    final hay = '${m['name']} ${m['email']} ${m['mobile']} ${m['status']}'
        .toLowerCase();
    return hay.contains(_q.toLowerCase());
  }

  Widget _userCard(Map<String, dynamic> m) {
    final name = adminStr(m, 'name', 'User');
    final status =
        _statusOverride['${m['id']}'] ?? adminStr(m, 'status', 'active');
    final roles = m['roles'] is List
        ? (m['roles'] as List)
            .map((r) => switch ('$r') {
                  'customer' => 'Customer',
                  'worker' => 'Worker',
                  _ => '$r',
                })
            .join(', ')
        : '';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            PhotoAvatar(
                name: name,
                photoData: m['photoData'] as String?,
                photoUrl: m['photoUrl'] as String?,
                backgroundColor: AppColors.tint,
                foregroundColor: AppColors.primaryPressed),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (roles.isNotEmpty)
                    Text(roles,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                ])),
            AdminStatusChip(status),
          ]),
          if (adminStr(m, 'email').isNotEmpty)
            AdminVerifiedLine(
                icon: Icons.email_outlined,
                value: adminStr(m, 'email'),
                verified: m['emailVerified'] == true),
          if (adminStr(m, 'mobile').isNotEmpty)
            AdminVerifiedLine(
                icon: Icons.phone_android,
                value: adminStr(m, 'mobile'),
                verified: m['phoneVerified'] == true),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: status == 'suspended'
                ? FilledButton.icon(
                    icon: const Icon(Icons.lock_open_outlined, size: 18),
                    label: const Text('Restore'),
                    onPressed: () async {
                      final ok = await _setUserStatus(
                          context, '${m['id']}', 'active', name,
                          onConfirmed: () {
                        if (mounted) {
                          setState(
                              () => _statusOverride['${m['id']}'] = 'active');
                        }
                      });
                      if (!ok && mounted) {
                        setState(() => _statusOverride.remove('${m['id']}'));
                      }
                    })
                : TextButton.icon(
                    icon: const Icon(Icons.block_outlined, size: 18),
                    label: const Text('Suspend'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.dangerText),
                    onPressed: () async {
                      final ok = await _setUserStatus(
                          context, '${m['id']}', 'suspended', name,
                          onConfirmed: () {
                        if (mounted) {
                          setState(() =>
                              _statusOverride['${m['id']}'] = 'suspended');
                        }
                      });
                      if (!ok && mounted) {
                        setState(() => _statusOverride.remove('${m['id']}'));
                      }
                    }),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'users',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Users & customers', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .limit(200)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin users', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load users',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where(_matches)
                        .toList()
                      ..sort((a, b) =>
                          adminStr(a, 'name').compareTo(adminStr(b, 'name')));
                    if (snap.data!.docs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.people_outline,
                        title: 'No users yet',
                        subtitle:
                            'Customers and workers will appear here as soon as they register.',
                      );
                    }
                    return HunarPullToRefresh(
                        onRefresh: () async {
                          if (mounted) setState(() {});
                        },
                        child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 16),
                            children: [
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 12, 16, 4),
                                child: AdminSearchField(
                                    hint: 'Search by name, email or mobile',
                                    onChanged: (v) => setState(() => _q = v)),
                              ),
                              if (rows.isEmpty)
                                const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Text('No user matches this search.',
                                        textAlign: TextAlign.center)),
                              for (final m in rows)
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(16, 8, 16, 0),
                                    child: _userCard(m)),
                            ]));
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

/// All workers (approved, pending, suspended) with search.
class AdminWorkersScreen extends StatefulWidget {
  const AdminWorkersScreen({super.key});
  @override
  State<AdminWorkersScreen> createState() => _AdminWorkersState();
}

class _AdminWorkersState extends State<AdminWorkersScreen> {
  String _q = '';
  String _filter = 'all';
  int _retry = 0;
  final Map<String, String> _statusOverride = {};

  static const _filters = [
    ('all', 'All'),
    ('approved', 'Approved'),
    ('under_review', 'Pending'),
    ('suspended', 'Suspended'),
  ];

  bool _matches(Map<String, dynamic> m) {
    final status = _statusOverride['${m['id']}'] ?? m['status'];
    if (_filter != 'all' && status != _filter) return false;
    if (_q.isEmpty) return true;
    return '${m['displayName']} ${m['mainTrade']} ${m['areaLabel']}'
        .toLowerCase()
        .contains(_q.toLowerCase());
  }

  Widget _workerCard(Map<String, dynamic> m) {
    final name = adminStr(m, 'displayName', 'Worker');
    final status =
        _statusOverride['${m['id']}'] ?? adminStr(m, 'status', 'draft');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            PhotoAvatar(
                name: name,
                photoData: m['photoData'] as String?,
                photoUrl: m['photoUrl'] as String?,
                backgroundColor: AppColors.tint,
                foregroundColor: AppColors.primaryPressed),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                      status == 'approved'
                          ? '${approvedTradesOf(m).isEmpty ? 'No approved trade' : approvedTradesOf(m).join(', ')} • ${adminStr(m, 'areaLabel')}'
                          : '${adminStr(m, 'mainTrade')} • ${adminStr(m, 'areaLabel')}',
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary)),
                  if (m['ratingAvg'] != null)
                    Text(
                        '★ ${adminNum(m, 'ratingAvg')} (${adminNum(m, 'reviewCount').toInt()} reviews)'
                        '${m['available'] == true ? ' • Available' : ''}',
                        style: const TextStyle(fontSize: 12)),
                ])),
            AdminStatusChip(status),
          ]),
          AdminContactLine(uid: '${m['id']}'),
          // Fee state visible for every worker, not only in the
          // approval queue (v5.1.10).
          AdminWorkerFeeLine(worker: m),
          const SizedBox(height: 10),
          Wrap(alignment: WrapAlignment.end, spacing: 8, children: [
            TextButton.icon(
                icon: const Icon(Icons.handyman_outlined, size: 18),
                label: const Text('Trades'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AdminWorkerTradesScreen(
                        workerId: '${m['id']}', name: name)))),
            if (status == 'under_review')
              TextButton(
                  onPressed: () => context.go('/admin/approvals'),
                  child: const Text('Review application')),
            if (status == 'suspended')
              FilledButton.icon(
                  icon: const Icon(Icons.lock_open_outlined, size: 18),
                  label: const Text('Restore'),
                  onPressed: () async {
                    final ok = await _setUserStatus(
                        context, '${m['id']}', 'active', name, onConfirmed: () {
                      if (mounted) {
                        setState(
                            () => _statusOverride['${m['id']}'] = 'approved');
                      }
                    });
                    if (!ok && mounted) {
                      setState(() => _statusOverride.remove('${m['id']}'));
                    }
                  })
            else if (status == 'approved')
              OutlinedButton.icon(
                  icon: const Icon(Icons.block_outlined, size: 18),
                  label: const Text('Suspend'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger),
                  onPressed: () async {
                    final ok = await _setUserStatus(
                        context, '${m['id']}', 'suspended', name,
                        onConfirmed: () {
                      if (mounted) {
                        setState(
                            () => _statusOverride['${m['id']}'] = 'suspended');
                      }
                    });
                    if (!ok && mounted) {
                      setState(() => _statusOverride.remove('${m['id']}'));
                    }
                  }),
          ]),
        ]),
      ),
    );
  }

  Widget _header() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(children: [
          Row(children: [
            Expanded(
                child: AdminSearchField(
                    hint: 'Search by worker, trade or area',
                    onChanged: (v) => setState(() => _q = v))),
            TextButton.icon(
                icon: const Icon(Icons.assessment_outlined),
                label: const Text('Reports'),
                onPressed: () => context.push('/admin/worker-reports')),
          ]),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final (value, label) in _filters)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: _filter == value,
                    onSelected: (_) => setState(() => _filter = value),
                  ),
                ),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'workers',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'All workers', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('workers')
                      .limit(200)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin workers', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load workers',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    if (snap.data!.docs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.engineering_outlined,
                        title: 'No workers yet',
                        subtitle:
                            'Workers will appear here as soon as they register.',
                      );
                    }
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where(_matches)
                        .toList();
                    return HunarPullToRefresh(
                        onRefresh: () async {
                          if (mounted) setState(() {});
                        },
                        child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 16),
                            children: [
                              _header(),
                              if (rows.isEmpty)
                                const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Text(
                                        'No worker matches this filter.',
                                        textAlign: TextAlign.center)),
                              for (final m in rows)
                                Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(16, 8, 16, 0),
                                    child: _workerCard(m)),
                            ]));
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}
