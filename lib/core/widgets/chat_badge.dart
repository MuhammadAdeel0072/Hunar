import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../features/chat/chat_models.dart';
import '../data/providers.dart' show firebaseReady;

/// Realtime unread-chat badge for the Chats nav icon (Customer and
/// Worker): total unread messages across all chats, 1, 2, 3 ... 9,
/// then 9+. Clears as chats are opened/read (unreadCounts reset).
class ChatBadgeIcon extends StatelessWidget {
  const ChatBadgeIcon({
    super.key,
    this.icon = Icons.chat_bubble_outline,
    this.color,
  });

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final uid = firebaseReady ? FirebaseAuth.instance.currentUser?.uid : null;
    if (uid == null) return Icon(icon, color: color);
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .where('participants', arrayContains: uid)
          .snapshots(),
      builder: (_, snap) {
        final count = snap.hasData
            ? chatUnreadTotal(snap.data!.docs.map((d) => d.data()), uid)
            : 0;
        return Badge(
          isLabelVisible: count > 0,
          label: Text(chatBadgeLabel(count)),
          child: Icon(icon, color: color),
        );
      },
    );
  }
}
