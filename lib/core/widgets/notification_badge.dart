import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/notification_logic.dart';
import '../data/providers.dart' show firebaseReady;

/// Realtime unread-notification badge: 1, 2, 3 ... 9, then 9+.
/// Streams only 10 docs — enough to know the count passed 9.
class NotificationBadgeIcon extends StatelessWidget {
  const NotificationBadgeIcon({
    super.key,
    this.icon = Icons.notifications_outlined,
    this.color,
    this.size,
  });

  final IconData icon;
  final Color? color;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final uid =
        firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;
    if (uid == null) return Icon(icon, color: color, size: size);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: uid)
          .where('read', isEqualTo: false)
          .limit(10)
          .snapshots(),
      builder: (_, snap) {
        final count = snap.hasData ? snap.data!.docs.length : 0;
        return Badge(
          isLabelVisible: count > 0,
          label: Text(notificationBadgeLabel(count)),
          child: Icon(icon, color: color, size: size),
        );
      },
    );
  }
}

/// Small red count pill for list rows / buttons (hidden at zero).
class NotificationCountPill extends StatelessWidget {
  const NotificationCountPill({super.key});

  @override
  Widget build(BuildContext context) {
    final uid =
        firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;
    if (uid == null) return const SizedBox.shrink();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('notifications')
          .where('userId', isEqualTo: uid)
          .where('read', isEqualTo: false)
          .limit(10)
          .snapshots(),
      builder: (_, snap) {
        final count = snap.hasData ? snap.data!.docs.length : 0;
        if (count == 0) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.error,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            notificationBadgeLabel(count),
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700),
          ),
        );
      },
    );
  }
}
