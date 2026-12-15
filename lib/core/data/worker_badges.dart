import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Seen-tracking for Worker "My bids" / "Wallet" badge counts.
/// Persisted locally per account; opening the section marks it seen
/// and the badge clears. Realtime streams recount against the stamp.
class WorkerBadgeSeen {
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

/// New bid feedback since [seenAt]. With no stamp yet (first run),
/// existing feedback counts so the worker notices it once.
int bidFeedbackCount(
    Iterable<Map<String, dynamic>> offers, DateTime? seenAt) {
  var count = 0;
  for (final o in offers) {
    if (!bidFeedbackStatuses.contains('${o['status']}')) continue;
    if (seenAt == null) {
      count++;
      continue;
    }
    final at = _ts(o['updatedAt']) ?? _ts(o['createdAt']);
    if (at != null && at.isAfter(seenAt)) count++;
  }
  return count;
}

/// New wallet events since [seenAt]: decided top-ups
/// (approved/rejected) plus ledger entries. First run counts
/// decided top-ups only, so old ledger history doesn't flood.
int walletEventCount(
  Iterable<Map<String, dynamic>> funding,
  Iterable<Map<String, dynamic>> ledger,
  DateTime? seenAt,
) {
  var count = 0;
  for (final f in funding) {
    final s = '${f['status']}';
    if (s != 'approved' && s != 'rejected' && s != 'verified') continue;
    if (seenAt == null) {
      count++;
      continue;
    }
    final at = _ts(f['reviewedAt']) ?? _ts(f['updatedAt']) ?? _ts(f['createdAt']);
    if (at != null && at.isAfter(seenAt)) count++;
  }
  if (seenAt != null) {
    for (final t in ledger) {
      final at = _ts(t['createdAt']);
      if (at != null && at.isAfter(seenAt)) count++;
    }
  }
  return count;
}
