import 'dart:math' as math;

/// Pure customer/worker journey logic (v5.1.8): worker visibility,
/// request notification eligibility, document shapes that must match
/// firestore.rules, profile repair and saved-address/favourite
/// persistence shapes. No Firebase types, so every rule-facing shape
/// is unit-testable without a backend.
///
/// Spark-plan note: there are no Cloud Functions, so the customer
/// client computes `notifiedWorkerIds` when a request is created (and
/// refreshes it while waiting), and each side writes the other side's
/// in-app notification document directly. Rules validate both.

/// A worker is visible to customers only when an admin has approved
/// the application AND the worker has switched Available on.
bool workerVisibleToCustomers(Map<String, dynamic> worker) =>
    worker['status'] == 'approved' && worker['available'] == true;

/// Approval (v5.1.10, owner change request): payment never blocks
/// approval. An application awaiting review may always be approved;
/// when the fee is not verified the admin confirms "Approve anyway"
/// and the override is recorded on the worker document and in the
/// audit log (see [approvalNeedsFeeOverride] / [approveWorkerFields]).
/// Mirrored in firestore.rules and the approveWorker function.
bool workerApprovable(Map<String, dynamic> worker) =>
    worker['status'] == 'under_review' || worker['status'] == 'pending';

/// Registration-fee state shown to the admin (approval + fee review)
/// and to the worker (own dashboard/profile). [kind] is one of
/// paid / pending / unpaid / rejected / waived; [label] is the plain
/// English chip text. Amount/method/reference/date come from the
/// latest feePayments document when available, else from fee fields
/// mirrored on the worker row (demo rows). A simulated/demo payment
/// is always labelled simulated, never presented as real money.
class FeeStatusInfo {
  const FeeStatusInfo({
    required this.kind,
    required this.label,
    this.amount,
    this.method = '',
    this.reference = '',
    this.date,
    this.simulated = false,
  });

  final String kind;
  final String label;
  final num? amount;
  final String method;
  final String reference;

  /// Raw date value (Firestore Timestamp, DateTime, epoch or ISO
  /// string); formatting stays with the UI layer.
  final Object? date;
  final bool simulated;

  /// Fee settled (verified) or explicitly waived: plain "Approve".
  bool get isSettled => kind == 'paid' || kind == 'waived';

  /// Approving now would override an unverified fee.
  bool get needsOverride => !isSettled;
}

bool _looksSimulated(Map<String, dynamic>? m) {
  if (m == null) return false;
  if (m['simulated'] == true || m['isDemo'] == true) return true;
  final method = '${m['method'] ?? ''}'.toLowerCase();
  return method.contains('demo') || method.contains('simulat');
}

/// Fee state for a worker row, enriched with the latest payment
/// document when the caller could read one.
FeeStatusInfo feeStatusInfo(Map<String, dynamic> worker,
    {Map<String, dynamic>? payment}) {
  final amount = (payment?['amount'] as num?) ??
      (worker['feeAmount'] as num?) ??
      (worker['amount'] as num?);
  final method = '${payment?['method'] ?? worker['feeMethod'] ?? ''}'.trim();
  final reference =
      '${payment?['reference'] ?? worker['feeReference'] ?? ''}'.trim();
  final date = payment?['createdAt'] ??
      payment?['submittedAt'] ??
      worker['feeSubmittedAt'] ??
      worker['feePaidAt'];
  final simulated = _looksSimulated(payment) || _looksSimulated(worker);
  FeeStatusInfo make(String kind, String label) => FeeStatusInfo(
      kind: kind,
      label: label,
      amount: amount,
      method: method,
      reference: reference,
      date: date,
      simulated: simulated);
  if (worker['feeRequired'] == false) return make('waived', 'Fee waived');
  // A verified payment document settles the fee even if the worker
  // row has not caught up; a rejected latest payment does not undo
  // an already-verified fee.
  final fee = '${worker['feeStatus'] ?? ''}'.trim().toLowerCase();
  if (fee == 'verified' || payment?['status'] == 'verified') {
    return make('paid', 'Paid');
  }
  if (fee == 'pending' || payment?['status'] == 'pending') {
    return make('pending', 'Pending');
  }
  if (fee == 'rejected' || payment?['status'] == 'rejected') {
    return make('rejected', 'Payment rejected');
  }
  return make('unpaid', 'Unpaid');
}

/// Fee state for one feePayments row (fee review queue).
FeeStatusInfo paymentStatusInfo(Map<String, dynamic> payment) => feeStatusInfo(
      {'feeStatus': payment['status']},
      payment: payment,
    );

/// True when approving this worker overrides an unverified fee, so
/// the UI must ask "Approve anyway?" and audit the override.
bool approvalNeedsFeeOverride(Map<String, dynamic> worker) =>
    workerApprovable(worker) && feeStatusInfo(worker).needsOverride;

/// Worker-document fields written on approval. The fee state at
/// approval time is kept on the document so the override stays
/// visible afterwards (the fee itself is never marked paid).
/// [approvedAt]/[updatedAt] pass through (server timestamps in the
/// app, plain values in tests).
Map<String, dynamic> approveWorkerFields(
  Map<String, dynamic> worker, {
  required Object approvedAt,
  required Object updatedAt,
  String? approvedBy,
}) {
  final fee = feeStatusInfo(worker);
  return {
    'status': 'approved',
    'approvedAt': approvedAt,
    'updatedAt': updatedAt,
    'feeOverride': fee.needsOverride,
    'feeStatusAtApproval': '${worker['feeStatus'] ?? 'unpaid'}',
    if (approvedBy != null && approvedBy.isNotEmpty) 'approvedBy': approvedBy,
  };
}

// ---------------------------------------------------------- role label

/// Profile role label logic (v5.1.10):
///
/// * A privileged (owner/admin-claim) account in the private build
///   always reads as that privileged role on its profile, even
///   though its public profile document carries a customer/worker
///   role. The label itself is passed in by the caller from behind
///   the build-flavour guard, so no privileged wording is compiled
///   into the public build.
/// * Otherwise the current mode wins when the account holds that
///   role: worker mode/profile reads "Worker", customer mode reads
///   "Customer" (one account may hold both roles).
/// * With no usable mode, a worker-only account reads "Worker";
///   everyone else reads "Customer".
String profileRoleLabel({
  required Iterable<Object?> roles,
  String? mode,
  bool isPrivilegedAccount = false,
  String? privilegedLabel,
}) {
  if (isPrivilegedAccount &&
      privilegedLabel != null &&
      privilegedLabel.isNotEmpty) {
    return privilegedLabel;
  }
  final held = roles.map((r) => '$r'.trim().toLowerCase()).toSet();
  final m = mode?.trim().toLowerCase();
  if (m == 'worker' && held.contains('worker')) return 'Worker';
  if (m == 'customer' && held.contains('customer')) return 'Customer';
  if (held.contains('worker') && !held.contains('customer')) {
    return 'Worker';
  }
  return 'Customer';
}

/// Plain English label for a stored status value, so raw codes such
/// as `under_review` / `on_the_way` never reach the screen.
String statusLabel(Object? status) {
  final s = '${status ?? ''}'.trim().toLowerCase();
  return switch (s) {
    '' => '',
    'under_review' => 'Under review',
    'on_the_way' => 'On the way',
    'in_progress' => 'In progress',
    'no_show' => 'No show',
    'done_by_worker' => 'Done by worker',
    'awaiting_acceptance' => 'Awaiting professional acceptance',
    _ => s
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' '),
  };
}

double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLng = (lng2 - lng1) * math.pi / 180;
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// True when [worker] offers [category]: the multi-category list
/// (Phase 3, FR-PROF-002 / FR-CAT-004) contains it, or the legacy
/// single `mainTrade` equals it. Legacy documents written before
/// `categories[]` existed keep matching through `mainTrade`, and
/// new documents always store `mainTrade` = first category, so
/// both checks agree for them.
bool workerOffersCategory(Map<String, dynamic> worker, String category) {
  final wanted = category.trim().toLowerCase();
  if (wanted.isEmpty) return false;
  bool matches(Object? v) => '$v'.trim().toLowerCase() == wanted;
  if (matches(worker['mainTrade'])) return true;
  final categories = worker['categories'];
  return categories is List && categories.any(matches);
}

/// True when the stored category spelling differs from the request
/// category only by case/spaces. Firestore rules compare category
/// strings exactly, so the client repairs the worker's stored
/// spelling to the request's before offering (own-profile update).
bool workerCategorySpellingDiffers(
    Map<String, dynamic> worker, String category) {
  if (!workerOffersCategory(worker, category)) return false;
  if (worker['mainTrade'] == category) return false;
  final categories = worker['categories'];
  return !(categories is List && categories.contains(category));
}

/// Workers a new request is shown to: approved + available, matching
/// category (or the one targeted worker), inside their service radius
/// when both points are known. A worker with no base point yet is
/// still notified (their area label matched the trade search), so a
/// missing map pin never silently hides a real worker. The customer
/// is never notified about their own request. Capped at 50, which is
/// also the rules limit for `notifiedWorkerIds`.
List<String> eligibleNotifiedWorkerIds({
  required Iterable<({String id, Map<String, dynamic> data})> workers,
  required String category,
  required String customerId,
  String? targetWorkerId,
  double? lat,
  double? lng,
  int cap = 50,
}) {
  final out = <String>[];
  for (final w in workers) {
    if (out.length >= cap) break;
    if (w.id == customerId) continue;
    if (!workerVisibleToCustomers(w.data)) continue;
    if (targetWorkerId != null && targetWorkerId.isNotEmpty) {
      if (w.id != targetWorkerId) continue;
    } else if (!workerOffersCategory(w.data, category)) {
      continue;
    }
    final base = w.data['base'];
    final baseLat = base is Map ? (base['lat'] as num?)?.toDouble() : null;
    final baseLng = base is Map ? (base['lng'] as num?)?.toDouble() : null;
    if (lat != null && lng != null && baseLat != null && baseLng != null) {
      final radius = (w.data['radiusKm'] as num?)?.toDouble() ?? 10;
      if (haversineKm(lat, lng, baseLat, baseLng) > radius) continue;
    }
    out.add(w.id);
  }
  return out;
}

/// Request document shape. [location], [geo], [scheduledAt],
/// [expiresAt] and [createdAt] are passed through (Firestore types in
/// the app, plain values in tests). Rules require: customerId == uid,
/// status 'open', offerCount 0, notifiedCount == notifiedWorkerIds
/// size (<= 50), no assignedWorkerId at create.
Map<String, dynamic> requestDocShape({
  required String customerId,
  required String category,
  required String subService,
  required String description,
  required Object location,
  required Object geo,
  required int proposedPrice,
  required List<String> notifiedWorkerIds,
  String? targetWorkerId,
  Object? scheduledAt,
  required Object expiresAt,
  required Object createdAt,
}) =>
    {
      'customerId': customerId,
      'category': category,
      'subService': subService,
      'description': description,
      'location': location,
      'geo': geo,
      'proposedPrice': proposedPrice,
      'scheduledAt': scheduledAt,
      'status': 'open',
      if (targetWorkerId != null && targetWorkerId.isNotEmpty)
        'targetWorkerId': targetWorkerId,
      'notifiedWorkerIds': notifiedWorkerIds,
      'notifiedCount': notifiedWorkerIds.length,
      'offerCount': 0,
      'expiresAt': expiresAt,
      'createdAt': createdAt,
    };

/// Offer document shape. Rules require: workerId == uid, status
/// 'pending', price > 0, request still 'open', worker approved.
Map<String, dynamic> offerDocShape({
  required String requestId,
  required String workerId,
  required String workerName,
  required String category,
  required int price,
  int? etaMinutes,
  String message = '',
  required Object createdAt,
}) =>
    {
      'requestId': requestId,
      'workerId': workerId,
      'workerName': workerName,
      'category': category,
      'price': price,
      'etaMinutes': etaMinutes,
      'message': message,
      'status': 'pending',
      'createdAt': createdAt,
    };

/// Booking document shape, created by the customer selecting the
/// winning bid (FR-BOOK-001): exactly one booking, awaiting
/// professional acceptance, agreed price frozen from the accepted
/// bid/counter. [scheduledAt] is copied from the request so both
/// parties see the same agreed schedule (FR-BOOK-004).
Map<String, dynamic> bookingDocShape({
  required String requestId,
  required String customerId,
  required String workerId,
  required String workerName,
  required String category,
  required num agreedPrice,
  required Object createdAt,
  String? offerId,
  Object? scheduledAt,
  int? commissionPaisa,
  int? commissionBps,
}) =>
    {
      'requestId': requestId,
      'customerId': customerId,
      'workerId': workerId,
      'workerName': workerName,
      'category': category,
      'agreedPrice': agreedPrice,
      if (offerId != null) 'offerId': offerId,
      'scheduledAt': scheduledAt,
      'status': 'awaiting_acceptance',
      // Commission stamped at booking creation from
      // settings/system (rules recompute the formula, so a
      // modified client cannot plant zero/negative commission).
      // Worker acceptance revalidates against the then-current
      // settings; after that the fields are immutable in rules.
      if (commissionPaisa != null) 'commissionPaisa': commissionPaisa,
      if (commissionBps != null) 'commissionBps': commissionBps,
      if (commissionPaisa != null && commissionBps != null)
        'commissionState': 'pending',
      'createdAt': createdAt,
    };

/// Owner rule: worker sees the exact customer address BEFORE accepting
/// (new-request / bid view and awaiting_acceptance booking) and after
/// acceptance. Declined/cancelled bookings hide it again.
bool bookingAddressVisible(Object? status) => const {
      'awaiting_acceptance',
      'booked',
      'on_the_way',
      'in_progress',
      'done_by_worker',
      'completed',
      'disputed',
    }.contains(status);

/// Address lives on the request's location map (booking docs never
/// copied it); legacy booking fields win when present.
({String address, String area, String landmark}) bookingAddressOf({
  Map<String, dynamic>? booking,
  Map<String, dynamic>? request,
}) {
  String pick(Object? v) => v is String ? v.trim() : '';
  final loc = request?['location'];
  final locMap = loc is Map ? loc.cast<String, dynamic>() : const {};
  var address = pick(booking?['address']);
  if (address.isEmpty) address = pick(locMap['address']);
  var area = pick(booking?['areaLabel']);
  if (area.isEmpty) area = pick(locMap['areaLabel']);
  var landmark = pick(booking?['landmark']);
  if (landmark.isEmpty) landmark = pick(locMap['landmark']);
  if (address.isEmpty) address = area;
  return (address: address, area: area, landmark: landmark);
}

const notificationTypes = [
  'new_request',
  'new_offer',
  'offer_countered',
  'offer_accepted',
  'offer_declined',
  'offer_withdrawn',
  'booking_update',
  'announcement',
  'chat_message',
  'dispute_update',
  'wallet_update',
  'support_update',
  'verification_update',
  'request_no_offers',
  'registration_fee_paid',
];

/// In-app notification written by the other party (no Cloud
/// Functions on the Spark plan). Rules require: senderId == uid,
/// type in [notificationTypes] AND bound to a real relationship
/// (request/offer/booking/chat/announcement) between sender and
/// recipient — announcement/wallet/verification/support types are
/// admin-module only. read == false, title <= 120, body <= 1000.
Map<String, dynamic> notificationDocShape({
  required String userId,
  required String senderId,
  required String type,
  required String title,
  required String body,
  String? requestId,
  String? bookingId,
  String? chatId,
  String? announcementId,
  required Object createdAt,
}) {
  assert(notificationTypes.contains(type), 'unknown notification type $type');
  return {
    'userId': userId,
    'senderId': senderId,
    'type': type,
    'title': title.length > 120 ? title.substring(0, 120) : title,
    'body': body.length > 1000 ? body.substring(0, 1000) : body,
    if (requestId != null) 'requestId': requestId,
    if (bookingId != null) 'bookingId': bookingId,
    if (chatId != null) 'chatId': chatId,
    if (announcementId != null) 'announcementId': announcementId,
    'read': false,
    'createdAt': createdAt,
  };
}

// ---------------------------------------------------------- profile

const publicRoles = ['customer', 'worker'];

/// True when a users/{uid} document is missing or incomplete (for
/// example a partial document left by an older merge-write) and must
/// be repaired before the account can use the app normally.
bool profileNeedsRepair(Map<String, dynamic>? profile) {
  if (profile == null) return true;
  final name = profile['name'];
  if (name is! String || name.trim().length < 3) return true;
  final roles = profile['roles'];
  if (roles is! List ||
      roles.isEmpty ||
      !roles.every((r) => publicRoles.contains(r))) {
    return true;
  }
  if (profile['status'] == null) return true;
  if (profile['createdAt'] == null) return true;
  return false;
}

/// True when the missing pieces can be filled without asking the
/// user (name and a valid role already exist).
bool profileRepairableWithoutInput(Map<String, dynamic>? profile) {
  if (profile == null) return false;
  final name = profile['name'];
  final roles = profile['roles'];
  return name is String &&
      name.trim().length >= 3 &&
      roles is List &&
      roles.isNotEmpty &&
      roles.every((r) => publicRoles.contains(r));
}

/// Fields that repair an incomplete profile in place. Only missing
/// pieces are written; existing values (including a role the user
/// added later) are never removed. [createdAt] is passed through
/// (server timestamp in the app).
Map<String, dynamic> profileRepairFields(
  Map<String, dynamic> existing, {
  required String name,
  required String role,
  required Object createdAt,
}) {
  final out = <String, dynamic>{};
  final existingName = existing['name'];
  if (existingName is! String || existingName.trim().length < 3) {
    out['name'] = name;
  }
  final roles = existing['roles'];
  final validRoles = roles is List
      ? roles.where((r) => publicRoles.contains(r)).cast<String>().toList()
      : <String>[];
  if (!validRoles.contains(role)) validRoles.add(role);
  if (roles is! List || roles.length != validRoles.length) {
    out['roles'] = validRoles;
  }
  if (existing['status'] == null) out['status'] = 'active';
  if (existing['createdAt'] == null) out['createdAt'] = createdAt;
  if (existing['language'] == null) out['language'] = 'en';
  return out;
}

// ------------------------------------------- addresses / favourites

/// Saved addresses as stored on users/{uid}.savedAddresses.
List<Map<String, dynamic>> addressesToFirestore(
        List<Map<String, String>> addresses) =>
    [
      for (final a in addresses)
        {
          'label': a['label'] ?? 'Home',
          'address': a['address'] ?? '',
          if (a['lat'] != null) 'lat': a['lat'],
          if (a['lng'] != null) 'lng': a['lng'],
        }
    ];

List<Map<String, String>> addressesFromFirestore(Object? raw) {
  if (raw is! List) return [];
  return [
    for (final e in raw)
      if (e is Map && '${e['address'] ?? ''}'.trim().isNotEmpty)
        {
          'label': '${e['label'] ?? 'Home'}',
          'address': '${e['address']}',
          if (e['lat'] != null) 'lat': '${e['lat']}',
          if (e['lng'] != null) 'lng': '${e['lng']}',
        }
  ];
}

/// Firestore is the source when signed in; local-only addresses (added
/// before sign-in or while offline) are merged in, never lost.
List<Map<String, String>> mergeAddresses(
  List<Map<String, String>> local,
  List<Map<String, String>> remote,
) {
  final seen = <String>{};
  final out = <Map<String, String>>[];
  for (final a in [...remote, ...local]) {
    final key = '${a['label']}|${a['address']}';
    if (seen.add(key)) out.add(a);
  }
  return out;
}

/// Favourites merge the same way: union, so a heart tapped offline
/// or on another phone is never silently dropped.
Set<String> mergeFavourites(Set<String> local, Object? remoteRaw) {
  final remote = remoteRaw is List
      ? remoteRaw.map((e) => '$e').where((e) => e.isNotEmpty)
      : const <String>[];
  return {...remote, ...local};
}
