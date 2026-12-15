import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../features/chat/chat_models.dart';
import '../data/providers.dart' show firebaseReady;

/// App-wide presence + delivered receipts (Spark-compatible).
///
/// While signed in and the app is in the foreground this host:
///  * heartbeats `presence/{uid}` ({online, lastSeen, updatedAt})
///    every 30s, and writes online:false on background/sign-out.
///    Presence writes fail silently until the presence rules are
///    published; nothing else depends on them.
///  * marks incoming chat messages delivered (`deliveredTo` union)
///    as soon as they arrive while the app is open ANYWHERE — so the
///    sender sees two grey ticks when the recipient is online, one
///    tick while offline, and two blue ticks only after the chat
///    room itself is opened (readBy, handled in the chat screen).
///    Delivered marking uses fields the published rules already
///    whitelist, so it works before any rules publish.
class PresenceHost extends StatefulWidget {
  const PresenceHost({super.key, required this.child});
  final Widget child;

  @override
  State<PresenceHost> createState() => _PresenceHostState();
}

class _PresenceHostState extends State<PresenceHost>
    with WidgetsBindingObserver {
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatsSub;
  Timer? _heartbeat;
  String? _uid;

  /// chatId -> signature of the last delivered-marking pass, so the
  /// chats stream re-emitting (e.g. our own writes) does not loop.
  final _marked = <String, String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (firebaseReady) {
      _authSub = FirebaseAuth.instance.authStateChanges().listen(_onAuth);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartbeat?.cancel();
    _authSub?.cancel();
    _chatsSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _writePresence(online: true);
      _startHeartbeat();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      _heartbeat?.cancel();
      _writePresence(online: false);
    }
  }

  void _onAuth(User? user) {
    final next = user?.uid;
    if (next == _uid) return;
    if (_uid != null && next == null) _writePresence(online: false);
    _uid = next;
    _marked.clear();
    _chatsSub?.cancel();
    _heartbeat?.cancel();
    if (next == null) return;
    _writePresence(online: true);
    _startHeartbeat();
    _chatsSub = FirebaseFirestore.instance
        .collection('chats')
        .where('participants', arrayContains: next)
        .snapshots()
        .listen(_onChats, onError: (_) {});
  }

  void _startHeartbeat() {
    _heartbeat?.cancel();
    _heartbeat =
        Timer.periodic(presenceHeartbeat, (_) => _writePresence(online: true));
  }

  Future<void> _writePresence({required bool online}) async {
    final uid = _uid;
    if (uid == null || !firebaseReady) return;
    try {
      await FirebaseFirestore.instance.collection('presence').doc(uid).set({
        'online': online,
        'lastSeen': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Presence rules not published yet: delivered receipts below
      // still work under the published chat rules.
    }
  }

  void _onChats(QuerySnapshot<Map<String, dynamic>> snap) {
    final me = _uid;
    if (me == null) return;
    for (final doc in snap.docs) {
      final data = doc.data();
      if (chatUnreadFor(data, me) <= 0) continue;
      final at = data['lastMessageAt'];
      final signature =
          '${chatUnreadFor(data, me)}|${at is Timestamp ? at.millisecondsSinceEpoch : at}';
      if (_marked[doc.id] == signature) continue;
      _marked[doc.id] = signature;
      unawaited(_markDelivered(doc.reference, me));
    }
  }

  Future<void> _markDelivered(
      DocumentReference<Map<String, dynamic>> chatRef, String me) async {
    try {
      final msgs = await chatRef
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();
      final batch = FirebaseFirestore.instance.batch();
      var dirty = false;
      for (final d in msgs.docs) {
        final m = d.data();
        if (shouldMarkDelivered(
          senderId: m['senderId'] as String?,
          me: me,
          deliveredTo: (m['deliveredTo'] as List?) ?? const [],
        )) {
          // Delivered only — never readBy here, so ticks stay grey
          // until the recipient actually opens the chat.
          batch.update(d.reference, {
            'deliveredTo': FieldValue.arrayUnion([me]),
          });
          dirty = true;
        }
      }
      if (dirty) await batch.commit();
    } catch (_) {
      // Best effort; opening the chat marks delivered+read anyway.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
