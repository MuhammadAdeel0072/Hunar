import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/data/worker_report.dart';
import '../../core/download/download.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import 'admin_core.dart';

/// Admin worker reports: daily / 7-day / 30-day / custom period,
/// exported client-side as PDF or CSV document (no paid service).
class AdminWorkerReportsScreen extends StatefulWidget {
  const AdminWorkerReportsScreen({super.key});
  @override
  State<AdminWorkerReportsScreen> createState() =>
      _AdminWorkerReportsState();
}

class _AdminWorkerReportsState extends State<AdminWorkerReportsScreen> {
  String _period = 'today';
  DateTimeRange? _custom;
  int _retry = 0;
  bool _exporting = false;

  (DateTime, DateTime, String) get _range {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (_period) {
      'week' => (
          today.subtract(const Duration(days: 6)),
          today.add(const Duration(days: 1)),
          'Last 7 days'
        ),
      'month' => (
          today.subtract(const Duration(days: 29)),
          today.add(const Duration(days: 1)),
          'Last 30 days'
        ),
      'custom' when _custom != null => (
          _custom!.start,
          _custom!.end.add(const Duration(days: 1)),
          '${_custom!.start.toIso8601String().substring(0, 10)} to '
              '${_custom!.end.toIso8601String().substring(0, 10)}'
        ),
      'all' => (DateTime(2020), today.add(const Duration(days: 1)), 'All time'),
      _ => (today, today.add(const Duration(days: 1)), 'Today (daily)'),
    };
  }

  Future<void> _export(List<WorkerReportRow> rows, String label,
      {required bool pdf}) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final name = 'hunar-worker-report-$stamp.${pdf ? 'pdf' : 'csv'}';
      final bytes = pdf
          ? buildSimplePdf(workerReportLines(rows, periodLabel: label))
          : utf8.encode(workerReportCsv(rows, periodLabel: label));
      final saved = await saveExportFile(
          name, bytes, pdf ? 'application/pdf' : 'text/csv');
      if (mounted) adminSnack(context, 'Report exported: $saved');
    } catch (e) {
      if (mounted) {
        adminSnack(context, 'Could not export the report. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) => AdminGate(
        module: 'workers',
        builder: (context) {
          final (start, end, label) = _range;
          return Scaffold(
            appBar: adminBar(context, 'Worker reports', showBack: true),
            body: !adminBackendReady
                ? AdminBackendUnavailable(
                    onRetry: () => setState(() => _retry++))
                : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    key: ValueKey(_retry),
                    stream: FirebaseFirestore.instance
                        .collection('workers')
                        .limit(500)
                        .snapshots(),
                    builder: (context, snap) {
                      if (snap.hasError) {
                        logLoadError('worker reports', snap.error!);
                        return AdminLoadError(
                            title: 'Could not load workers',
                            error: snap.error,
                            onRetry: () => setState(() => _retry++));
                      }
                      if (!snap.hasData) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }
                      final all = snap.data!.docs
                          .map((d) => WorkerReportRow.from(d.id, d.data()))
                          .toList();
                      final rows = filterReportRows(all,
                          start: start, endExclusive: end);
                      final summary = summarizeReport(rows);
                      return ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Wrap(spacing: 8, runSpacing: 8, children: [
                              for (final (v, l) in const [
                                ('today', 'Daily (today)'),
                                ('week', '7 days'),
                                ('month', '30 days'),
                                ('all', 'All time'),
                              ])
                                ChoiceChip(
                                  label: Text(l),
                                  selected: _period == v,
                                  onSelected: (_) =>
                                      setState(() => _period = v),
                                ),
                              ChoiceChip(
                                label: const Text('Custom period'),
                                selected: _period == 'custom',
                                onSelected: (_) async {
                                  final picked = await showDateRangePicker(
                                    context: context,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime.now(),
                                    initialDateRange: _custom,
                                  );
                                  if (picked != null && mounted) {
                                    setState(() {
                                      _custom = picked;
                                      _period = 'custom';
                                    });
                                  }
                                },
                              ),
                            ]),
                            const SizedBox(height: 14),
                            Card(
                                child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text('Workers — $label',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16)),
                                    const SizedBox(height: 6),
                                    Text('Total: ${summary.total}'),
                                    Text(
                                        'By status: ${summary.byStatus.entries.map((e) => '${e.key} ${e.value}').join(', ')}'),
                                    Text(
                                        'By fee: ${summary.byFeeStatus.entries.map((e) => '${e.key} ${e.value}').join(', ')}'),
                                  ]),
                            )),
                            const SizedBox(height: 12),
                            Row(children: [
                              Expanded(
                                  child: FilledButton.icon(
                                      icon: const Icon(
                                          Icons.picture_as_pdf_outlined),
                                      label: const Text('Export PDF'),
                                      onPressed: _exporting
                                          ? null
                                          : () =>
                                              _export(rows, label, pdf: true))),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: OutlinedButton.icon(
                                      icon: const Icon(
                                          Icons.description_outlined),
                                      label: const Text('Export CSV'),
                                      onPressed: _exporting
                                          ? null
                                          : () => _export(rows, label,
                                              pdf: false))),
                            ]),
                            const SizedBox(height: 14),
                            if (rows.isEmpty)
                              const FriendlyEmpty(
                                icon: Icons.assessment_outlined,
                                title: 'No workers in this period',
                                subtitle:
                                    'Choose another period to generate the report.',
                              )
                            else
                              for (final r in rows)
                                Card(
                                    child: ListTile(
                                  leading: const Icon(
                                      Icons.engineering_outlined,
                                      color: AppColors.primary),
                                  title: Text(r.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  subtitle: Text(
                                      '${r.trade} • ${r.area} • fee ${r.feeStatus} • '
                                      '${r.date?.toIso8601String().substring(0, 10) ?? '-'}'),
                                  trailing: AdminStatusChip(r.status),
                                )),
                          ]);
                    },
                  ),
            bottomNavigationBar: const AdminNav(index: 4),
          );
        },
      );
}
