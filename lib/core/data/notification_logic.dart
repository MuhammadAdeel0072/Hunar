/// Phase 10 pure notification logic (FR-NOTIF-001..006).
/// Spark pilot: in-app records + FCM receiving only; automated
/// push sending is DEFERRED — SPARK LIMITATION (no trusted sender).

const notificationCategories = ['offers', 'chat', 'bookings'];

/// Preference category for a notification type, or null for
/// mandatory/announcement types that preferences never suppress
/// (mandatory-category policy OD-NOTIF-02 still pending, so only
/// the three existing user toggles are enforced).
String? notificationCategory(String type) => switch (type) {
      'new_offer' ||
      'offer_countered' ||
      'offer_accepted' ||
      'offer_declined' ||
      'offer_withdrawn' =>
        'offers',
      'chat_message' => 'chat',
      'booking_update' || 'new_request' => 'bookings',
      _ => null,
    };

/// Recipient-side preference enforcement for the in-app centre and
/// badge. Server-side send enforcement needs a trusted dispatcher
/// (deferred); sender clients cannot read recipient preferences.
bool notificationAllowed(Map<String, dynamic> prefs, String type) {
  final cat = notificationCategory(type);
  if (cat == null) return true;
  final key = switch (cat) {
    'offers' => 'notifyOffers',
    'chat' => 'notifyChat',
    _ => 'notifyBookings',
  };
  return prefs[key] != false;
}

/// Badge text: 1..9 as-is, anything above 9 shows 9+.
String notificationBadgeLabel(int count) => count > 9 ? '9+' : '$count';

int unreadNotificationCount(
        Iterable<Map<String, dynamic>> items, Map<String, dynamic> prefs) =>
    items
        .where((n) =>
            n['read'] != true &&
            notificationAllowed(prefs, n['type'] as String? ?? ''))
        .length;

/// Authorised deep link for a notification/push payload. Only
/// known in-app routes are produced; subject screens enforce
/// ownership themselves, so forged ids land on denied/empty views.
String notificationDeepLink(Map<String, dynamic> n) {
  final type = n['type'] as String? ?? '';
  if (type == 'announcement') {
    final id = n['announcementId'] as String? ?? '';
    return '/announcement/${id.isEmpty ? 'detail' : id}';
  }
  if (type == 'new_request') return '/worker/requests';
  // Worker-facing offer updates belong in My bids; the request
  // offers screen lists every worker's offers for the customer.
  if (type == 'offer_countered' || type == 'offer_declined') {
    return '/worker/bids';
  }
  final bookingId = n['bookingId'] as String?;
  if (bookingId != null && bookingId.isNotEmpty) return '/booking/$bookingId';
  final chatId = n['chatId'] as String?;
  if (chatId != null && chatId.isNotEmpty) return '/chat/$chatId';
  final requestId = n['requestId'] as String?;
  if (requestId != null && requestId.isNotEmpty) {
    return '/request/$requestId/offers';
  }
  if (type == 'support_update') return '/support';
  if (type == 'wallet_update' || type == 'registration_fee_paid') {
    return '/worker/wallet';
  }
  // No subject screen (verification/dispute without a booking,
  // unknown types): open the notification detail page. Returning
  // '/notifications' here pushed a duplicate notifications page,
  // so Back needed repeated clicks.
  return '/notification-detail';
}

/// Stable device-token document id (FNV-1a hash; token itself is
/// stored in the owner-only document, never in the id).
String deviceTokenDocId(String token) {
  var hash = 0x811c9dc5;
  for (final c in token.codeUnits) {
    hash ^= c;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return 'dev_${hash.toRadixString(16).padLeft(8, '0')}';
}

bool shouldRegisterToken({
  required bool signedIn,
  required bool permissionGranted,
  required String? token,
}) =>
    signedIn && permissionGranted && token != null && token.isNotEmpty;

/// Top-banner decision: only a brand-new (not initial-snapshot, not
/// already seen), unread offer/counter-offer/booking notification
/// banners while the app is open. One tap then deep-links straight
/// to that offer or booking page (worker booking parity with the
/// customer counter-offer banner).
bool shouldShowNotificationBanner({
  required bool isInitialSnapshot,
  required bool alreadySeen,
  required Map<String, dynamic> notification,
}) {
  if (isInitialSnapshot || alreadySeen) return false;
  if (notification['read'] == true) return false;
  // Every meaningful event banners while the app is open: offers,
  // bookings, chat, new requests, wallet/dispute/support/
  // verification decisions and announcements.
  return const {
    'new_offer',
    'offer_countered',
    'offer_accepted',
    'offer_declined',
    'offer_withdrawn',
    'booking_update',
    'chat_message',
    'new_request',
    'wallet_update',
    'registration_fee_paid',
    'dispute_update',
    'support_update',
    'verification_update',
    'announcement',
  }.contains(notification['type']);
}

/// True when tapping should open the detail page (title + full
/// content) instead of a subject screen.
bool notificationOpensDetail(Map<String, dynamic> n) {
  final route = notificationDeepLink(n);
  return route.startsWith('/announcement/') || route == '/notification-detail';
}
