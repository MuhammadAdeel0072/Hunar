import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/demo/demo_store.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import 'admin_core.dart';
import 'admin_demo.dart';

/// Users/Customers and all-workers admin modules (v5.1.2).
/// Three-state pattern: real Firestore data, friendly empty, or
/// clearly-labelled demo data with working local actions when the
/// backend is not set up yet / a stream fails.

Future<bool> _setUserStatus(
    BuildContext context, String uid, String status, String name) async {
  final suspending = status == 'suspended';
  final reason = await promptReason(context,
      title: suspending ? 'Suspend $name?' : 'Restore $name?',
      hint: suspending ? 'Reason for suspending' : 'Reason for restoring',
      required: suspending);
  if (reason == null || !context.mounted) return false;
  if (!await ensureStepUp(context) || !context.mounted) return false;
  return adminCall(context, 'adminSetUserStatus',
      {'uid': uid, 'status': status, 'reason': reason},
      doneMessage: suspending ? 'Account suspended.' : 'Account restored.');
}

/// Rebuild when a persisted demo decision lands so decided items
/// disappear at once and stay gone on reopen (v5.1.7).
mixin _DemoDecisionListener<T extends StatefulWidget> on State<T> {
  void _onDemoChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    DemoStore.instance.ensureLoaded();
    DemoStore.instance.addListener(_onDemoChanged);
  }

  @override
  void dispose() {
    DemoStore.instance.removeListener(_onDemoChanged);
    super.dispose();
  }
}

/// SCR-127 Customers / users list.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersState();
}

class _AdminUsersState extends State<AdminUsersScreen>
    with _DemoDecisionListener {
  String _q = '';
  int _retry = 0;
  List<AdminDemoRow> get _demo => demoUsers();
  final Map<String, String> _statusOverride = {};

  bool _matches(Map<String, dynamic> m) {
    if (_q.isEmpty) return true;
    final hay = '${m['name']} ${m['email']} ${m['mobile']} ${m['status']}'
        .toLowerCase();
    return hay.contains(_q.toLowerCase());
  }

  Widget _userCard(Map<String, dynamic> m, {required bool isDemo}) {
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
            CircleAvatar(
                backgroundColor: AppColors.tint,
                child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(
                        color: AppColors.primaryPressed,
                        fontWeight: FontWeight.w700))),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  if (isDemo)
                    adminDemoTitle(name)
                  else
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
                      if (isDemo) {
                        DemoStore.instance.decideQueueItem(
                            adminQueueUsers, '${m['id']}', 'active');
                        adminSnack(context, 'Demo: account restored.');
                      } else {
                        setState(
                            () => _statusOverride['${m['id']}'] = 'active');
                        final ok = await _setUserStatus(
                            context, '${m['id']}', 'active', name);
                        if (!ok && mounted) {
                          setState(() => _statusOverride.remove('${m['id']}'));
                        }
                      }
                    })
                : OutlinedButton.icon(
                    icon: const Icon(Icons.block_outlined, size: 18),
                    label: const Text('Suspend'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger),
                    onPressed: () async {
                      if (isDemo) {
                        final reason = await promptReason(context,
                            title: 'Suspend $name?',
                            hint: 'Reason for suspending');
                        if (reason != null && mounted) {
                          DemoStore.instance.decideQueueItem(
                              adminQueueUsers, '${m['id']}', 'suspended');
                          adminSnack(context, 'Demo: account suspended.');
                        }
                      } else {
                        setState(
                            () => _statusOverride['${m['id']}'] = 'suspended');
                        final ok = await _setUserStatus(
                            context, '${m['id']}', 'suspended', name);
                        if (!ok && mounted) {
                          setState(() => _statusOverride.remove('${m['id']}'));
                        }
                      }
                    }),
          ),
        ]),
      ),
    );
  }

  Widget _demoBody() {
    final rows = _demo.where(_matches).toList();
    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      DemoBanner(onRetry: () => setState(() => _retry++)),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _userCard(m, isDemo: true)),
    ]);
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'users',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Users & customers', showBack: true),
          body: !adminBackendReady
              ? _demoBody()
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .limit(200)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin users', snap.error!);
                      return _demoBody();
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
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
                    return ListView(
                        padding: const EdgeInsets.only(bottom: 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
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
                                child: _userCard(m, isDemo: false)),
                        ]);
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

class _AdminWorkersState extends State<AdminWorkersScreen>
    with _DemoDecisionListener {
  String _q = '';
  String _filter = 'all';
  int _retry = 0;
  List<AdminDemoRow> get _demo => demoAllWorkers();
  final Map<String, String> _statusOverride = {};

  static const _filters = [
    ('all', 'All'),
    ('approved', 'Approved'),
    ('under_review', 'Pending'),
    ('suspended', 'Suspended'),
  ];

  bool _matches(Map<String, dynamic> m) {
    if (_filter != 'all' && m['status'] != _filter) return false;
    if (_q.isEmpty) return true;
    return '${m['displayName']} ${m['mainTrade']} ${m['areaLabel']}'
        .toLowerCase()
        .contains(_q.toLowerCase());
  }

  Widget _workerCard(Map<String, dynamic> m, {required bool isDemo}) {
    final name = adminStr(m, 'displayName', 'Worker');
    final status =
        _statusOverride['${m['id']}'] ?? adminStr(m, 'status', 'draft');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(
                backgroundColor: AppColors.tint,
                child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(
                        color: AppColors.primaryPressed,
                        fontWeight: FontWeight.w700))),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  if (isDemo)
                    adminDemoTitle(name)
                  else
                    Text(name,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                      '${adminStr(m, 'mainTrade')} • ${adminStr(m, 'areaLabel')}',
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
          if (isDemo && adminStr(m, 'email').isNotEmpty)
            AdminVerifiedLine(
                icon: Icons.email_outlined,
                value: adminStr(m, 'email'),
                verified: m['emailVerified'] == true),
          if (!isDemo) AdminContactLine(uid: '${m['id']}'),
          // Fee state visible for every worker, not only in the
          // approval queue (v5.1.10).
          if (isDemo)
            AdminFeeStatusLine(worker: m)
          else
            AdminWorkerFeeLine(worker: m),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            if (status == 'under_review')
              TextButton(
                  onPressed: () => context.go('/admin/approvals'),
                  child: const Text('Review application')),
            if (status == 'suspended')
              FilledButton.icon(
                  icon: const Icon(Icons.lock_open_outlined, size: 18),
                  label: const Text('Restore'),
                  onPressed: () async {
                    if (isDemo) {
                      DemoStore.instance.decideQueueItem(
                          adminQueueWorkers, '${m['id']}', 'approved');
                      adminSnack(context, 'Demo: worker restored.');
                    } else {
                      setState(
                          () => _statusOverride['${m['id']}'] = 'approved');
                      final ok = await _setUserStatus(
                          context, '${m['id']}', 'active', name);
                      if (!ok && mounted) {
                        setState(() => _statusOverride.remove('${m['id']}'));
                      }
                    }
                  })
            else if (status == 'approved')
              OutlinedButton.icon(
                  icon: const Icon(Icons.block_outlined, size: 18),
                  label: const Text('Suspend'),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger),
                  onPressed: () async {
                    if (isDemo) {
                      final reason = await promptReason(context,
                          title: 'Suspend $name?',
                          hint: 'Reason for suspending');
                      if (reason != null && mounted) {
                        DemoStore.instance.decideQueueItem(
                            adminQueueWorkers, '${m['id']}', 'suspended');
                        adminSnack(context, 'Demo: worker suspended.');
                      }
                    } else {
                      setState(
                          () => _statusOverride['${m['id']}'] = 'suspended');
                      final ok = await _setUserStatus(
                          context, '${m['id']}', 'suspended', name);
                      if (!ok && mounted) {
                        setState(() => _statusOverride.remove('${m['id']}'));
                      }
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
          AdminSearchField(
              hint: 'Search by worker, trade or area',
              onChanged: (v) => setState(() => _q = v)),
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

  Widget _demoBody() {
    final rows = _demo.where(_matches).toList();
    return ListView(padding: const EdgeInsets.only(bottom: 16), children: [
      DemoBanner(onRetry: () => setState(() => _retry++)),
      _header(),
      if (rows.isEmpty)
        const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No worker matches this filter.',
                textAlign: TextAlign.center)),
      for (final m in rows)
        Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _workerCard(m, isDemo: true)),
    ]);
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'workers',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'All workers', showBack: true),
          body: !adminBackendReady
              ? _demoBody()
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('workers')
                      .limit(200)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin workers', snap.error!);
                      return _demoBody();
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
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
                    return ListView(
                        padding: const EdgeInsets.only(bottom: 16),
                        children: [
                          _header(),
                          if (rows.isEmpty)
                            const Padding(
                                padding: EdgeInsets.all(24),
                                child: Text('No worker matches this filter.',
                                    textAlign: TextAlign.center)),
                          for (final m in rows)
                            Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 0),
                                child: _workerCard(m, isDemo: false)),
                        ]);
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}
