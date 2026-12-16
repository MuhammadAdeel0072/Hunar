/// Pure chat logic (SRS FR-CHAT): deterministic room ids, message shapes
/// that match firestore.rules exactly, tick state, delete/edit windows,
/// and specific English error text. Kept free of Firebase types so it
/// is unit-testable without a backend.
library;

import 'dart:convert';

/// Deterministic 1-to-1 room id: same pair always opens the same room,
/// from either side, so customer and worker never get duplicate chats.
String chatIdForPair(String a, String b) {
  final pair = [a, b]..sort();
  return pair.join('_');
}

List<String> sortedPair(String a, String b) => [a, b]..sort();

/// Deterministic message document id from the sender's stable
/// clientId (Stage 4): a retry after an ambiguous failure (commit
/// landed, response lost) targets the SAME document, so the send
/// transaction can see it already exists and skip the duplicate
/// message, unread increment and notification. clientId must be
/// generated once per composed message and reused on every retry.
String messageDocId(String senderId, String clientId) =>
    'msg_${senderId}_$clientId';

/// Chat document shape written by openChat. Must stay in lock-step with
/// the chats/{id} block in firestore.rules.
Map<String, dynamic> chatDocShape({
  required String me,
  required String otherUid,
  String myName = '',
  String otherName = '',
  String? myPhotoData,
  String? otherPhotoData,
  String? requestId,
  String? bookingId,
  String? customerId,
  String? workerId,
}) {
  final pair = sortedPair(me, otherUid);
  return {
    'participants': pair,
    'participantIds': pair,
    'participantNames': {me: myName, otherUid: otherName},
    // Synced profile photos (base64 JPEG data URIs, v5.1.11) so both
    // sides see each other's photo in inbox/thread. Each side also
    // refreshes its own entry when opening the thread.
    'participantPhotos': <String, String>{
      if (myPhotoData != null && myPhotoData.isNotEmpty) me: myPhotoData,
      if (otherPhotoData != null && otherPhotoData.isNotEmpty)
        otherUid: otherPhotoData,
    },
    'customerId': customerId ?? me,
    'workerId': workerId ?? otherUid,
    if (requestId != null) 'requestId': requestId,
    if (bookingId != null) 'bookingId': bookingId,
    'lastMessage': '',
    'lastSenderId': '',
    'unreadCounts': {me: 0, otherUid: 0},
    'typing': <String, dynamic>{},
    'pinnedBy': <String>[],
    'mutedBy': <String>[],
    'archivedBy': <String>[],
    'blockedBy': <String>[],
  };
}

const chatMessageTypes = [
  'text',
  'image',
  'video',
  'document',
  'voice',
  'location',
  'live_location',
  'contact',
  'system',
];

/// Message document shape. [createdAt] is added by the caller as a
/// server timestamp (kept out of the pure shape for tests).
Map<String, dynamic> messageDocShape({
  required String senderId,
  required String type,
  String text = '',
  String? mediaUrl,
  String? mediaPath,
  String? mediaName,
  int? mediaSize,
  String? mediaMime,
  int? durationMs,
  double? lat,
  double? lng,
  String? locationLabel,
  String? replyToId,
  String? replyToText,
  String? replyToSenderId,
  bool forwarded = false,
  required String clientId,
}) {
  assert(chatMessageTypes.contains(type), 'unknown chat message type $type');
  return {
    'senderId': senderId,
    'type': type,
    'text': text.length > 4000 ? text.substring(0, 4000) : text,
    if (mediaUrl != null) 'mediaUrl': mediaUrl,
    if (mediaPath != null) 'mediaPath': mediaPath,
    if (mediaName != null) 'mediaName': mediaName,
    if (mediaSize != null) 'mediaSize': mediaSize,
    if (mediaMime != null) 'mediaMime': mediaMime,
    if (durationMs != null) 'durationMs': durationMs,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    if (locationLabel != null) 'locationLabel': locationLabel,
    if (replyToId != null) 'replyToId': replyToId,
    if (replyToText != null) 'replyToText': replyToText,
    if (replyToSenderId != null) 'replyToSenderId': replyToSenderId,
    'reactions': <String, String>{},
    'starredBy': <String>[],
    'deletedFor': <String>[],
    'deletedForEveryone': false,
    'deliveredTo': <String>[],
    'readBy': <String>[],
    'forwarded': forwarded,
    'clientId': clientId,
  };
}

enum TickState { queued, sent, delivered, read }

/// WhatsApp-style ticks from deliveredTo/readBy lists (FR-CHAT-05):
/// recipient offline = one tick (sent); recipient online/app open
/// anywhere = two grey ticks (delivered, NOT blue); recipient opened
/// the chat and saw it = two blue ticks (read).
TickState tickStateFor({
  required bool hasServerTimestamp,
  required List<dynamic> deliveredTo,
  required List<dynamic> readBy,
  required String otherUid,
}) {
  if (!hasServerTimestamp) return TickState.queued;
  if (readBy.contains(otherUid)) return TickState.read;
  if (deliveredTo.contains(otherUid)) return TickState.delivered;
  return TickState.sent;
}

/// Delete-for-everyone window: 60 minutes (FR-CHAT-02/19).
bool canDeleteForEveryone(DateTime sentAt, DateTime now) =>
    now.difference(sentAt) <= const Duration(minutes: 60);

/// Edit window: 5 minutes (FR-CHAT-13).
bool canEditMessage(DateTime sentAt, DateTime now) =>
    now.difference(sentAt) <= const Duration(minutes: 5);

/// Media size limits. Firebase Spark has no Storage for this project,
/// so chat media travels as a base64 data URI inside the Firestore
/// message document (1 MiB hard limit). 650 KB raw -> ~867 KB base64,
/// leaving room for the other message fields.
const chatMediaMaxBytes = 650 * 1024;

int mediaLimitBytes(String type) => chatMediaMaxBytes;

String mediaTooLargeMessage(String type) =>
    'This ${type == 'voice' ? 'voice note' : 'file'} is too large to '
    'send in chat. Maximum 650 KB. '
    '${type == 'image' ? 'Try a smaller photo.' : type == 'video' ? 'Videos are usually too large; send a photo or document instead.' : 'Try a shorter note or smaller file.'}';

/// Base64 data URI stored in the existing `mediaUrl` field, so the
/// published Firestore rules (which whitelist that field) accept it
/// with no rules change.
String mediaDataUri(String mime, List<int> bytes) =>
    'data:$mime;base64,${base64Encode(bytes)}';

bool isMediaDataUri(String? v) => v != null && v.startsWith('data:');

/// Decoded bytes of a data URI, or null for legacy http(s) URLs.
List<int>? bytesFromMediaDataUri(String? v) {
  if (!isMediaDataUri(v)) return null;
  final comma = v!.indexOf(',');
  if (comma < 0) return null;
  try {
    return base64Decode(v.substring(comma + 1));
  } catch (_) {
    return null;
  }
}

/// Insert [emoji] at the cursor (replacing any selection).
/// Returns (newText, newCursorOffset).
(String, int) insertEmojiAtCursor(
    String text, int selStart, int selEnd, String emoji) {
  final start = selStart < 0 ? text.length : selStart.clamp(0, text.length);
  final end = selEnd < 0 ? start : selEnd.clamp(start, text.length);
  final next = text.replaceRange(start, end, emoji);
  return (next, start + emoji.length);
}

/// Specific English chat error + support code line. Never a bare
/// generic message when the cause is known.
String chatErrorMessage(Object error) {
  final s = '$error';
  final code = RegExp(r'\[([a-z-]+)/([a-z-]+)\]').firstMatch(s)?.group(2) ??
      (s.contains('permission-denied')
          ? 'permission-denied'
          : s.contains('unavailable')
              ? 'unavailable'
              : s.contains('unauthenticated')
                  ? 'unauthenticated'
                  : s.contains('not-found')
                      ? 'not-found'
                      : 'unknown');
  final body = switch (code) {
    'permission-denied' =>
      'Chat could not be opened for this offer. Refresh the offers '
          'and try again; if it continues, the offer may have closed.',
    'unavailable' ||
    'network-request-failed' =>
      'No internet connection. Check your connection and try again.',
    'unauthenticated' => 'Session expired. Please log in again.',
    'not-found' => 'Chat not found. It may have been deleted.',
    'quota-exceeded' ||
    'resource-exhausted' =>
      'Limit reached. Please try again later.',
    'unauthorized' ||
    'object-not-found' =>
      'File upload failed. Storage may not be set up yet.',
    _ => 'Something went wrong in chat. Please try again.',
  };
  return body;
}

/// Last-message preview for inbox (media gets a labelled preview).
String messagePreview(Map<String, dynamic> m) {
  if (m['deletedForEveryone'] == true) return 'This message was deleted';
  return switch (m['type'] as String? ?? 'text') {
    'image' => '📷 Photo',
    'video' => '🎥 Video',
    'document' => '📄 ${m['mediaName'] ?? 'Document'}',
    'voice' => '🎤 Voice message',
    'location' => '📍 Location',
    'live_location' => '📍 Live location',
    'contact' => '👤 Contact',
    _ => (m['text'] as String? ?? ''),
  };
}

String formatChatTime(DateTime t, DateTime now) {
  final diff = now.difference(t);
  if (diff.inDays == 0 && t.day == now.day) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour >= 12 ? 'PM' : 'AM'}';
  }
  if (diff.inDays < 7) {
    return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][t.weekday - 1];
  }
  return '${t.day}/${t.month}/${t.year}';
}

/// Calendar day (local timezone) containing [t], at local midnight.
/// Grouping by local date — not 24-hour windows — is what makes a
/// message sent at 11:59 PM yesterday and one at 12:01 AM today land
/// under different separators, exactly like WhatsApp.
DateTime chatLocalDay(DateTime t) {
  final local = t.toLocal();
  return DateTime(local.year, local.month, local.day);
}

bool isSameChatLocalDay(DateTime a, DateTime b) =>
    chatLocalDay(a) == chatLocalDay(b);

/// WhatsApp-style date separator label for a message group:
/// "Today", "Yesterday", or the specific date ("12 Dec 2026").
/// Comparison is by local calendar day, so month/year boundaries
/// (31 Dec -> 1 Jan) still read as Yesterday/Today correctly.
String chatDateSeparatorLabel(DateTime messageAt, DateTime now) {
  final day = chatLocalDay(messageAt);
  final today = chatLocalDay(now);
  if (day == today) return 'Today';
  // Constructing via DateTime(y, m, d - 1) rolls over month/year
  // boundaries and is immune to DST day-length differences.
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  if (day == yesterday) return 'Yesterday';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${day.day} ${months[day.month - 1]} ${day.year}';
}

/// A separator is shown before the first visible message and before
/// every message whose local calendar day differs from the previous
/// visible message (deleted-for-me messages are already filtered out
/// by the caller, so groups reflect what the user actually sees).
bool shouldShowChatDateSeparator({
  required DateTime? previousMessageAt,
  required DateTime messageAt,
}) =>
    previousMessageAt == null ||
    !isSameChatLocalDay(previousMessageAt, messageAt);

String formatDurationMs(int ms) {
  final s = (ms / 1000).round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// Normalised chat-search text: case/space-insensitive so typing the
/// first letter of a name (e.g. "I" for Iqtedar) matches immediately.
String normalizeChatSearch(String v) =>
    v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// True when [query] matches the chat title, last message, or any
/// stored participant name (a chat whose display title fell back to
/// "Chat" must still be findable by the person's real name).
bool chatSearchMatches({
  required String title,
  required String subtitle,
  required String query,
  Iterable<String> alsoNames = const [],
}) {
  final q = normalizeChatSearch(query);
  if (q.isEmpty) return true;
  final haystacks = [title, subtitle, ...alsoNames];
  return haystacks.any((h) => normalizeChatSearch(h).contains(q));
}

/// MIME type embedded in a base64 media data URI, if any.
String? mimeFromMediaDataUri(String? v) {
  if (!isMediaDataUri(v)) return null;
  final semi = v!.indexOf(';');
  if (semi <= 5) return null;
  final mime = v.substring(5, semi).trim();
  return mime.isEmpty ? null : mime;
}

/// MIME type to hand the audio player for a voice note. Web recorders
/// produce WebM/Opus; playing those bytes as the player's default
/// audio/mpeg can fail silently, so the stored type must be passed.
String voicePlaybackMime({String? mediaMime, String? mediaUrl}) {
  final raw = (mediaMime != null && mediaMime.isNotEmpty)
      ? mediaMime
      : mimeFromMediaDataUri(mediaUrl) ?? 'audio/webm';
  // Strip parameters (e.g. "audio/webm;codecs=opus"): blob/player
  // MIME handling rejects the parameterised form on some browsers,
  // which made replay fail after a successful first play.
  return raw.split(';').first.trim().toLowerCase();
}

/// Owner rule (2026-12-16): customer ↔ worker chat lives only while
/// the service is active. Once the booking reaches a closed status
/// (completed — including a later dispute, which goes through the
/// separate dispute/support flow — cancelled, declined or expired)
/// the thread disappears from both chat lists and no new message may
/// be sent. Bid chats (no booking yet) stay open while the bid is
/// live; firestore.rules already rejects sends for closed bids.
const chatClosedBookingStatuses = {
  'completed',
  'disputed',
  'cancelled',
  'declined',
  'expired',
};

bool chatClosedForBookingStatus(String? status) =>
    status != null && chatClosedBookingStatuses.contains(status);

/// Whether a chat document belongs in the inbox / unread badge,
/// given the live status of its linked booking ([bookingStatuses]
/// maps bookingId -> status). A chat with no booking (bid stage) is
/// visible. A booking whose status is not known yet (not loaded /
/// legacy) stays visible rather than vanishing on a guess; the room
/// itself checks the exact booking before allowing a send.
bool chatVisibleForBooking(
  Map<String, dynamic> chat,
  Map<String, String> bookingStatuses,
) {
  final bookingId = chat['bookingId'];
  if (bookingId is! String || bookingId.isEmpty) return true;
  return !chatClosedForBookingStatus(bookingStatuses[bookingId]);
}

/// Unread total counting only chats still visible (a completed
/// booking's thread must not keep the nav badge lit).
int chatVisibleUnreadTotal(
  Iterable<Map<String, dynamic>> chats,
  String me,
  Map<String, String> bookingStatuses,
) =>
    chats
        .where((c) => chatVisibleForBooking(c, bookingStatuses))
        .fold(0, (sum, c) => sum + chatUnreadFor(c, me));

/// Unread messages for [me] in one chat document (never negative).
int chatUnreadFor(Map<String, dynamic> chat, String me) {
  final n = ((chat['unreadCounts'] as Map?)?[me] as num?)?.toInt() ?? 0;
  return n < 0 ? 0 : n;
}

/// Total unread chat messages across all of my chats (nav badge).
int chatUnreadTotal(Iterable<Map<String, dynamic>> chats, String me) =>
    chats.fold(0, (sum, c) => sum + chatUnreadFor(c, me));

/// Chat badge text: 1..9 as-is, above 9 shows 9+.
String chatBadgeLabel(int count) => count > 9 ? '9+' : '$count';

/// Presence heartbeat cadence / staleness (Stage 4 quota cut).
/// The app writes presence/{uid} every 3 minutes while open
/// (was 30s: ~2,880 writes/day/user on Spark); a lastSeen older
/// than 7 minutes — more than two missed beats — or an explicit
/// offline flag on background/sign-out means offline. Trade-off:
/// a crashed/killed app can look online for up to ~7 minutes.
const presenceHeartbeat = Duration(minutes: 3);
const presenceStaleAfter = Duration(minutes: 7);

bool isPresenceOnline({
  required bool? online,
  required DateTime? lastSeen,
  required DateTime now,
}) {
  if (online != true || lastSeen == null) return false;
  final age = now.difference(lastSeen);
  return !age.isNegative && age <= presenceStaleAfter;
}

/// Recipient-side delivered receipt: mark delivered (two grey ticks
/// for the sender) when my app is open anywhere and I have not yet
/// been recorded. Reading (blue) happens only inside the chat room.
bool shouldMarkDelivered({
  required String? senderId,
  required String me,
  required List<dynamic> deliveredTo,
}) =>
    senderId != null && senderId != me && !deliveredTo.contains(me);

/// Whether the recipient-side host should run a delivered-marking
/// pass for this chat. Deliberately NOT gated on unreadCounts alone:
/// if the sender's unread increment was missed (legacy chat, partial
/// send), an incoming last message must still earn two grey ticks
/// while the recipient app is open.
bool chatNeedsDeliveredPass(Map<String, dynamic> chat, String me) {
  if (chatUnreadFor(chat, me) > 0) return true;
  final lastSender = chat['lastSenderId'];
  return lastSender is String && lastSender.isNotEmpty && lastSender != me;
}
