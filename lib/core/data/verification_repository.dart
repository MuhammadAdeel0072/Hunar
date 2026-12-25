import 'package:cloud_firestore/cloud_firestore.dart';

import 'audit.dart';
import 'trade_approval.dart';
import 'transactions.dart';

/// A decision that cannot be saved, in words for the person who made it.
class VerificationException implements Exception {
  VerificationException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Identity and trade approval (FR-PRO-004 to 010, FR-ADM-004 to 007).
/// Professionals apply; only staff decide, and never on their own case.
class VerificationRepository {
  VerificationRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  CollectionReference<Json> get _applications =>
      _db.collection('tradeApplications');
  DocumentReference<Json> _worker(String uid) =>
      _db.collection('workers').doc(uid);
  DocumentReference<Json> identityRef(String uid) =>
      _worker(uid).collection('private').doc('identity');

  // ------------------------------------------------------- professional

  Stream<List<Json>> applicationsOf(String uid) =>
      _applications.where('workerId', isEqualTo: uid).snapshots().map((s) => [
            for (final d in s.docs) {...d.data(), 'id': d.id}
          ]);

  Stream<Json?> identityOf(String uid) =>
      identityRef(uid).snapshots().map((d) => d.data());

  /// The category document of a trade name.
  Future<({String id, Json data})?> categoryOf(String trade) async {
    final found = await _db
        .collection('categories')
        .where('name', isEqualTo: trade)
        .limit(1)
        .get();
    if (found.docs.isEmpty) return null;
    return (id: found.docs.first.id, data: found.docs.first.data());
  }

  /// Sends, corrects or sends again the application for one trade. Other
  /// trades keep working, and earlier decisions stay in its history.
  Future<void> apply(
      {required String uid,
      required String trade,
      required Map<String, String> evidence}) async {
    final clean = cleanEvidence(evidence);
    final problem = evidenceError(clean);
    if (problem != null) throw VerificationException(problem);
    final category = await categoryOf(trade);
    if (category == null) {
      throw VerificationException('$trade is no longer offered.');
    }
    final id = tradeApplicationId(uid, category.id);
    final mine = await _applications.where('workerId', isEqualTo: uid).get();
    final current = mine.docs.where((d) => d.id == id).firstOrNull?.data();
    final ref = _applications.doc(id);
    if (current == null) {
      return ref.set({
        'workerId': uid,
        'categoryId': category.id,
        'trade': trade,
        'status': 'submitted',
        'evidence': clean,
        'submittedAt': FieldValue.serverTimestamp(),
      });
    }
    if (!canApply('${current['status']}')) {
      throw VerificationException(
          'This trade is ${tradeStatusLabels[current['status']]?.toLowerCase()}. '
          'Contact support to change it.');
    }
    return ref.update({
      'status': 'submitted',
      'evidence': clean,
      // A correction keeps its place in the queue.
      if (current['status'] != 'submitted')
        'submittedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> withdraw(String applicationId) =>
      _applications.doc(applicationId).update({'status': 'withdrawn'});

  // -------------------------------------------------------------- staff

  /// Records an identity check done in person: result, date and person
  /// only. A failed check returns a waiting profile with the reason.
  Future<void> recordIdentity({
    required String workerId,
    required String actorId,
    required bool passed,
    required DateTime checkedOn,
    String reason = '',
  }) {
    if (workerId == actorId) {
      throw VerificationException('You cannot decide your own identity check.');
    }
    if (!passed && reason.trim().isEmpty) {
      throw VerificationException('A reason is required.');
    }
    return _db.runTransactionChecked((tx) async {
      final ref = identityRef(workerId);
      final before = (await tx.get(ref)).data();
      final worker = (await tx.get(_worker(workerId))).data();
      if (worker == null) {
        throw VerificationException('Professional not found.');
      }
      final decision = passed ? 'passed' : 'failed';
      final on = Timestamp.fromDate(checkedOn);
      final audit = addAudit((r, d) => tx.set(r, d),
          target: ref,
          action: 'identity_$decision',
          reason: reason,
          details: {'workerId': workerId});
      tx.set(ref, {
        'decision': decision,
        'method': 'in_person',
        'checkedOn': on,
        'reason': reason.trim(),
        'decidedBy': actorId,
        'decidedAt': FieldValue.serverTimestamp(),
        'lastAudit': audit,
        'history': decisionHistory(before),
      });
      final waiting =
          const ['under_review', 'pending'].contains(worker['status']);
      tx.update(_worker(workerId), {
        'identityCheck': passed
            ? {'method': 'in_person', 'checkedOn': on}
            : FieldValue.delete(),
        if (!passed && waiting) ...{
          'status': 'rejected',
          'rejectReason': reason.trim(),
        },
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Approves, rejects or suspends one trade. Returns the application.
  Future<Json> decideTrade({
    required String applicationId,
    required String actorId,
    required String status,
    List<String> checks = const [],
    String exception = '',
    String reason = '',
    String assessor = '',
    DateTime? checkedOn,
    DateTime? validUntil,
  }) =>
      _db.runTransactionChecked((tx) async {
        final ref = _applications.doc(applicationId);
        final a = (await tx.get(ref)).data();
        if (a == null) throw VerificationException('Application not found.');
        final workerId = '${a['workerId']}';
        final trade = '${a['trade']}';
        if (workerId == actorId) {
          throw VerificationException('You cannot decide your own trade.');
        }
        final from = switch (status) {
          'approved' => const ['submitted', 'approved', 'suspended'],
          'rejected' => const ['submitted'],
          _ => const ['approved'],
        };
        if (!from.contains(a['status'])) {
          throw VerificationException(
              'This application is ${tradeStatusLabels[a['status']]?.toLowerCase()}. '
              'Refresh and try again.');
        }
        final category = (await tx
                .get(_db.collection('categories').doc('${a['categoryId']}')))
            .data();
        final problem = tradeDecisionError(
            status: status,
            riskLevel: riskLevelOf(category),
            checks: checks,
            exception: exception,
            reason: reason,
            assessor: assessor);
        if (problem != null) throw VerificationException(problem);
        final worker = (await tx.get(_worker(workerId))).data();
        if (worker == null) {
          throw VerificationException('Professional not found.');
        }
        final approving = status == 'approved';
        if (approving) {
          final identity = (await tx.get(identityRef(workerId))).data();
          if (identity?['decision'] != 'passed') {
            throw VerificationException(
                'Record a passed identity check first.');
          }
          if (worker['status'] != 'approved') {
            throw VerificationException('Approve the profile first.');
          }
        }
        final on = Timestamp.fromDate(checkedOn ?? DateTime.now());
        final until =
            validUntil == null ? null : Timestamp.fromDate(validUntil);
        final audit = addAudit((r, d) => tx.set(r, d),
            target: ref,
            action: 'trade_$status',
            reason: approving ? exception : reason,
            details: {'workerId': workerId, 'trade': trade});
        final decision = {
          'status': status,
          'decision': status,
          'checks': checks,
          'exception': exception.trim(),
          'reason': reason.trim(),
          'assessor': assessor.trim(),
          'checkedOn': on,
          'validUntil': until ?? FieldValue.delete(),
          'decidedBy': actorId,
          'decidedAt': FieldValue.serverTimestamp(),
          'lastAudit': audit,
          'history': decisionHistory(a),
        };
        tx.update(ref, decision);
        final held = tradesHeld(worker).contains(trade);
        if (approving || held) {
          final next = tradesAfterDecision(
              worker,
              trade,
              approving
                  ? {
                      'checks': checks,
                      'checkedOn': on,
                      if (until != null) 'validUntil': until,
                    }
                  : null);
          tx.update(_worker(workerId), {
            'approvedTrades': next.trades,
            'tradeChecks': next.checks,
            'lastTradeApplication': applicationId,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        return a;
      });

  /// Hides or restores a review and takes its rating out of the average,
  /// or puts it back, in the same write (FR-ADM-029, FR-SYS-038).
  Future<void> moderateReview(
      {required String reviewId,
      required String actorId,
      required bool hidden,
      required String reason}) {
    if (reason.trim().isEmpty) {
      throw VerificationException('A reason is required.');
    }
    return _db.runTransactionChecked((tx) async {
      final ref = _db.collection('reviews').doc(reviewId);
      final review = (await tx.get(ref)).data();
      if (review == null) throw VerificationException('Review not found.');
      if ([review['workerId'], review['customerId']].contains(actorId)) {
        throw VerificationException('You cannot decide on your own review.');
      }
      if ((review['hidden'] == true) == hidden) {
        throw VerificationException(
            'This review is already ${hidden ? 'hidden' : 'visible'}.');
      }
      final worker = _worker('${review['workerId']}');
      final w = (await tx.get(worker)).data();
      final audit = addAudit((r, d) => tx.set(r, d),
          target: ref,
          action: 'adminModerateReview',
          reason: reason,
          details: {'hidden': hidden});
      tx.update(ref, {
        'hidden': hidden,
        'moderatedBy': actorId,
        'moderatedAt': FieldValue.serverTimestamp(),
        'moderationReason': reason.trim(),
        'lastAudit': audit,
      });
      if (w != null) {
        final next = ratingAfterModeration(w,
            rating: (review['rating'] as num), hidden: hidden);
        tx.update(worker, {
          'ratingAvg': next.ratingAvg,
          'reviewCount': next.reviewCount,
          'ratingSum': next.ratingSum,
          'lastReviewId': reviewId,
        });
      }
    });
  }
}

/// The average without a hidden review, or with a restored one.
({num ratingAvg, int reviewCount, num ratingSum}) ratingAfterModeration(
    Json worker,
    {required num rating,
    required bool hidden}) {
  final count = ((worker['reviewCount'] as num?) ?? 0).toInt();
  final sum = (worker['ratingSum'] as num?) ??
      ((worker['ratingAvg'] as num?) ?? 0) * count;
  final next = count + (hidden ? -1 : 1);
  final total = sum + (hidden ? -rating : rating);
  return (
    ratingAvg: next <= 0 ? 0 : (total / next * 10).round() / 10,
    reviewCount: next,
    ratingSum: next == 0 ? 0 : total,
  );
}
