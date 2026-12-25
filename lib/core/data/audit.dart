import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../app_config.dart';

typedef Json = Map<String, dynamic>;
typedef SetDocument = void Function(DocumentReference<Json> ref, Json data);

/// The audit entry of one administrator change (FR-ADM-036). Pure, so its
/// shape can be tested against firestore.rules.
Json auditEntry({
  required String action,
  required String target,
  required String? actorId,
  String? actorEmail,
  String? reason,
  Json details = const {},
}) =>
    {
      ...details,
      'action': action,
      'target': target,
      'actorId': actorId,
      if (actorEmail != null) 'actorEmail': actorEmail,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      'appVersion': AppConfig.appVersion,
      'createdAt': FieldValue.serverTimestamp(),
    };

/// Adds that entry with [set], part of the batch or transaction that
/// changes [target], and returns its ID. The changed document must store
/// the ID as `lastAudit`: the rules refuse one without the other.
String addAudit(
  SetDocument set, {
  required DocumentReference<Json> target,
  required String action,
  String? reason,
  Json details = const {},
}) {
  final user = FirebaseAuth.instance.currentUser;
  final entry = target.firestore.collection('auditLog').doc();
  set(
      entry,
      auditEntry(
          action: action,
          target: target.path,
          actorId: user?.uid,
          actorEmail: user?.email,
          reason: reason,
          details: details));
  return entry.id;
}

/// One administrator change of one document, with its audit entry. It
/// merges into the document; with [update] a map field is replaced whole.
Future<void> auditedWrite(
  DocumentReference<Json> target,
  Json change, {
  required String action,
  String? reason,
  Json details = const {},
  bool update = false,
}) {
  final batch = target.firestore.batch();
  addAuditedWrite(batch, target, change,
      action: action, reason: reason, details: details, update: update);
  return batch.commit();
}

/// The same, as part of [batch].
void addAuditedWrite(
  WriteBatch batch,
  DocumentReference<Json> target,
  Json change, {
  required String action,
  String? reason,
  Json details = const {},
  bool update = false,
}) {
  final id = addAudit((ref, data) => batch.set(ref, data),
      target: target, action: action, reason: reason, details: details);
  final data = {...change, 'lastAudit': id};
  update
      ? batch.update(target, data)
      : batch.set(target, data, SetOptions(merge: true));
}
