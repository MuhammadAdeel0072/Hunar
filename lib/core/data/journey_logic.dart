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

/// Approval gate (FR-FEE-06): an admin may approve only when the
/// registration fee is verified, unless the fee was explicitly waived
/// (`feeRequired == false`). Mirrored in firestore.rules.
bool workerApprovable(Map<String, dynamic> worker) =>
    (worker['status'] == 'under_review' || worker['status'] == 'pending') &&
    (worker['feeRequired'] == false || worker['feeStatus'] == 'verified');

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

/// Workers a new request is shown to: approved + available, matching
/// trade (or the one targeted worker), inside their service radius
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
    } else if (w.data['mainTrade'] != category) {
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

/// Booking document shape, created by the customer accepting an
/// offer. Rules require: customerId == uid, status 'booked', and the
/// request belongs to the customer.
Map<String, dynamic> bookingDocShape({
  required String requestId,
  required String customerId,
  required String workerId,
  required String workerName,
  required String category,
  required num agreedPrice,
  required Object createdAt,
}) =>
    {
      'requestId': requestId,
      'customerId': customerId,
      'workerId': workerId,
      'workerName': workerName,
      'category': category,
      'agreedPrice': agreedPrice,
      'status': 'booked',
      'createdAt': createdAt,
    };

const notificationTypes = [
  'new_request',
  'new_offer',
  'offer_countered',
  'offer_accepted',
  'booking_update',
  'announcement',
];

/// In-app notification written by the other party (no Cloud
/// Functions on the Spark plan). Rules require: senderId == uid,
/// userId != uid, type in [notificationTypes], read == false,
/// title <= 120 chars, body <= 1000 chars, whitelisted keys only.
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
