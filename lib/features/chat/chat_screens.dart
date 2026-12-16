// WhatsApp-style customer ↔ worker chat (SRS 6.11, FR-CHAT-01..25).
//
// Real rooms live in Firestore `chats/{pairId}/messages`. Spark has no
// Storage here, so small media travels as base64 data URIs in the
// message document. Backend failures surface as genuine error states
// with retry; sample conversations are never substituted for real ones.
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../core/data/providers.dart';
import '../../core/download/download.dart';
import '../../core/location/free_map.dart';
import '../../core/data/notifications.dart';
import '../../core/profile_photo.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/widgets.dart';
import '../../core/widgets/actor_nav.dart';
import '../profile/local_profile.dart';
import 'chat_models.dart';
import '../../core/widgets/pull_to_refresh.dart';

FirebaseFirestore get _db => FirebaseFirestore.instance;
String? get _uid =>
    firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;

void _snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// Opens (or creates) the private 1-to-1 room between the signed-in user
/// and [otherUid] (FR-CHAT-01). Deterministic id = no duplicate rooms.
/// Backend failures are reported so the user can retry.
Future<void> openChat(BuildContext context, String otherUid,
    {String otherName = '', String? bookingId, String? requestId}) async {
  if (!firebaseReady) {
    _snack(context,
        'Chat is not available right now. Check your connection and try again.');
    return;
  }
  final me = _uid;
  if (me == null) {
    context.push('/login');
    return;
  }
  if (otherUid.isEmpty) {
    _snack(context, 'Could not load the worker details. Please try again.');
    return;
  }
  if (me == otherUid) {
    _snack(context, 'This is your own profile.');
    return;
  }
  // FR-CHAT-001: chat opens only after a bid (request context) or for
  // a booking. Profile/discovery entry points explain instead of
  // creating an unscoped conversation.
  if (bookingId == null && requestId == null) {
    _snack(context, 'Chat opens after a professional bids on your request.');
    return;
  }
  final chatId = chatIdForPair(me, otherUid);
  try {
    await LocalProfile.instance.syncWithFirestore();
    final ref = _db.collection('chats').doc(chatId);
    // Never get() a possibly-missing chat doc: published rules read
    // resource.data, which is null for a missing document, so the
    // first chat between a pair was denied before it could be
    // created. A participant-filtered query returns empty instead.
    final existing = await _db
        .collection('chats')
        .where('participants', arrayContains: me)
        .limit(200)
        .get();
    final snap = existing.docs.where((d) => d.id == chatId).firstOrNull;
    // Owner rule: chat ends when the service completes. Opening a
    // completed/closed booking's chat is refused (dispute/support
    // have their own flow); a NEW request with the same worker
    // reopens the thread under the new request instead.
    Map<String, dynamic>? bookingData;
    if (bookingId != null) {
      try {
        bookingData =
            (await _db.collection('bookings').doc(bookingId).get()).data();
      } catch (_) {}
      if (requestId == null &&
          chatClosedForBookingStatus(bookingData?['status'] as String?)) {
        if (context.mounted) {
          _snack(
              context, 'This service is completed, so chat for it is closed.');
        }
        return;
      }
    }
    if (snap == null) {
      // Roles: from the booking when there is one (a worker opening
      // the chat first must not be recorded as the customer);
      // otherwise the other side is the worker (profile/offer entry).
      var customerId = me;
      var workerId = otherUid;
      if (bookingData?['customerId'] is String &&
          bookingData?['workerId'] is String) {
        customerId = bookingData!['customerId'] as String;
        workerId = bookingData['workerId'] as String;
      }
      // Other side's synced photo from their public worker doc.
      String? otherPhoto;
      try {
        final w = await _db.collection('workers').doc(otherUid).get();
        otherPhoto = w.data()?['photoData'] as String?;
      } catch (_) {}
      await ref.set({
        ...chatDocShape(
            me: me,
            otherUid: otherUid,
            myName: LocalProfile.instance.name,
            otherName: otherName,
            myPhotoData: LocalProfile.instance.photoData,
            otherPhotoData: otherPhoto,
            requestId: requestId,
            bookingId: bookingId,
            customerId: customerId,
            workerId: workerId),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'lastMessageAt': FieldValue.serverTimestamp(),
      });
    }
    if (snap != null && (requestId != null || bookingId != null)) {
      // Same pair, new request, but the thread still points at the
      // old completed booking: clear that linkage or the reopened
      // chat would stay hidden/closed. Rules allow clearing only
      // when the old booking is in a closed status.
      var clearBooking = false;
      final storedBookingId = snap.data()['bookingId'] as String?;
      if (bookingId == null &&
          requestId != null &&
          storedBookingId != null &&
          storedBookingId.isNotEmpty) {
        try {
          final old =
              await _db.collection('bookings').doc(storedBookingId).get();
          clearBooking =
              chatClosedForBookingStatus(old.data()?['status'] as String?);
        } catch (_) {}
      }
      try {
        await ref.update({
          if (requestId != null) 'requestId': requestId,
          if (bookingId != null) 'bookingId': bookingId,
          if (clearBooking) 'bookingId': '',
        });
      } catch (_) {}
    }
    if (snap != null) {
      // Repair missing/generic names so inbox search by the person's
      // real name works (older chats could store '' or 'Customer').
      final storedNames = (snap.data()['participantNames'] as Map?) ?? const {};
      // Own entry only: rules reject writing the other side's
      // name (they maintain their own entry).
      final repairs = <String, dynamic>{
        if (LocalProfile.instance.name.trim().isNotEmpty &&
            ((storedNames[me] as String?)?.trim().isEmpty ?? true))
          'participantNames.$me': LocalProfile.instance.name.trim(),
      };
      if (repairs.isNotEmpty) {
        try {
          await ref.update(repairs);
        } catch (_) {}
      }
      // Keep my name/photo entry current for the other side.
      final photos = (snap.data()['participantPhotos'] as Map?) ?? const {};
      final mine = LocalProfile.instance.photoData ?? '';
      if (photos[me] != mine) {
        try {
          await ref.update({'participantPhotos.$me': mine});
        } catch (_) {}
      }
    }
    if (context.mounted) context.push('/chat/$chatId');
  } catch (e) {
    logLoadError('openChat', e);
    // FR-CHAT-007: never substitute sample content for a real thread;
    // surface the failure so the user can retry.
    if (context.mounted) _snack(context, chatErrorMessage(e));
  }
}

/// Chat entry from a professional profile / map card. Chat is
/// bid/booking-scoped (FR-CHAT-001), so resolve an existing booking
/// or bid between the two users first; with neither, guide the
/// customer to send a request instead of a dead-end error.
Future<void> openChatWithWorker(BuildContext context, String workerUid,
    {String otherName = ''}) async {
  final me = _uid;
  if (!firebaseReady || me == null) {
    await openChat(context, workerUid, otherName: otherName);
    return;
  }
  try {
    final bookings = await _db
        .collection('bookings')
        .where('customerId', isEqualTo: me)
        .where('workerId', isEqualTo: workerUid)
        .limit(5)
        .get()
        .timeout(const Duration(seconds: 6));
    // Only an ACTIVE booking keeps chat open; a completed one must
    // not reopen the thread (a fresh bid below still can).
    final activeBooking = bookings.docs.where(
        (d) => !chatClosedForBookingStatus(d.data()['status'] as String?));
    if (activeBooking.isNotEmpty) {
      if (context.mounted) {
        await openChat(context, workerUid,
            otherName: otherName, bookingId: activeBooking.first.id);
      }
      return;
    }
    final offers = await _db
        .collection('offers')
        .where('workerId', isEqualTo: workerUid)
        .limit(20)
        .get()
        .timeout(const Duration(seconds: 6));
    for (final offer in offers.docs) {
      if (!const {'pending', 'countered', 'accepted'}
          .contains(offer.data()['status'])) {
        continue;
      }
      final requestId = offer.data()['requestId'] as String?;
      if (requestId == null) continue;
      final req = await _db.collection('requests').doc(requestId).get();
      if (req.data()?['customerId'] == me) {
        if (context.mounted) {
          await openChat(context, workerUid,
              otherName: otherName, requestId: requestId);
        }
        return;
      }
    }
  } catch (e) {
    logLoadError('openChatWithWorker', e);
  }
  if (context.mounted) {
    _snack(
        context,
        'Chat opens after this professional bids on your request. '
        'Tap "Request this worker" to start.');
  }
}

// ---------------------------------------------------------------- inbox

/// Live inbox data: my chats plus the status of every booking I am
/// part of, so a thread disappears from the list the moment its
/// booking completes (owner rule 2026-12-16) without a refresh.
/// Emits (chats snapshot, bookingId -> status).
Stream<(QuerySnapshot<Map<String, dynamic>>, Map<String, String>)> _inboxStream(
    String me) {
  late StreamController<
      (QuerySnapshot<Map<String, dynamic>>, Map<String, String>)> ctrl;
  QuerySnapshot<Map<String, dynamic>>? chats;
  final statuses = <String, String>{};
  final subs = <StreamSubscription<dynamic>>[];
  void emit() {
    if (chats != null && !ctrl.isClosed) {
      ctrl.add((chats!, Map.of(statuses)));
    }
  }

  void onBookings(QuerySnapshot<Map<String, dynamic>> snap) {
    for (final d in snap.docs) {
      final s = d.data()['status'];
      if (s is String) statuses[d.id] = s;
    }
    emit();
  }

  ctrl = StreamController(onListen: () {
    subs.add(_db
        .collection('chats')
        .where('participants', arrayContains: me)
        .limit(200)
        .snapshots()
        .listen((snap) {
      chats = snap;
      emit();
    }, onError: ctrl.addError));
    // Bounded; a completed booking old enough to fall outside these
    // windows keeps its (already long-closed) thread listed until
    // the room check — never the reverse (active chat hidden).
    subs.add(_db
        .collection('bookings')
        .where('customerId', isEqualTo: me)
        .limit(200)
        .snapshots()
        .listen(onBookings, onError: (_) {}));
    subs.add(_db
        .collection('bookings')
        .where('workerId', isEqualTo: me)
        .limit(200)
        .snapshots()
        .listen(onBookings, onError: (_) {}));
  }, onCancel: () async {
    for (final s in subs) {
      await s.cancel();
    }
  });
  return ctrl.stream;
}

class _InboxRow {
  _InboxRow({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.unread,
    required this.pinned,
    required this.muted,
    required this.archived,
    this.photoData,
    this.searchNames = const [],
  });
  final String id, title, subtitle;
  final DateTime time;
  final int unread;
  final bool pinned, muted, archived;
  final String? photoData;
  final List<String> searchNames;
}

/// SCR-074 Chat inbox: search, pin/mute/archive, unread badges (FR-CHAT-20).
class ChatInboxScreen extends StatefulWidget {
  const ChatInboxScreen({super.key, this.workerMode = false});

  /// True when mounted under `/worker/chats`: bottom navigation
  /// and back fallback stay inside the Worker section.
  final bool workerMode;
  @override
  State<ChatInboxScreen> createState() => _ChatInboxState();
}

class _ChatInboxState extends State<ChatInboxScreen> {
  bool _showArchived = false;
  int _retry = 0;
  String _query = '';

  List<_InboxRow> _sorted(List<_InboxRow> rows) {
    final q = _query.trim().toLowerCase();
    final filtered = rows
        .where((r) =>
            // Searching looks through archived chats too, otherwise a
            // person whose chat was archived can never be found by name.
            (_showArchived || !r.archived || q.isNotEmpty) &&
            chatSearchMatches(
                title: r.title,
                subtitle: r.subtitle,
                query: q,
                alsoNames: r.searchNames))
        .toList()
      ..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.time.compareTo(a.time);
      });
    return filtered;
  }

  Future<void> _rowActions(_InboxRow r) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading:
                  Icon(r.pinned ? Icons.push_pin : Icons.push_pin_outlined),
              title: Text(r.pinned ? 'Unpin chat' : 'Pin chat'),
              onTap: () {
                Navigator.pop(sheet);
                _toggleChatListField(r.id, 'pinnedBy');
              }),
          ListTile(
              leading: Icon(
                  r.muted ? Icons.volume_up : Icons.notifications_off_outlined),
              title: Text(r.muted ? 'Unmute' : 'Mute notifications'),
              onTap: () {
                Navigator.pop(sheet);
                _toggleChatListField(r.id, 'mutedBy');
              }),
          ListTile(
              leading: const Icon(Icons.archive_outlined),
              title: Text(r.archived ? 'Unarchive chat' : 'Archive chat'),
              onTap: () {
                Navigator.pop(sheet);
                _toggleChatListField(r.id, 'archivedBy');
              }),
        ]),
      ),
    );
  }

  Future<void> _toggleChatListField(String chatId, String field) async {
    final me = _uid;
    if (me == null) return;
    try {
      final ref = _db.collection('chats').doc(chatId);
      final snap = await ref.get();
      final list = ((snap.data()?[field] as List?) ?? const []).cast<dynamic>();
      await ref.update({
        field: list.contains(me)
            ? FieldValue.arrayRemove([me])
            : FieldValue.arrayUnion([me]),
      });
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  Widget _rowTile(_InboxRow r) => Card(
        child: ListTile(
          leading: PhotoAvatar(
              name: r.title,
              photoData: r.photoData,
              backgroundColor: AppColors.tint,
              foregroundColor: AppColors.primaryPressed),
          title: Row(children: [
            Flexible(
                child: Text(r.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700))),
            if (r.pinned)
              const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.push_pin, size: 14)),
            if (r.muted)
              const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.volume_off, size: 14)),
          ]),
          subtitle: Text(r.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: r.unread > 0
                  ? const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.text)
                  : null),
          trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formatChatTime(r.time, DateTime.now()),
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight:
                            r.unread > 0 ? FontWeight.w700 : FontWeight.normal,
                        color: r.unread > 0
                            ? AppColors.primary
                            : AppColors.textSecondary)),
                if (r.unread > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10)),
                    child: Text(chatBadgeLabel(r.unread),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
              ]),
          onTap: () => context.push('/chat/${r.id}'),
          onLongPress: () => _rowActions(r),
        ),
      );

  Widget _list(List<_InboxRow> rows) {
    if (rows.isEmpty) {
      final searching = _query.trim().isNotEmpty;
      return FriendlyEmpty(
        icon: Icons.chat_bubble_outline,
        title: searching
            ? 'No matching chats'
            : _showArchived
                ? 'No archived chats'
                : 'No chats yet',
        subtitle: searching
            ? 'Try a different search.'
            : 'Chat opens after a professional bids on your request or a booking is made. Your conversations will appear here.',
        actionLabel: searching ? null : 'View my requests',
        onAction: searching ? null : () => context.go('/requests'),
      );
    }
    return HunarPullToRefresh(
        onRefresh: () async {
          if (mounted) setState(() {});
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const SizedBox(height: 8),
            for (final r in rows)
              Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _rowTile(r)),
          ],
        ));
  }

  @override
  Widget build(BuildContext context) {
    final me = _uid;
    return Scaffold(
      appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Chats'),
          actions: [
            IconButton(
              icon: Icon(
                  _showArchived ? Icons.unarchive : Icons.archive_outlined),
              tooltip: _showArchived ? 'Hide archived' : 'Show archived',
              onPressed: () => setState(() => _showArchived = !_showArchived),
            ),
          ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Search chats',
              prefixIcon: Icon(Icons.search),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: !firebaseReady
              ? FriendlyEmpty(
                  icon: Icons.cloud_off_outlined,
                  title: 'Chats could not be loaded',
                  subtitle:
                      'The server is not available right now. Check your connection and try again.',
                  actionLabel: 'Retry',
                  onAction: () => setState(() => _retry++),
                )
              : me == null
                  ? FriendlyEmpty(
                      icon: Icons.chat_bubble_outline,
                      title: 'Sign in to view chats',
                      subtitle: 'Sign in to see your chats.',
                      actionLabel: 'Login',
                      onAction: () => context.go('/login'),
                    )
                  : StreamBuilder<
                      (
                        QuerySnapshot<Map<String, dynamic>>,
                        Map<String, String>
                      )>(
                      key: ValueKey(_retry),
                      // Chats + live booking statuses: a completed
                      // booking's thread leaves this list at once.
                      stream: _inboxStream(me),
                      builder: (context, snap) {
                        if (snap.hasError) {
                          logLoadError('chats', snap.error!);
                          return FriendlyEmpty(
                            icon: Icons.cloud_off_outlined,
                            title: 'Chats could not be loaded',
                            subtitle:
                                'Check your internet connection and try again.\n${describeLoadError(snap.error!)}',
                            actionLabel: 'Retry',
                            onAction: () => setState(() => _retry++),
                          );
                        }
                        if (!snap.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final (chatSnap, bookingStatuses) = snap.data!;
                        final rows = chatSnap.docs
                            // Completed/closed booking: thread is
                            // gone from the chat list for both sides.
                            .where((d) => chatVisibleForBooking(
                                d.data(), bookingStatuses))
                            .map((d) {
                          final m = d.data();
                          final names =
                              (m['participantNames'] as Map?) ?? const {};
                          final other =
                              ((m['participants'] as List?) ?? const [])
                                  .firstWhere((p) => p != me, orElse: () => '');
                          final storedName =
                              (names[other] as String?)?.trim() ?? '';
                          final fallbackName = [
                            m['workerName'],
                            m['customerName'],
                            m['name'],
                          ].whereType<String>().firstWhere(
                              (n) => n.trim().isNotEmpty,
                              orElse: () => '');
                          final title = storedName.isNotEmpty
                              ? storedName
                              : fallbackName.trim().isNotEmpty
                                  ? fallbackName.trim()
                                  : 'Chat';
                          final ts = m['lastMessageAt'] ?? m['updatedAt'];
                          final unread =
                              ((m['unreadCounts'] as Map?)?[me] as num?)
                                      ?.toInt() ??
                                  0;
                          bool has(String f) =>
                              ((m[f] as List?) ?? const []).contains(me);
                          final photos =
                              (m['participantPhotos'] as Map?) ?? const {};
                          return _InboxRow(
                            id: d.id,
                            title: title,
                            photoData: photos[other] as String?,
                            subtitle: m['lastMessage'] as String? ?? '',
                            time:
                                ts is Timestamp ? ts.toDate() : DateTime(2000),
                            unread: unread,
                            pinned: has('pinnedBy'),
                            muted: has('mutedBy'),
                            archived: has('archivedBy'),
                            searchNames: [
                              for (final v in names.values)
                                if (v is String) v,
                              if (m['workerName'] is String)
                                m['workerName'] as String,
                              if (m['customerName'] is String)
                                m['customerName'] as String,
                            ],
                          );
                        }).toList();
                        final capped = chatSnap.docs.length >= 200;
                        return Column(children: [
                          Expanded(child: _list(_sorted(rows))),
                          if (capped)
                            const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                  'Showing 200 chats. Older chats are '
                                  'not listed here.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: AppColors.textSecondary)),
                            ),
                        ]);
                      },
                    ),
        ),
      ]),
      bottomNavigationBar: widget.workerMode
          ? const WorkerNav(index: 3)
          : const CustomerNav(index: 3),
    );
  }
}

// ---------------------------------------------------------------- room

/// One rendered Firestore message.
class _Msg {
  _Msg({
    required this.id,
    required this.mine,
    required this.type,
    required this.text,
    required this.at,
    this.mediaUrl,
    this.mediaName,
    this.durationMs,
    this.lat,
    this.lng,
    this.locationLabel,
    this.replyToText,
    this.reactions = const {},
    this.starred = false,
    this.deletedForEveryone = false,
    this.tick = TickState.sent,
    this.raw,
  });
  final String id, type, text;
  final bool mine;
  final DateTime at;
  final String? mediaUrl, mediaName, locationLabel, replyToText;
  final int? durationMs;
  final double? lat, lng;
  final Map<String, String> reactions;
  final bool starred, deletedForEveryone;
  final TickState tick;
  final Map<String, dynamic>? raw;
}

class _QueuedMedia {
  _QueuedMedia(this.bytes, this.type, this.name, this.mime, {this.durationMs})
      // Stable per queued item (Stage 4): retries reuse it, so the
      // deterministic message id dedupes an ambiguous first send.
      : clientId = '${DateTime.now().microsecondsSinceEpoch}';
  final String clientId;
  final Uint8List bytes;
  final String type, name, mime;
  int get size => bytes.length;
  final int? durationMs;
  bool failed = false;
  String? error;
}

/// SCR-075 Chat room: text/emoji, media, voice, location, reply, react,
/// delete, ticks, typing, block/report (FR-CHAT-02..11, 14, 19).
class ChatRoomScreen extends StatefulWidget {
  const ChatRoomScreen({super.key, required this.chatId});
  final String chatId;
  @override
  State<ChatRoomScreen> createState() => _ChatRoomState();
}

class _ChatRoomState extends State<ChatRoomScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  AudioRecorder? _recorder;
  AudioPlayer? _player;
  AudioRecorder get _rec => _recorder ??= AudioRecorder();
  int _retry = 0;
  _Msg? _replyTo;
  String _otherName = 'Chat';
  String _otherUid = '';
  String? _otherPhoto;
  bool _otherPhotoTried = false;
  bool _blocked = false; // I blocked them
  bool _blockedByOther = false; // they blocked me
  bool _chatClosed = false; // booking completed/closed: chat ended
  String? _offerCheckKey;
  Future<bool>? _offerCheckFuture;

  /// Cached: is there still a live bid for this thread's request?
  /// (Same pair, new request after an old completed booking.)
  Future<bool> _offerStillActive(String requestId, String workerId) {
    final key = '${requestId}_$workerId';
    if (_offerCheckKey != key) {
      _offerCheckKey = key;
      _offerCheckFuture = _db
          .collection('offers')
          .doc(key)
          .get()
          .then((d) => const {'pending', 'countered', 'accepted'}
              .contains(d.data()?['status']))
          .catchError((_) => false);
    }
    return _offerCheckFuture!;
  }

  Widget _chatClosedEmpty() => FriendlyEmpty(
        icon: Icons.check_circle_outline,
        title: 'Service completed',
        subtitle: 'This service is completed, so chat for it is closed. '
            'For any issue, use the dispute option on the booking or '
            'contact support.',
        actionLabel: 'Back to chats',
        onAction: () => context.go('/chats'),
      );
  bool get _sendBlocked => _blocked || _blockedByOther || _chatClosed;
  String get _blockedMessage => _chatClosed
      ? 'This service is completed, so chat for it is closed.'
      : _blocked
          ? 'You have blocked this user. Unblock them to send a message.'
          : 'You cannot send messages in this chat.';
  bool _recording = false;
  DateTime? _recordStart;
  Timer? _recordTimer;
  int _recordSecs = 0;
  String _recordMime = 'audio/webm';
  String _recordExt = '.webm';
  String? _playingId;
  final List<_QueuedMedia> _uploads = [];
  Timer? _typingTimer;
  // Stable id for the current text draft (Stage 4): generated on
  // first send attempt, kept across a failed retry of the same
  // draft, cleared on success or when the draft text changes.
  String? _pendingTextClientId;
  String? _pendingTextDraft;
  bool _typingSent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (firebaseReady && _uid != null) _markReadAndDelivered();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    _recordTimer?.cancel();
    _typingTimer?.cancel();
    _recorder?.dispose();
    _player?.dispose();
    super.dispose();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  // ---- real backend helpers ----
  DocumentReference<Map<String, dynamic>> get _chatRef =>
      _db.collection('chats').doc(widget.chatId);

  Future<void> _markReadAndDelivered() async {
    final me = _uid;
    if (me == null) return;
    try {
      await _chatRef.update({'unreadCounts.$me': 0});
      final msgs = await _chatRef
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      final batch = _db.batch();
      var dirty = false;
      for (final d in msgs.docs) {
        final m = d.data();
        if (m['senderId'] == me) continue;
        final readBy = (m['readBy'] as List?) ?? const [];
        final deliveredTo = (m['deliveredTo'] as List?) ?? const [];
        if (!readBy.contains(me) || !deliveredTo.contains(me)) {
          batch.update(d.reference, {
            'readBy': FieldValue.arrayUnion([me]),
            'deliveredTo': FieldValue.arrayUnion([me]),
          });
          dirty = true;
        }
      }
      if (dirty) await batch.commit();
    } catch (e) {
      logLoadError('chat mark read', e);
    }
  }

  void _onTyping(String v) {
    if (_uid == null) return;
    if (!_typingSent && v.isNotEmpty) {
      _typingSent = true;
      _chatRef.update(
          {'typing.$_uid': FieldValue.serverTimestamp()}).catchError((_) {});
    }
    _typingTimer?.cancel();
    _typingTimer = Timer(const Duration(seconds: 3), () {
      _typingSent = false;
      _chatRef.update({'typing.$_uid': null}).catchError((_) {});
    });
  }

  Future<void> _sendReal(Map<String, dynamic> shape, String preview) async {
    final me = _uid!;
    final clientId = '${shape['clientId'] ?? ''}';
    final msgRef =
        _chatRef.collection('messages').doc(messageDocId(me, clientId));
    // Stage 4 duplicate prevention: message + unread increment in
    // one transaction keyed by the deterministic message id. If a
    // previous attempt actually committed but its response was
    // lost, the retry sees the existing document and does nothing
    // — no duplicate message, unread bump or notification.
    var alreadySent = false;
    var other = _otherUid;
    await _db.runTransaction((tx) async {
      final existing = await tx.get(msgRef);
      if (existing.exists) {
        alreadySent = true;
        return;
      }
      // Resolve the recipient inside the transaction when the chat
      // stream has not filled _otherUid yet, instead of silently
      // skipping the unread increment (badge stayed 0).
      if (other.isEmpty) {
        final doc = await tx.get(_chatRef);
        other = ((doc.data()?['participants'] as List?) ?? const [])
            .whereType<String>()
            .firstWhere((p) => p != me, orElse: () => '');
        if (other.isNotEmpty) _otherUid = other;
      }
      tx.set(msgRef, {
        ...shape,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.update(_chatRef, {
        'lastMessage': preview,
        'lastSenderId': me,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        if (other.isNotEmpty) 'unreadCounts.$other': FieldValue.increment(1),
      });
    });
    if (!alreadySent && other.isNotEmpty) {
      await sendNotification(
        userId: other,
        type: 'chat_message',
        title: 'New message',
        body: 'You have a new chat message.',
        chatId: _chatRef.id,
        // Deterministic per message: a retry overwrites the same
        // notification document instead of duplicating it.
        dedupeEvent: clientId,
      );
    }
  }

  Future<void> _sendText() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    if (_sendBlocked) {
      _snack(context, _blockedMessage);
      return;
    }
    if (_uid == null) {
      _snack(context, 'Sign in to send a message.');
      return;
    }
    _ctrl.clear();
    final reply = _replyTo;
    setState(() => _replyTo = null);
    // Same draft retried after a failure reuses its clientId.
    if (_pendingTextDraft != text) {
      _pendingTextDraft = text;
      _pendingTextClientId = '${DateTime.now().microsecondsSinceEpoch}';
    }
    try {
      await _sendReal(
        messageDocShape(
          senderId: _uid!,
          type: 'text',
          text: text,
          replyToId: reply?.id,
          replyToText: reply?.text,
          clientId: _pendingTextClientId!,
        ),
        text,
      );
      _pendingTextDraft = null;
      _pendingTextClientId = null;
      _scrollDown();
    } catch (e) {
      logLoadError('send message', e);
      if (mounted) {
        // Nothing was sent: restore the draft so the user can retry.
        _ctrl.text = text;
        _ctrl.selection =
            TextSelection.fromPosition(TextPosition(offset: text.length));
        setState(() => _replyTo = reply);
        _snack(context, chatErrorMessage(e));
      }
    }
  }

  // ---- media ----
  // Spark has no Firebase Storage for this project, so media is sent
  // as a small base64 data URI inside the Firestore message (see
  // chatMediaMaxBytes). Bytes are read directly from the picker /
  // recorder, which also works on web where file paths do not exist.
  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
          source: source, imageQuality: 60, maxWidth: 1280, maxHeight: 1280);
      if (picked == null) return;
      await _queueMedia(
          await picked.readAsBytes(), 'image', picked.name, 'image/jpeg');
    } catch (e) {
      if (mounted) _snack(context, 'Photo could not be opened. Try again.');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final picked = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (picked == null) return;
      await _queueMedia(
          await picked.readAsBytes(), 'video', picked.name, 'video/mp4');
    } catch (e) {
      if (mounted) _snack(context, 'Video could not be opened. Try again.');
    }
  }

  Future<void> _pickDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt', 'zip'],
        withData: true, // bytes on web too; path is null there
      );
      final file = result?.files.single;
      if (file == null) return;
      final bytes = file.bytes;
      if (bytes == null) {
        if (mounted) {
          _snack(context, 'This file could not be read. Try another file.');
        }
        return;
      }
      final ext = file.name.split('.').last.toLowerCase();
      final mime = switch (ext) {
        'pdf' => 'application/pdf',
        'doc' => 'application/msword',
        'docx' =>
          'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'xls' => 'application/vnd.ms-excel',
        'xlsx' =>
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'zip' => 'application/zip',
        _ => 'text/plain',
      };
      await _queueMedia(bytes, 'document', file.name, mime);
    } catch (e) {
      if (mounted) _snack(context, 'File could not be opened. Try again.');
    }
  }

  Future<void> _queueMedia(
      Uint8List bytes, String type, String name, String mime,
      {int? durationMs}) async {
    if (bytes.length > mediaLimitBytes(type)) {
      if (mounted) _snack(context, mediaTooLargeMessage(type));
      return;
    }
    if (_uid == null) {
      if (mounted) _snack(context, 'Sign in to send media.');
      return;
    }
    if (_sendBlocked) {
      if (mounted) _snack(context, _blockedMessage);
      return;
    }
    final q = _QueuedMedia(bytes, type, name, mime, durationMs: durationMs);
    setState(() => _uploads.add(q));
    await _upload(q);
  }

  Future<void> _upload(_QueuedMedia q) async {
    setState(() {
      q.failed = false;
      q.error = null;
    });
    try {
      final shape = messageDocShape(
        senderId: _uid!,
        type: q.type,
        mediaUrl: mediaDataUri(q.mime, q.bytes),
        mediaName: q.name,
        mediaSize: q.size,
        mediaMime: q.mime,
        durationMs: q.durationMs,
        clientId: q.clientId,
      );
      await _sendReal(shape, messagePreview(shape));
      if (mounted) setState(() => _uploads.remove(q));
      _scrollDown();
    } catch (e) {
      logLoadError('chat media send', e);
      if (mounted) {
        setState(() {
          q.failed = true;
          q.error = chatErrorMessage(e);
        });
      }
    }
  }

  // ---- voice notes ----
  Future<void> _toggleRecord() async {
    if (_recording) {
      String? path;
      try {
        path = await _rec.stop();
      } catch (e) {
        logLoadError('voice stop', e);
      }
      _recordTimer?.cancel();
      final elapsedMs = _recordStart == null
          ? _recordSecs * 1000
          : DateTime.now().difference(_recordStart!).inMilliseconds;
      setState(() {
        _recording = false;
        _recordSecs = 0;
      });
      if (path == null || path.isEmpty) {
        if (mounted) {
          _snack(context,
              'Voice note could not be recorded. Check microphone permission for this site and try again.');
        }
        return;
      }
      if (elapsedMs < 500) {
        if (mounted) {
          _snack(
              context, 'Voice note too short. Tap mic, speak, then tap stop.');
        }
        return;
      }
      try {
        // Mobile: file path. Web: blob URL. XFile reads both.
        final bytes = await XFile(path).readAsBytes();
        if (bytes.isEmpty) {
          if (mounted) {
            _snack(context,
                'Voice note was empty. Check microphone permission and try again.');
          }
          return;
        }
        await _queueMedia(
            bytes,
            'voice',
            'voice_${DateTime.now().millisecondsSinceEpoch}$_recordExt',
            _recordMime,
            durationMs: elapsedMs);
      } catch (e) {
        logLoadError('voice read', e);
        if (mounted) {
          _snack(context, 'Voice note could not be saved. Try again.');
        }
      }
      return;
    }
    if (_sendBlocked) {
      _snack(context, _blockedMessage);
      return;
    }
    // Some browsers throw on the permissions query itself; that must
    // not block recording - start() prompts via getUserMedia anyway.
    var permitted = true;
    try {
      permitted = await _rec.hasPermission();
    } catch (e) {
      logLoadError('voice permission query', e);
    }
    if (!permitted) {
      if (mounted) {
        _snack(context,
            'Microphone permission is needed for voice notes. Allow it in your browser/device settings.');
      }
      return;
    }
    // Web: Opus/WebM first, AAC fallback (Safari has no Opus). The web
    // recorder swallows start errors internally, so verify it is
    // actually recording before showing the recording UI. No forced
    // sample rate on web: device constraints can reject it.
    const attempts = kIsWeb
        ? [
            (AudioEncoder.opus, 'audio/webm', '.webm'),
            (AudioEncoder.aacLc, 'audio/mp4', '.m4a'),
          ]
        : [(AudioEncoder.aacLc, 'audio/mp4', '.m4a')];
    var started = false;
    Object? lastError;
    for (final (encoder, mime, ext) in attempts) {
      try {
        if (kIsWeb && !await _rec.isEncoderSupported(encoder)) continue;
        final path = kIsWeb
            ? ''
            : '${(await getTemporaryDirectory()).path}'
                '/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        await _rec.start(
            RecordConfig(
                encoder: encoder,
                bitRate: 32000,
                sampleRate: kIsWeb ? 48000 : 16000,
                numChannels: 1),
            path: path);
        if (await _rec.isRecording()) {
          _recordMime = mime;
          _recordExt = ext;
          started = true;
          break;
        }
      } catch (e) {
        lastError = e;
        logLoadError('voice start $encoder', e);
      }
    }
    if (!started) {
      if (lastError != null) logLoadError('voice start', lastError);
      if (mounted) {
        _snack(context,
            'Microphone could not start. Allow microphone for this site in browser settings, then try again.');
      }
      return;
    }
    setState(() {
      _recording = true;
      _recordStart = DateTime.now();
      _recordSecs = 0;
    });
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() =>
          _recordSecs = DateTime.now().difference(_recordStart!).inSeconds);
      if (_recordSecs >= 120) _toggleRecord(); // 2 min cap (size limit)
    });
  }

  Future<void> _playVoice(_Msg m) async {
    if (_playingId == m.id) {
      await _player?.pause();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    final bytes = bytesFromMediaDataUri(m.mediaUrl);
    final isUrl = m.mediaUrl != null && m.mediaUrl!.startsWith('http');
    if (bytes == null && !isUrl) {
      _snack(context, 'This voice note is unavailable.');
      return;
    }
    if (mounted) setState(() => _playingId = m.id);
    // Fresh player per play: reusing one player across
    // complete/pause/stop left it in a dead state on web, so the
    // second tap (replay) failed with "could not be played".
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await _player?.dispose();
        final player = AudioPlayer();
        _player = player;
        await player.setReleaseMode(ReleaseMode.stop);
        if (bytes != null) {
          await player.play(BytesSource(Uint8List.fromList(bytes),
              mimeType: voicePlaybackMime(
                  mediaMime: m.raw?['mediaMime'] as String?,
                  mediaUrl: m.mediaUrl)));
        } else {
          await player.play(UrlSource(m.mediaUrl!));
        }
        player.onPlayerComplete.first.then((_) {
          if (mounted && _playingId == m.id) {
            setState(() => _playingId = null);
          }
        });
        return;
      } catch (e) {
        logLoadError('play voice attempt $attempt', e);
        if (attempt == 1 && mounted) {
          _snack(context, 'Voice note could not be played. Try again.');
          setState(() => _playingId = null);
        }
      }
    }
  }

  Future<void> _openDocument(_Msg m) async {
    final bytes = bytesFromMediaDataUri(m.mediaUrl);
    if (bytes == null) {
      _snack(context, 'This file is unavailable.');
      return;
    }
    try {
      await saveExportFile(m.mediaName ?? 'document', bytes,
          (m.raw?['mediaMime'] as String?) ?? 'application/octet-stream');
    } catch (e) {
      if (mounted) _snack(context, 'File could not be saved on this device.');
    }
  }

  // ---- location ----
  Future<void> _shareLocation({bool live = false}) async {
    if (_uid == null) {
      _snack(context, 'Sign in to share your location.');
      return;
    }
    if (_sendBlocked) {
      _snack(context, _blockedMessage);
      return;
    }
    // Real pin only: the user's actual GPS position, never a canned point.
    double lat, lng;
    String label;
    try {
      final result = await fetchCurrentPosition();
      if (result.outcome != CurrentLocationOutcome.granted ||
          result.position == null) {
        final message = currentLocationMessage(result.outcome,
            manualFallback: 'Location is needed to share a pin.');
        if (mounted && message != null) _snack(context, message);
        return;
      }
      final pos = result.position!;
      lat = pos.latitude;
      lng = pos.longitude;
      label = live ? 'Live location' : 'My location';
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
      return;
    }
    try {
      final shape = messageDocShape(
        senderId: _uid!,
        type: live ? 'live_location' : 'location',
        lat: lat,
        lng: lng,
        locationLabel: label,
        clientId: '${DateTime.now().microsecondsSinceEpoch}',
      );
      await _sendReal(shape, messagePreview(shape));
      _scrollDown();
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  void _openMapCard(_Msg m) {
    if (m.lat == null || m.lng == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.62,
        child: Column(children: [
          ListTile(
            leading: const Icon(Icons.location_on, color: AppColors.primary),
            title: Text(m.locationLabel ?? 'Location'),
            subtitle: Text(m.type == 'live_location'
                ? 'Live location (booking tracking)'
                : 'Shared location pin'),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                  initialCenter: LatLng(m.lat!, m.lng!), initialZoom: 15),
              children: [
                TileLayer(
                  urlTemplate: freeMapTileUrlTemplate,
                  userAgentPackageName: freeMapUserAgentPackageName,
                  maxNativeZoom: freeMapMaxNativeZoom,
                ),
                MarkerLayer(markers: [
                  Marker(
                      point: LatLng(m.lat!, m.lng!),
                      width: 44,
                      height: 44,
                      child: const Icon(Icons.location_on,
                          color: AppColors.danger, size: 40)),
                ]),
                const RichAttributionWidget(
                    attributions: [TextSourceAttribution(freeMapAttribution)]),
              ],
            ),
          ),
        ]),
      ),
    );
  }

  // ---- calls (honest: media needs TURN + two devices) ----
  void _openCall({required bool video}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) =>
          _CallScreen(name: _otherName, video: video, photoData: _otherPhoto),
    ));
  }

  // ---- block / report ----
  Future<void> _toggleBlock() async {
    if (_uid == null) {
      _snack(context, 'Sign in to manage this chat.');
      return;
    }
    try {
      await _chatRef.update({
        'blockedBy': _blocked
            ? FieldValue.arrayRemove([_uid])
            : FieldValue.arrayUnion([_uid]),
      });
      setState(() => _blocked = !_blocked);
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  Future<void> _report() async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Report'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
              hintText: 'Enter a reason (spam, abuse, fraud…)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Send report')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (_uid == null) {
      _snack(context, 'Sign in to report this chat. Nothing was sent.');
      return;
    }
    try {
      await _db.collection('reports').add({
        'type': 'chat',
        'chatId': widget.chatId,
        'reportedUserId': _otherUid,
        'reporterId': _uid,
        'reason': reasonCtrl.text.trim(),
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      });
      // Flag the thread so it appears in the admin reported-chats
      // queue (rules allow participants to set `reported`).
      await _chatRef.update({'reported': true}).catchError((_) {});
      if (mounted) {
        _snack(context, 'Report sent. The admin team will review it.');
      }
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  // ---- message actions (FR-CHAT-19) ----
  Future<void> _messageActions(_Msg m) async {
    final now = DateTime.now();
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final e in ['❤️', '👍', '😂', '😮', '😢', '🙏'])
                  InkWell(
                    onTap: () {
                      Navigator.pop(sheet);
                      _react(m, e);
                    },
                    child: Text(e, style: const TextStyle(fontSize: 27)),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
              leading: const Icon(Icons.reply),
              title: const Text('Reply'),
              onTap: () {
                Navigator.pop(sheet);
                setState(() => _replyTo = m);
              }),
          if (m.type == 'text' && m.text.isNotEmpty)
            ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('Copy'),
                onTap: () {
                  Navigator.pop(sheet);
                  Clipboard.setData(ClipboardData(text: m.text));
                  _snack(context, 'Copied.');
                }),
          ListTile(
              leading: Icon(m.starred ? Icons.star : Icons.star_border),
              title: Text(m.starred ? 'Unstar' : 'Star'),
              onTap: () {
                Navigator.pop(sheet);
                _toggleStar(m);
              }),
          ListTile(
              leading: const Icon(Icons.forward),
              title: const Text('Forward'),
              onTap: () {
                Navigator.pop(sheet);
                _forward(m);
              }),
          if (m.mine && m.type == 'text' && canEditMessage(m.at, now))
            ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit (within 5 minutes)'),
                onTap: () {
                  Navigator.pop(sheet);
                  _editMessage(m);
                }),
          ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Delete for me'),
              onTap: () {
                Navigator.pop(sheet);
                _deleteForMe(m);
              }),
          if (m.mine && !m.deletedForEveryone)
            ListTile(
                leading: const Icon(Icons.delete_forever_outlined,
                    color: AppColors.danger),
                title: const Text('Delete for everyone'),
                onTap: () {
                  Navigator.pop(sheet);
                  _deleteForEveryone(m);
                }),
        ]),
      ),
    );
  }

  Future<void> _react(_Msg m, String emoji) async {
    try {
      final current = m.reactions[_uid];
      await _chatRef.collection('messages').doc(m.id).update({
        'reactions.$_uid': current == emoji ? FieldValue.delete() : emoji,
      });
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  Future<void> _toggleStar(_Msg m) async {
    try {
      await _chatRef.collection('messages').doc(m.id).update({
        'starredBy': m.starred
            ? FieldValue.arrayRemove([_uid])
            : FieldValue.arrayUnion([_uid]),
      });
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  Future<bool> _isLatestMessage(_Msg m) async {
    try {
      final snap = await _chatRef
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
      return snap.docs.isNotEmpty && snap.docs.first.id == m.id;
    } catch (_) {
      return false;
    }
  }

  Future<void> _deleteForMe(_Msg m) async {
    try {
      await _chatRef.collection('messages').doc(m.id).update({
        'deletedFor': FieldValue.arrayUnion([_uid]),
      });
      if (mounted) _snack(context, 'Deleted for you.');
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  Future<void> _deleteForEveryone(_Msg m) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete for everyone?'),
        content: const Text('This message will be deleted for both sides. '
            'This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete for everyone')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      final wasLatest = await _isLatestMessage(m);
      await _chatRef.collection('messages').doc(m.id).update({
        'deletedForEveryone': true,
        'text': '',
        'mediaUrl': '',
        'mediaPath': '',
        'mediaName': '',
      });
      // Preview only changes when the deleted message was the latest;
      // deleting an older message must not overwrite a newer preview.
      if (wasLatest) {
        await _chatRef.update(
            {'lastMessage': 'This message was deleted'}).catchError((_) {});
      }
      if (mounted) _snack(context, 'Deleted for everyone.');
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  Future<void> _editMessage(_Msg m) async {
    final ctrl = TextEditingController(text: m.text);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit message'),
        content: TextField(controller: ctrl, maxLines: 3),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true || ctrl.text.trim().isEmpty) return;
    try {
      await _chatRef.collection('messages').doc(m.id).update({
        'text': ctrl.text.trim(),
        'editedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  /// Forward into another of my real Firestore chats. The picker lists
  /// only chats I participate in; the forwarded copy is a new message
  /// in the target room (media reuses its uploaded URL).
  Future<void> _forward(_Msg m) async {
    final me = _uid;
    if (me == null) {
      _snack(context, 'Sign in to forward messages.');
      return;
    }
    List<QueryDocumentSnapshot<Map<String, dynamic>>> targets;
    try {
      final snap = await _db
          .collection('chats')
          .where('participants', arrayContains: me)
          .limit(50)
          .get();
      targets = snap.docs
          .where((d) =>
              d.id != widget.chatId &&
              ((d.data()['blockedBy'] as List?) ?? const []).isEmpty)
          .toList();
    } catch (e) {
      logLoadError('forward targets', e);
      if (mounted) _snack(context, chatErrorMessage(e));
      return;
    }
    if (!mounted) return;
    if (targets.isEmpty) {
      _snack(context, 'No other chats to forward to yet.');
      return;
    }
    String otherOf(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
        ((d.data()['participants'] as List?) ?? const [])
            .firstWhere((x) => x != me, orElse: () => '') as String;
    String nameOf(QueryDocumentSnapshot<Map<String, dynamic>> d) {
      final names = (d.data()['participantNames'] as Map?) ?? const {};
      final n = names[otherOf(d)] as String?;
      return (n == null || n.isEmpty) ? 'Chat' : n;
    }

    final picked =
        await showModalBottomSheet<QueryDocumentSnapshot<Map<String, dynamic>>>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const ListTile(title: Text('Forward to')),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final d in targets)
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(nameOf(d)),
                    onTap: () => Navigator.pop(sheet, d),
                  ),
              ],
            ),
          ),
        ]),
      ),
    );
    if (picked == null) return;
    try {
      final shape = messageDocShape(
        senderId: me,
        type: m.type,
        text: m.text,
        mediaUrl: m.mediaUrl,
        mediaName: m.mediaName,
        durationMs: m.durationMs,
        lat: m.lat,
        lng: m.lng,
        locationLabel: m.locationLabel,
        forwarded: true,
        clientId: '${DateTime.now().microsecondsSinceEpoch}',
      );
      // Atomic + deterministic id (Stage 4), same as _sendReal.
      final other = otherOf(picked);
      final fwdRef = picked.reference
          .collection('messages')
          .doc(messageDocId(me, '${shape['clientId']}'));
      var alreadySent = false;
      await _db.runTransaction((tx) async {
        if ((await tx.get(fwdRef)).exists) {
          alreadySent = true;
          return;
        }
        tx.set(fwdRef, {
          ...shape,
          'createdAt': FieldValue.serverTimestamp(),
        });
        tx.update(picked.reference, {
          'lastMessage': messagePreview(shape),
          'lastSenderId': me,
          'lastMessageAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          if (other.isNotEmpty) 'unreadCounts.$other': FieldValue.increment(1),
        });
      });
      if (!alreadySent && other.isNotEmpty) {
        await sendNotification(
          userId: other,
          type: 'chat_message',
          title: 'New message',
          body: 'You have a new chat message.',
          chatId: picked.id,
          dedupeEvent: '${shape['clientId']}',
        );
      }
      if (mounted) _snack(context, 'Message forwarded.');
    } catch (e) {
      logLoadError('forward message', e);
      if (mounted) _snack(context, chatErrorMessage(e));
    }
  }

  // ---- rendering ----
  Widget _ticks(_Msg m) {
    if (!m.mine) return const SizedBox.shrink();
    final (icon, color) = switch (m.tick) {
      TickState.queued => (Icons.schedule, Colors.white70),
      // One grey tick = sent (recipient offline); two grey ticks =
      // delivered (recipient online, not seen yet); two blue ticks
      // = seen/read inside the chat.
      TickState.sent => (Icons.done, Colors.white70),
      TickState.delivered => (Icons.done_all, Colors.white70),
      TickState.read => (Icons.done_all, const Color(0xFF38BDF8)),
    };
    return Icon(icon, size: 15, color: color);
  }

  Widget _chatImage(String url, {double? width, double? height, BoxFit? fit}) {
    final bytes = bytesFromMediaDataUri(url);
    const broken = SizedBox(
        width: 220, height: 120, child: Icon(Icons.broken_image, size: 40));
    if (bytes != null) {
      return Image.memory(Uint8List.fromList(bytes),
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => broken);
    }
    return Image.network(url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => broken);
  }

  Widget _bubbleContent(_Msg m) {
    if (m.deletedForEveryone) {
      return const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.block, size: 15),
        SizedBox(width: 5),
        Text('This message was deleted',
            style: TextStyle(fontStyle: FontStyle.italic)),
      ]);
    }
    switch (m.type) {
      case 'image':
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (m.mediaUrl != null)
            InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => Scaffold(
                        backgroundColor: Colors.black,
                        appBar: AppBar(
                            leading: const AppBackButton(fallback: '/chats'),
                            backgroundColor: Colors.black),
                        body: Center(
                            child: InteractiveViewer(
                                child: _chatImage(m.mediaUrl!))),
                      ))),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _chatImage(m.mediaUrl!,
                    width: 220, height: 160, fit: BoxFit.cover),
              ),
            )
          else
            const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.photo, size: 34),
              SizedBox(width: 8),
              Text('Photo unavailable'),
            ]),
          if (m.text.isNotEmpty) Text(m.text),
        ]);
      case 'video':
        return Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.play_circle_fill, size: 38),
          const SizedBox(width: 8),
          Flexible(child: Text(m.mediaName ?? 'Video')),
        ]);
      case 'document':
        return InkWell(
            onTap: () => _openDocument(m),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.description, size: 34),
              const SizedBox(width: 8),
              Flexible(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(m.mediaName ?? 'Document',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const Text('Tap to download',
                        style: TextStyle(fontSize: 11.5)),
                  ])),
            ]));
      case 'voice':
        return Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => _playVoice(m),
            icon: Icon(_playingId == m.id
                ? Icons.pause_circle_filled
                : Icons.play_circle_filled),
          ),
          // waveform-ish bars
          Row(children: [
            for (final h in [8.0, 14.0, 20.0, 12.0, 18.0, 9.0, 15.0, 11.0])
              Container(
                width: 3,
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 1.2),
                decoration: BoxDecoration(
                    color: m.mine ? Colors.white70 : AppColors.primary,
                    borderRadius: BorderRadius.circular(2)),
              ),
          ]),
          const SizedBox(width: 8),
          Text(formatDurationMs(m.durationMs ?? 0)),
        ]);
      case 'location':
      case 'live_location':
        return InkWell(
          onTap: () => _openMapCard(m),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 220,
              height: 110,
              decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.map, size: 44, color: AppColors.primary),
            ),
            const SizedBox(height: 5),
            Text(
                '${m.type == 'live_location' ? 'Live location' : 'Location'}: ${m.locationLabel ?? ''}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ]),
        );
      default:
        return Text(m.text,
            style: TextStyle(color: m.mine ? Colors.white : Colors.black87));
    }
  }

  Widget _bubble(_Msg m) {
    final fg = m.mine ? Colors.white : Colors.black87;
    return Align(
      alignment: m.mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _messageActions(m),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78),
          decoration: BoxDecoration(
            color: m.mine ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: m.mine ? null : Border.all(color: AppColors.border),
          ),
          child: DefaultTextStyle(
            style: TextStyle(color: fg, fontSize: 14.5),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (m.replyToText != null && m.replyToText!.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                      color: m.mine ? Colors.white24 : AppColors.surface,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(m.replyToText!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12.5,
                          color:
                              m.mine ? Colors.white : AppColors.textSecondary)),
                ),
                const SizedBox(height: 5),
              ],
              _bubbleContent(m),
              const SizedBox(height: 3),
              Row(mainAxisSize: MainAxisSize.min, children: [
                if (m.starred)
                  Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(Icons.star,
                          size: 12,
                          color:
                              m.mine ? Colors.amberAccent : AppColors.accent)),
                Text(formatChatTime(m.at, DateTime.now()),
                    style: TextStyle(
                        fontSize: 10.5,
                        color:
                            m.mine ? Colors.white70 : AppColors.textSecondary)),
                const SizedBox(width: 4),
                _ticks(m),
              ]),
              if (m.reactions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Wrap(spacing: 4, children: [
                    for (final e in m.reactions.values.toSet())
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                            color: m.mine ? Colors.white24 : AppColors.surface,
                            borderRadius: BorderRadius.circular(9)),
                        child: Text(e, style: const TextStyle(fontSize: 12)),
                      ),
                  ]),
                ),
            ]),
          ),
        ),
      ),
    );
  }

  /// WhatsApp-style centred date pill ("Today" / "Yesterday" /
  /// "12 Dec 2026") shown above the first message of each local
  /// calendar day, so users can find messages by date.
  Widget _dateSeparator(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 6),
      child: Center(
        child: Semantics(
          header: true,
          label: label,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.tint,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 3,
                    offset: Offset(0, 1)),
              ],
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _thread(List<_Msg> msgs) {
    if (msgs.isEmpty) {
      return const FriendlyEmpty(
        icon: Icons.chat_bubble_outline,
        title: 'Start the conversation',
        subtitle: 'Send a message to get started.',
      );
    }
    _scrollDown();
    // One "now" for the whole build so every separator agrees even
    // if the thread rebuilds across local midnight.
    final now = DateTime.now();
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.all(14),
      itemCount: msgs.length,
      itemBuilder: (_, i) {
        final m = msgs[i];
        final showDate = shouldShowChatDateSeparator(
          previousMessageAt: i == 0 ? null : msgs[i - 1].at,
          messageAt: m.at,
        );
        if (!showDate) return _bubble(m);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _dateSeparator(chatDateSeparatorLabel(m.at, now)),
            _bubble(m),
          ],
        );
      },
    );
  }

  Widget _realThread() {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      key: ValueKey('chat-$_retry'),
      stream: _chatRef.snapshots(),
      builder: (context, chatSnap) {
        if (chatSnap.hasError) {
          logLoadError('chat room', chatSnap.error!);
          return FriendlyEmpty(
            icon: Icons.cloud_off_outlined,
            title: 'Chat could not be loaded',
            subtitle: chatErrorMessage(chatSnap.error!),
            actionLabel: 'Retry',
            onAction: () => setState(() => _retry++),
          );
        }
        if (!chatSnap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!chatSnap.data!.exists) {
          return FriendlyEmpty(
            icon: Icons.chat_bubble_outline,
            title: 'Chat not found',
            subtitle:
                'This conversation no longer exists or is not available to your account.',
            actionLabel: 'Back to chats',
            onAction: () => context.go('/chats'),
          );
        }
        final cm = chatSnap.data?.data();
        if (cm != null) {
          final me = _uid;
          _otherUid = ((cm['participants'] as List?) ?? const [])
              .firstWhere((p) => p != me, orElse: () => '') as String;
          final names = (cm['participantNames'] as Map?) ?? const {};
          final n = names[_otherUid] as String?;
          if (n != null && n.isNotEmpty && n != _otherName) {
            _otherName = n;
            // Refresh the app-bar title once this frame completes.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() {});
            });
          }
          final photos = (cm['participantPhotos'] as Map?) ?? const {};
          final op = photos[_otherUid] as String?;
          if (op != null && op.isNotEmpty) _otherPhoto = op;
          // Refresh my own photo entry for the other side, and fall
          // back to the other side's public worker photo when the
          // chat document has none yet.
          final mine = LocalProfile.instance.photoData ?? '';
          if (me != null && photos[me] != mine) {
            _chatRef.update({'participantPhotos.$me': mine}).catchError((_) {});
          }
          if ((_otherPhoto == null || _otherPhoto!.isEmpty) &&
              !_otherPhotoTried &&
              _otherUid.isNotEmpty) {
            _otherPhotoTried = true;
            _db.collection('workers').doc(_otherUid).get().then((w) {
              final wp = w.data()?['photoData'] as String?;
              if (wp != null && wp.isNotEmpty && mounted) {
                setState(() => _otherPhoto = wp);
              }
            }).catchError((_) {});
          }
          final blockedBy = (cm['blockedBy'] as List?) ?? const [];
          _blocked = blockedBy.contains(me);
          _blockedByOther =
              _otherUid.isNotEmpty && blockedBy.contains(_otherUid);
          final typing = (cm['typing'] as Map?) ?? const {};
          final otherTyping = typing[_otherUid] is Timestamp &&
              DateTime.now()
                      .difference((typing[_otherUid] as Timestamp).toDate())
                      .inSeconds <
                  8;
          Widget thread() => Column(children: [
                if (otherTyping)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('typing…',
                        style: TextStyle(
                            color: AppColors.primary,
                            fontStyle: FontStyle.italic,
                            fontSize: 12.5)),
                  ),
                Expanded(child: _messagesStream()),
                _composer(),
              ]);
          final bookingId = cm['bookingId'] as String?;
          if (bookingId == null || bookingId.isEmpty) {
            _chatClosed = false;
            return thread();
          }
          // Live booking status: the moment the service completes,
          // this room closes for both sides (no composer, thread
          // leaves the inbox). A newer live bid between the same
          // pair keeps the thread open under that request.
          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            key: ValueKey('booking-$bookingId'),
            stream: _db.collection('bookings').doc(bookingId).snapshots(),
            builder: (context, bookingSnap) {
              final status = bookingSnap.data?.data()?['status'] as String?;
              if (!chatClosedForBookingStatus(status)) {
                _chatClosed = false;
                return thread();
              }
              final requestId = cm['requestId'] as String?;
              final workerId = cm['workerId'] as String?;
              // The winning offer stays 'accepted' after completion;
              // only a bid for a different (newer) request reopens.
              final bookingRequestId =
                  bookingSnap.data?.data()?['requestId'] as String?;
              if (requestId == null ||
                  requestId.isEmpty ||
                  requestId == bookingRequestId ||
                  workerId == null ||
                  workerId.isEmpty) {
                _chatClosed = true;
                return _chatClosedEmpty();
              }
              return FutureBuilder<bool>(
                future: _offerStillActive(requestId, workerId),
                builder: (context, offerSnap) {
                  if (offerSnap.data == true) {
                    _chatClosed = false;
                    return thread();
                  }
                  _chatClosed = true;
                  return _chatClosedEmpty();
                },
              );
            },
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _messagesStream() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey('messages-$_retry'),
      stream: _chatRef
          .collection('messages')
          .orderBy('createdAt')
          .limitToLast(300)
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          logLoadError('chat messages', snap.error!);
          return FriendlyEmpty(
            icon: Icons.cloud_off_outlined,
            title: 'Messages could not be loaded',
            subtitle: chatErrorMessage(snap.error!),
            actionLabel: 'Retry',
            onAction: () => setState(() => _retry++),
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final me = _uid;
        final msgs = snap.data!.docs
            .where((d) =>
                !(((d.data()['deletedFor'] as List?) ?? const []).contains(me)))
            .map((d) {
          final m = d.data();
          final ts = m['createdAt'];
          return _Msg(
            id: d.id,
            mine: m['senderId'] == me,
            type: m['type'] as String? ?? 'text',
            text: m['text'] as String? ?? '',
            at: ts is Timestamp ? ts.toDate() : DateTime.now(),
            mediaUrl: m['mediaUrl'] as String?,
            mediaName: m['mediaName'] as String?,
            durationMs: (m['durationMs'] as num?)?.toInt(),
            lat: (m['lat'] as num?)?.toDouble(),
            lng: (m['lng'] as num?)?.toDouble(),
            locationLabel: m['locationLabel'] as String?,
            replyToText: m['replyToText'] as String?,
            reactions: ((m['reactions'] as Map?) ?? const {})
                .map((k, v) => MapEntry('$k', '$v')),
            starred: ((m['starredBy'] as List?) ?? const []).contains(me),
            deletedForEveryone: m['deletedForEveryone'] == true,
            tick: tickStateFor(
              hasServerTimestamp: ts is Timestamp,
              deliveredTo: (m['deliveredTo'] as List?) ?? const [],
              readBy: (m['readBy'] as List?) ?? const [],
              otherUid: _otherUid,
            ),
            raw: m,
          );
        }).toList();
        // Mark newly arrived messages read while the room is open.
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _markReadAndDelivered());
        return _thread(msgs);
      },
    );
  }

  void _attachSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Wrap(children: [
          for (final (icon, label, action)
              in <(IconData, String, VoidCallback)>[
            (
              Icons.photo_library,
              'Gallery photo',
              () => _pickImage(ImageSource.gallery)
            ),
            (
              Icons.camera_alt,
              'Camera photo',
              () => _pickImage(ImageSource.camera)
            ),
            (Icons.videocam, 'Video', _pickVideo),
            (Icons.description, 'Document', _pickDocument),
            (Icons.location_on, 'Location pin', () => _shareLocation()),
            (
              Icons.my_location,
              'Live location',
              () => _shareLocation(live: true)
            ),
          ])
            SizedBox(
              width: MediaQuery.of(sheet).size.width / 3,
              child: InkWell(
                onTap: () {
                  Navigator.pop(sheet);
                  action();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Column(children: [
                    CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.tint,
                        child: Icon(icon, color: AppColors.primary)),
                    const SizedBox(height: 6),
                    Text(label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12.5)),
                  ]),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  void _emojiSheet() {
    const emojis = [
      '😀',
      '😂',
      '😊',
      '😍',
      '🥰',
      '😎',
      '🤔',
      '😴',
      '😢',
      '😭',
      '😮',
      '😡',
      '🙏',
      '👍',
      '👎',
      '👏',
      '🤝',
      '💪',
      '👌',
      '✌️',
      '❤️',
      '🔥',
      '🎉',
      '⭐',
      '✅',
      '❌',
      '⏰',
      '📍',
      '🛠️',
      '💡',
      '📞',
      '💰',
      '🏠',
      '🚗',
      '🍽️',
      '☕',
      '🌧️',
      '☀️',
      '🙂',
      '😉',
      '🤗',
      '😇',
      '🥳',
      '😅',
      '🙌',
      '👋',
      '💯',
      '📌',
    ];
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Expanded(
                  child: Text('Emoji',
                      style: TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15))),
              IconButton(
                icon: const Icon(Icons.backspace_outlined),
                tooltip: 'Delete',
                onPressed: () {
                  final sel = _ctrl.selection;
                  final text = _ctrl.text;
                  if (text.isEmpty) return;
                  if (sel.isValid && !sel.isCollapsed) {
                    _ctrl.text = text.replaceRange(sel.start, sel.end, '');
                    _ctrl.selection =
                        TextSelection.collapsed(offset: sel.start);
                  } else {
                    // Remove last grapheme (emoji may be multi-code-unit).
                    final chars = text.characters;
                    _ctrl.text = chars.skipLast(1).toString();
                    _ctrl.selection =
                        TextSelection.collapsed(offset: _ctrl.text.length);
                  }
                  setState(() {});
                },
              ),
              TextButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: const Text('Done')),
            ]),
            Flexible(
              child: GridView.count(
                crossAxisCount: 8,
                shrinkWrap: true,
                children: [
                  for (final e in emojis)
                    InkWell(
                      onTap: () {
                        // Insert at cursor; sheet stays open so several
                        // emojis can be added, then Done / send.
                        final sel = _ctrl.selection;
                        final (next, cursor) = insertEmojiAtCursor(
                            _ctrl.text,
                            sel.isValid ? sel.start : -1,
                            sel.isValid ? sel.end : -1,
                            e);
                        _ctrl.text = next;
                        _ctrl.selection =
                            TextSelection.collapsed(offset: cursor);
                        setState(() {});
                      },
                      child: Center(
                          child: Text(e, style: const TextStyle(fontSize: 27))),
                    ),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _composer() {
    return SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_uploads.isNotEmpty)
          for (final q in _uploads)
            ListTile(
              dense: true,
              leading: Icon(q.type == 'image'
                  ? Icons.photo
                  : q.type == 'voice'
                      ? Icons.mic
                      : Icons.description),
              title: Text(q.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: q.failed
                  ? Text(q.error ?? 'Upload failed',
                      style: const TextStyle(color: AppColors.danger))
                  : const LinearProgressIndicator(),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (q.failed)
                  IconButton(
                      icon: const Icon(Icons.refresh),
                      tooltip: 'Retry upload',
                      onPressed: () => _upload(q)),
                IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Cancel',
                    onPressed: () {
                      setState(() => _uploads.remove(q));
                    }),
              ]),
            ),
        if (_replyTo != null)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border)),
            child: Row(children: [
              const Icon(Icons.reply, size: 17, color: AppColors.primary),
              const SizedBox(width: 7),
              Expanded(
                  child: Text(
                      _replyTo!.text.isEmpty
                          ? messagePreview({'type': _replyTo!.type})
                          : _replyTo!.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis)),
              IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close, size: 17),
                  onPressed: () => setState(() => _replyTo = null)),
            ]),
          ),
        if (_blockedByOther && !_blocked)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: const Color(0xFFFDECEA),
                borderRadius: BorderRadius.circular(10)),
            child: const Row(children: [
              Expanded(child: Text('You cannot send messages in this chat.')),
            ]),
          ),
        if (_blocked)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 6, 12, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: const Color(0xFFFDECEA),
                borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Expanded(child: Text('You have blocked this user.')),
              TextButton(onPressed: _toggleBlock, child: const Text('Unblock')),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
          child: Row(children: [
            IconButton(
                icon: const Icon(Icons.emoji_emotions_outlined),
                tooltip: 'Emoji',
                onPressed: _emojiSheet),
            IconButton(
                icon: const Icon(Icons.attach_file),
                tooltip: 'Photo, video, document, location',
                onPressed: _attachSheet),
            Expanded(
              child: TextField(
                controller: _ctrl,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onChanged: (v) {
                  _onTyping(v);
                  setState(() {});
                },
                onSubmitted: (_) => _sendText(),
                decoration: InputDecoration(
                  hintText: _recording
                      ? 'Recording… ${_recordSecs}s'
                      : 'Type a message',
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 6),
            if (_ctrl.text.trim().isEmpty)
              FilledButton(
                onPressed: _toggleRecord,
                style: FilledButton.styleFrom(
                    backgroundColor:
                        _recording ? AppColors.danger : AppColors.primary,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(14)),
                child: Icon(_recording ? Icons.stop : Icons.mic, size: 19),
              )
            else
              FilledButton(
                onPressed: _sendText,
                style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(14)),
                child: const Icon(Icons.send, size: 19),
              ),
          ]),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _otherName;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: '/chats'),
        // WhatsApp-style tight header: DP circle sits right next to
        // the back arrow instead of after the default 56-wide leading
        // slot + 16 title spacing gap.
        leadingWidth: 44,
        titleSpacing: 0,
        title: Row(children: [
          PhotoAvatar(
              name: title,
              photoData: _otherPhoto,
              radius: 17,
              backgroundColor: AppColors.tint,
              foregroundColor: AppColors.primaryPressed),
          const SizedBox(width: 8),
          Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
        ]),
        actions: [
          IconButton(
              icon: const Icon(Icons.call_outlined),
              tooltip: 'Voice call',
              onPressed: () => _openCall(video: false)),
          IconButton(
              icon: const Icon(Icons.videocam_outlined),
              tooltip: 'Video call',
              onPressed: () => _openCall(video: true)),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'block') _toggleBlock();
              if (v == 'report') _report();
              if (v == 'media') {
                _snack(context,
                    'Shared media appears in this chat as photos and documents.');
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'media', child: Text('Shared media')),
              PopupMenuItem(
                  value: 'block', child: Text(_blocked ? 'Unblock' : 'Block')),
              const PopupMenuItem(value: 'report', child: Text('Report')),
            ],
          ),
        ],
      ),
      body: !firebaseReady
          ? FriendlyEmpty(
              icon: Icons.cloud_off_outlined,
              title: 'Chat could not be loaded',
              subtitle:
                  'The server is not available right now. Check your connection and try again.',
              actionLabel: 'Retry',
              onAction: () => setState(() => _retry++),
            )
          : _uid == null
              ? FriendlyEmpty(
                  icon: Icons.chat_bubble_outline,
                  title: 'Sign in to view this chat',
                  subtitle: 'Sign in to see your conversation.',
                  actionLabel: 'Login',
                  onAction: () => context.go('/login'),
                )
              : _realThread(),
    );
  }
}

/// Call screen. Honest state: WebRTC media needs a TURN server + two
/// devices (SRS FR-CHAT-16); until that is deployed this screen says so
/// plainly instead of faking a connected call.
class _CallScreen extends StatefulWidget {
  const _CallScreen({required this.name, required this.video, this.photoData});
  final String name;
  final bool video;
  final String? photoData;
  @override
  State<_CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<_CallScreen> {
  bool _muted = false;
  bool _speaker = false;
  bool _cameraOff = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF0B3D24),
        body: SafeArea(
          child: Column(children: [
            const Spacer(),
            PhotoAvatar(
                name: widget.name,
                photoData: widget.photoData,
                radius: 52,
                backgroundColor: AppColors.tint,
                foregroundColor: AppColors.primaryPressed),
            const SizedBox(height: 16),
            Text(widget.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Text(
                widget.video
                    ? 'Video calling setup (TURN server) is still pending, '
                        'so the call cannot connect. Please use chat '
                        'or a voice note for now.'
                    : 'Voice calling setup (TURN server) is still pending, '
                        'so the call cannot connect. Please use chat '
                        'or a voice note for now.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, height: 1.4),
              ),
            ),
            const Spacer(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _callBtn(_muted ? Icons.mic_off : Icons.mic, 'Mute',
                  () => setState(() => _muted = !_muted)),
              _callBtn(Icons.call_end, 'End', () => Navigator.pop(context),
                  danger: true),
              _callBtn(_speaker ? Icons.volume_up : Icons.volume_down,
                  'Speaker', () => setState(() => _speaker = !_speaker)),
              if (widget.video)
                _callBtn(_cameraOff ? Icons.videocam_off : Icons.videocam,
                    'Camera', () => setState(() => _cameraOff = !_cameraOff)),
            ]),
            const SizedBox(height: 34),
          ]),
        ),
      );

  Widget _callBtn(IconData icon, String label, VoidCallback onTap,
          {bool danger = false}) =>
      Column(children: [
        FilledButton(
          onPressed: onTap,
          style: FilledButton.styleFrom(
              backgroundColor: danger ? AppColors.danger : Colors.white24,
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(17)),
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 5),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ]);
}
