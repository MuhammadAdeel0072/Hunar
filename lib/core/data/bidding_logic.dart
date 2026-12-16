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


/// Latest request first: newest [createdAt] on top, older below in
/// sequence. Missing/invalid timestamps sink to the bottom.
List<Map<String, dynamic>> sortRequestsLatestFirst(
    List<Map<String, dynamic>> requests) {
  DateTime at(Map<String, dynamic> r) {
    final v = r['createdAt'];
    if (v is DateTime) return v;
    if (v is num) return DateTime.fromMillisecondsSinceEpoch(v.toInt());
    if (v is String) return DateTime.tryParse(v) ?? DateTime(1970);
    return DateTime(1970);
  }

  return [...requests]..sort((a, b) => at(b).compareTo(at(a)));
}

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
  // A counter price is valid ONLY in the exact state the worker's
  // Accept-counter write produces: counterAccepted true, status back
  // to pending, and price already moved to the counter price. A
  // re-counter (status countered again) or any stale/tampered
  // counterAccepted flag therefore falls back to the worker's own
  // price, never to a counter the worker has not accepted.
  if (o['counterAccepted'] == true &&
      o['status'] != 'countered' &&
      o['counterPrice'] is num &&
      o['counterPrice'] == o['price']) {
    return o['counterPrice'] as num;
  }
  return (o['price'] as num?) ?? 0;
}

/// Customer counter / re-counter write. Clearing counterAccepted is
/// mandatory: without it a second counter inherited the worker's
/// acceptance of the first one and priced the booking at a counter
/// nobody accepted. Firestore rules require exactly this shape.
Map<String, dynamic> counterOfferFields(int price) => {
      'counterPrice': price,
      'counterAccepted': false,
      'status': 'countered',
    };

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

/// Specific reason a worker cannot offer, mirroring firestore.rules
/// offer-create gates exactly (approved status, category match,
/// notified list, open + unexpired, not own request, verified
/// e-mail, maintenance off). Null = eligible. Used as a preflight
/// so the worker sees the real reason instead of a generic
/// permission-denied guess.
String? offerEligibilityReason({
  required Map<String, dynamic> worker,
  required Map<String, dynamic> request,
  required String workerId,
  required DateTime now,
  bool emailVerified = true,
  bool maintenanceMode = false,
  bool ignoreNotified = false,
}) {
  if (maintenanceMode) {
    return 'Offer not sent: Hunar is under maintenance right now. Try again later.';
  }
  if (!emailVerified) {
    return 'Offer not sent: verify your e-mail first, then send the offer.';
  }
  if (worker['status'] != 'approved') {
    return 'Offer not sent: your worker profile is '
        '${worker['status'] ?? 'not approved'} — Admin approval is required before offering.';
  }
  if (request['customerId'] == workerId) {
    return 'Offer not sent: this is your own request.';
  }
  if (request['status'] != 'open') {
    return 'Offer not sent: this request is ${request['status'] ?? 'closed'}, not open.';
  }
  if (requestExpired(request, now)) {
    return 'Offer not sent: this request has expired.';
  }
  final category = '${request['category'] ?? ''}';
  if (!workerOffersCategory(worker, category)) {
    return 'Offer not sent: this request is for $category, which is not '
        'in your profile professions (${[worker['mainTrade'], ...((worker['categories'] as List?) ?? const [])].where((e) => '$e'.trim().isNotEmpty).toSet().join(', ')}). '
        'Add $category in Worker Profile.';
  }
  final notified = request['notifiedWorkerIds'];
  if (!ignoreNotified && (notified is! List || !notified.contains(workerId))) {
    return 'Offer not sent: you were not in this request\'s notified '
        'worker list (approved/available after it was posted, or outside '
        'the service area). Ask the customer to repost, or wait for new requests.';
  }
  return null;
}

/// Customer My Requests filter tabs. "All" is first and shows every
/// request regardless of status; the rest keep their meaning.
const myRequestTabs = ['All', 'Open', 'Offers', 'Booked', 'Done'];

bool myRequestTabMatches(String tab, Map<String, dynamic> request, DateTime now) {
  final status = effectiveRequestStatus(request, now);
  final offers = (request['offerCount'] as num?)?.toInt() ?? 0;
  return switch (tab) {
    'All' => true,
    'Offers' => const {'open', 'offered', 'offers', 'pending', 'waiting'}
            .contains(status) &&
        (offers > 0 || status == 'offered' || status == 'offers'),
    'Booked' => const {
        'awaiting_acceptance', 'booked', 'accepted', 'confirmed',
        'on_the_way', 'in_progress'
      }.contains(status),
    'Done' => const {
        'completed', 'done', 'disputed', 'declined', 'cancelled', 'expired'
      }.contains(status),
    _ => const {'open', 'pending', 'waiting'}.contains(status) && offers == 0,
  };
}

/// Status chip label for a My Requests card: open with offers reads
/// "Offers", completed reads "Done", otherwise the stored status.
String myRequestStatusLabel(Map<String, dynamic> request, DateTime now) {
  final status = effectiveRequestStatus(request, now);
  final offers = (request['offerCount'] as num?)?.toInt() ?? 0;
  if (const {'open', 'offered', 'offers', 'pending', 'waiting'}.contains(status) &&
      offers > 0) {
    return 'Offers';
  }
  return switch (status) {
    'open' || 'pending' || 'waiting' => 'Open',
    'completed' || 'done' => 'Done',
    'awaiting_acceptance' => 'Booked',
    'booked' || 'accepted' || 'confirmed' => 'Booked',
    'on_the_way' => 'On the way',
    'in_progress' => 'In progress',
    'expired' => 'Expired',
    'cancelled' => 'Cancelled',
    'declined' => 'Declined',
    'disputed' => 'Disputed',
    _ => status.isEmpty ? 'Open' : status,
  };
}

/// Exact reason accepting an offer cannot proceed, or null when it
/// can. Expiry is only reported when the deadline really passed —
/// never as a generic guess for other failures.
String? acceptOfferBlockReason({
  required Map<String, dynamic> request,
  required Map<String, dynamic> offer,
  required String customerId,
  required DateTime now,
}) {
  if (request['customerId'] != customerId) {
    return 'This request does not belong to your account.';
  }
  final status = '${request['status'] ?? ''}';
  if (status != 'open' && status != 'offered') {
    return 'This request is already $status, so offers can no longer be accepted.';
  }
  if (requestExpired(request, now)) {
    return 'This request expired before the offer was accepted. Post a new request to continue.';
  }
  if (!bidActive(offer)) {
    return 'This offer is ${offer['status'] ?? 'no longer active'} and cannot be accepted.';
  }
  return null;
}
