import 'package:flutter/material.dart';

import '../../core/data/trade_approval.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/widgets.dart' show PrimaryButton;

AppTone tradeTone(String? status) => switch (status) {
      'approved' => AppTone.success,
      'submitted' => AppTone.warning,
      'rejected' || 'suspended' => AppTone.danger,
      _ => AppTone.neutral,
    };

/// The professional's identity check and each trade, with its own status
/// and reason (FR-PRO-004, FR-PRO-007 to FR-PRO-010).
class VerificationCard extends StatelessWidget {
  const VerificationCard(
      {super.key,
      required this.trades,
      required this.applications,
      required this.approvedTrades,
      required this.identity,
      required this.onApply});

  /// Selected in the profile; applied and approved ones are added.
  final List<String> trades;
  final List<Map<String, dynamic>> applications;
  final List<String> approvedTrades;
  final Map<String, dynamic>? identity;
  final void Function(String trade) onApply;

  @override
  Widget build(BuildContext context) {
    final byTrade = {for (final a in applications) '${a['trade']}': a};
    final all = {
      ...trades,
      ...approvedTrades,
      for (final a in applications)
        if (a['status'] != 'withdrawn') '${a['trade']}',
    };
    final checked = identity?['decision'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Checks and approval', style: AppType.bodyStrong),
          const SizedBox(height: AppSpace.xs),
          const Text(
              'You receive requests only for trades that are approved. Each '
              'trade is checked separately, and approved trades keep working '
              'while a new one waits.',
              style: AppType.caption),
          const SizedBox(height: AppSpace.md),
          _row(
            title: 'Identity',
            label: switch (checked) {
              'passed' => 'Checked',
              'failed' => 'Not passed',
              _ => 'Waiting for check',
            },
            tone: switch (checked) {
              'passed' => AppTone.success,
              'failed' => AppTone.danger,
              _ => AppTone.warning,
            },
            detail: switch (checked) {
              'passed' => null,
              'failed' => '${identity?['reason'] ?? ''}',
              _ => 'Our staff check your CNIC in person. Do not send a photo '
                  'of it; the app never stores one.',
            },
          ),
          for (final trade in all) _trade(trade, byTrade[trade]),
        ]),
      ),
    );
  }

  Widget _trade(String trade, Map<String, dynamic>? a) {
    final status = a?['status'] as String? ??
        (approvedTrades.contains(trade) ? 'approved' : null);
    final reason = '${a?['reason'] ?? ''}'.trim();
    final earlier = decisionHistory(a);
    return _row(
      title: trade,
      label: status == null
          ? 'Not applied yet'
          : tradeStatusLabels[status] ?? status,
      tone: tradeTone(status),
      detail: [
        if (const ['rejected', 'suspended'].contains(status) &&
            reason.isNotEmpty)
          reason,
        // After sending it again, the earlier answer stays visible.
        if (status == 'submitted')
          for (final h in earlier.where((h) => '${h['reason']}'.isNotEmpty))
            'Earlier: ${h['reason']}',
        if (status == 'suspended') 'Contact support to have it reviewed.',
      ].join('\n'),
      action: !canApply(status)
          ? null
          : TextButton(
              onPressed: () => onApply(trade),
              child: Text(switch (status) {
                null || 'withdrawn' => 'Apply',
                'rejected' => 'Correct and send again',
                _ => 'Edit',
              })),
    );
  }

  Widget _row(
          {required String title,
          required String label,
          required AppTone tone,
          String? detail,
          Widget? action}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title, style: AppType.body),
                StatusBadge(label: label, tone: tone),
                if (action != null) action,
              ]),
          if (detail != null && detail.isNotEmpty)
            Text(detail,
                style: const TextStyle(
                    fontSize: 12.5, color: AppColors.textSecondary)),
        ]),
      );
}

/// Asks for the evidence of one trade. Null when the person goes back.
Future<Map<String, String>?> showTradeApplicationSheet(BuildContext context,
        {required String trade, Map<String, dynamic> initial = const {}}) =>
    showModalBottomSheet<Map<String, String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _TradeApplicationSheet(trade: trade, initial: initial),
    );

class _TradeApplicationSheet extends StatefulWidget {
  const _TradeApplicationSheet({required this.trade, required this.initial});
  final String trade;
  final Map<String, dynamic> initial;
  @override
  State<_TradeApplicationSheet> createState() => _TradeApplicationSheetState();
}

class _TradeApplicationSheetState extends State<_TradeApplicationSheet> {
  late final _fields = {
    for (final key in evidenceLabels.keys)
      key: TextEditingController(text: '${widget.initial[key] ?? ''}')
  };
  String? _error;

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _send() {
    final evidence =
        cleanEvidence({for (final e in _fields.entries) e.key: e.value.text});
    final error = evidenceError(evidence);
    if (error != null) return setState(() => _error = error);
    Navigator.pop(context, evidence);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg,
            AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Apply for ${widget.trade}', style: AppType.title),
          const SizedBox(height: AppSpace.xs),
          const Text(
              'Only you and the staff who check applications can read this. '
              'Bring documents when we meet you; do not write your CNIC '
              'number here.',
              style: AppType.caption),
          for (final MapEntry(:key, value: label)
              in evidenceLabels.entries) ...[
            const SizedBox(height: AppSpace.md),
            TextField(
              key: ValueKey('evidence-$key'),
              controller: _fields[key],
              minLines: 1,
              maxLines: 4,
              maxLength: 1000,
              decoration: InputDecoration(
                  labelText: key == 'references' ? label : '$label, optional',
                  counterText: ''),
            ),
          ],
          if (_error != null)
            Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Text(_error!,
                    style: const TextStyle(color: AppColors.dangerText))),
          const SizedBox(height: AppSpace.lg),
          PrimaryButton(label: 'Send for review', onPressed: _send),
        ]),
      );
}
