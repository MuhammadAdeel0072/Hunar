import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/audit.dart';
import '../../core/data/providers.dart' show adminClaimsProvider;
import '../../core/data/support_contact.dart';

import '../../core/data/journey_logic.dart' show statusLabel;
import '../../core/data/worker_report.dart' show buildSimplePdf;
import '../../core/download/download.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import 'admin_core.dart';
import '../../core/widgets/pull_to_refresh.dart';

/// Moderation, admin accounts, audit, system settings and analytics
/// modules (v5.1.2). See admin_ops.dart for the shared pattern.

/// Newest first by createdAt; documents without a date go last
/// instead of vanishing (an orderBy query would drop them).
List<Map<String, dynamic>> sortAdminRowsNewest(
    List<Map<String, dynamic>> rows) {
  final out = [...rows];
  out.sort((a, b) {
    final da = parseAdminDate(a['createdAt']);
    final db = parseAdminDate(b['createdAt']);
    if (da == null && db == null) return 0;
    if (da == null) return 1;
    if (db == null) return -1;
    return db.compareTo(da);
  });
  return out;
}

String _reportCsvCell(Object? v) => '"${'${v ?? ''}'.replaceAll('"', '""')}"';

/// CSV export of user reports (same shape as the worker report).
String adminReportsCsv(List<Map<String, dynamic>> rows,
    {required String filterLabel}) {
  final b = StringBuffer()
    ..writeln('Hunar user reports,$filterLabel')
    ..writeln(
        'Report ID,Type,Status,Reason,Reported user ID,Reporter ID,Chat ID,Created,Resolved by');
  for (final m in rows) {
    b.writeln([
      m['id'],
      m['type'],
      m['status'],
      m['reason'],
      m['reportedUserId'],
      m['reporterId'],
      m['chatId'],
      parseAdminDate(m['createdAt'])?.toIso8601String() ?? '',
      m['resolvedBy'],
    ].map(_reportCsvCell).join(','));
  }
  return b.toString();
}

/// PDF lines for user reports (fed to buildSimplePdf).
List<String> adminReportsLines(List<Map<String, dynamic>> rows,
    {required String filterLabel}) {
  final open = rows.where((m) => m['status'] == 'open').length;
  return [
    'Hunar - User Reports',
    'Filter: $filterLabel',
    'Total: ${rows.length} (open $open, resolved ${rows.length - open})',
    '',
    for (final m in rows)
      '${fmtAdminDate(m['createdAt'])} | ${adminStr(m, 'type', 'report')} | '
          '${adminStr(m, 'status', 'open')} | ${adminStr(m, 'reason')} | '
          'reported ${adminStr(m, 'reportedUserId')} | '
          'by ${adminStr(m, 'reporterId')}',
  ];
}

/// Read-only reported-chat viewer shared by Reported chats and
/// Reports. Newest 100 messages, shown oldest-to-newest.
void openReportedChatSheet(BuildContext context, String chatId, String title,
    {Map<String, dynamic> participantNames = const {}}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Row(children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700))),
            const AdminStatusChip('read-only'),
          ]),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('chats')
                .doc(chatId)
                .collection('messages')
                .orderBy('createdAt', descending: true)
                .limit(100)
                .snapshots(),
            builder: (context, snap) {
              if (snap.hasError) {
                logLoadError('admin chat read', snap.error!);
                return const Center(
                    child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                      'Could not open this chat. It may not be flagged '
                      'as reported, or your account may not have the '
                      'support permission.',
                      textAlign: TextAlign.center),
                ));
              }
              if (!snap.hasData) return const SkeletonList();
              final docs = snap.data!.docs.reversed.toList();
              if (docs.isEmpty) {
                return const Center(
                    child: Text('There are no messages in this chat.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final m = docs[i].data();
                  final senderId = adminStr(m, 'senderId');
                  final sender = adminStr(m, 'senderName',
                      '${participantNames[senderId] ?? senderId}');
                  final text = adminStr(m, 'text');
                  return Card(
                    child: ListTile(
                      title: Text(text.isNotEmpty
                          ? text
                          : '(${adminStr(m, 'type', 'attachment')})'),
                      subtitle:
                          Text('$sender • ${fmtAdminDate(m['createdAt'])}'),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]),
    ),
  );
}

// ------------------------------------------------------------ reviews

/// Review moderation: admin reads ALL reviews (including hidden);
/// public queries filter `hidden == false`.
class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});
  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsState();
}

class _AdminReviewsState extends State<AdminReviewsScreen> {
  String _q = '';
  int _retry = 0;

  /// Optimistic hidden-state overrides for real reviews, rolled
  /// back if the backend call fails (v5.1.7).
  final Map<String, bool> _hiddenOverride = {};
  final Set<String> _busy = {};

  Future<void> _setHidden(Map<String, dynamic> m, bool hidden) async {
    if (!_busy.add('${m['id']}')) return;
    try {
      await _setHiddenInner(m, hidden);
    } finally {
      _busy.remove('${m['id']}');
      if (mounted) setState(() {});
    }
  }

  Future<void> _setHiddenInner(Map<String, dynamic> m, bool hidden) async {
    final reason = await promptReason(context,
        title: hidden ? 'Hide this review?' : 'Show this review again?',
        hint: 'The rating is taken out of the average, or put back.',
        required: true);
    if (reason == null || !mounted) return;
    if (!await ensureStepUp(context) || !mounted) return;
    setState(() => _hiddenOverride['${m['id']}'] = hidden);
    final ok = await adminCall(
        context,
        'adminModerateReview',
        {'reviewId': m['id'], 'hidden': hidden, 'reason': reason},
        doneMessage: hidden ? 'Review hidden.' : 'Review is now visible.');
    if (!ok && mounted) {
      setState(() => _hiddenOverride.remove('${m['id']}'));
    }
  }

  bool _matches(Map<String, dynamic> m) =>
      _q.isEmpty ||
      '${m['customerName']} ${m['text']} ${m['workerId']} ${m['bookingId']}'
          .toLowerCase()
          .contains(_q.toLowerCase());

  Widget _card(Map<String, dynamic> m) {
    final hidden = _hiddenOverride['${m['id']}'] ?? (m['hidden'] == true);
    final rating = adminNum(m, 'rating').toInt();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(adminStr(m, 'customerName', 'Customer'),
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            AdminStatusChip(hidden ? 'hidden' : 'visible'),
          ]),
          const SizedBox(height: 4),
          Row(children: [
            for (var i = 1; i <= 5; i++)
              Icon(i <= rating ? Icons.star : Icons.star_border,
                  size: 17, color: AppColors.accent),
            const SizedBox(width: 8),
            Expanded(
                child: Text(fmtAdminDate(m['createdAt']),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary))),
          ]),
          const SizedBox(height: 6),
          Text(adminStr(m, 'text')),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: hidden
                ? FilledButton.icon(
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Unhide'),
                    onPressed: _busy.contains('${m['id']}')
                        ? null
                        : () => _setHidden(m, false))
                : TextButton.icon(
                    icon: const Icon(Icons.visibility_off_outlined, size: 18),
                    label: const Text('Hide review'),
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.dangerText),
                    onPressed: _busy.contains('${m['id']}')
                        ? null
                        : () => _setHidden(m, true)),
          ),
        ]),
      ),
    );
  }

  Widget _list(List<Map<String, dynamic>> rows) =>
      ListView(padding: const EdgeInsets.only(bottom: 16), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: AdminSearchField(
              hint: 'Search reviews', onChanged: (v) => setState(() => _q = v)),
        ),
        if (rows.isEmpty)
          const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No review found.', textAlign: TextAlign.center)),
        for (final m in rows)
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _card(m)),
      ]);

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'support',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Review moderation', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('reviews')
                      .limit(100)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin reviews', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load reviews',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    if (snap.data!.docs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.rate_review_outlined,
                        title: 'No reviews yet',
                        subtitle:
                            'Reviews will appear here as soon as they arrive.',
                      );
                    }
                    final rows = sortAdminRowsNewest(snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where(_matches)
                        .toList());
                    return _list(rows);
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 3),
        ),
      );
}

// ------------------------------------------------------------ reports

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});
  @override
  State<AdminReportsScreen> createState() => _AdminReportsState();
}

class _AdminReportsState extends State<AdminReportsScreen> {
  int _retry = 0;
  String _filter = 'open';
  String _q = '';
  bool _exporting = false;
  final Set<String> _busy = {};

  bool _matches(Map<String, dynamic> m) {
    if (_filter != 'all' && m['status'] != _filter) return false;
    if (_q.isEmpty) return true;
    return '${m['reason']} ${m['type']} ${m['reportedUserId']} '
            '${m['reporterId']} ${m['chatId']}'
        .toLowerCase()
        .contains(_q.toLowerCase());
  }

  Future<void> _setStatus(
      Map<String, dynamic> m,
      DocumentReference<Map<String, dynamic>> ref,
      String status) async {
    if (!_busy.add('${m['id']}')) return;
    setState(() {});
    try {
      final me = FirebaseAuth.instance.currentUser?.uid ?? '';
      await auditedWrite(
          ref,
          {
            'status': status,
            'resolvedBy': status == 'resolved' ? me : null,
            'resolvedAt':
                status == 'resolved' ? FieldValue.serverTimestamp() : null,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          action: status == 'resolved' ? 'report_resolve' : 'report_reopen',
          update: true);
      // A resolved chat report also leaves the reported-chats queue
      // (rules let a support admin clear only that flag). Best
      // effort: the report itself is already resolved.
      final chatId = adminStr(m, 'chatId');
      if (status == 'resolved' && chatId.isNotEmpty) {
        try {
          await FirebaseFirestore.instance
              .collection('chats')
              .doc(chatId)
              .update({'reported': false});
        } catch (_) {}
      }
      if (mounted) {
        adminSnack(context,
            status == 'resolved' ? 'Report resolved.' : 'Report reopened.');
      }
    } catch (e) {
      logLoadError('admin report status', e);
      if (mounted) adminSnack(context, friendlyAdminError(e));
    } finally {
      _busy.remove('${m['id']}');
      if (mounted) setState(() {});
    }
  }

  Future<void> _export(List<Map<String, dynamic>> rows,
      {required bool pdf}) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final label = switch (_filter) {
        'open' => 'Open reports',
        'resolved' => 'Resolved reports',
        _ => 'All reports',
      };
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final name = 'hunar-user-reports-$stamp.${pdf ? 'pdf' : 'csv'}';
      final bytes = pdf
          ? buildSimplePdf(adminReportsLines(rows, filterLabel: label))
          : utf8.encode(adminReportsCsv(rows, filterLabel: label));
      final saved = await saveExportFile(
          name, bytes, pdf ? 'application/pdf' : 'text/csv');
      if (mounted) adminSnack(context, 'Report exported: $saved');
    } catch (e) {
      logLoadError('admin reports export', e);
      if (mounted) {
        adminSnack(context, 'Could not export the reports. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Widget _card(
      Map<String, dynamic> m, DocumentReference<Map<String, dynamic>> ref) {
    final status = adminStr(m, 'status', 'open');
    final chatId = adminStr(m, 'chatId');
    final busy = _busy.contains('${m['id']}');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.flag_outlined, color: AppColors.danger),
            const SizedBox(width: 8),
            Expanded(
                child: Text(adminStr(m, 'reason', 'Report'),
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            AdminStatusChip(status),
          ]),
          const SizedBox(height: 6),
          Text(
              [
                'Type: ${adminStr(m, 'type', 'report')}',
                if (adminStr(m, 'reportedUserId').isNotEmpty)
                  'Reported user: ${adminStr(m, 'reportedUserId')}',
                if (adminStr(m, 'reporterId').isNotEmpty)
                  'Reported by: ${adminStr(m, 'reporterId')}',
                if (fmtAdminDate(m['createdAt']).isNotEmpty)
                  fmtAdminDate(m['createdAt']),
              ].join('\n'),
              style: const TextStyle(
                  fontSize: 12.5, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(alignment: WrapAlignment.end, children: [
            if (chatId.isNotEmpty)
              TextButton.icon(
                  icon: const Icon(Icons.forum_outlined, size: 18),
                  label: const Text('View chat'),
                  onPressed: () =>
                      openReportedChatSheet(context, chatId, 'Reported chat')),
            if (status == 'resolved')
              TextButton(
                  onPressed: busy ? null : () => _setStatus(m, ref, 'open'),
                  child: const Text('Reopen'))
            else
              FilledButton(
                  onPressed: busy ? null : () => _setStatus(m, ref, 'resolved'),
                  child: const Text('Resolve')),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'support',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Reports', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('reports')
                      .limit(200)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin reports', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load reports',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    final all = sortAdminRowsNewest(snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .toList());
                    final refs = {
                      for (final d in snap.data!.docs) d.id: d.reference
                    };
                    final rows = all.where(_matches).toList();
                    return ListView(
                        padding: const EdgeInsets.only(bottom: 16),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                            child: Column(children: [
                              AdminSearchField(
                                  hint: 'Search reason, type or user ID',
                                  onChanged: (v) => setState(() => _q = v)),
                              const SizedBox(height: 10),
                              Row(children: [
                                for (final (v, l) in const [
                                  ('open', 'Open'),
                                  ('resolved', 'Resolved'),
                                  ('all', 'All'),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ChoiceChip(
                                      label: Text(l),
                                      selected: _filter == v,
                                      onSelected: (_) =>
                                          setState(() => _filter = v),
                                    ),
                                  ),
                                const Spacer(),
                                IconButton(
                                  tooltip: 'Export PDF',
                                  icon:
                                      const Icon(Icons.picture_as_pdf_outlined),
                                  onPressed: _exporting
                                      ? null
                                      : () => _export(rows, pdf: true),
                                ),
                                IconButton(
                                  tooltip: 'Export CSV',
                                  icon: const Icon(Icons.description_outlined),
                                  onPressed: _exporting
                                      ? null
                                      : () => _export(rows, pdf: false),
                                ),
                              ]),
                            ]),
                          ),
                          if (rows.isEmpty)
                            Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                    all.isEmpty
                                        ? 'No reports yet. User reports will appear here as soon as they arrive.'
                                        : 'No report matches this filter.',
                                    textAlign: TextAlign.center)),
                          for (final m in rows)
                            Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 8, 16, 0),
                                child: _card(m, refs['${m['id']}']!)),
                        ]);
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 3),
        ),
      );
}

// ------------------------------------------------------------ reported chats

/// Read-only view of chats a user reported. Admin never sends
/// messages from here; "Mark reviewed" only clears the reported
/// flag so the chat leaves this queue.
class AdminReportedChatsScreen extends StatefulWidget {
  const AdminReportedChatsScreen({super.key});
  @override
  State<AdminReportedChatsScreen> createState() => _AdminReportedChatsState();
}

class _AdminReportedChatsState extends State<AdminReportedChatsScreen> {
  int _retry = 0;
  final Set<String> _busy = {};

  Future<void> _markReviewed(
      QueryDocumentSnapshot<Map<String, dynamic>> d) async {
    if (!await confirmAdminAction(context,
            title: 'Mark chat reviewed?',
            body:
                'This chat will leave the reported-chats queue. The chat itself is not changed.',
            confirmLabel: 'Mark reviewed') ||
        !mounted) {
      return;
    }
    if (!_busy.add(d.id)) return;
    if (mounted) setState(() {});
    try {
      // Rules allow a support admin to clear ONLY this flag, so a
      // reviewed chat leaves the queue; nothing else on the chat
      // document is touched.
      await d.reference.update({'reported': false});
      if (mounted) adminSnack(context, 'Chat marked reviewed.');
    } catch (e) {
      logLoadError('admin reported chat reviewed', e);
      if (mounted) adminSnack(context, friendlyAdminError(e));
    } finally {
      _busy.remove(d.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'support',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Reported chats', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('chats')
                      .where('reported', isEqualTo: true)
                      .limit(50)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin reported chats', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load reported chats',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    if (snap.data!.docs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.forum_outlined,
                        title: 'No reported chats',
                        subtitle:
                            'Reported chats will appear here in read-only form.',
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
                              for (final d in snap.data!.docs)
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 8, 16, 0),
                                  child: Card(
                                    child: ListTile(
                                      leading: const Icon(Icons.forum_outlined,
                                          color: AppColors.primary),
                                      title: Text(
                                          adminStr(d.data(), 'title',
                                              'Chat ${d.id.substring(0, 6)}'),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      subtitle: Text(
                                          adminStr(d.data(), 'lastMessage')),
                                      trailing: TextButton(
                                        onPressed: _busy.contains(d.id)
                                            ? null
                                            : () => _markReviewed(d),
                                        child: const Text('Mark reviewed'),
                                      ),
                                      onTap: () => openReportedChatSheet(
                                          context,
                                          d.id,
                                          adminStr(d.data(), 'title', 'Chat')),
                                    ),
                                  ),
                                ),
                            ]));
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 3),
        ),
      );
}

// ------------------------------------------------------------ admin accounts

/// SuperAdmin only: admin accounts, roles and modules.
///
/// Spark-compatible: listing/creating Admin accounts needs the
/// Firebase Admin SDK (Cloud Functions cannot deploy on the free
/// Spark plan), so this screen never calls undeployed callables —
/// that only produced a generic "something went wrong". It shows
/// the signed-in Admin's own account, role and modules from the
/// ID-token claims, plus owner guidance. Claims are never granted
/// from the client.
class AdminAccountsScreen extends ConsumerWidget {
  const AdminAccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminGate(
        module: 'settings',
        superAdminOnly: true,
        builder: (context) {
          final claims = ref.watch(adminClaimsProvider).valueOrNull;
          final user =
              adminBackendReady ? FirebaseAuth.instance.currentUser : null;
          final role = claims?['adminRole'] as String? ?? AdminSession.role;
          final mods = claims?['adminModules'];
          final modules = role == 'superAdmin'
              ? adminModuleNames
              : (mods is List
                  ? mods.map((e) => '$e').toList()
                  : AdminSession.modules);
          return Scaffold(
            appBar: adminBar(context, 'Admin accounts & roles',
                subtitle: 'SuperAdmin', showBack: true),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                AdminProfileHeader(
                    email: user?.email ?? AdminSession.email,
                    name: user?.displayName,
                    role: role,
                    modulesCount: modules.length,
                    compact: true),
                const SizedBox(height: 14),
                const Text('Your Admin account',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Role: ${role ?? '—'}',
                              style: const TextStyle(
                                  color: AppColors.textSecondary)),
                          if (user != null)
                            Text('Account ID: ${user.uid}',
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary)),
                          const SizedBox(height: 10),
                          const Text('Modules',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          if (modules.isEmpty)
                            const Text('No modules in this account claims.',
                                style:
                                    TextStyle(color: AppColors.textSecondary))
                          else
                            Wrap(spacing: 6, runSpacing: 6, children: [
                              for (final m in modules)
                                Chip(label: Text(statusLabel(m))),
                            ]),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () =>
                                ref.invalidate(adminClaimsProvider),
                            icon: const Icon(Icons.refresh),
                            label: const Text('Refresh my claims'),
                          ),
                        ]),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Adding another Admin',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Admin accounts cannot be created or listed inside '
                      'the app on the free Firebase Spark plan, and the '
                      'app must never grant Admin access itself.\n\n'
                      'Owner steps:\n'
                      '1. Create the user in Firebase Console > '
                      'Authentication (project hunar-near-me-2026).\n'
                      '2. On your own computer, run '
                      'scripts/r1/admin_roles.mjs to list, add, limit or '
                      'disable administrators. Keep the service-account '
                      'key on your computer only — never share it.\n'
                      '3. The new Admin signs in here and sets up an '
                      'authenticator app. After a change of access, sign '
                      'out and in again so it loads.',
                      style: TextStyle(height: 1.45),
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: const AdminNav(index: 4),
          );
        },
      );
}

// ------------------------------------------------------------ audit log

/// Every word of [query] appears in the person, action, target, reason
/// or professional of this entry (FR-ADM-036).
bool auditMatches(Map<String, dynamic> m, String query) {
  final text = [
    m['action'],
    statusLabel('${m['action'] ?? ''}'),
    for (final key in [
      'actorEmail', 'actorId', 'target', 'reason', 'workerId', //
      'trade', 'name', 'bookingId', 'reference'
    ])
      m[key] ?? '',
  ].join(' ').toLowerCase();
  return query.toLowerCase().split(RegExp(r'\s+')).every(text.contains);
}

class AdminAuditScreen extends StatefulWidget {
  const AdminAuditScreen({super.key});
  @override
  State<AdminAuditScreen> createState() => _AdminAuditState();
}

class _AdminAuditState extends State<AdminAuditScreen> {
  String _q = '';
  int _retry = 0;
  DateTimeRange? _range;

  /// Entries read so far; the search looks at these.
  int _limit = 200;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2024),
        lastDate: now,
        initialDateRange: _range);
    if (picked != null && mounted) {
      setState(() {
        _range = picked;
        _limit = 200;
      });
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> get _stream {
    Query<Map<String, dynamic>> q = FirebaseFirestore.instance
        .collection('auditLog')
        .orderBy('createdAt', descending: true);
    final range = _range;
    if (range != null) {
      q = q
          .where('createdAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(range.start))
          .where('createdAt',
              isLessThan: Timestamp.fromDate(
                  DateUtils.addDaysToDate(range.end, 1)));
    }
    return q.limit(_limit).snapshots();
  }

  Widget _list(List<Map<String, dynamic>> rows, {required int read}) =>
      ListView(padding: const EdgeInsets.only(bottom: 16), children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: AdminSearchField(
              hint: 'Search by person, action or target',
              onChanged: (v) => setState(() => _q = v)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                    avatar: const Icon(Icons.date_range_outlined, size: 18),
                    label: Text(_range == null
                        ? 'All dates'
                        : '${DateUtils.dateOnly(_range!.start).toString().substring(0, 10)}'
                            ' to ${DateUtils.dateOnly(_range!.end).toString().substring(0, 10)}'),
                    onPressed: _pickRange),
                if (_range != null)
                  TextButton(
                      onPressed: () => setState(() => _range = null),
                      child: const Text('Clear dates')),
              ]),
        ),
        if (rows.isEmpty)
          const Padding(
              padding: EdgeInsets.all(24),
              child:
                  Text('No audit entry found.', textAlign: TextAlign.center)),
        for (final m in rows)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.history_outlined,
                    color: AppColors.primary),
                title: Text(statusLabel(adminStr(m, 'action', 'action')),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text([
                  [
                    adminStr(m, 'actorEmail', adminStr(m, 'actorId')),
                    fmtAdminDate(m['createdAt']),
                  ].where((s) => s.isNotEmpty).join(' • '),
                  if (adminStr(m, 'target').isNotEmpty)
                    'Changed: ${adminStr(m, 'target')}',
                  if (adminStr(m, 'reason').isNotEmpty)
                    'Reason: ${adminStr(m, 'reason')}',
                ].join('\n')),
              ),
            ),
          ),
        if (read >= _limit)
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton(
                onPressed: () => setState(() => _limit += 200),
                child: Text('Read older entries ($read searched so far)')),
          ),
      ]);

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'settings',
        superAdminOnly: true,
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Audit log',
              subtitle: 'SuperAdmin', showBack: true),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey((_retry, _range, _limit)),
                  stream: _stream,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin audit', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load the audit log',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    if (snap.data!.docs.isEmpty && _range == null) {
                      return const FriendlyEmpty(
                        icon: Icons.history_outlined,
                        title: 'The audit log is empty',
                        subtitle: 'Admin actions will be recorded here.',
                      );
                    }
                    final rows = snap.data!.docs
                        .map((d) => {...d.data(), 'id': d.id})
                        .where((m) => auditMatches(m, _q))
                        .toList();
                    return _list(rows, read: snap.data!.docs.length);
                  },
                ),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ system settings

/// SuperAdmin only: `settings/system` doc.
class AdminSystemSettingsScreen extends StatefulWidget {
  const AdminSystemSettingsScreen({super.key});
  @override
  State<AdminSystemSettingsScreen> createState() => _AdminSystemSettingsState();
}

class _AdminSystemSettingsState extends State<AdminSystemSettingsScreen> {
  final _radius = TextEditingController(text: '10');
  final _expiry = TextEditingController(text: '15');
  final _bidPresets = TextEditingController(text: '24');
  final _bidDefault = TextEditingController(text: '24');
  final _commission = TextEditingController(text: '5');
  final _otpAttempts = TextEditingController(text: '5');
  final _otpCooldown = TextEditingController(text: '60');
  final _minVersion = TextEditingController(text: '5.1.2');
  final _supportPhone =
      TextEditingController(text: SupportContact.fallback.phoneDisplay);
  bool _maintenance = false;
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
          .doc('system')
          .get();
      final supportDoc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('support')
          .get();
      final m = doc.data() ?? const <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        _radius.text = '${adminNum(m, 'defaultRadiusKm', 10)}';
        _expiry.text = '${adminNum(m, 'requestExpiryMinutes', 15).toInt()}';
        _bidPresets.text =
            ((m['bidDurationPresetsHours'] as List?) ?? const [24]).join(', ');
        _bidDefault.text =
            '${adminNum(m, 'defaultBidDurationHours', 24).toInt()}';
        _commission.text = '${adminNum(m, 'commissionBps', 500) / 100}';
        _otpAttempts.text = '${adminNum(m, 'otpMaxAttempts', 5).toInt()}';
        _otpCooldown.text = '${adminNum(m, 'otpCooldownSeconds', 60).toInt()}';
        _minVersion.text = adminStr(m, 'minAppVersion', '5.1.2');
        _maintenance = m['maintenanceMode'] == true;
        _supportPhone.text =
            SupportContact.fromMap(supportDoc.data()).phoneDisplay;
        _loaded = true;
      });
    } catch (e) {
      logLoadError('admin system settings', e);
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
          'Admin backend is not configured, so settings cannot be saved.');
      return;
    }
    final support = SupportContact.tryParse(_supportPhone.text);
    if (support == null) {
      adminSnack(context,
          'Enter a valid Pakistani mobile number, for example 0326 2630381.');
      return;
    }
    if (!await ensureStepUp(context) || !mounted) return;
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      addAuditedWrite(
          batch,
          db.collection('settings').doc('support'),
          {
            ...support.toMap(
                updatedBy: FirebaseAuth.instance.currentUser?.uid ?? ''),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          action: 'support_number_change',
          details: {'phoneDisplay': support.phoneDisplay});
      addAuditedWrite(
          batch,
          db.collection('settings').doc('system'),
          {
            'defaultRadiusKm': double.tryParse(_radius.text.trim()) ?? 10,
            'requestExpiryMinutes': int.tryParse(_expiry.text.trim()) ?? 15,
            'bidDurationPresetsHours': _bidPresets.text
                .split(',')
                .map((e) => int.tryParse(e.trim()))
                .whereType<int>()
                .where((v) => v >= 1 && v <= 168)
                .toList(),
            'defaultBidDurationHours':
                int.tryParse(_bidDefault.text.trim()) ?? 24,
            'commissionBps':
                ((double.tryParse(_commission.text.trim()) ?? 5) * 100)
                    .round()
                    .clamp(0, 5000),
            'otpMaxAttempts': int.tryParse(_otpAttempts.text.trim()) ?? 5,
            'otpCooldownSeconds': int.tryParse(_otpCooldown.text.trim()) ?? 60,
            'maintenanceMode': _maintenance,
            'minAppVersion': _minVersion.text.trim(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          action: 'system_settings_change');
      await batch.commit();
      if (mounted) {
        adminSnack(context, 'System settings saved.');
      }
    } catch (e) {
      logLoadError('admin system save', e);
      if (mounted) {
        adminSnack(
            context, 'Could not save. Check the server setup and permissions.');
      }
    }
  }

  Widget _numField(TextEditingController c, String label, IconData icon) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: LabeledField(
          label: label,
          child: AppField(
              controller: c,
              hint: 'Enter a number',
              icon: icon,
              keyboard: TextInputType.number),
        ),
      );

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'settings',
        superAdminOnly: true,
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'System settings',
              subtitle: 'SuperAdmin', showBack: true),
          body: !_loaded
              ? const Center(child: CircularProgressIndicator())
              : !adminBackendReady
                  ? AdminBackendUnavailable(onRetry: _load)
                  : _loadError != null
                      ? AdminLoadError(
                          title: 'Could not load system settings',
                          error: _loadError,
                          onRetry: _load)
                      : ListView(padding: const EdgeInsets.all(16), children: [
                          _numField(_radius, 'Default worker radius (km)',
                              Icons.radar_outlined),
                          _numField(_expiry, 'Request expiry (minutes, legacy)',
                              Icons.timer_outlined),
                          LabeledField(
                            label:
                                'Bid duration presets (hours, comma separated)',
                            child: AppField(
                                controller: _bidPresets,
                                hint: 'For example: 6, 12, 24',
                                icon: Icons.gavel_outlined),
                          ),
                          const SizedBox(height: 12),
                          _numField(_bidDefault, 'Default bid duration (hours)',
                              Icons.hourglass_bottom_outlined),
                          _numField(
                              _commission,
                              'Commission % (initial 5, max 50)',
                              Icons.percent_outlined),
                          _numField(_otpAttempts, 'OTP max attempts',
                              Icons.pin_outlined),
                          _numField(
                              _otpCooldown,
                              'OTP resend cooldown (seconds)',
                              Icons.hourglass_bottom_outlined),
                          LabeledField(
                            label: 'Minimum app version (force update)',
                            child: AppField(
                                controller: _minVersion,
                                hint: 'For example: 5.1.2',
                                icon: Icons.system_update_outlined),
                          ),
                          const SizedBox(height: 12),
                          LabeledField(
                            label: 'Help & support number (Call / WhatsApp)',
                            child: AppField(
                                controller: _supportPhone,
                                hint: '03XX XXXXXXX',
                                icon: Icons.support_agent,
                                keyboard: TextInputType.phone),
                          ),
                          const SizedBox(height: 8),
                          Card(
                            child: SwitchListTile(
                              title: const Text('Maintenance mode',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w700)),
                              subtitle: const Text(
                                  'When this is on, users will see a maintenance message.'),
                              value: _maintenance,
                              onChanged: (v) =>
                                  setState(() => _maintenance = v),
                            ),
                          ),
                          const SizedBox(height: 16),
                          PrimaryButton(
                              label: 'Save system settings', onPressed: _save),
                        ]),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ analytics

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});
  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsState();
}

class _AdminAnalyticsState extends State<AdminAnalyticsScreen> {
  bool _loading = true;
  Object? _loadError;
  List<(String, num)> _byCategory = const [];
  List<(String, num)> _byArea = const [];
  List<(String, num)> _noResult = const [];
  int _totalRequests = 0;
  bool _sampleCapped = false;
  int _completed = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    if (!adminBackendReady) {
      setState(() => _loading = false);
      return;
    }
    try {
      final db = FirebaseFirestore.instance;
      final requests = await db.collection('requests').limit(500).get();
      final cat = <String, int>{};
      final area = <String, int>{};
      final expired = <String, int>{};
      for (final d in requests.docs) {
        final m = d.data();
        final c = adminStr(m, 'category', 'Other');
        cat[c] = (cat[c] ?? 0) + 1;
        final loc = m['location'];
        final a = loc is Map
            ? adminStr(loc.cast<String, dynamic>(), 'areaLabel')
            : adminStr(m, 'areaLabel');
        if (a.isNotEmpty) area[a] = (area[a] ?? 0) + 1;
        if (m['status'] == 'expired') expired[c] = (expired[c] ?? 0) + 1;
      }
      final bookings = await db
          .collection('bookings')
          .where('status', isEqualTo: 'completed')
          .count()
          .get();
      // Exact total (Stage 4): docs.length was capped at 500 and
      // silently presented as the total.
      final total = await db.collection('requests').count().get();
      List<(String, num)> sorted(Map<String, int> m) =>
          (m.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
              .take(6)
              .map((e) => (e.key, e.value as num))
              .toList();
      if (!mounted) return;
      setState(() {
        _loading = false;
        _byCategory = sorted(cat);
        _byArea = sorted(area);
        _noResult = sorted(expired);
        _totalRequests = total.count ?? requests.docs.length;
        _sampleCapped = requests.docs.length >= 500;
        _completed = bookings.count ?? 0;
      });
    } catch (e) {
      logLoadError('admin analytics', e);
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = e;
        });
      }
    }
  }

  Widget _barsCard(String title, List<(String, num)> rows,
      {String emptyText = 'No data yet.'}) {
    final maxV = rows.fold<num>(1, (m, r) => r.$2 > m ? r.$2 : m);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 8),
          if (rows.isEmpty)
            Text(emptyText,
                style: const TextStyle(color: AppColors.textSecondary))
          else
            for (final (label, value) in rows)
              AdminHBar(label: label, value: value, max: maxV),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'analytics',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Analytics', showBack: true),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : !adminBackendReady
                  ? AdminBackendUnavailable(onRetry: _load)
                  : _loadError != null
                      ? AdminLoadError(
                          title: 'Could not load analytics',
                          error: _loadError,
                          onRetry: _load)
                      : ListView(padding: const EdgeInsets.all(16), children: [
                          Row(children: [
                            Expanded(
                                child: AdminKpiCard(
                                    icon: Icons.assignment_outlined,
                                    label: 'Total requests',
                                    value: '$_totalRequests')),
                            const SizedBox(width: 10),
                            Expanded(
                                child: AdminKpiCard(
                                    icon: Icons.task_alt_outlined,
                                    label: 'Completed jobs',
                                    value: '$_completed')),
                          ]),
                          if (_sampleCapped)
                            const Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: Text(
                                  'Breakdowns below are based on a '
                                  '500-request sample; the totals above '
                                  'are exact.',
                                  style: TextStyle(
                                      color: AppColors.textSecondary)),
                            ),
                          const AdminSectionTitle('Top categories'),
                          _barsCard('Requests by category', _byCategory),
                          const AdminSectionTitle('Top areas / cities'),
                          _barsCard('Requests by area', _byArea),
                          const AdminSectionTitle('No-result demand (expired)'),
                          _barsCard('Expired requests by category', _noResult,
                              emptyText:
                                  'No expired requests — demand is being met.'),
                        ]),
          bottomNavigationBar: const AdminNav(index: 4),
        ),
      );
}

// ------------------------------------------------------------ disputes (Phase 8)
/// Display name for one dispute party. Never returns a raw uid: the
/// dispute doc itself only stores customerId/workerId, so the name is
/// resolved from (in order) a name stamped on the dispute, the booking
/// (workerName is stamped at booking creation), then the party's
/// profile documents (`users.name`/`displayName`, `workers.displayName`).
/// Falls back to the plain role label when nothing resolves.
String disputePartyName({
  required Map<String, dynamic> dispute,
  Map<String, dynamic>? booking,
  Map<String, dynamic>? userProfile,
  Map<String, dynamic>? workerProfile,
  required bool isCustomer,
}) {
  final uid = '${dispute[isCustomer ? 'customerId' : 'workerId'] ?? ''}';
  final candidates = <Object?>[
    dispute[isCustomer ? 'customerName' : 'workerName'],
    booking?[isCustomer ? 'customerName' : 'workerName'],
    userProfile?['name'],
    userProfile?['displayName'],
    workerProfile?['displayName'],
    workerProfile?['name'],
  ];
  for (final c in candidates) {
    final name = '${c ?? ''}'.trim();
    if (name.isNotEmpty && name != uid && name != 'null') return name;
  }
  return isCustomer ? 'Customer' : 'Worker';
}

/// Card heading for a dispute: the booked category when known, never
/// the booking/dispute id.
String disputeCardTitle(Map<String, dynamic>? booking) {
  final category = '${booking?['category'] ?? ''}'.trim();
  return category.isEmpty || category == 'null'
      ? 'Dispute'
      : '$category dispute';
}

/// Admin dispute queue: decision records outcome/reason/maker/time and an
/// audit history entry. No refund/reversal is performed (owner decision).
class AdminDisputesScreen extends StatefulWidget {
  const AdminDisputesScreen({super.key});
  @override
  State<AdminDisputesScreen> createState() => _AdminDisputesState();
}

class _AdminDisputesState extends State<AdminDisputesScreen> {
  int _retry = 0;
  String _filter = 'open';
  final Set<String> _busy = {};

  /// Resolved party names per dispute id, cached so stream rebuilds
  /// do not refetch booking/profile documents.
  final Map<String, Future<({String customer, String worker, String title})>>
      _namesCache = {};

  Future<Map<String, dynamic>?> _docOrNull(String path) async {
    try {
      final parts = path.split('/');
      return (await FirebaseFirestore.instance
              .collection(parts[0])
              .doc(parts[1])
              .get())
          .data();
    } catch (_) {
      // Missing/deleted profile or a rules refusal must never break
      // the queue; the role-label fallback covers it.
      return null;
    }
  }

  Future<({String customer, String worker, String title})> _resolveNames(
      QueryDocumentSnapshot<Map<String, dynamic>> d) {
    return _namesCache.putIfAbsent(d.id, () async {
      final m = d.data();
      final bookingId = '${m['bookingId'] ?? ''}';
      final customerId = '${m['customerId'] ?? ''}';
      final workerId = '${m['workerId'] ?? ''}';
      final results = await Future.wait([
        if (bookingId.isNotEmpty)
          _docOrNull('bookings/$bookingId')
        else
          Future.value(null),
        if (customerId.isNotEmpty)
          _docOrNull('users/$customerId')
        else
          Future.value(null),
        if (workerId.isNotEmpty)
          _docOrNull('users/$workerId')
        else
          Future.value(null),
        if (workerId.isNotEmpty)
          _docOrNull('workers/$workerId')
        else
          Future.value(null),
      ]);
      return (
        customer: disputePartyName(
            dispute: m,
            booking: results[0],
            userProfile: results[1],
            isCustomer: true),
        worker: disputePartyName(
            dispute: m,
            booking: results[0],
            userProfile: results[2],
            workerProfile: results[3],
            isCustomer: false),
        title: disputeCardTitle(results[0]),
      );
    });
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'bookings',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Disputes', showBack: true),
          bottomNavigationBar: const AdminNav(index: 4),
          body: !adminBackendReady
              ? AdminBackendUnavailable(onRetry: () => setState(() => _retry++))
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  key: ValueKey(_retry),
                  stream: FirebaseFirestore.instance
                      .collection('disputes')
                      .orderBy('createdAt', descending: true)
                      .limit(100) // bounded (Stage 4): newest 100
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.hasError) {
                      logLoadError('admin disputes', snap.error!);
                      return AdminLoadError(
                          title: 'Could not load disputes',
                          error: snap.error,
                          onRetry: () => setState(() => _retry++));
                    }
                    if (!snap.hasData) return const SkeletonList();
                    final allDocs = snap.data!.docs;
                    final docs = allDocs
                        .where((d) =>
                            _filter == 'all' || d.data()['status'] == _filter)
                        .toList();
                    if (allDocs.isEmpty) {
                      return const FriendlyEmpty(
                        icon: Icons.gavel_outlined,
                        title: 'No disputes',
                        subtitle:
                            'Disputes will appear here as soon as they are opened.',
                      );
                    }
                    return HunarPullToRefresh(
                        onRefresh: () async {
                          if (mounted) setState(() {});
                        },
                        child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: AppSpace.page,
                            children: [
                              Wrap(spacing: 8, children: [
                                for (final (v, l) in const [
                                  ('open', 'Open'),
                                  ('decided', 'Decided'),
                                  ('all', 'All'),
                                ])
                                  ChoiceChip(
                                    label: Text(l),
                                    selected: _filter == v,
                                    onSelected: (_) =>
                                        setState(() => _filter = v),
                                  ),
                              ]),
                              const SizedBox(height: AppSpace.md),
                              if (docs.isEmpty)
                                const Padding(
                                    padding: EdgeInsets.all(24),
                                    child: Text(
                                        'No dispute matches this filter.',
                                        textAlign: TextAlign.center)),
                              for (final d in docs)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: AppSpace.md),
                                  child: FutureBuilder<
                                      ({
                                        String customer,
                                        String worker,
                                        String title
                                      })>(
                                    future: _resolveNames(d),
                                    builder: (context, namesSnap) {
                                      // Names resolve from the booking /
                                      // profiles; raw ids are never shown.
                                      final names = namesSnap.data ??
                                          (
                                            customer: disputePartyName(
                                                dispute: d.data(),
                                                isCustomer: true),
                                            worker: disputePartyName(
                                                dispute: d.data(),
                                                isCustomer: false),
                                            title: 'Dispute',
                                          );
                                      return Card(
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.all(AppSpace.lg),
                                          child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(children: [
                                                  Expanded(
                                                      child: Text(names.title,
                                                          style: AppType
                                                              .bodyStrong)),
                                                  const SizedBox(
                                                      width: AppSpace.sm),
                                                  AdminStatusChip(
                                                      '${d.data()['status']}'),
                                                ]),
                                                const SizedBox(
                                                    height: AppSpace.sm),
                                                Text('${d.data()['reason']}',
                                                    style: AppType.body),
                                                const SizedBox(
                                                    height: AppSpace.xs),
                                                Text(
                                                    'Customer: ${names.customer}'
                                                    '\nWorker: ${names.worker}'
                                                    '${fmtAdminDate(d.data()['createdAt']).isEmpty ? '' : '\nOpened: ${fmtAdminDate(d.data()['createdAt'])}'}'
                                                    '\nCommission: ${statusLabel(d.data()['commissionState'] ?? 'deducted_frozen')}'
                                                    '${d.data()['decision'] != null ? '\nDecision: ${statusLabel(d.data()['decision'])} — ${d.data()['decisionReason']}' : ''}',
                                                    style: AppType.caption),
                                                if (d.data()['status'] ==
                                                    'open') ...[
                                                  const SizedBox(
                                                      height: AppSpace.md),
                                                  SizedBox(
                                                    width: double.infinity,
                                                    child: FilledButton(
                                                        onPressed: _busy
                                                                .contains(d.id)
                                                            ? null
                                                            : () => _decide(d,
                                                                customerName:
                                                                    names
                                                                        .customer,
                                                                workerName: names
                                                                    .worker),
                                                        child: const Text(
                                                            'Review and decide')),
                                                  ),
                                                ],
                                              ]),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ]));
                  },
                ),
        ),
      );

  Future<void> _decide(QueryDocumentSnapshot<Map<String, dynamic>> d,
      {required String customerName, required String workerName}) async {
    var outcome = 'no_action';
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
        context: context,
        builder: (_) => StatefulBuilder(
            builder: (context, setState) => AlertDialog(
                  title: const Text('Decide dispute'),
                  content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Customer: $customerName\nWorker: $workerName'),
                        const SizedBox(height: 12),
                        DropdownButton<String>(
                            value: outcome,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(
                                  value: 'customer_upheld',
                                  child: Text('Customer upheld')),
                              DropdownMenuItem(
                                  value: 'professional_upheld',
                                  child: Text('Professional upheld')),
                              DropdownMenuItem(
                                  value: 'no_action', child: Text('No action')),
                            ],
                            onChanged: (v) =>
                                setState(() => outcome = v ?? outcome)),
                        TextField(
                            controller: reason,
                            maxLines: 3,
                            decoration: const InputDecoration(
                                labelText: 'Decision reason (required)')),
                        const Text(
                            'No refund or commission reversal is performed automatically.'),
                      ]),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Record decision')),
                  ],
                )));
    if (ok != true) {
      reason.dispose();
      return;
    }
    if (reason.text.trim().isEmpty) {
      if (mounted) {
        adminSnack(context, 'Enter a decision reason. Nothing was recorded.');
      }
      return;
    }
    if (reason.text.trim().length > 1000) {
      if (mounted) {
        adminSnack(context,
            'Decision reason is too long. Keep it under 1000 characters.');
      }
      return;
    }
    if (!_busy.add(d.id)) return;
    if (mounted) setState(() {});
    try {
      // Sensitive decision: fresh-password step-up first (no
      // re-ask while still fresh), then the shared admin_core
      // logic, which re-checks self-decide/already-decided inside
      // its transaction and records decision + audit + history
      // atomically. adminCall shows the plain success/error
      // message; nothing here writes Firestore directly any more.
      if (!await ensureStepUp(context) || !mounted) return;
      await adminCall(
        context,
        'adminDecideDispute',
        {
          'disputeId': d.id,
          'outcome': outcome,
          'reason': reason.text.trim(),
        },
        doneMessage: 'Dispute decision recorded.',
      );
    } catch (e) {
      logLoadError('admin dispute decision', e);
      if (mounted) adminSnack(context, friendlyAdminError(e));
    } finally {
      _busy.remove(d.id);
      if (mounted) setState(() {});
    }
  }
}
