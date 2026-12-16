import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../features/chat/chat_models.dart';
import '../data/providers.dart' show firebaseReady;

/// Realtime unread-chat badge for the Chats nav icon (Customer and
/// Worker): total unread messages across all chats, 1, 2, 3 ... 9,
/// then 9+. Clears as chats are opened/read (unreadCounts reset).
///
/// Stateful on purpose: the nav destinations are const, so a
/// stateless badge that snapshots `currentUser` in build() can be
/// frozen with a null/stale uid (auth not restored yet, account
/// switch) and never rebuild. This widget follows auth changes
/// itself and resubscribes its chats stream after any error, so a
/// single stream failure cannot kill the badge for the session.
class ChatBadgeIcon extends StatefulWidget {
  const ChatBadgeIcon({
    super.key,
    this.icon = Icons.chat_bubble_outline,
    this.color,
  });

  final IconData icon;
  final Color? color;

  @override
  State<ChatBadgeIcon> createState() => _ChatBadgeIconState();
}

class _ChatBadgeIconState extends State<ChatBadgeIcon> {
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatsSub;
  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>
      _bookingSubs = [];
  Timer? _retry;
  String? _uid;
  int _count = 0;
  List<Map<String, dynamic>> _chats = const [];
  final Map<String, String> _bookingStatuses = {};

  void _recount(String uid) {
    if (!mounted || uid != _uid) return;
    // Completed bookings' threads are closed: their unread must
    // not keep the badge lit.
    final count = chatVisibleUnreadTotal(_chats, uid, _bookingStatuses);
    if (count != _count) setState(() => _count = count);
  }

  @override
  void initState() {
    super.initState();
    if (firebaseReady) {
      _authSub = FirebaseAuth.instance.authStateChanges().listen(_onAuth);
    }
  }

  @override
  void dispose() {
    _retry?.cancel();
    _authSub?.cancel();
    _chatsSub?.cancel();
    for (final s in _bookingSubs) {
      s.cancel();
    }
    super.dispose();
  }

  void _onAuth(User? user) {
    final next = user?.uid;
    if (next == _uid && _chatsSub != null) return;
    _uid = next;
    _retry?.cancel();
    _chatsSub?.cancel();
    _chatsSub = null;
    for (final s in _bookingSubs) {
      s.cancel();
    }
    _bookingSubs.clear();
    _chats = const [];
    _bookingStatuses.clear();
    if (mounted) setState(() => _count = 0);
    if (next != null) _subscribe(next);
  }

  void _subscribe(String uid) {
    _chatsSub?.cancel();
    for (final s in _bookingSubs) {
      s.cancel();
    }
    _bookingSubs.clear();
    for (final field in ['customerId', 'workerId']) {
      _bookingSubs.add(FirebaseFirestore.instance
          .collection('bookings')
          .where(field, isEqualTo: uid)
          .limit(200)
          .snapshots()
          .listen((snap) {
        for (final d in snap.docs) {
          final status = d.data()['status'];
          if (status is String) _bookingStatuses[d.id] = status;
        }
        _recount(uid);
      }, onError: (_) {}));
    }
    _chatsSub = FirebaseFirestore.instance
        .collection('chats')
        .where('participants', arrayContains: uid)
        .limit(200) // bounded (Stage 4); badge counts first 200 chats
        .snapshots()
        .listen(
      (snap) {
        if (!mounted || uid != _uid) return;
        _chats = snap.docs.map((d) => d.data()).toList();
        _recount(uid);
      },
      onError: (_) {
        // A terminated snapshots stream never recovers on its own;
        // resubscribe so the badge comes back without a restart.
        _chatsSub = null;
        _retry?.cancel();
        _retry = Timer(const Duration(seconds: 3), () {
          if (mounted && _uid == uid) _subscribe(uid);
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) => Badge(
        isLabelVisible: _count > 0,
        label: Text(chatBadgeLabel(_count)),
        child: Icon(widget.icon, color: widget.color),
      );
}
