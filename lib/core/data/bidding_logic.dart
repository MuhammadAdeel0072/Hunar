/// Phase 5 pure bidding logic (FR-REQ-001..008, FR-BID-001..010,
/// FR-CONFIG-001). No Firebase types: deadlines/statuses are plain
/// values so every lifecycle rule is unit-testable. Spark plan: no
/// scheduled expiry job exists, so expiry is enforced lazily at
/// every read/write boundary (lists, bid submit, winner selection)
/// and in Firestore rules via request.time.
library;

import 'journey_logic.dart' show workerOffersCategory;

const defaultBidDurationHours = 24;
const bidExtensionHours = 24;

/// Admin presets from settings/system; invalid entries dropped,
/// default 24h always available.
List<int> bidDurationPresets(Object? raw) {
  final out = <int>{defaultBidDurationHours};
  if (raw is List) {
    for (final e in raw) {
      final v = e is num ? e.toInt() : int.tryParse('$e');
      if (v != null && v >= 1 && v <= 168) out.add(v);
    }
  }
  return out.toList()..sort();
}

int defaultBidHours(Object? raw, List<int> presets) {
  final v = raw is num ? raw.toInt() : int.tryParse('${raw ?? ''}');
  return (v != null && presets.contains(v)) ? v : defaultBidDurationHours;
}

DateTime bidDeadline(DateTime publishedAt, int hours) =>
    publishedAt.add(Duration(hours: hours));

bool requestExpired(Map<String, dynamic> r, DateTime now) {
  if (r['status'] != 'open' && r['status'] != 'offered') return false;
  final exp = r['expiresAt'];
  final d = exp is DateTime ? exp : null;
  return d != null && !now.isBefore(d);
}

/// Effective status: an open request past its deadline is expired
/// even though no scheduled job flipped the stored status (Spark).
String effectiveRequestStatus(Map<String, dynamic> r, DateTime now) =>
    requestExpired(r, now) ? 'expired' : '${r['status'] ?? 'open'}';

bool biddingOpen(Map<String, dynamic> r, DateTime now) =>
    (r['status'] == 'open' || r['status'] == 'offered') &&
    !requestExpired(r, now);

/// One +24h extension, only while bidding is still open.
bool canExtendRequest(Map<String, dynamic> r, DateTime now) =>
    biddingOpen(r, now) && r['extensionUsed'] != true;

DateTime extendedDeadline(DateTime current) =>
    current.add(const Duration(hours: bidExtensionHours));

String? validateRequestInput({
  required String category,
  required String description,
  required bool hasLocation,
  required int price,
  DateTime? scheduledAt,
  DateTime? now,
}) {
  if (category.trim().isEmpty) return 'Choose a service category.';
  if (description.trim().length < 5) {
    return 'Describe the work (at least 5 characters).';
  }
  if (!hasLocation) return 'Choose the service location.';
  if (price <= 0) return 'Enter a price above zero.';
  if (scheduledAt != null &&
      now != null &&
      scheduledAt.isBefore(now.subtract(const Duration(minutes: 1)))) {
    return 'Scheduled time cannot be in the past.';
  }
  return null;
}

String? validateBidInput({required int? price, String message = ''}) {
  if (price == null || price <= 0) return 'Enter a bid price above zero.';
  if (message.length > 1000) return 'Message is too long.';
  return null;
}

/// Deterministic offer id: one document per professional per
/// request, so duplicate active bids are structurally impossible.
String offerDocId(String requestId, String workerId) =>
    '${requestId}_$workerId';

/// Deterministic booking id: winner selection can create at most
/// one booking per request, even under concurrent taps.
String bookingDocId(String requestId) => 'booking_$requestId';

bool canBid({
  required Map<String, dynamic> worker,
  required Map<String, dynamic> request,
  required String workerId,
  required DateTime now,
}) {
  if (worker['status'] != 'approved') return false;
  if (request['customerId'] == workerId) return false;
  if (!biddingOpen(request, now)) return false;
  final target = request['targetWorkerId'];
  if (target != null && '$target'.isNotEmpty && target != workerId) {
    return false;
  }
  final notified = request['notifiedWorkerIds'];
  if (notified is List && notified.isNotEmpty && !notified.contains(workerId)) {
    return false;
  }
  return workerOffersCategory(worker, '${request['category'] ?? ''}');
}

const activeBidStatuses = {'pending', 'countered'};

bool bidActive(Map<String, dynamic> o) =>
    activeBidStatuses.contains(o['status'] ?? 'pending');

/// Price a booking may use: the counter price ONLY after the
/// professional explicitly accepted it (FR-BID-006/007); otherwise
/// the professional's own bid price. A pending counteroffer can
/// never silently become the booking price.
num agreedBidPrice(Map<String, dynamic> o) {
  if (o['counterAccepted'] == true && o['counterPrice'] is num) {
    return o['counterPrice'] as num;
  }
  return (o['price'] as num?) ?? 0;
}

/// Chat opens after a bid exists and stays for the winner; losing /
/// withdrawn / declined bids close to new negotiation (FR-CHAT-001,
/// full closure enforced in Phase 6).
bool chatAvailableForBid(Map<String, dynamic>? o) =>
    o != null && const {'pending', 'countered', 'accepted'}.contains(o['status']);

/// Winner-selection plan: exactly one accepted, every other active
/// bid closed as not_selected. Throws on ineligible winner.
Map<String, String> winnerSelectionPlan({
  required List<({String id, Map<String, dynamic> data})> offers,
  required String winnerOfferId,
}) {
  final winner = offers.where((o) => o.id == winnerOfferId).firstOrNull;
  if (winner == null || !bidActive(winner.data)) {
    throw StateError('Winner bid is not active.');
  }
  return {
    for (final o in offers)
      if (bidActive(o.data))
        o.id: o.id == winnerOfferId ? 'accepted' : 'not_selected',
  };
}

String bidTimeRemaining(DateTime? expiresAt, DateTime now) {
  if (expiresAt == null) return '';
  final left = expiresAt.difference(now);
  if (left.isNegative) return 'Expired';
  if (left.inDays >= 1) return '${left.inDays}d ${left.inHours % 24}h left';
  if (left.inHours >= 1) return '${left.inHours}h ${left.inMinutes % 60}m left';
  return '${left.inMinutes}m left';
}
