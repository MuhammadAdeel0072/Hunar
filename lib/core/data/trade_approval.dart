/// Approval by trade (SRS BR-030, section 15.4). Approval in one trade
/// gives no right in another; firestore.rules checks the same rules and
/// test-vectors/trade_checks.json keeps both in step.
library;

/// Every check staff can record, with the label shown to people.
const tradeCheckLabels = {
  'address': 'Address checked',
  'police_certificate': 'Police certificate seen',
  'assessment': 'Practical assessment passed',
  'certificate': 'Certificate or assessor sign-off',
  'references': 'Two references checked',
  'supervised_jobs': 'Supervised first jobs',
  'trial_job': 'Trial job',
};

/// Proposed levels, open until OD-24 is decided. A police certificate is
/// asked for only where lawful, so it never blocks approval.
const requiredTradeChecks = {
  'high': [
    'address', 'assessment', 'certificate', 'references', 'supervised_jobs' //
  ],
  'medium': ['address', 'assessment', 'references'],
  'standard': ['address', 'references', 'trial_job'],
};

const riskLevelLabels = {
  'high': 'High risk',
  'medium': 'Medium risk',
  'standard': 'Standard risk',
};

/// A category without a level needs the checks of the highest one.
String riskLevelOf(Map<String, dynamic>? category) {
  final level = category?['riskLevel'];
  return requiredTradeChecks.containsKey(level) ? '$level' : 'high';
}

List<String> missingTradeChecks(String riskLevel, Iterable<String> done) => [
      for (final check
          in requiredTradeChecks[riskLevel] ?? requiredTradeChecks['high']!)
        if (!done.contains(check)) check
    ];

String _key(Object? v) => '$v'.trim().toLowerCase();

DateTime? _date(Object? v) => v is DateTime
    ? v
    : v == null
        ? null
        : (v as dynamic).toDate() as DateTime;

/// The approval list as stored. A profile approved before separate trade
/// approval keeps its main trade only (decision D2).
List<String> tradesHeld(Map<String, dynamic> worker) {
  final list = worker['approvedTrades'];
  if (list is List) return list.map((e) => '$e').toList();
  return ['${worker['mainTrade'] ?? ''}'];
}

/// The trades this professional may work in now: approved profile,
/// approved trade, approval not expired.
List<String> approvedTradesOf(Map<String, dynamic> worker, {DateTime? now}) {
  if (worker['status'] != 'approved') return const [];
  final checks = worker['tradeChecks'];
  final at = now ?? DateTime.now();
  return [
    for (final trade in tradesHeld(worker))
      if (trade.trim().isNotEmpty &&
          !(_date((checks is Map ? checks[trade] as Map? : null)?['validUntil'])
                  ?.isBefore(at) ??
              false))
        trade
  ];
}

/// The trade shown to customers: never one that waits for approval.
String shownTrade(Map<String, dynamic> worker) {
  final approved = approvedTradesOf(worker);
  final main = '${worker['mainTrade'] ?? ''}';
  return approved.any((t) => _key(t) == _key(main))
      ? main
      : approved.firstOrNull ?? '';
}

/// True when the professional is approved for [category] and has not
/// switched it off in their profile.
bool worksInTrade(Map<String, dynamic> worker, String category,
    {DateTime? now}) {
  final wanted = _key(category);
  if (wanted.isEmpty) return false;
  if (!approvedTradesOf(worker, now: now).any((t) => _key(t) == wanted)) {
    return false;
  }
  final chosen = worker['categories'];
  return chosen is! List ||
      chosen.isEmpty ||
      _key(worker['mainTrade']) == wanted ||
      chosen.any((c) => _key(c) == wanted);
}

/// One checked trade as a customer sees it: what was checked, and when.
typedef CheckedTrade = ({String trade, List<String> checks, DateTime? on});

List<CheckedTrade> checkedTrades(Map<String, dynamic> worker, {DateTime? now}) {
  final all = worker['tradeChecks'];
  return [
    for (final trade in approvedTradesOf(worker, now: now))
      (() {
        final c = all is Map ? all[trade] as Map? : null;
        return (
          trade: trade,
          checks: [
            for (final id in (c?['checks'] as List?) ?? const [])
              if (tradeCheckLabels[id] != null) tradeCheckLabels[id]!
          ],
          on: _date(c?['checkedOn']),
        );
      })()
  ];
}

// ---------------------------------------------------------- applications

String tradeApplicationId(String uid, String categoryId) =>
    '${uid}_$categoryId';

const tradeStatusLabels = {
  'submitted': 'Waiting for review',
  'approved': 'Approved',
  'rejected': 'Not approved',
  'suspended': 'Suspended',
  'withdrawn': 'Withdrawn',
};

/// What the professional supplies as text. Documents are shown in
/// person; the app stores no image of them (OD-29).
const evidenceLabels = {
  'references': 'Two references (name and phone number)',
  'certificate': 'Certificate (name, number and who issued it)',
  'experience': 'Where you worked in this trade',
};

Map<String, String> cleanEvidence(Map<String, String> input) => {
      for (final key in evidenceLabels.keys)
        if ((input[key] ?? '').trim().isNotEmpty) key: input[key]!.trim()
    };

/// Null when the application can be sent.
String? evidenceError(Map<String, String> evidence) {
  if ((evidence['references'] ?? '').trim().length < 10) {
    return 'Add two references: a name and phone number for each.';
  }
  if (evidence.values.any((v) => v.trim().length > 1000)) {
    return 'Use 1,000 characters or less in each field.';
  }
  return null;
}

/// The professional can send, correct or send again; a suspended or
/// approved trade is changed by staff only.
bool canApply(String? status) =>
    status == null ||
    const ['submitted', 'rejected', 'withdrawn'].contains(status);

/// Selected trades without an application, for the list of missing items.
List<String> tradesWithoutApplication(
        Iterable<String> selected, Iterable<Map<String, dynamic>> applications,
        {Iterable<String> approved = const []}) =>
    [
      for (final trade in selected)
        if (!approved.any((t) => _key(t) == _key(trade)) &&
            !applications.any((a) =>
                _key(a['trade']) == _key(trade) &&
                !const ['rejected', 'withdrawn'].contains(a['status'])))
          trade
    ];

/// Every decision made before the next one, oldest first.
List<Map<String, dynamic>> decisionHistory(Map<String, dynamic>? record) {
  final earlier = [
    for (final h in (record?['history'] as List?) ?? const [])
      Map<String, dynamic>.from(h as Map)
  ];
  if ('${record?['decision'] ?? ''}'.isEmpty) return earlier;
  return [
    ...earlier,
    {
      'decision': record!['decision'],
      'reason': record['reason'] ?? '',
      'checks': record['checks'] ?? const [],
      'decidedBy': record['decidedBy'],
      'decidedAt': record['decidedAt'],
    }
  ];
}

/// Why staff cannot save this decision yet; null when they can.
String? tradeDecisionError({
  required String status,
  required String riskLevel,
  required List<String> checks,
  required String exception,
  required String reason,
  required String assessor,
}) {
  if (status != 'approved') {
    return reason.trim().isEmpty ? 'A reason is required.' : null;
  }
  if (assessor.trim().isEmpty) return 'Enter who did the checks.';
  final missing = missingTradeChecks(riskLevel, checks);
  if (missing.isNotEmpty && exception.trim().isEmpty) {
    return 'Missing: ${missing.map((c) => tradeCheckLabels[c]).join(', ')}. '
        'Complete them, or explain the exception.';
  }
  return null;
}

/// The profile after a decision: exactly [trade] is added or removed.
({List<String> trades, Map<String, dynamic> checks}) tradesAfterDecision(
    Map<String, dynamic> worker, String trade, Map<String, dynamic>? approval) {
  final held = tradesHeld(worker);
  final checks = {...?(worker['tradeChecks'] as Map?)?.cast<String, dynamic>()}
    ..remove(trade);
  return (
    trades: approval == null
        ? held.where((t) => t != trade).toList()
        : {...held, trade}.toList(),
    checks: {...checks, if (approval != null) trade: approval},
  );
}
