import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/data/trade_approval.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/widgets.dart' show PrimaryButton;
import '../worker/trade_applications.dart' show tradeTone;
import 'admin_core.dart';

/// How long an application has waited, for the queue (FR-ADM-005).
String waitingLabel(DateTime? since, DateTime now) {
  if (since == null) return 'Just sent';
  final d = now.difference(since);
  if (d.inHours < 1) return 'Waiting less than an hour';
  if (d.inHours < 24) return 'Waiting ${d.inHours} h';
  return 'Waiting ${d.inDays} ${d.inDays == 1 ? 'day' : 'days'}';
}

String _day(DateTime d) => '${d.day}/${d.month}/${d.year}';

/// "Today" for a check done today, or the start of an earlier day.
DateTime _checkTime(DateTime day) {
  final now = DateTime.now();
  return DateUtils.isSameDay(day, now)
      ? now.subtract(const Duration(minutes: 1))
      : DateUtils.dateOnly(day);
}

class _DateField extends StatelessWidget {
  const _DateField(
      {required this.label,
      required this.value,
      required this.onChanged,
      required this.first,
      required this.last,
      this.empty = 'Not set'});
  final String label;
  final String empty;
  final DateTime? value;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(label),
        subtitle: Text(value == null ? empty : _day(value!)),
        trailing: const Icon(Icons.calendar_today_outlined, size: 20),
        onTap: () async {
          final picked = await showDatePicker(
              context: context,
              initialDate: value ?? first,
              firstDate: first,
              lastDate: last);
          if (picked != null) onChanged(picked);
        },
      );
}

// --------------------------------------------------------------- identity

typedef IdentityAnswer = ({bool passed, DateTime checkedOn, String reason});

/// The result of a CNIC check done in person. No image or number is asked
/// for or stored (FR-PRO-007, FR-ADM-006, OD-29).
Future<IdentityAnswer?> showIdentityCheckDialog(
        BuildContext context, String name) =>
    showDialog<IdentityAnswer>(
        context: context, builder: (_) => _IdentityDialog(name: name));

class _IdentityDialog extends StatefulWidget {
  const _IdentityDialog({required this.name});
  final String name;
  @override
  State<_IdentityDialog> createState() => _IdentityDialogState();
}

class _IdentityDialogState extends State<_IdentityDialog> {
  bool? _passed;
  DateTime _day = DateTime.now();
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _save() {
    if (_passed == null) {
      return setState(() => _error = 'Choose the result.');
    }
    if (_passed == false && _reason.text.trim().isEmpty) {
      return setState(() => _error = 'A reason is required.');
    }
    Navigator.pop(context, (
      passed: _passed!,
      checkedOn: _checkTime(_day),
      reason: _reason.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text('Identity check: ${widget.name}'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Look at the original CNIC in person and compare name '
                'and face. Record only the result here.'),
            RadioGroup<bool>(
              groupValue: _passed,
              onChanged: (v) => setState(() => _passed = v),
              child: const Column(children: [
                RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    value: true,
                    title: Text('Passed')),
                RadioListTile(
                    contentPadding: EdgeInsets.zero,
                    value: false,
                    title: Text('Not passed')),
              ]),
            ),
            _DateField(
                label: 'Date of the check',
                value: _day,
                first: DateTime(2024),
                last: DateTime.now(),
                onChanged: (d) => setState(() => _day = d)),
            if (_passed == false)
              TextField(
                  controller: _reason,
                  maxLines: 3,
                  minLines: 1,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                      labelText: 'Reason, shown to the professional',
                      counterText: '')),
            if (_error != null)
              Text(_error!,
                  style: const TextStyle(color: AppColors.dangerText)),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(onPressed: _save, child: const Text('Save result')),
        ],
      );
}

/// Asks, confirms the password and saves. True when it was recorded.
Future<bool> recordIdentityCheck(
    BuildContext context, String workerId, String name) async {
  final a = await showIdentityCheckDialog(context, name);
  if (a == null || !context.mounted) return false;
  if (!await ensureStepUp(context) || !context.mounted) return false;
  return adminCall(
      context,
      'recordIdentity',
      {
        'workerId': workerId,
        'passed': a.passed,
        'checkedOn': a.checkedOn,
        'reason': a.reason,
      },
      doneMessage: 'Identity result recorded.');
}

// ------------------------------------------------------------- one trade

/// Records the checks and approves [application], or changes them.
Future<bool> approveTradeFlow(BuildContext context,
    Map<String, dynamic> application, String riskLevel) async {
  final data = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          TradeApprovalSheet(application: application, riskLevel: riskLevel));
  if (data == null || !context.mounted) return false;
  if (!await ensureStepUp(context) || !context.mounted) return false;
  return adminCall(context, 'decideTrade',
      {'applicationId': application['id'], 'status': 'approved', ...data},
      doneMessage: '${application['trade']} approved.');
}

/// Rejects or suspends one trade, with a reason the professional reads.
Future<bool> refuseTradeFlow(BuildContext context,
    Map<String, dynamic> application, String status) async {
  final suspend = status == 'suspended';
  final reason = await promptReason(context,
      title: '${suspend ? 'Suspend' : 'Reject'} ${application['trade']}?',
      hint: 'The professional will see this reason. Other trades keep working.',
      required: true);
  if (reason == null || !context.mounted) return false;
  if (!await ensureStepUp(context) || !context.mounted) return false;
  return adminCall(context, 'decideTrade',
      {'applicationId': application['id'], 'status': status, 'reason': reason},
      doneMessage:
          '${application['trade']} ${suspend ? 'suspended' : 'rejected'}.');
}

class TradeApprovalSheet extends StatefulWidget {
  const TradeApprovalSheet(
      {super.key, required this.application, required this.riskLevel});
  final Map<String, dynamic> application;
  final String riskLevel;
  @override
  State<TradeApprovalSheet> createState() => _TradeApprovalSheetState();
}

class _TradeApprovalSheetState extends State<TradeApprovalSheet> {
  late final Set<String> _done = {
    for (final c in (widget.application['checks'] as List?) ?? const [])
      if (tradeCheckLabels.containsKey(c)) '$c'
  };
  late final _assessor =
      TextEditingController(text: '${widget.application['assessor'] ?? ''}');
  final _exception = TextEditingController();
  DateTime _day = DateTime.now();
  DateTime? _until;
  String? _error;

  @override
  void dispose() {
    _assessor.dispose();
    _exception.dispose();
    super.dispose();
  }

  void _save() {
    final checks = [
      for (final c in tradeCheckLabels.keys)
        if (_done.contains(c)) c
    ];
    final error = tradeDecisionError(
        status: 'approved',
        riskLevel: widget.riskLevel,
        checks: checks,
        exception: _exception.text,
        reason: '',
        assessor: _assessor.text);
    if (error != null) return setState(() => _error = error);
    Navigator.pop(context, {
      'checks': checks,
      'assessor': _assessor.text.trim(),
      'exception': _exception.text.trim(),
      'checkedOn': _checkTime(_day),
      'validUntil': _until,
    });
  }

  @override
  Widget build(BuildContext context) {
    final required = requiredTradeChecks[widget.riskLevel]!;
    final missing = missingTradeChecks(widget.riskLevel, _done);
    final tomorrow =
        DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 1));
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg,
          AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Approve ${widget.application['trade']}', style: AppType.title),
        Text(
            '${riskLevelLabels[widget.riskLevel]}. Tick only the checks that '
            'were done; customers see them with the date.',
            style: AppType.caption),
        for (final MapEntry(key: id, value: label) in tradeCheckLabels.entries)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: _done.contains(id),
            title: Text(label),
            subtitle: required.contains(id) ? const Text('Required') : null,
            onChanged: (on) =>
                setState(() => on == true ? _done.add(id) : _done.remove(id)),
          ),
        TextField(
            key: const ValueKey('assessor'),
            controller: _assessor,
            maxLength: 120,
            decoration: const InputDecoration(
                labelText: 'Who did the checks', counterText: '')),
        _DateField(
            label: 'Date of the checks',
            value: _day,
            first: DateTime(2024),
            last: DateTime.now(),
            onChanged: (d) => setState(() => _day = d)),
        _DateField(
            label: 'Approval ends on, optional',
            empty: 'No end date',
            value: _until,
            first: tomorrow,
            last: tomorrow.add(const Duration(days: 3650)),
            onChanged: (d) => setState(() => _until = d)),
        if (missing.isNotEmpty)
          TextField(
              key: const ValueKey('exception'),
              controller: _exception,
              minLines: 1,
              maxLines: 3,
              maxLength: 1000,
              decoration: InputDecoration(
                  labelText: 'Why approve without the missing checks?',
                  helperMaxLines: 3,
                  helperText: 'Missing: '
                      '${missing.map((c) => tradeCheckLabels[c]).join(', ')}. '
                      'The exception is kept in the audit log.',
                  counterText: '')),
        if (_error != null)
          Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: Text(_error!,
                  style: const TextStyle(color: AppColors.dangerText))),
        const SizedBox(height: AppSpace.lg),
        PrimaryButton(label: 'Approve this trade', onPressed: _save),
      ]),
    );
  }
}

/// One trade application: evidence, completeness, waiting time and the
/// decisions that are possible now.
class TradeApplicationCard extends StatelessWidget {
  const TradeApplicationCard(
      {super.key,
      required this.application,
      required this.worker,
      required this.riskLevel,
      required this.now,
      this.ownCase = false,
      this.showWorker = true,
      this.onApprove,
      this.onRefuse,
      this.onIdentity});
  final Map<String, dynamic> application;
  final Map<String, dynamic>? worker;
  final String riskLevel;
  final DateTime now;
  final bool ownCase;
  final bool showWorker;
  final VoidCallback? onApprove;
  final void Function(String status)? onRefuse;

  /// Records the identity check of someone approved before it was asked.
  final VoidCallback? onIdentity;

  /// What still has to happen before this trade can be approved.
  String? get _blocker => ownCase
      ? 'This is your own application. Another administrator must decide it.'
      : worker?['identityCheck'] == null
          ? 'Record the identity check first.'
          : worker?['status'] != 'approved'
              ? 'Approve the profile first.'
              : null;

  @override
  Widget build(BuildContext context) {
    final a = application;
    final status = '${a['status']}';
    final evidence = (a['evidence'] as Map?) ?? const {};
    final checks = [
      for (final c in (a['checks'] as List?) ?? const [])
        tradeCheckLabels[c] ?? '$c'
    ];
    final notGiven = [
      for (final e in evidenceLabels.entries)
        if ('${evidence[e.key] ?? ''}'.isEmpty) e.value
    ];
    final history = decisionHistory(a);
    final undecided = status == 'submitted';
    Widget line(String text) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.xs),
        child: Text(text, style: AppType.caption));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${a['trade']}', style: AppType.bodyStrong),
                StatusBadge(
                    label: tradeStatusLabels[status] ?? status,
                    tone: tradeTone(status)),
                Text(riskLevelLabels[riskLevel]!, style: AppType.caption),
              ]),
          if (showWorker) line(adminStr(worker, 'displayName', 'Professional')),
          if (undecided)
            line(waitingLabel(parseAdminDate(a['submittedAt']), now)),
          for (final e in evidenceLabels.entries)
            if ('${evidence[e.key] ?? ''}'.isNotEmpty)
              line('${e.value}: ${evidence[e.key]}'),
          if (undecided && notGiven.isNotEmpty)
            line('Not given: ${notGiven.join('; ')}'),
          if (checks.isNotEmpty) line('Checks done: ${checks.join(', ')}'),
          if ('${a['exception'] ?? ''}'.isNotEmpty)
            line('Exception: ${a['exception']}'),
          for (final h in history)
            line([
              tradeStatusLabels[h['decision']] ?? '${h['decision']}',
              fmtAdminDate(h['decidedAt']),
              'by ${h['decidedBy']}',
              if ('${h['reason']}'.isNotEmpty) '${h['reason']}',
            ].where((s) => s.isNotEmpty).join(' • ')),
          if (_blocker != null && status != 'rejected')
            Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Text(_blocker!,
                    style: const TextStyle(color: AppColors.dangerText))),
          if (!ownCase)
            Wrap(spacing: AppSpace.sm, children: [
              if (worker != null &&
                  worker!['identityCheck'] == null &&
                  status != 'rejected')
                OutlinedButton(
                    onPressed: onIdentity,
                    child: const Text('Record identity check')),
              if (const ['submitted', 'approved', 'suspended'].contains(status))
                FilledButton(
                    onPressed: _blocker == null ? onApprove : null,
                    child: Text(switch (status) {
                      'approved' => 'Update checks',
                      'suspended' => 'Reinstate',
                      _ => 'Approve trade',
                    })),
              if (undecided)
                OutlinedButton(
                    onPressed: () => onRefuse?.call('rejected'),
                    child: const Text('Reject')),
              if (status == 'approved')
                OutlinedButton(
                    onPressed: () => onRefuse?.call('suspended'),
                    child: const Text('Suspend trade')),
            ]),
        ]),
      ),
    );
  }
}

/// Every trade of one professional, with approve, suspend and reinstate
/// for one trade at a time (FR-ADM-004).
class AdminWorkerTradesScreen extends StatelessWidget {
  const AdminWorkerTradesScreen(
      {super.key, required this.workerId, required this.name});
  final String workerId;
  final String name;

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'approvals',
        builder: (context) => Scaffold(
          appBar: adminBar(context, 'Trades of $name', showBack: true),
          body: AdminTradeApplications(workerId: workerId),
        ),
      );
}

/// Trade applications from Firestore: the waiting queue, oldest first, or
/// every trade of one professional.
class AdminTradeApplications extends StatefulWidget {
  const AdminTradeApplications({super.key, this.workerId});
  final String? workerId;
  @override
  State<AdminTradeApplications> createState() => _AdminTradeApplicationsState();
}

class _AdminTradeApplicationsState extends State<AdminTradeApplications> {
  int _retry = 0;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> get _stream {
    final all = _db.collection('tradeApplications');
    return (widget.workerId == null
            ? all.where('status', isEqualTo: 'submitted')
            : all.where('workerId', isEqualTo: widget.workerId))
        .limit(100)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
        key: ValueKey(_retry),
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            logLoadError('trade applications', snap.error!);
            return AdminLoadError(
                title: 'Could not load trade applications',
                error: snap.error,
                onRetry: () => setState(() => _retry++));
          }
          if (!snap.hasData) return const SkeletonList();
          final rows = [
            for (final d in snap.data!.docs) {...d.data(), 'id': d.id}
          ]..sort((a, b) => (parseAdminDate(a['submittedAt']) ?? DateTime.now())
              .compareTo(parseAdminDate(b['submittedAt']) ?? DateTime.now()));
          if (rows.isEmpty) {
            return const FriendlyEmpty(
                icon: Icons.handyman_outlined,
                title: 'No trade applications',
                subtitle: 'Each trade a professional applies for appears here '
                    'as its own item.');
          }
          return ListView(
              padding: const EdgeInsets.all(AppSpace.lg),
              children: [
                for (final a in rows)
                  _ApplicationItem(
                      key: ValueKey(a['id']),
                      application: a,
                      showWorker: widget.workerId == null)
              ]);
        },
      );
}

/// One application with its professional and the risk level of its trade.
class _ApplicationItem extends StatefulWidget {
  const _ApplicationItem(
      {super.key, required this.application, required this.showWorker});
  final Map<String, dynamic> application;
  final bool showWorker;
  @override
  State<_ApplicationItem> createState() => _ApplicationItemState();
}

class _ApplicationItemState extends State<_ApplicationItem> {
  late final _worker = FirebaseFirestore.instance
      .doc('workers/${widget.application['workerId']}')
      .snapshots();
  late final _category = FirebaseFirestore.instance
      .doc('categories/${widget.application['categoryId']}')
      .get();

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: _worker,
        builder: (context, worker) => FutureBuilder(
          future: _category,
          builder: (context, category) {
            final a = widget.application;
            final risk = riskLevelOf(category.data?.data());
            return TradeApplicationCard(
              application: a,
              worker: worker.data?.data(),
              riskLevel: risk,
              now: DateTime.now(),
              showWorker: widget.showWorker,
              ownCase: a['workerId'] == FirebaseAuth.instance.currentUser?.uid,
              onApprove: category.hasData
                  ? () => approveTradeFlow(context, a, risk)
                  : null,
              onRefuse: (status) => refuseTradeFlow(context, a, status),
              onIdentity: () => recordIdentityCheck(context, '${a['workerId']}',
                  adminStr(worker.data?.data(), 'displayName', 'Professional')),
            );
          },
        ),
      );
}
