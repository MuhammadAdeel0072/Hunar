import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/features/admin/admin_ops.dart';

/// Emulator-like logic model of the notifications create rule for an
/// announcement notification (firestore.rules match /notifications):
/// shape whitelist, sender binding, recipient exists+active, type
/// whitelist, read/createdAt, and the announcement typeBinding
/// (module, sentBy/title/body/segment bound to announcement doc).
bool announcementNotificationAllowed({
  required Map<String, dynamic> doc,
  required String authUid,
  required bool isSuperAdmin,
  required Map<String, dynamic>? recipient,
  required Map<String, dynamic>? announcement,
  required DateTime requestTime,
}) {
  const allowedKeys = {
    'userId', 'senderId', 'type', 'title', 'body', 'requestId',
    'bookingId', 'chatId', 'announcementId', 'read', 'createdAt',
  };
  const allowedTypes = {
    'new_request', 'new_offer', 'offer_countered', 'offer_accepted',
    'offer_declined', 'offer_withdrawn', 'booking_update',
    'announcement', 'chat_message', 'dispute_update', 'wallet_update',
    'support_update', 'verification_update', 'request_no_offers',
  };
  if (!doc.keys.every(allowedKeys.contains)) return false;
  if (doc['senderId'] != authUid) return false;
  if (doc['userId'] is! String || (doc['userId'] as String).isEmpty) {
    return false;
  }
  if (recipient == null) return false; // exists(users/{userId})
  if (['suspended', 'deleted'].contains(recipient['status'])) return false;
  if (doc['userId'] == authUid) return false;
  if (!allowedTypes.contains(doc['type'])) return false;
  final title = doc['title'], body = doc['body'];
  if (title is! String || title.isEmpty || title.length > 120) return false;
  if (body is! String || body.length > 1000) return false;
  if (doc['read'] != false) return false;
  if (doc['createdAt'] != requestTime) return false;
  // typeBindingOk announcement branch
  if (doc['type'] != 'announcement' || !isSuperAdmin) return false;
  if (announcement == null) return false;
  if (announcement['sentBy'] != authUid) return false;
  if (announcement['title'] != title || announcement['body'] != body) {
    return false;
  }
  final segment = announcement['segment'];
  final roles = (recipient['roles'] as List?) ?? const [];
  return segment == 'all' ||
      (segment == 'customers' && roles.contains('customer')) ||
      (segment == 'workers' && roles.contains('worker'));
}

/// Rules access calls (get/exists) one announcement notification
/// evaluation performs: exists(recipient) + accountActive get +
/// nAnn() get. Firestore allows 10 per single-doc request but only
/// 20 shared across a whole batch/transaction.
const announcementAccessCallsPerDoc = 3;
const batchAccessCallLimit = 20;

void main() {
  final now = DateTime(2026, 12, 17, 5, 10);
  Map<String, dynamic> payload(String userId) => notificationDocShape(
        userId: userId,
        senderId: 'admin1',
        type: 'announcement',
        title: 'IMP',
        body: 'Use system correct',
        announcementId: 'ann1',
        createdAt: now,
      );
  final announcement = {
    'segment': 'all',
    'segmentValue': null,
    'title': 'IMP',
    'body': 'Use system correct',
    'sentBy': 'admin1',
    'sentCount': 30,
    'createdAt': now,
  };

  test('single announcement notification passes the rules model', () {
    expect(
      announcementNotificationAllowed(
        doc: payload('u1'),
        authUid: 'admin1',
        isSuperAdmin: true,
        recipient: {'status': 'active', 'roles': ['customer']},
        announcement: announcement,
        requestTime: now,
      ),
      isTrue,
    );
    // Suspended recipient and segment mismatch still denied.
    expect(
      announcementNotificationAllowed(
        doc: payload('u2'),
        authUid: 'admin1',
        isSuperAdmin: true,
        recipient: {'status': 'suspended', 'roles': ['customer']},
        announcement: announcement,
        requestTime: now,
      ),
      isFalse,
    );
  });

  test('batch fan-out exceeds shared rules budget (root cause)', () {
    // 30 recipients in ONE batch: 30 x 3 access calls >> 20 limit,
    // so Firestore denies the entire batch with permission-denied
    // even though each doc passes alone (test above). Even 7
    // recipients (21 calls) already exceed it.
    expect(30 * announcementAccessCallsPerDoc,
        greaterThan(batchAccessCallLimit));
    expect(7 * announcementAccessCallsPerDoc,
        greaterThan(batchAccessCallLimit));
    // Individual writes: each request uses 3 of its own 10 calls.
    expect(announcementAccessCallsPerDoc, lessThanOrEqualTo(10));
  });

  test('fan-out groups bound concurrency, cover everyone once', () {
    final recipients = [for (var i = 0; i < 30; i++) 'u$i'];
    final groups = announcementFanoutGroups(recipients);
    expect(groups.length, 3);
    expect(groups.every((g) => g.length <= 10), isTrue);
    expect(groups.expand((g) => g).toList(), recipients);
    expect(announcementFanoutGroups(const []), isEmpty);
  });

  test('client writes individually, never a batch; rules whitelist fixed',
      () {
    final ops = File('lib/features/admin/admin_ops.dart').readAsStringSync();
    final screen = ops.substring(ops.indexOf('class AdminAnnouncementsScreen'));
    expect(screen.contains('db.batch()'), isFalse);
    expect(screen.contains('announcementFanoutGroups(recipients)'), isTrue);
    final core = File('lib/features/admin/admin_core.dart').readAsStringSync();
    final direct = core.substring(core.indexOf("case 'adminSendAnnouncement':"),
        core.indexOf("case 'adminDecideDispute':"));
    expect(direct.contains('db.batch()'), isFalse);

    final rules = File('firestore.rules').readAsStringSync();
    // Every client notification type must be in the rules type
    // whitelist (offer_declined/withdrawn were missing, so those
    // notifications were always denied despite typeBindingOk).
    for (final type in notificationTypes) {
      expect(rules.contains("'$type'"), isTrue, reason: type);
    }
    final createRule =
        rules.substring(rules.indexOf('match /notifications/{id}'));
    expect(createRule, contains("'offer_declined', 'offer_withdrawn',"));
  });
}
