import 'dart:convert';

/// Admin worker report: pure filtering/summary/export logic.
/// Period is inclusive [start, endExclusive). A worker belongs to
/// the period by approvedAt when present, else createdAt.
class WorkerReportRow {
  const WorkerReportRow({
    required this.id,
    required this.name,
    required this.trade,
    required this.area,
    required this.status,
    required this.feeStatus,
    required this.rating,
    required this.reviews,
    required this.available,
    required this.date,
  });
  final String id;
  final String name;
  final String trade;
  final String area;
  final String status;
  final String feeStatus;
  final double rating;
  final int reviews;
  final bool available;
  final DateTime? date;

  factory WorkerReportRow.from(String id, Map<String, dynamic> m) {
    DateTime? d(Object? v) {
      if (v == null) return null;
      try {
        return (v as dynamic).toDate() as DateTime;
      } catch (_) {
        return v is DateTime ? v : null;
      }
    }

    return WorkerReportRow(
      id: id,
      name: '${m['displayName'] ?? 'Worker'}',
      trade: '${m['mainTrade'] ?? ''}',
      area: '${m['areaLabel'] ?? ''}',
      status: '${m['status'] ?? 'draft'}',
      feeStatus: '${m['feeStatus'] ?? 'unpaid'}',
      rating: ((m['ratingAvg'] as num?) ?? 0).toDouble(),
      reviews: ((m['reviewCount'] as num?) ?? 0).toInt(),
      available: m['available'] == true,
      date: d(m['approvedAt']) ?? d(m['createdAt']),
    );
  }
}

List<WorkerReportRow> filterReportRows(
  List<WorkerReportRow> rows, {
  required DateTime start,
  required DateTime endExclusive,
}) =>
    rows.where((r) {
      final d = r.date;
      if (d == null) return false;
      return !d.isBefore(start) && d.isBefore(endExclusive);
    }).toList()
      ..sort((a, b) => (a.date ?? start).compareTo(b.date ?? start));

class WorkerReportSummary {
  const WorkerReportSummary(this.total, this.byStatus, this.byFeeStatus);
  final int total;
  final Map<String, int> byStatus;
  final Map<String, int> byFeeStatus;
}

WorkerReportSummary summarizeReport(List<WorkerReportRow> rows) {
  final byStatus = <String, int>{};
  final byFee = <String, int>{};
  for (final r in rows) {
    byStatus[r.status] = (byStatus[r.status] ?? 0) + 1;
    byFee[r.feeStatus] = (byFee[r.feeStatus] ?? 0) + 1;
  }
  return WorkerReportSummary(rows.length, byStatus, byFee);
}

String _csvCell(String v) => '"${v.replaceAll('"', '""')}"';

String workerReportCsv(List<WorkerReportRow> rows,
    {required String periodLabel}) {
  final b = StringBuffer()
    ..writeln('Hunar worker report,$periodLabel')
    ..writeln(
        'Name,Trade,Area,Status,Fee status,Rating,Reviews,Available,Date,Worker ID');
  for (final r in rows) {
    b.writeln([
      r.name,
      r.trade,
      r.area,
      r.status,
      r.feeStatus,
      r.rating.toStringAsFixed(1),
      '${r.reviews}',
      r.available ? 'yes' : 'no',
      r.date?.toIso8601String() ?? '',
      r.id,
    ].map(_csvCell).join(','));
  }
  return b.toString();
}

List<String> workerReportLines(List<WorkerReportRow> rows,
    {required String periodLabel}) {
  final s = summarizeReport(rows);
  return [
    'Hunar - Worker Report',
    'Period: $periodLabel',
    'Total workers: ${s.total}',
    'By status: ${s.byStatus.entries.map((e) => '${e.key} ${e.value}').join(', ')}',
    'By fee: ${s.byFeeStatus.entries.map((e) => '${e.key} ${e.value}').join(', ')}',
    '',
    for (final r in rows)
      '${r.name} | ${r.trade} | ${r.area} | ${r.status} | fee ${r.feeStatus} | '
          '${r.rating.toStringAsFixed(1)} (${r.reviews}) | '
          '${r.date?.toIso8601String().substring(0, 10) ?? '-'}',
  ];
}

/// Minimal valid multi-page PDF (no paid/package dependency),
/// text lines in Helvetica. ASCII-safe: non-ASCII becomes '?'.
List<int> buildSimplePdf(List<String> lines) {
  String esc(String s) => s
      .replaceAll('\\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)')
      .split('')
      .map((c) => c.codeUnitAt(0) < 128 ? c : '?')
      .join();
  const perPage = 45;
  final pages = <List<String>>[];
  for (var i = 0; i < lines.length; i += perPage) {
    pages.add(lines.sublist(
        i, i + perPage > lines.length ? lines.length : i + perPage));
  }
  if (pages.isEmpty) pages.add(const []);
  final objects = <String>[];
  // 1 catalog, 2 pages, 3 font; then page+content pairs.
  final pageIds = [for (var i = 0; i < pages.length; i++) 4 + i * 2];
  objects.add('<< /Type /Catalog /Pages 2 0 R >>');
  objects.add(
      '<< /Type /Pages /Kids [${pageIds.map((i) => '$i 0 R').join(' ')}] /Count ${pages.length} >>');
  objects.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');
  for (var p = 0; p < pages.length; p++) {
    final contentId = pageIds[p] + 1;
    objects.add('<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 3 0 R >> >> /Contents $contentId 0 R >>');
    final stream = StringBuffer('BT /F1 10 Tf 40 800 Td 14 TL ');
    for (final line in pages[p]) {
      stream.write('(${esc(line)}) Tj T* ');
    }
    stream.write('ET');
    final s = stream.toString();
    objects.add('<< /Length ${s.length} >>\nstream\n$s\nendstream');
  }
  final out = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var i = 0; i < objects.length; i++) {
    offsets.add(out.length);
    out.write('${i + 1} 0 obj\n${objects[i]}\nendobj\n');
  }
  final xref = out.length;
  out.write('xref\n0 ${objects.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    out.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  out.write(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF');
  return utf8.encode(out.toString());
}
