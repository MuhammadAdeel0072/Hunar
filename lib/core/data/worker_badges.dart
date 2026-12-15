import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Seen-tracking for Worker "My bids" / "Wallet" badge counts.
/// Persisted locally per account; opening the section marks it seen
/// and the badge clears. Realtime streams recount against the stamp.
class WorkerBadgeSeen {
  /// Bumped whenever a section is marked seen, so badge widgets
  /// already on screen (Requests page behind My bids/Wallet)
  /// reload their stamp and clear immediately.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static String _key(String section, String uid) =>
      'worker_badge_seen_${section}_$uid';

  static Future<DateTime?> seenAt(String section, String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_key(section, uid));
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  static Future<void> markSeen(String section, String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        _key(section, uid), DateTime.now().millisecondsSinceEpoch);
    revision.value++;
  }
}

DateTime? _ts(Object? v) => v is Timestamp ? v.toDate() : null;

/// Offer statuses that are feedback from the customer/Admin side.
const bidFeedbackStatuses = {
  'countered',
  'accepted',
  'not_selected',
  'declined',
  'rejected',
};

/// New bid feedback since [seenAt]. No stamp yet (first run)
/// counts ZERO: old history must not inflate the badge with
/// phantom items the worker has already seen in the list.
/// The badge widget baselines the stamp on first load.
int bidFeedbackCount(Iterable<Map<String, dynamic>> offers, DateTime? seenAt) {
  if (seenAt == null) return 0;
  var count = 0;
  for (final o in offers) {
    if (!bidFeedbackStatuses.contains('${o['status']}')) continue;
    final at = _ts(o['updatedAt']) ?? _ts(o['createdAt']);
    if (at != null && at.isAfter(seenAt)) count++;
  }
  return count;
}

/// New wallet events since [seenAt], counting ONLY ledger
/// entries — those are the records actually visible in the
/// Wallet "Transactions" list. An approved top-up also writes
/// a ledger entry, so counting funding requests too double-
/// counted one event (badge 6, one visible record). First run
/// (no stamp) counts zero; old history is not "new".
int walletEventCount(
  Iterable<Map<String, dynamic>> ledger,
  DateTime? seenAt,
) {
  if (seenAt == null) return 0;
  var count = 0;
  for (final t in ledger) {
    final at = _ts(t['createdAt']);
    if (at != null && at.isAfter(seenAt)) count++;
  }
  return count;
}
