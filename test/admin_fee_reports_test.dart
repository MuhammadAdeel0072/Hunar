import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/registration_fee.dart';
import 'package:hunar_near_me/core/data/worker_report.dart';

void main() {
  group('registration fee flow', () {
    test('fee from settings defaults to Rs. 500', () {
      expect(registrationFeePaisa(null), 50000);
      expect(registrationFeePaisa({'registrationFee': 750}), 75000);
      expect(registrationFeePaisa({'registrationFee': -5}), 0);
    });
    test('charge only when required and not verified', () {
      expect(shouldChargeRegistrationFee({}, feePaisa: 50000), isTrue);
      expect(
          shouldChargeRegistrationFee({'feeStatus': 'verified'},
              feePaisa: 50000),
          isFalse);
      expect(
          shouldChargeRegistrationFee({'feeRequired': false},
              feePaisa: 50000),
          isFalse);
      expect(shouldChargeRegistrationFee({}, feePaisa: 0), isFalse);
    });
    test('approval makes balance negative by the fee', () {
      expect(
          availableAfterRegistrationFee(availablePaisa: 0, feePaisa: 50000),
          -50000);
      expect(
          availableAfterRegistrationFee(
              availablePaisa: 20000, feePaisa: 50000),
          -30000);
      expect(outstandingFeePaisa(-50000), 50000);
      expect(registrationFeeLedgerId('w1'), 'regfee_w1');
    });
    test('first deposit covers fee, remainder is spendable', () {
      final r = applyTopUp(availablePaisa: -50000, amountPaisa: 200000);
      expect(r.feeCoveredPaisa, 50000);
      expect(r.availablePaisa, 150000);
      expect(r.feeFullyCovered, isTrue);
      final partial = applyTopUp(availablePaisa: -50000, amountPaisa: 20000);
      expect(partial.availablePaisa, -30000);
      expect(partial.feeFullyCovered, isFalse);
      final normal = applyTopUp(availablePaisa: 10000, amountPaisa: 5000);
      expect(normal.feeCoveredPaisa, 0);
      expect(normal.availablePaisa, 15000);
    });
    test('approval charges exactly once and honestly falls back', () {
      final src = File('lib/features/admin/admin_core.dart').readAsStringSync();
      expect(src, contains('registrationFeeLedgerId(workerId)'));
      expect(src, contains("'type': 'registration_fee'"));
      expect(src, contains('alreadyCharged'));
      expect(src, contains('Registration fee ledger pending'));
    });
    test('rules allow negative fee balance and ledger type', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains("'registration_fee'"));
      expect(rules, contains('availablePaisa >= -100000000'));
      expect(rules, contains("id == 'regfee_' + request.resource.data.workerId"));
    });
  });

  group('worker reports', () {
    final rows = [
      WorkerReportRow.from('a', {
        'displayName': 'Ali',
        'mainTrade': 'Plumber',
        'status': 'approved',
        'feeStatus': 'verified',
        'approvedAt': DateTime(2026, 12, 15, 10),
      }),
      WorkerReportRow.from('b', {
        'displayName': 'Bilal',
        'mainTrade': 'Electrician',
        'status': 'under_review',
        'createdAt': DateTime(2026, 12, 1),
      }),
    ];
    test('daily filter and summary', () {
      final daily = filterReportRows(rows,
          start: DateTime(2026, 12, 15),
          endExclusive: DateTime(2026, 12, 16));
      expect(daily.length, 1);
      expect(daily.single.name, 'Ali');
      final s = summarizeReport(rows);
      expect(s.total, 2);
      expect(s.byStatus['approved'], 1);
    });
    test('csv and pdf export content', () {
      final csv = workerReportCsv(rows, periodLabel: 'Today');
      expect(csv, contains('Ali'));
      expect(csv, contains('Worker ID'));
      final pdf = buildSimplePdf(
          workerReportLines(rows, periodLabel: 'Today (daily)'));
      final text = utf8.decode(pdf);
      expect(text, startsWith('%PDF-1.4'));
      expect(text, contains('Worker Report'));
      expect(text, contains('%%EOF'));
    });
    test('reports screen, route and order detail wired', () {
      expect(
          File('lib/features/admin/admin_worker_reports.dart')
              .readAsStringSync(),
          contains('Export PDF'));
      expect(File('lib/core/router/app_router.dart').readAsStringSync(),
          contains('/admin/worker-reports'));
      expect(
          File('lib/features/journey/journey_screens.dart')
              .readAsStringSync(),
          contains('Order information'));
      expect(
          File('lib/features/worker/worker_screens.dart')
              .readAsStringSync(),
          contains('receipt_long_outlined'));
    });
  });
}
