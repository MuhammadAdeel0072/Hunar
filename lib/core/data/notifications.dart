import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'booking_logic.dart';
import 'journey_logic.dart';
import 'providers.dart' show firebaseReady;

/// In-app notifications without Cloud Functions (Spark plan): the
/// acting user's client writes the other party's notification
/// document directly; firestore.rules validates the shape and that
/// the sender is the signed-in user. Push (FCM) still needs
/// Functions/Blaze — until then this list is the live channel, and
/// every write here is best-effort so it never blocks the action
/// that caused it.
Future<void> sendNotification({
  required String userId,
  required String type,
  required String title,
  required String body,
  String? requestId,
  String? bookingId,
  String? chatId,
  String? dedupeEvent,
}) async {
  if (!firebaseReady) return;
  final me = FirebaseAuth.instance.currentUser?.uid;
  if (me == null || userId.isEmpty || userId == me) return;
  try {
    final col = FirebaseFirestore.instance.collection('notifications');
    // Deterministic id for subject events: a retry/double-tap of the
    // same booking/offer/chat event overwrites one document instead
    // of duplicating the notification.
    final subject = bookingId ?? requestId ?? chatId;
    final ref = subject == null
        ? col.doc()
        : col.doc(notificationDocId(
            userId: userId,
            type: type,
            subjectId: subject,
            event: dedupeEvent ?? ''));
    await ref.set(
          notificationDocShape(
            userId: userId,
            senderId: me,
            type: type,
            title: title,
            body: body,
            requestId: requestId,
            bookingId: bookingId,
            chatId: chatId,
            createdAt: FieldValue.serverTimestamp(),
          ),
          SetOptions(merge: true),
        );
  } catch (_) {
    // Best effort: the request/offer/booking itself already saved.
  }
}

/// Fan-out variant (new request to many workers, announcement).
Future<void> sendNotifications(
  Iterable<String> userIds, {
  required String type,
  required String title,
  required String body,
  String? requestId,
  String? bookingId,
  String? announcementId,
}) async {
  if (!firebaseReady) return;
  final me = FirebaseAuth.instance.currentUser?.uid;
  if (me == null) return;
  final targets = userIds.where((id) => id.isNotEmpty && id != me).toSet();
  if (targets.isEmpty) return;
  try {
    final db = FirebaseFirestore.instance;
    // Firestore batches cap at 500 writes; chunk well under it.
    final list = targets.toList();
    for (var i = 0; i < list.length; i += 400) {
      final batch = db.batch();
      for (final userId in list.skip(i).take(400)) {
        batch.set(
          db.collection('notifications').doc(),
          notificationDocShape(
            userId: userId,
            senderId: me,
            type: type,
            title: title,
            body: body,
            requestId: requestId,
            bookingId: bookingId,
            announcementId: announcementId,
            createdAt: FieldValue.serverTimestamp(),
          ),
        );
      }
      await batch.commit();
    }
  } catch (_) {
    // Best effort, as above.
  }
}
