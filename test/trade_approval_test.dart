// Approval by trade (FR-PRO-004, 008 to 010, FR-ADM-007, FR-CUS-007,
// FR-SYS-007, AT-06, AT-11, AT-28).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/lifecycle.dart';
import 'package:hunar_near_me/core/data/trade_approval.dart';

final now = DateTime(2026, 12, 25);
Map<String, dynamic> worker([Map<String, dynamic> rest = const {}]) => {
      'status': 'approved',
      'available': true,
      'mainTrade': 'Painter',
      'categories': ['Painter', 'Electrician'],
      'approvedTrades': ['Painter'],
      ...rest,
    };

void main() {
  test('the app and the rules use the same table of checks', () {
    final v =
        jsonDecode(File('test-vectors/trade_checks.json').readAsStringSync())
            as Map;
    expect(requiredTradeChecks, v['required']);
    expect(tradeCheckLabels.keys, unorderedEquals(v['known'] as List));
    final rules = File('firestore.rules').readAsStringSync();
    for (final MapEntry(:key, :value) in requiredTradeChecks.entries) {
      expect(
          rules, contains("'$key': [${value.map((c) => "'$c'").join(', ')}]"));
    }
    expect(riskLevelOf(null), 'high');
    expect(riskLevelOf(const {'riskLevel': 'odd'}), 'high');
  });

  test('a waiting trade gives no matching and is not shown (AT-06)', () {
    expect(workerOffersCategory(worker(), 'Painter'), isTrue);
    expect(workerOffersCategory(worker(), 'Electrician'), isFalse);
    expect(shownTrade(worker({'mainTrade': 'Electrician'})), 'Painter');
    expect(checkedTrades(worker()).map((t) => t.trade), ['Painter']);
  });

  test('before migration the main trade only keeps working (D2)', () {
    final old = worker()..remove('approvedTrades');
    expect(approvedTradesOf(old), ['Painter']);
    expect(workerOffersCategory(old, 'Electrician'), isFalse);
    expect(approvedTradesOf({...old, 'mainTrade': ''}), isEmpty);
  });

  test('an unapproved profile or an expired approval gives nothing', () {
    expect(approvedTradesOf(worker({'status': 'suspended'})), isEmpty);
    Map<String, dynamic> until(DateTime d) => worker({
          'tradeChecks': {
            'Painter': {'validUntil': d}
          }
        });
    expect(approvedTradesOf(until(DateTime(2026, 12, 24)), now: now), isEmpty);
    expect(approvedTradesOf(until(DateTime(2027)), now: now), ['Painter']);
  });

  test('an approved trade the professional switched off is not matched', () {
    final w = worker({
      'approvedTrades': ['Painter', 'Electrician'],
      'categories': ['Painter'],
    });
    expect(workerOffersCategory(w, 'Electrician'), isFalse);
    expect(workerOffersCategory(w, 'painter'), isTrue);
  });

  test('customers see each check with its date', () {
    final t = checkedTrades(worker({
      'tradeChecks': {
        'Painter': {
          'checks': ['address', 'references', 'unknown'],
          'checkedOn': now,
        }
      }
    })).single;
    expect(t.checks, ['Address checked', 'Two references checked']);
    expect(t.on, now);
  });

  test('matching: 20 professionals give exactly the expected list (AT-11)', () {
    final base = {'lat': 33.68, 'lng': 73.05};
    final set = <String, Map<String, dynamic>>{
      'ok1': worker({'base': base}),
      'ok2': worker({
        'base': base,
        'approvedTrades': ['Plumber', 'Painter']
      }),
      'ok-edge': worker({
        'base': {'lat': 33.77, 'lng': 73.05},
        'radiusKm': 10
      }),
      'ok-nopin': worker(),
      'ok-legacy': worker({'base': base})..remove('approvedTrades'),
      'pending-trade': worker({
        'approvedTrades': ['Electrician'],
        'base': base
      }),
      'none-approved': worker({'approvedTrades': [], 'base': base}),
      'legacy-other': worker({'mainTrade': 'Electrician', 'base': base})
        ..remove('approvedTrades'),
      'switched-off': worker({
        'categories': ['Electrician'],
        'mainTrade': 'Electrician',
        'base': base
      }),
      'busy': worker({'available': false, 'base': base}),
      'suspended': worker({'status': 'suspended', 'base': base}),
      'draft': worker({'status': 'draft', 'base': base}),
      'review': worker({'status': 'under_review', 'base': base}),
      'rejected': worker({'status': 'rejected', 'base': base}),
      'deleted': worker({'status': 'deleted', 'base': base}),
      'far': worker({
        'base': {'lat': 34.2, 'lng': 73.05}
      }),
      'small-radius': worker({
        'base': {'lat': 33.73, 'lng': 73.05},
        'radiusKm': 2
      }),
      'other-city': worker({
        'base': {'lat': 31.5, 'lng': 74.3},
        'radiusKm': 50
      }),
      'customer': worker({'base': base}),
      'expired': worker({
        'base': base,
        'tradeChecks': {
          'Painter': {'validUntil': DateTime(2020)}
        }
      }),
    };
    expect(set, hasLength(20));
    List<String> match() => eligibleNotifiedWorkerIds(
          workers: set.entries.map((e) => (id: e.key, data: e.value)),
          category: 'Painter',
          customerId: 'customer',
          lat: 33.68,
          lng: 73.05,
        );
    expect(match(), ['ok1', 'ok2', 'ok-edge', 'ok-nopin', 'ok-legacy']);
    expect(match(), match());
  });

  test('a professional asked by name must also be approved for the trade', () {
    List<String> ask(String category) => eligibleNotifiedWorkerIds(
        workers: [(id: 'w1', data: worker())],
        category: category,
        customerId: 'c1',
        targetWorkerId: 'w1');
    expect(ask('Painter'), ['w1']);
    expect(ask('Electrician'), isEmpty);
  });

  test('approval needs every check of the level, or an exception', () {
    String? error(List<String> checks,
            {String exception = '', String assessor = 'Office'}) =>
        tradeDecisionError(
            status: 'approved',
            riskLevel: 'standard',
            checks: checks,
            exception: exception,
            reason: '',
            assessor: assessor);
    expect(error(['address', 'references', 'trial_job']), isNull);
    expect(error(['address', 'references']), contains('Trial job'));
    expect(error(['address'], exception: 'Known for years'), isNull);
    expect(error(['address', 'references', 'trial_job'], assessor: ' '),
        isNotNull);
  });

  test('rejecting and suspending need a reason', () {
    for (final status in ['rejected', 'suspended']) {
      String? error(String reason) => tradeDecisionError(
          status: status,
          riskLevel: 'high',
          checks: const [],
          exception: '',
          reason: reason,
          assessor: '');
      expect(error('  '), isNotNull);
      expect(error('Certificate missing'), isNull);
    }
  });

  test('a decision changes one trade and leaves the others', () {
    final w = worker({
      'tradeChecks': {
        'Painter': {
          'checks': ['address']
        }
      }
    });
    final added = tradesAfterDecision(w, 'Electrician', {'checks': []});
    expect(added.trades, ['Painter', 'Electrician']);
    expect(added.checks.keys, ['Painter', 'Electrician']);
    final removed = tradesAfterDecision(
        {...w, 'approvedTrades': added.trades, 'tradeChecks': added.checks},
        'Painter',
        null);
    expect(removed.trades, ['Electrician']);
    expect(removed.checks.keys, ['Electrician']);
  });

  test('a new decision keeps the earlier one', () {
    expect(decisionHistory(null), isEmpty);
    final first = {
      'decision': 'rejected',
      'reason': 'No certificate',
      'decidedBy': 'a1',
      'decidedAt': now,
    };
    final once = decisionHistory(first);
    expect(once.single['reason'], 'No certificate');
    final twice = decisionHistory({
      'decision': 'approved',
      'decidedBy': 'a2',
      'decidedAt': now,
      'history': once
    });
    expect(twice.map((h) => h['decision']), ['rejected', 'approved']);
  });

  test('only a completed booking counts as a job, once, for its own', () {
    final done = {'status': 'completed', 'workerId': 'w1'};
    expect(countsAsJob(done, 'w1'), isTrue);
    expect(countsAsJob(done, 'c1'), isFalse);
    expect(countsAsJob({...done, 'jobCounted': true}, 'w1'), isFalse);
    expect(countsAsJob({...done, 'status': 'disputed'}, 'w1'), isFalse);
  });

  test('trades still to apply for are listed', () {
    expect(
        tradesWithoutApplication([
          'Painter',
          'Plumber',
          'Electrician',
          'Cook'
        ], [
          {'trade': 'Plumber', 'status': 'submitted'},
          {'trade': 'Electrician', 'status': 'rejected'},
        ], approved: [
          'painter'
        ]),
        ['Electrician', 'Cook']);
    expect(canApply('suspended'), isFalse);
    expect(canApply('approved'), isFalse);
    expect(canApply(null), isTrue);
  });

  test('evidence is text, and two references are required', () {
    expect(evidenceError(const {}), isNotNull);
    expect(evidenceError(const {'references': 'Ali 0300, Sara 0301'}), isNull);
    expect(
        cleanEvidence(
            const {'references': ' a ', 'image': 'x', 'certificate': ' '}),
        {'references': 'a'});
  });
}
