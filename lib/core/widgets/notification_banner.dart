import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/notification_logic.dart';
import '../data/providers.dart' show firebaseReady;
import '../theme/app_colors.dart';

/// Top in-app banner for a newly arriving offer/counter-offer
/// notification while the app is open. One tap goes straight to
/// that offer page (deep link); auto-dismisses after 6 seconds.
/// Notifications already present at app start never banner.
class NotificationBannerHost extends StatefulWidget {
  const NotificationBannerHost(
      {super.key, required this.child, required this.onOpen});

  final Widget child;

  /// Called once with the deep-link route when the banner is tapped.
  final void Function(String route, Map<String, dynamic>? extra) onOpen;

  @override
  State<NotificationBannerHost> createState() => _NotificationBannerHostState();
}

class _NotificationBannerHostState extends State<NotificationBannerHost> {
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _notifSub;

  /// docId -> createdAt signature last bannered/seen. Deterministic
  /// notification ids are reused on re-events (merge overwrite), so
  /// the same id with a newer createdAt must banner again.
  final _seen = <String, String>{};
  String? _uid;
  Timer? _retry;
  bool _baselineDone = false;
  Map<String, dynamic>? _banner;
  String? _bannerDocId;
  Timer? _dismiss;

  @override
  void initState() {
    super.initState();
    if (!firebaseReady) return;
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_watch);
  }

  void _watch(User? user) {
    // authStateChanges can re-emit the same user (token refresh);
    // resetting baseline then would swallow a booking notification
    // arriving right after. Only a real account change resets.
    if (user?.uid == _uid && _notifSub != null) return;
    _uid = user?.uid;
    _notifSub?.cancel();
    _notifSub = null;
    _retry?.cancel();
    _seen.clear();
    _baselineDone = false;
    if (user == null) return;
    _subscribe(user.uid);
  }

  void _subscribe(String uid) {
    _notifSub?.cancel();
    _notifSub = FirebaseFirestore.instance
        .collection('notifications')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .limit(5)
        .snapshots()
        .listen((snap) {
      for (final doc in snap.docs) {
        final n = doc.data();
        final created = n['createdAt'];
        final signature =
            '${created is Timestamp ? created.millisecondsSinceEpoch : created}';
        final show = shouldShowNotificationBanner(
          isInitialSnapshot: !_baselineDone,
          alreadySeen: _seen[doc.id] == signature,
          notification: n,
        );
        _seen[doc.id] = signature;
        if (show && mounted) {
          _dismiss?.cancel();
          setState(() {
            _banner = n;
            _bannerDocId = doc.id;
          });
          _dismiss = Timer(const Duration(seconds: 8), () {
            if (mounted) setState(() => _banner = null);
          });
        }
      }
      _baselineDone = true;
    }, onError: (_) {
      // A terminated stream never recovers alone: resubscribe so a
      // single error cannot silence booking banners for the session.
      _notifSub = null;
      _retry?.cancel();
      _retry = Timer(const Duration(seconds: 3), () {
        if (mounted && _uid == uid) _subscribe(uid);
      });
    });
  }

  Future<void> _tap() async {
    final n = _banner;
    final id = _bannerDocId;
    if (n == null) return;
    _dismiss?.cancel();
    setState(() => _banner = null);
    // Navigate first (single tap, no waiting on the read-marking),
    // then mark read best-effort.
    widget.onOpen(
        notificationDeepLink(n),
        notificationOpensDetail(n)
            ? {
                'title': n['title'],
                'body': n['body'],
                'type': n['type'],
                'createdAtMillis': n['createdAt'] is Timestamp
                    ? (n['createdAt'] as Timestamp).millisecondsSinceEpoch
                    : null,
              }
            : null);
    if (id != null) {
      try {
        await FirebaseFirestore.instance
            .collection('notifications')
            .doc(id)
            .update({'read': true, 'readAt': FieldValue.serverTimestamp()});
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _notifSub?.cancel();
    _retry?.cancel();
    _dismiss?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _banner;
    return Stack(
      children: [
        widget.child,
        if (n != null)
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 12,
            right: 12,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(14),
              color: AppColors.primary,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _tap,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.notifications_active_outlined,
                          color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(n['title'] as String? ?? 'New offer update',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                            if ('${n['body'] ?? ''}'.isNotEmpty)
                              Text('${n['body']}',
                                  style: const TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                      const Text('View',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
