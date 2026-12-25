import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_config.dart';
import '../../core/data/audit.dart';
import '../../core/data/server_operations.dart';
import '../../core/data/trade_approval.dart';
import '../../core/data/verification_repository.dart';
import '../../core/data/journey_logic.dart'
    show
        FeeStatusInfo,
        approveWorkerFields,
        feeStatusInfo,
        notificationDocShape,
        statusLabel,
        workerApprovable;
import '../../core/data/lifecycle.dart' show roundOf;
import '../../core/data/notification_logic.dart' show notificationBadgeLabel;
import '../../core/data/notifications.dart' show sendNotification;
import '../../core/data/providers.dart';
import '../../core/data/wallet_logic.dart' show WalletBalances, ledgerDocId;
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/states.dart';
import '../../core/widgets/ui_kit.dart';
import '../../core/widgets/widgets.dart';
import '../worker/profile_completeness.dart' show missingWorkerFieldsFromDocs;
import '../../core/data/transactions.dart';

/// Shared admin plumbing: session lock, role gate, password
/// session/claims checks for sensitive actions, callable wrapper and the
/// small shared widgets every admin module uses.
///
/// This file is only reachable from the private Admin build
/// (`--dart-define=ADMIN_BUILD=true`); in the public build every
/// reference to it sits behind a const-false branch and tree-shakes
/// out. See lib/core/build_flags.dart.

bool get adminBackendReady => Firebase.apps.isNotEmpty;

/// Admin session state: expires after 30 minutes of inactivity.
/// One login + verified claims covers all Admin actions.
/// Authorization itself comes from Firebase custom claims
/// (`adminRole`/`adminModules`), enforced again by Firestore rules.
class AdminSession {
  static DateTime? _lastActivity;
  static DateTime? _stepUpAt;
  static bool locked = true;

  /// Inactivity limit; only genuine user activity (pointer input
  /// on an Admin screen, Admin login, a successful step-up)
  /// resets it — widget rebuilds never do.
  static const inactivityLimit = Duration(minutes: 30);

  /// A password reauthentication stays fresh this long for
  /// sensitive actions; after that ensureStepUp asks again.
  static const stepUpFreshness = Duration(minutes: 5);

  static bool expiredAt(DateTime now, DateTime? lastActivity) =>
      lastActivity == null || now.difference(lastActivity) > inactivityLimit;

  static bool stepUpFreshAt(DateTime now, DateTime? stepUpAt) =>
      stepUpAt != null && now.difference(stepUpAt) <= stepUpFreshness;

  static bool get stepUpFresh => stepUpFreshAt(DateTime.now(), _stepUpAt);

  static void markStepUp() {
    _stepUpAt = DateTime.now();
    touch();
  }

  /// Cached from the ID-token claims by AdminGate / admin login.
  static String? role;
  static List<String> modules = const [];
  static String? email;
  static String? displayName;

  static void touch() => _lastActivity = DateTime.now();

  static bool get expired => expiredAt(DateTime.now(), _lastActivity);

  /// Admin login just proved the password against Firebase Auth,
  /// so it also counts as a fresh step-up.
  static void markUnlocked() {
    locked = false;
    markStepUp();
  }

  static void lock() {
    locked = true;
    _lastActivity = null;
    _stepUpAt = null;
  }

  /// Leaving Admin for the customer view ends the Admin session:
  /// returning to /admin requires Admin login (password) again,
  /// even though the Firebase account stays signed in as customer.
  static void leaveToCustomerView() => lock();

  static void signOutReset() {
    lock();
    role = null;
    modules = const [];
    email = null;
    displayName = null;
    _lastActivity = null;
  }
}

DateTime? parseAdminDate(Object? v) {
  if (v is Timestamp) return v.toDate();
  if (v is DateTime) return v;
  if (v is num) {
    // Epoch seconds or milliseconds from a callable response.
    final ms = v > 100000000000 ? v.toInt() : (v * 1000).toInt();
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }
  if (v is String) return DateTime.tryParse(v);
  if (v is Map) {
    final s = v['_seconds'] ?? v['seconds'];
    if (s is num) {
      return DateTime.fromMillisecondsSinceEpoch((s * 1000).toInt());
    }
  }
  return null;
}

String fmtAdminDate(Object? v) {
  final d = parseAdminDate(v);
  if (d == null) return '';
  final now = DateTime.now();
  final sameDay =
      d.year == now.year && d.month == now.month && d.day == now.day;
  final hh = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute.toString().padLeft(2, '0');
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  if (sameDay) return 'Today $hh:$mm $ap';
  return '${d.day}/${d.month}/${d.year} $hh:$mm $ap';
}

String adminStr(Map<String, dynamic>? m, String key, [String fallback = '']) {
  final v = m?[key];
  if (v == null) return fallback;
  final s = '$v'.trim();
  return s.isEmpty ? fallback : s;
}

num adminNum(Map<String, dynamic>? m, String key, [num fallback = 0]) {
  final v = m?[key];
  return v is num ? v : fallback;
}

void adminSnack(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Records that the Admin app was opened. Every change writes its own
/// entry together with the change (see addAudit), so this is the only
/// entry that stands alone.
Future<void> auditAdminOpened() async {
  if (!adminBackendReady) return;
  try {
    await FirebaseFirestore.instance.collection('auditLog').add({
      'action': 'admin_mode_open',
      'actorId': FirebaseAuth.instance.currentUser?.uid,
      'actorEmail': FirebaseAuth.instance.currentUser?.email,
      'appVersion': AppConfig.appVersion,
      'createdAt': FieldValue.serverTimestamp(),
    });
  } catch (_) {}
}

// ------------------------------------------------------------ callables

class AdminCallException implements Exception {
  AdminCallException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => message;
}

/// Plain English wording for callable failures, with a Code line.
/// The server message is used when it already reads plainly;
/// unknown codes are reported as internal, never shown raw.
String plainCallableError(String? code, String? serverMessage) {
  switch (code) {
    case 'permission-denied':
      return '${serverMessage ?? 'This account is not allowed to do that.'}';
    case 'unauthenticated':
      return 'Your session has expired. Please sign in again.';
    case 'not-found':
      return '${serverMessage ?? 'That record could not be found. Refresh and try again.'}';
    case 'already-exists':
      return '${serverMessage ?? 'Already exists.'}';
    case 'resource-exhausted':
      return 'Too many attempts. Please wait and try again.';
    case 'invalid-argument':
      return '${serverMessage ?? 'Please check the details and try again.'}';
    case 'failed-precondition':
      return '${serverMessage ?? 'This cannot be done right now.'}';
    case 'unavailable':
    case 'deadline-exceeded':
      return 'Could not reach the server. Check your connection and try again.';
    default:
      return (serverMessage == null || serverMessage == 'internal')
          ? 'Something went wrong. Please try again.'
          : serverMessage;
  }
}

/// Human-readable message for any Admin failure; raw codes stay in logs.
String friendlyAdminError(Object e) {
  if (e is AdminCallException) return e.message;
  final code = e is FirebaseException ? e.code : '';
  return switch (code) {
    'permission-denied' =>
      'You do not have permission for this action. Refresh and try again.',
    'unauthenticated' ||
    'user-token-expired' =>
      'Your session has expired. Please sign in again.',
    'unavailable' ||
    'network-request-failed' ||
    'deadline-exceeded' =>
      'Could not reach the server. Check your connection and try again.',
    'not-found' => 'That record could not be found. Refresh and try again.',
    'already-exists' => 'That already exists.',
    'resource-exhausted' => 'Too many attempts. Please wait and try again.',
    _ => 'Something went wrong. Please try again.',
  };
}

/// Pure session check: one login + verified claims is enough.
bool adminSessionActionAllowed(
        {required bool signedIn,
        required String? role,
        required bool expired}) =>
    signedIn && role != null && role.isNotEmpty && !expired;

Map<String, dynamic> _asStringMap(Object? v) {
  if (v is Map) {
    return v.map((k, value) => MapEntry('$k', _deepConvert(value)));
  }
  return const {};
}

Object? _deepConvert(Object? v) {
  if (v is Map) return _asStringMap(v);
  if (v is List) return v.map(_deepConvert).toList();
  return v;
}

/// Calls a Cloud Function. Admin authorization is carried by the
/// Firebase ID token custom claims. Throws [AdminCallException]
/// with a plain message on failure.
Future<Map<String, dynamic>> adminCallable(
    String name, Map<String, dynamic> data) async {
  if (!adminBackendReady) {
    throw AdminCallException(
        'unavailable', plainCallableError('unavailable', null));
  }
  try {
    final result = await FirebaseFunctions.instance
        .httpsCallable(name)
        .call(data)
        .timeout(const Duration(seconds: 30));
    return _asStringMap(result.data);
  } on FirebaseFunctionsException catch (e) {
    throw AdminCallException(e.code, plainCallableError(e.code, e.message));
  } catch (e) {
    throw AdminCallException('internal', plainCallableError(null, null));
  }
}

/// Actions that can run as direct, rules-gated Firestore writes when
/// Cloud Functions are not deployed (Spark plan: Functions cannot
/// deploy without Blaze, so approval/fee/booking actions must not
/// depend on them). Each mirrors its callable's gates; the rules
/// enforce the module claim and the state transition.
/// Decision outcomes an Admin may record on a dispute (mirrors the
/// `disputes` update rule in firestore.rules).
const adminDisputeOutcomes = {
  'customer_upheld',
  'professional_upheld',
  'no_action',
};

/// Plain validation error for a dispute decision, or null when the
/// decision may be recorded. The reason is required (the parties see
/// it) and capped at the notification-body limit so the decision
/// notice can always carry it.
String? adminDisputeDecisionError(String outcome, String reason) {
  if (!adminDisputeOutcomes.contains(outcome)) {
    return 'Choose a decision outcome.';
  }
  final trimmed = reason.trim();
  if (trimmed.isEmpty) return 'A decision reason is required.';
  if (trimmed.length > 1000) {
    return 'Decision reason must be 1000 characters or less.';
  }
  return null;
}

/// Audit amount (paisa) for a fee payment whose `amount` is in
/// rupees, or null when the stored amount cannot be audited exactly
/// (missing, non-positive, or a fraction of a paisa). The rules bind
/// the audit amount to `amount * 100`, so guessing here would make
/// every verify/reject fail with a bare permission error.
int? feePaymentAuditAmountPaisa(Object? amount) {
  if (amount is! num || amount <= 0) return null;
  final paisa = amount * 100;
  if (paisa != paisa.roundToDouble()) return null;
  return paisa.toInt();
}

const adminDirectActions = {
  'approveWorker',
  'requestWorkerInfo',
  'rejectWorker',
  'verifyPayment',
  'rejectPayment',
  'adminSetUserStatus',
  'adminBookingAction',
  'adminModerateReview',
  'adminSendAnnouncement',
  'adminDecideDispute',
  'recordIdentity',
  'decideTrade',
};

/// Runs [fn] as a direct Firestore write. Returns a result map like
/// the callable's, plus an optional plain-English `note` when the
/// direct path cannot do everything the function would (for example
/// disabling an Auth sign-in). Throws [AdminCallException] with a
/// plain message on refusal. Only call this when the callable is
/// missing/unreachable — never to bypass a permission refusal from
/// a deployed function.
Future<Map<String, dynamic>> adminDirectAction(
    String fn, Map<String, dynamic> data) async {
  if (fn == 'adminBookingAction' && data['action'] == 'forceComplete') {
    // Force-complete writes more linked records than the rules can
    // check in one request, so only the function may do it.
    throw AdminCallException('failed-precondition', forceCompleteUnavailable);
  }
  final db = FirebaseFirestore.instance;
  final me = FirebaseAuth.instance.currentUser?.uid;
  if (me == null) {
    throw AdminCallException(
        'unauthenticated', plainCallableError('unauthenticated', null));
  }
  String need(String key) {
    final v = data[key];
    if (v is String && v.isNotEmpty) return v;
    throw AdminCallException('invalid-argument', 'Missing $key.');
  }

  /// A reason the affected user will read: whitespace-only counts as
  /// missing, and the stored value is trimmed.
  String needReason([String key = 'reason']) {
    final v = data[key];
    if (v is String && v.trim().isNotEmpty) return v.trim();
    throw AdminCallException(
        'invalid-argument', 'A reason is required for this action.');
  }

  try {
    switch (fn) {
      case 'approveWorker':
        if (need('workerId') == me) {
          throw AdminCallException('failed-precondition',
              'You cannot approve your own worker profile.');
        }
        final ref = db.collection('workers').doc(need('workerId'));
        final w = (await ref.get()).data();
        if (w == null) {
          throw AdminCallException('not-found', 'Worker not found.');
        }
        if (!workerApprovable(w)) {
          throw AdminCallException('failed-precondition',
              'Worker is not awaiting approval (status: ${w['status'] ?? 'unknown'}).');
        }
        // Mandatory-information gate: approval only when the profile
        // is complete, including private contact phone on users/{uid}.
        final userDoc =
            await db.collection('users').doc(need('workerId')).get();
        final missing = missingWorkerFieldsFromDocs(w, userDoc.data());
        if (missing.isNotEmpty) {
          throw AdminCallException(
              'failed-precondition',
              'Cannot approve yet. Missing: ${missing.join('; ')}. '
                  'Use Request information so the worker can complete it.');
        }
        // v5.1.10: an unverified fee never blocks approval. The
        // override is recorded on the worker document (feeOverride +
        // fee state at approval) and audit-logged by the caller.
        final identity = (await VerificationRepository()
                .identityRef(need('workerId'))
                .get())
            .data();
        if (identity?['decision'] != 'passed') {
          throw AdminCallException('failed-precondition',
              'Cannot approve yet. Record a passed identity check first.');
        }
        final fields = approveWorkerFields(w,
            approvedAt: FieldValue.serverTimestamp(),
            updatedAt: FieldValue.serverTimestamp(),
            approvedBy: me);
        // Registration fee is NOT charged at approval and never
        // gates Available for work. It stays Unpaid until the
        // worker pays through wallet (manual deduction, no Admin
        // fee approval). Approval only gates availability.
        final workerId = need('workerId');
        await db.runTransactionChecked((tx) async {
          final current = (await tx.get(ref)).data();
          if (current == null || !workerApprovable(current)) {
            throw AdminCallException('failed-precondition',
                'Worker is no longer awaiting approval (status: ${current?['status'] ?? 'unknown'}). Refresh and try again.');
          }
          final audit = addAudit((r, d) => tx.set(r, d),
              target: ref,
              action: 'approveWorker',
              details: {
                'workerId': workerId,
                'feeOverride': fields['feeOverride'],
                'feeStatusAtApproval': fields['feeStatusAtApproval'],
              });
          tx.update(ref, {...fields, 'lastAudit': audit});
        });
        await sendNotification(
          userId: workerId,
          type: 'verification_update',
          title: 'Worker application approved',
          body: 'You receive requests for each trade once it is approved.',
        );
        return {
          'ok': true,
          'feeOverride': fields['feeOverride'],
          'feeStatusAtApproval': fields['feeStatusAtApproval'],
        };
      case 'requestWorkerInfo':
        final workerId = need('workerId');
        if (workerId == me) {
          throw AdminCallException('failed-precondition',
              'You cannot request information on your own worker profile.');
        }
        final ref = db.collection('workers').doc(workerId);
        final w = (await ref.get()).data();
        if (w == null) {
          throw AdminCallException('not-found', 'Worker not found.');
        }
        if (!['under_review', 'pending', 'draft'].contains(w['status'])) {
          throw AdminCallException('failed-precondition',
              'Information can only be requested while the application is awaiting review.');
        }
        final userDoc = await db.collection('users').doc(workerId).get();
        final missing = missingWorkerFieldsFromDocs(w, userDoc.data());
        final givenReason = (data['reason'] as String?)?.trim();
        final detail = missing.isEmpty
            ? (givenReason == null || givenReason.isEmpty
                ? 'Please review and update your profile information.'
                : givenReason)
            : 'Missing information: ${missing.join('; ')}.';
        // Reuses the published-rules reject transition (status +
        // rejectReason) so the worker sees it on their profile and
        // can edit + resubmit; no rules change needed. Status is
        // re-checked in the transaction so a worker approved a
        // moment ago is never flipped back to rejected. The
        // notification is sent afterwards, best-effort: putting it
        // in the same batch made the whole action fail whenever
        // the notification rules refused it (e.g. a suspended or
        // missing users document).
        await db.runTransactionChecked((tx) async {
          final current = (await tx.get(ref)).data();
          if (current == null ||
              !['under_review', 'pending', 'draft']
                  .contains(current['status'])) {
            throw AdminCallException('failed-precondition',
                'Worker is no longer awaiting review (status: ${current?['status'] ?? 'unknown'}). Refresh and try again.');
          }
          tx.update(ref, {
            'status': 'rejected',
            'rejectReason': detail,
            'updatedAt': FieldValue.serverTimestamp(),
            'lastAudit': addAudit((r, d) => tx.set(r, d),
                target: ref,
                action: 'requestWorkerInfo',
                reason: detail,
                details: {'workerId': workerId}),
          });
        });
        await sendNotification(
          userId: workerId,
          type: 'verification_update',
          title: 'Profile information needed',
          body: '$detail Open Worker Profile, add the missing '
              'information, then resubmit for review.',
        );
        return {'ok': true, 'missing': missing};
      case 'rejectWorker':
        final workerId = need('workerId');
        final reason = needReason();
        if (workerId == me) {
          throw AdminCallException('failed-precondition',
              'You cannot reject your own worker profile.');
        }
        final ref = db.collection('workers').doc(workerId);
        await db.runTransactionChecked((tx) async {
          final w = (await tx.get(ref)).data();
          if (w == null) {
            throw AdminCallException('not-found', 'Worker not found.');
          }
          if (!['under_review', 'pending', 'draft'].contains(w['status'])) {
            throw AdminCallException('failed-precondition',
                'Worker cannot be rejected from status: ${w['status'] ?? 'unknown'}. Refresh and try again.');
          }
          tx.update(ref, {
            'status': 'rejected',
            'rejectReason': reason,
            'updatedAt': FieldValue.serverTimestamp(),
            'lastAudit': addAudit((r, d) => tx.set(r, d),
                target: ref,
                action: 'rejectWorker',
                reason: reason,
                details: {'workerId': workerId}),
          });
        });
        await sendNotification(
          userId: workerId,
          type: 'verification_update',
          title: 'Worker application not approved',
          body: reason,
        );
        return {'ok': true};
      case 'recordIdentity':
        final workerId = need('workerId');
        final passed = data['passed'] == true;
        final reason = '${data['reason'] ?? ''}'.trim();
        await VerificationRepository().recordIdentity(
            workerId: workerId,
            actorId: me,
            passed: passed,
            checkedOn: data['checkedOn'] as DateTime,
            reason: reason);
        await sendNotification(
          userId: workerId,
          type: 'verification_update',
          title: passed ? 'Identity checked' : 'Identity check not passed',
          body: passed ? 'Your identity check is recorded.' : reason,
        );
        return {'ok': true};
      case 'decideTrade':
        final status = need('status');
        final reason = '${data['reason'] ?? ''}'.trim();
        final application = await VerificationRepository().decideTrade(
          applicationId: need('applicationId'),
          actorId: me,
          status: status,
          checks: (data['checks'] as List<String>?) ?? const [],
          exception: '${data['exception'] ?? ''}',
          reason: reason,
          assessor: '${data['assessor'] ?? ''}',
          checkedOn: data['checkedOn'] as DateTime?,
          validUntil: data['validUntil'] as DateTime?,
        );
        await sendNotification(
          userId: '${application['workerId']}',
          type: 'verification_update',
          title: '${application['trade']}: '
              '${tradeStatusLabels[status]?.toLowerCase()}',
          body: status == 'approved'
              ? 'You can now receive ${application['trade']} requests.'
              : reason,
        );
        return {'ok': true};
      case 'verifyPayment':
      case 'rejectPayment':
        final paymentId = need('paymentId');
        final reason = fn == 'rejectPayment' ? needReason() : null;
        final ref = db.collection('feePayments').doc(paymentId);
        // One transaction re-checking payment + worker, so a second
        // Admin deciding the same payment gets a clear
        // already-decided error instead of a bare permission denial,
        // and the audit amount is validated before anything writes.
        String? decidedWorkerId;
        await db.runTransactionChecked((tx) async {
          final p = (await tx.get(ref)).data();
          if (p == null) {
            throw AdminCallException('not-found', 'Payment not found.');
          }
          if (p['status'] != 'pending') {
            throw AdminCallException('failed-precondition',
                'Payment already ${p['status'] ?? 'processed'}.');
          }
          final workerId = p['workerId'];
          if (workerId is! String || workerId.isEmpty) {
            throw AdminCallException('failed-precondition',
                'This payment has no valid worker, so it cannot be decided.');
          }
          if (workerId == me) {
            throw AdminCallException('failed-precondition',
                'You cannot verify or reject your own fee payment.');
          }
          final amountPaisa = feePaymentAuditAmountPaisa(p['amount']);
          if (amountPaisa == null) {
            throw AdminCallException('failed-precondition',
                'This payment has no valid amount, so it cannot be decided.');
          }
          final workerRef = db.collection('workers').doc(workerId);
          final w = (await tx.get(workerRef)).data();
          if (w == null) {
            throw AdminCallException('not-found', 'Worker not found.');
          }
          decidedWorkerId = workerId;
          if (fn == 'verifyPayment') {
            tx.update(ref, {
              'status': 'verified',
              'reviewerId': me,
              'reviewedAt': FieldValue.serverTimestamp(),
            });
            // Mark the fee verified in the same transaction from
            // any not-yet-verified state: 'pending' is the existing
            // path, and 'unpaid'/'rejected' (worker never marked
            // pending) is bound by the rules to this very payment
            // via feeVerifiedRef, so the worker doc can no longer
            // stay 'unpaid' behind a verified payment.
            if (w['feeStatus'] != 'verified') {
              tx.update(workerRef, {
                'feeStatus': 'verified',
                'feeVerifiedRef': paymentId,
                'status': ['draft', 'pending', 'rejected'].contains(w['status'])
                    ? 'under_review'
                    : w['status'],
                'updatedAt': FieldValue.serverTimestamp(),
              });
            }
          } else {
            tx.update(ref, {
              'status': 'rejected',
              'reason': reason,
              'reviewerId': me,
              'reviewedAt': FieldValue.serverTimestamp(),
            });
            if (w['feeStatus'] == 'pending') {
              tx.update(workerRef, {
                'feeStatus': 'rejected',
                'status': w['status'],
                'updatedAt': FieldValue.serverTimestamp(),
              });
            }
          }
          // Audit in the SAME transaction (rules require it via
          // getAfter, amount bound to the payment amount).
          tx.set(
              db.collection('auditLog').doc(
                  '${fn == 'verifyPayment' ? 'fee_verify' : 'fee_reject'}_$paymentId'),
              {
                'action': fn,
                'actorId': me,
                'workerId': workerId,
                'amountPaisa': amountPaisa,
                'reference': paymentId,
                'createdAt': FieldValue.serverTimestamp(),
              });
        });
        // Best-effort after the decision commits: a notification the
        // rules refuse (suspended/missing users doc) must never roll
        // back or block the payment decision itself.
        await sendNotification(
          userId: decidedWorkerId ?? '',
          type: 'wallet_update',
          title: fn == 'verifyPayment'
              ? 'Registration fee payment verified'
              : 'Registration fee payment rejected',
          body: fn == 'verifyPayment'
              ? 'Your fee payment has been verified.'
              : (reason ?? 'Your fee payment was rejected.'),
        );
        return {'ok': true};
      case 'adminSetUserStatus':
        final uid = need('uid');
        final status = need('status');
        if (status != 'active' && status != 'suspended') {
          throw AdminCallException(
              'invalid-argument', "Status must be active or suspended.");
        }
        if (uid == me) {
          throw AdminCallException(
              'failed-precondition', 'You cannot suspend your own account.');
        }
        if (status == 'suspended') needReason();
        // A legacy worker may have no users document (or vice versa):
        // updating a missing document fails the whole batch, so only
        // documents that exist are written, and neither existing is a
        // clear not-found instead of a bare failure.
        final userRef = db.collection('users').doc(uid);
        final workerRef = db.collection('workers').doc(uid);
        final userDoc = await userRef.get();
        final w = (await workerRef.get()).data();
        if (!userDoc.exists && w == null) {
          throw AdminCallException('not-found', 'Account not found.');
        }
        final batch = db.batch();
        final audit = addAudit((r, d) => batch.set(r, d),
            target: userDoc.exists ? userRef : workerRef,
            action: 'adminSetUserStatus',
            reason: data['reason'] as String?,
            details: {'status': status});
        if (userDoc.exists) {
          batch.update(userRef, {
            'lastAudit': audit,
            'status': status,
            'statusReason': (data['reason'] as String? ?? '').trim(),
            'statusUpdatedAt': FieldValue.serverTimestamp(),
          });
        }
        if (w != null) {
          if (status == 'suspended' && w['status'] == 'approved') {
            batch.update(workerRef, {
              'lastAudit': audit,
              'status': 'suspended',
              'available': false,
              'suspendedFrom': 'approved',
              'updatedAt': FieldValue.serverTimestamp(),
            });
          } else if (status == 'active' && w['status'] == 'suspended') {
            batch.update(workerRef, {
              'lastAudit': audit,
              'status': 'approved',
              'suspendedFrom': FieldValue.delete(),
              'updatedAt': FieldValue.serverTimestamp(),
            });
          }
        }
        await batch.commit();
        return {
          'ok': true,
          'note': 'Profile status updated.',
        };
      case 'adminBookingAction':
        final bookingId = need('bookingId');
        final action = need('action');
        final reason = need('reason');
        if (action != 'cancel') {
          throw AdminCallException(
              'invalid-argument', 'Action must be cancel or forceComplete.');
        }
        final ref = db.collection('bookings').doc(bookingId);
        final b0 = (await ref.get()).data();
        if (b0 == null) {
          throw AdminCallException('not-found', 'Booking not found.');
        }
        if (b0['workerId'] == me || b0['customerId'] == me) {
          throw AdminCallException('failed-precondition',
              'You cannot admin-cancel your own booking.');
        }
        if (!['awaiting_acceptance', 'booked', 'on_the_way', 'in_progress']
            .contains(b0['status'])) {
          throw AdminCallException('failed-precondition',
              'Booking cannot be cancelled from status: ${b0['status'] ?? 'unknown'}.');
        }
        // Settlement in the SAME transaction (rules bind booking +
        // wallet + deterministic ledger + audit via getAfter): a
        // reserved commission is released.
        await db.runTransactionChecked((tx) async {
          final snap = await tx.get(ref);
          final b = snap.data() ?? {};
          if (b['status'] != b0['status']) {
            throw AdminCallException(
                'failed-precondition', 'Booking changed. Refresh.');
          }
          final workerId = '${b['workerId'] ?? ''}';
          final commission = ((b['commissionPaisa'] as num?) ?? 0).toInt();
          final reserved = b['commissionState'] == 'reserved';
          // The request follows its booking, and the customer can then
          // choose another professional or reopen it (SRS 11.16).
          final requestRef =
              db.collection('requests').doc('${b['requestId'] ?? ''}');
          final request = (await tx.get(requestRef)).data();
          final offerRef = db.collection('offers').doc('${b['offerId'] ?? ''}');
          final offer = (await tx.get(offerRef)).data();
          if (reserved) {
            const ledgerType = 'commission_release';
            final walletRef = db.collection('wallets').doc(workerId);
            final w = await tx.get(walletRef);
            final balances = WalletBalances.from(w.data()).release(commission);
            tx.set(
                walletRef,
                {
                  'workerId': workerId,
                  'availablePaisa': balances.availablePaisa,
                  'reservedPaisa': balances.reservedPaisa,
                  'currency': 'PKR',
                  'lastOp': ledgerType,
                  'lastOpRef': bookingId,
                  'updatedAt': FieldValue.serverTimestamp(),
                },
                SetOptions(merge: true));
            tx.set(
                db
                    .collection('walletTransactions')
                    .doc(ledgerDocId(bookingId, ledgerType)),
                {
                  'workerId': workerId,
                  'type': ledgerType,
                  'amountPaisa': commission,
                  'currency': 'PKR',
                  'status': 'completed',
                  'reference': bookingId,
                  'bookingId': bookingId,
                  'commissionBps': ((b['commissionBps'] as num?) ?? 0).toInt(),
                  'agreedPricePkr': ((b['agreedPrice'] as num?) ?? 0).toInt(),
                  'actorId': me,
                  'createdAt': FieldValue.serverTimestamp(),
                });
          }
          if (request?['bookingId'] == bookingId) {
            tx.update(requestRef, {
              'status': 'action_needed',
              'statusUpdatedAt': FieldValue.serverTimestamp(),
              if (reserved) 'round': roundOf(request!) + 1,
            });
          }
          if (offer?['status'] == 'accepted') {
            tx.update(offerRef, {'status': reserved ? 'cancelled' : 'pending'});
          }
          tx.update(ref, {
            'status': 'cancelled',
            'statusUpdatedAt': FieldValue.serverTimestamp(),
            'adminAction': action,
            'adminReason': reason,
            'adminActorId': me,
            if (reserved) 'commissionState': 'released',
            'cancelledAt': FieldValue.serverTimestamp(),
          });
          tx.set(
              db.collection('auditLog').doc('booking_admin_cancel_$bookingId'),
              {
                'action': 'adminBookingAction_$action',
                'actorId': me,
                'workerId': workerId,
                'amountPaisa': reserved ? commission : 0,
                'reference': bookingId,
                'createdAt': FieldValue.serverTimestamp(),
              });
          for (final userId in [b['customerId'], b['workerId']]) {
            if (userId is String && userId.isNotEmpty && userId != me) {
              tx.set(
                  db.collection('notifications').doc(),
                  notificationDocShape(
                    userId: userId,
                    senderId: me,
                    type: 'booking_update',
                    title: 'Booking cancelled by admin',
                    body: reason,
                    bookingId: bookingId,
                    createdAt: FieldValue.serverTimestamp(),
                  ));
            }
          }
        });
        return {'ok': true, 'bookingId': bookingId, 'status': 'cancelled'};
      case 'adminModerateReview':
        final hidden = data['hidden'];
        if (hidden is! bool) {
          throw AdminCallException(
              'invalid-argument', 'hidden must be true or false.');
        }
        await VerificationRepository().moderateReview(
            reviewId: need('reviewId'),
            actorId: me,
            hidden: hidden,
            reason: needReason());
        return {'ok': true, 'hidden': hidden};
      case 'adminSendAnnouncement':
        final segment = need('segment');
        final title = need('title');
        final body = need('body');
        if (!['all', 'customers', 'workers'].contains(segment)) {
          throw AdminCallException('invalid-argument',
              'Choose all, customers or workers for this announcement.');
        }
        Query<Map<String, dynamic>> q = db.collection('users').limit(500);
        if (segment == 'customers') {
          q = db
              .collection('users')
              .where('roles', arrayContains: 'customer')
              .limit(500);
        } else if (segment == 'workers') {
          q = db
              .collection('users')
              .where('roles', arrayContains: 'worker')
              .limit(500);
        }
        final snap = await q.get();
        // Match announcementRecipients (admin_ops.dart, which the
        // announcement screen uses): suspended AND deleted
        // accounts are excluded — rules refuse a notification to
        // either, and one such recipient in a batch denies the
        // whole fan-out. (This direct action is currently unused
        // by the UI; keep it correct anyway. It cannot call
        // announcementRecipients without a circular import.)
        final recipients = snap.docs
            .where((d) =>
                d.data()['status'] != 'suspended' &&
                d.data()['status'] != 'deleted' &&
                d.id != me)
            .map((d) => d.id)
            .toList();
        final announcementRef = db.collection('announcements').doc();
        await auditedWrite(announcementRef, {
          'segment': segment,
          'segmentValue': null,
          'title': title,
          'body': body,
          'sentBy': me,
          'sentCount': recipients.length,
          'createdAt': FieldValue.serverTimestamp(),
        }, action: 'announcement_send');
        // Individual writes, NOT a batch: rules get()/exists() and
        // expression budgets are shared across a whole batch, so a
        // batch fan-out to more than a handful of users is denied
        // wholesale (permission-denied) even when each notification
        // is compliant alone. Groups only bound concurrency; one
        // bad recipient cannot block the rest.
        var delivered = 0;
        Object? firstError;
        for (var i = 0; i < recipients.length; i += 10) {
          final results =
              await Future.wait(recipients.skip(i).take(10).map((userId) async {
            try {
              await db.collection('notifications').doc().set(
                    notificationDocShape(
                      userId: userId,
                      senderId: me,
                      type: 'announcement',
                      title: title,
                      body: body,
                      announcementId: announcementRef.id,
                      createdAt: FieldValue.serverTimestamp(),
                    ),
                  );
              return true;
            } catch (e) {
              firstError ??= e;
              return false;
            }
          }));
          delivered += results.where((ok) => ok).length;
        }
        if (recipients.isNotEmpty && delivered == 0) {
          throw firstError ??
              StateError('Announcement notifications were not delivered.');
        }
        return {
          'ok': true,
          'sent': delivered,
          'announcementId': announcementRef.id,
          'note': delivered < recipients.length
              ? 'Announcement sent to $delivered of ${recipients.length} users.'
              : 'In-app notifications sent.',
        };
      case 'adminDecideDispute':
        // Dispute decision logic (the queue UI is in
        // admin_ops2.dart). Records outcome + reason + maker + time
        // atomically with the audit and history entries the rules
        // bind via getAfter; no refund/commission reversal is
        // performed (owner decision). Notifications go afterwards,
        // best-effort, so a refused notification can never roll
        // back the decision.
        final disputeId = need('disputeId');
        final outcome = need('outcome');
        final reason = (data['reason'] as String?) ?? '';
        final validationError = adminDisputeDecisionError(outcome, reason);
        if (validationError != null) {
          throw AdminCallException('invalid-argument', validationError);
        }
        final ref = db.collection('disputes').doc(disputeId);
        Map<String, dynamic>? decided;
        await db.runTransactionChecked((tx) async {
          final d = (await tx.get(ref)).data();
          if (d == null) {
            throw AdminCallException('not-found', 'Dispute not found.');
          }
          if (me == d['workerId'] || me == d['customerId']) {
            throw AdminCallException('failed-precondition',
                'You cannot decide a dispute on your own booking.');
          }
          if (d['status'] != 'open') {
            throw AdminCallException('failed-precondition',
                'This dispute was already decided. Refresh and try again.');
          }
          decided = d;
          tx.update(ref, {
            'status': 'decided',
            'decision': outcome,
            'decisionReason': reason.trim(),
            'decidedBy': me,
            'decidedAt': FieldValue.serverTimestamp(),
          });
          tx.set(db.collection('auditLog').doc('dispute_decision_$disputeId'), {
            'action': 'dispute_decision',
            'actorId': me,
            'workerId': '${d['workerId'] ?? ''}',
            'amountPaisa': 0,
            'reference': disputeId,
            'createdAt': FieldValue.serverTimestamp(),
          });
          tx.set(ref.collection('history').doc('decision'), {
            'action': 'decision',
            'decision': outcome,
            'reason': reason.trim(),
            'actorId': me,
            'createdAt': FieldValue.serverTimestamp(),
          });
        });
        for (final uid in [decided?['customerId'], decided?['workerId']]) {
          await sendNotification(
            userId: '${uid ?? ''}',
            type: 'dispute_update',
            title: 'Dispute decision recorded',
            body: reason.trim(),
            bookingId: '${decided?['bookingId'] ?? ''}',
            dedupeEvent: 'decision',
          );
        }
        return {'ok': true, 'decision': outcome};
      default:
        throw AdminCallException(
            'not-found', 'This action is not available in the current setup.');
    }
  } on AdminCallException {
    rethrow;
  } on VerificationException catch (e) {
    throw AdminCallException('failed-precondition', e.message);
  } on FirebaseException catch (e) {
    throw AdminCallException(
        e.code,
        e.code == 'permission-denied'
            ? 'You do not have permission for this action, or it is no longer allowed. Refresh and try again.'
            : 'Could not save. Check your connection and try again.');
  }
}

/// Callable first; when the function is not deployed (Spark plan)
/// the same action runs as a direct rules-gated Firestore write.
/// A permission refusal from a deployed function is never bypassed.
Future<Map<String, dynamic>> adminCallableOrDirect(
    String fn, Map<String, dynamic> data) async {
  // Money decisions run on the backend of this build, never on both.
  if (criticalOperations.contains(fn)) {
    try {
      return await runCriticalOperation(fn, data,
          direct: () => adminDirectAction(fn, data));
    } on ServerOperationException catch (e) {
      throw AdminCallException(e.code, e.message);
    }
  }
  // Spark pilot: Cloud Functions are not deployed, and calling one
  // returns a raw 'internal' error instead of not-found. Direct
  // rules-gated actions therefore run directly; claims + Firestore
  // rules remain the authority on every write.
  if (adminDirectActions.contains(fn)) {
    return adminDirectAction(fn, data);
  }
  return adminCallable(fn, data);
}

/// Fire-and-report variant for module actions: shows Done / the plain
/// error and returns whether it succeeded.
final _adminCallsInFlight = <String>{};

Future<bool> adminCall(
    BuildContext context, String fn, Map<String, dynamic> data,
    {String doneMessage = 'Done'}) async {
  final key = '$fn:${data.values.join('|')}';
  if (!_adminCallsInFlight.add(key)) return false; // duplicate tap
  try {
    final res = await adminCallableOrDirect(fn, data);
    // Each action wrote its audit entry together with the change.
    if (context.mounted) {
      final note = res['note'] as String?;
      adminSnack(context, note == null ? doneMessage : '$doneMessage $note');
    }
    return true;
  } on AdminCallException catch (e) {
    if (context.mounted) adminSnack(context, e.message);
    return false;
  } catch (e) {
    if (context.mounted) adminSnack(context, friendlyAdminError(e));
    return false;
  } finally {
    _adminCallsInFlight.remove(key);
  }
}

// ------------------------------------------------------------ second factor

/// Asks for the code of the authenticator app. Null when cancelled.
Future<String?> askAuthenticatorCode(BuildContext context, {String? error}) =>
    showDialog<String>(
      context: context,
      builder: (dialogContext) {
        final code = TextEditingController();
        return AlertDialog(
          title: const Text('Authenticator code'),
          content: TextField(
            controller: code,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
                labelText: '6-digit code from your authenticator app',
                counterText: '',
                errorText: error),
            onSubmitted: (v) => Navigator.pop(dialogContext, v.trim()),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(dialogContext, code.text.trim()),
                child: const Text('Confirm')),
          ],
        );
      },
    );

/// Runs a password sign-in and, when the account has an authenticator,
/// asks for its code until it is right. Null when the person cancels.
Future<UserCredential?> withAuthenticatorCode(
    Future<UserCredential> Function() signIn,
    Future<String?> Function(String? error) askCode) async {
  try {
    return await signIn();
  } on FirebaseAuthMultiFactorException catch (e) {
    final hint = e.resolver.hints
        .where((h) => h.factorId == 'totp')
        .firstOrNull;
    if (hint == null) rethrow;
    String? error;
    while (true) {
      final code = await askCode(error);
      if (code == null) return null;
      try {
        return await e.resolver.resolveSignIn(
            await TotpMultiFactorGenerator.getAssertionForSignIn(
                hint.uid, code));
      } on FirebaseAuthException catch (wrong) {
        if (!wrong.code.contains('invalid') &&
            !wrong.code.contains('missing')) {
          rethrow;
        }
        error = 'That code is not right. Use the newest one.';
      }
    }
  }
}

// ------------------------------------------------------------ step-up

/// Password step-up: re-enter the admin password (SRS FR-SENS-02).
/// Without a configured Firebase backend there is no admin session to
/// verify against, so this fails closed instead of waving actions
/// through.
Future<bool> stepUp(BuildContext context) async {
  if (!adminBackendReady) {
    adminSnack(
        context, 'Admin service is unavailable. Please try again later.');
    return false;
  }
  final user = FirebaseAuth.instance.currentUser;
  if (AdminSession.expired) {
    AdminSession.lock();
    if (context.mounted) {
      adminSnack(
          context, 'Your Admin session has expired. Please sign in again.');
    }
    return false;
  }
  if (!adminSessionActionAllowed(
      signedIn: user != null, role: AdminSession.role, expired: false)) {
    if (context.mounted) {
      adminSnack(context, 'Please sign in with an Admin account to continue.');
    }
    return false;
  }
  // Fresh password proof (Admin login or a step-up within the
  // freshness window) needs no new prompt.
  if (AdminSession.stepUpFresh) return true;
  final email = user?.email;
  if (user == null || email == null || email.isEmpty) {
    if (context.mounted) {
      adminSnack(context,
          'This Admin account has no e-mail password to confirm. Please sign in again.');
    }
    return false;
  }
  // Genuine reauthentication against Firebase Auth (works on
  // Spark; no Cloud Function involved). The password goes only
  // to Firebase Auth — never stored, logged or sent to Firestore.
  final password = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      final ctrl = TextEditingController();
      return AlertDialog(
        title: const Text('Confirm your Admin password'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'This is a sensitive action. Re-enter your Admin password to continue.'),
          const SizedBox(height: 12),
          TextField(
            controller: ctrl,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Admin password'),
            onSubmitted: (v) => Navigator.pop(dialogContext, v),
          ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, ctrl.text),
              child: const Text('Confirm')),
        ],
      );
    },
  );
  if (password == null || password.isEmpty) return false;
  try {
    final confirmed = await withAuthenticatorCode(
        () => user.reauthenticateWithCredential(
            EmailAuthProvider.credential(email: email, password: password)),
        (error) async => context.mounted
            ? await askAuthenticatorCode(context, error: error)
            : null);
    if (confirmed == null) return false;
    // Re-check claims on the fresh token: a revoked Admin must not
    // ride a stale cached role into a sensitive action.
    final claims = (await user.getIdTokenResult(true)).claims;
    if (claims?['adminRole'] == null) {
      AdminSession.lock();
      if (context.mounted) {
        adminSnack(context, 'This account no longer has Admin access.');
      }
      return false;
    }
    AdminSession.role = claims?['adminRole'] as String?;
    final mods = claims?['adminModules'];
    AdminSession.modules =
        mods is List ? mods.map((e) => '$e').toList() : const [];
    AdminSession.markStepUp();
    return true;
  } on FirebaseAuthException catch (e) {
    if (context.mounted) {
      adminSnack(
          context,
          e.code == 'too-many-requests'
              ? 'Too many attempts. Please wait a while and try again.'
              : e.code == 'network-request-failed'
                  ? 'No internet connection. Check your connection and try again.'
                  : 'Wrong Admin password. The action was not done.');
    }
    return false;
  } catch (_) {
    if (context.mounted) {
      adminSnack(context, 'Could not confirm your password. Try again.');
    }
    return false;
  }
}

/// Sensitive actions require a fresh password proof (see [stepUp]).
/// Honest limit: this is a client-side gate — Firestore rules and
/// custom claims remain the authority on every write, and rules
/// cannot verify reauthentication freshness on Spark.
Future<bool> ensureStepUp(BuildContext context) => stepUp(context);

Future<String?> promptReason(BuildContext context,
    {required String title,
    String hint = 'Enter a reason (the user will see this)',
    bool required = true}) async {
  final c = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (dialogContext, setDialogState) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(
              labelText: 'Reason', hintText: hint, errorText: error),
          onChanged: (_) {
            if (error != null) setDialogState(() => error = null);
          },
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                // Keep the dialog open with a clear error instead of
                // closing and silently doing nothing.
                if (required && c.text.trim().isEmpty) {
                  setDialogState(() => error = 'A reason is required.');
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Confirm')),
        ],
      ),
    ),
  );
  if (ok != true) return null;
  return c.text.trim();
}

Future<bool> confirmAdminAction(BuildContext context,
    {required String title,
    required String body,
    String confirmLabel = 'Confirm',
    bool danger = false}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel')),
        FilledButton(
          style: danger
              ? FilledButton.styleFrom(backgroundColor: AppColors.danger)
              : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

// ------------------------------------------------------------ gate

/// True when this sign-in used an authenticator code, or the owner set
/// the `adminPasswordOnly` claim for the account (OD-27). The rules,
/// Functions and Storage make the same check.
bool hasSecondFactor(Map<String, dynamic>? claims) {
  final firebase = claims?['firebase'];
  return claims?['adminPasswordOnly'] == true ||
      (firebase is Map && firebase['sign_in_second_factor'] != null);
}

/// Pure access check, unit-testable without Firebase.
bool adminAccessAllowed(
    Map<String, dynamic>? claims, String module, bool superAdminOnly) {
  final role = claims?['adminRole'] as String?;
  if (role == null) return false;
  // Every authenticated Admin may manage their own account password;
  // this grants no module/data access by itself.
  if (module == 'account') return true;
  if (!hasSecondFactor(claims)) return false;
  if (role == 'superAdmin') return true;
  if (superAdminOnly) return false;
  final mods = claims?['adminModules'];
  if (mods is! List) return false;
  const aliases = {
    'dashboard': 'analytics',
    'approvals': 'workers',
    'bookings': 'requests',
    'customers': 'users',
  };
  return mods.contains(module) || mods.contains(aliases[module]);
}

/// Role gate. The real protection is on the server (Cloud Functions +
/// Firestore rules); this only hides screens the account may not open
/// (SRS FR-ADM-M1, M3). Access requires real admin claims on the
/// signed-in account; there is no preview bypass.
class AdminGate extends ConsumerWidget {
  const AdminGate(
      {super.key,
      required this.module,
      required this.builder,
      this.superAdminOnly = false});
  final String module;
  final WidgetBuilder builder;

  /// FR-ADM-M5: roles, system settings, fee/merchant settings and the
  /// audit log are SuperAdmin-only.
  final bool superAdminOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(adminClaimsProvider)
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, __) => const _AdminDenied(),
        data: (claims) {
          if (!adminAccessAllowed(claims, module, superAdminOnly)) {
            return _AdminDenied(
                needsFactor:
                    claims?['adminRole'] != null && !hasSecondFactor(claims));
          }
          AdminSession.role = claims?['adminRole'] as String?;
          final mods = claims?['adminModules'];
          AdminSession.modules =
              mods is List ? mods.map((e) => '$e').toList() : const [];
          AdminSession.email = adminBackendReady
              ? FirebaseAuth.instance.currentUser?.email
              : AdminSession.email;
          AdminSession.displayName = adminBackendReady
              ? FirebaseAuth.instance.currentUser?.displayName
              : AdminSession.displayName;
          return SecureScreen(child: Builder(builder: builder));
        },
      );
}

class _AdminDenied extends StatelessWidget {
  const _AdminDenied({this.needsFactor = false});

  /// An administrator who signed in without an authenticator code.
  final bool needsFactor;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Admin')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.shield_outlined,
                  size: 52, color: AppColors.primary),
              const SizedBox(height: 14),
              Text(
                  needsFactor
                      ? 'An authenticator code is needed.'
                      : 'This account does not have Admin access.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                  needsFactor
                      ? 'Sign in again with Admin login to use your code or '
                          'to set it up.'
                      : 'Access denied. Sign in with an account that has Admin '
                          'custom claims assigned by the platform owner.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 18),
              SizedBox(
                width: 280,
                child: PrimaryButton(
                    label: 'Admin login',
                    onPressed: () => context.go('/admin-login')),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: 280,
                child: OutlineButtonX(
                    label: 'Back to app',
                    icon: Icons.home_outlined,
                    onPressed: () => context.go('/home')),
              ),
            ]),
          ),
        ),
      );
}

/// Blocks screenshots/recents previews on Admin screens (FLAG_SECURE,
/// SRS FR-ADM-M8) and re-locks on background / 30-minute inactivity.
class SecureScreen extends StatefulWidget {
  const SecureScreen({super.key, required this.child});
  final Widget child;
  @override
  State<SecureScreen> createState() => _SecureState();
}

class _SecureState extends State<SecureScreen> with WidgetsBindingObserver {
  static const _ch = MethodChannel('hunar/secure');
  Timer? _expiryTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ch.invokeMethod('enable').catchError((_) {});
    if (AdminSession.expired) {
      AdminSession.lock();
    }
    // Idle expiry must bite even while the screen sits untouched:
    // rebuilds do not count as activity, so poll the clock.
    _expiryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!AdminSession.locked && AdminSession.expired) {
        AdminSession.lock();
        if (mounted) setState(() {});
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Backgrounding/tab-switching must not force another password
    // prompt; only the 30-minute inactivity expiry ends the session.
    if (state == AppLifecycleState.resumed && AdminSession.expired) {
      AdminSession.lock();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _ch.invokeMethod('disable').catchError((_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AdminSession.locked) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin mode locked')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.lock_outline,
                  size: 52, color: AppColors.primary),
              const SizedBox(height: 14),
              const Text('The Admin dashboard is locked.',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text(
                  'Your Admin session has expired. Please sign in again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 18),
              SizedBox(
                width: 280,
                child: PrimaryButton(
                    label: 'Sign in again',
                    trailing: Icons.lock_open_outlined,
                    // Re-entry always requires the Admin password;
                    // verified claims alone never reopen Admin mode.
                    onPressed: () => context.go('/admin-login')),
              ),
              const SizedBox(height: 10),
              TextButton(
                  onPressed: () {
                    AdminSession.leaveToCustomerView();
                    context.go('/home');
                  },
                  child: const Text('Back to app')),
            ]),
          ),
        ),
      );
    }
    // Only real pointer activity counts toward the inactivity
    // limit — never this build (streams/rebuilds used to reset
    // the 30-minute timeout forever).
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => AdminSession.touch(),
      child: widget.child,
    );
  }
}

// ------------------------------------------------------------ shared UI

PreferredSizeWidget adminBar(BuildContext context, String title,
        {String? subtitle,
        bool showBack = false,
        List<Widget> actions = const []}) =>
    PreferredSize(
      // Slim bar that still fits two lines at larger text sizes.
      preferredSize: Size.fromHeight(
          16 + MediaQuery.textScalerOf(context).scale(48).clamp(48, 96)),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primaryPressed],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              if (showBack)
                IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/admin/more');
                    }
                  },
                )
              else
                const SizedBox(width: 8),
              Expanded(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              height: 1.25,
                              fontWeight: FontWeight.w800)),
                      Text(
                          '${subtitle ?? adminRoleLabel(AdminSession.role)} • 30 min session',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12, height: 1.3)),
                    ]),
              ),
              ...actions,
              IconButton(
                tooltip: 'Lock Admin',
                icon: const Icon(Icons.lock_outline, color: Colors.white),
                onPressed: () {
                  AdminSession.lock();
                  context.go('/admin-login');
                },
              ),
            ]),
          ),
        ),
      ),
    );

Widget _adminPill(IconData i, String t) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
        color: Colors.white24, borderRadius: BorderRadius.circular(14)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(i, size: 14, color: Colors.white),
      const SizedBox(width: 6),
      Flexible(
          child: Text(t,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12)))
    ]));

class AdminNav extends StatelessWidget {
  const AdminNav({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) => NavLabelScale(
          child: NavigationBar(
        selectedIndex: index,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tint,
        onDestinationSelected: (i) => context.go([
          '/admin',
          '/admin/approvals',
          '/admin/payments',
          '/admin/support',
          '/admin/more'
        ][i]),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.grid_view),
              selectedIcon: Icon(Icons.grid_view, color: AppColors.primary),
              label: 'Dashboard'),
          NavigationDestination(
              icon: StreamBuilder<int>(
                  stream: pendingWorkerApprovalsCount(),
                  builder: (_, snap) {
                    final count = snap.data ?? 0;
                    return Badge(
                        isLabelVisible: count > 0,
                        label: Text('$count'),
                        child: const Icon(Icons.how_to_reg_outlined));
                  }),
              label: 'Approvals'),
          const NavigationDestination(
              icon: Icon(Icons.payments_outlined),
              selectedIcon: Icon(Icons.payments, color: AppColors.primary),
              label: 'Payments'),
          const NavigationDestination(
              icon: Icon(Icons.support_agent),
              selectedIcon: Icon(Icons.support_agent, color: AppColors.primary),
              label: 'Support'),
          const NavigationDestination(
              icon: Icon(Icons.more_horiz),
              selectedIcon: Icon(Icons.more_horiz, color: AppColors.primary),
              label: 'More'),
        ],
      ));
}

class AdminSectionTitle extends StatelessWidget {
  const AdminSectionTitle(this.text, {super.key, this.trailing, this.icon});
  final String text;
  final Widget? trailing;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Row(children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 9),
          if (icon != null) ...[
            Icon(icon, size: 19, color: AppColors.primary),
            const SizedBox(width: 7),
          ],
          Expanded(
              child: Text(text,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      letterSpacing: -0.2))),
          if (trailing != null) trailing!,
        ]),
      );
}

/// Display name for the Admin header: the account's own name when
/// set, otherwise a readable form of the email prefix, never raw
/// claim values.
String adminDisplayName({String? displayName, String? email}) {
  final name = displayName?.trim() ?? '';
  if (name.isNotEmpty) return name;
  final prefix = (email ?? '').split('@').first.trim();
  if (prefix.isEmpty) return 'Admin';
  return prefix
      .replaceAll(RegExp(r'[._-]+'), ' ')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');
}

/// Premium Admin profile header (dashboard, More, accounts and
/// settings): green gradient card, circle avatar with the Admin's
/// initial, name, email and role/module chips. Identity only —
/// gating still comes from claims via AdminGate/adminCan.
class AdminProfileHeader extends StatelessWidget {
  const AdminProfileHeader(
      {super.key,
      this.name,
      this.email,
      this.role,
      this.modulesCount,
      this.compact = false});
  final String? name;
  final String? email;
  final String? role;
  final int? modulesCount;

  /// Row layout (avatar left) for accounts/settings screens where
  /// the full centred header would push content below the fold.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final shownEmail = email ?? AdminSession.email;
    final shownName = adminDisplayName(
        displayName: name ?? AdminSession.displayName, email: shownEmail);
    final shownRole = adminRoleLabel(role ?? AdminSession.role);
    final count = modulesCount ?? AdminSession.modules.length;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryPressed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x330A5C35), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(children: [
          const Positioned(
              right: -34,
              top: -44,
              child:
                  CircleAvatar(radius: 64, backgroundColor: Color(0x1FFFFFFF))),
          const Positioned(
              right: 42,
              bottom: -52,
              child:
                  CircleAvatar(radius: 46, backgroundColor: Color(0x14FFFFFF))),
          if (compact)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.tint,
                    child: Text(shownName[0].toUpperCase(),
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryPressed)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(shownName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 3),
                        Text(shownEmail ?? 'Admin account',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12.5)),
                        const SizedBox(height: 9),
                        Wrap(spacing: 7, runSpacing: 7, children: [
                          _adminPill(Icons.shield_outlined, shownRole),
                          if (count > 0)
                            _adminPill(
                                Icons.grid_view_outlined, '$count modules'),
                        ]),
                      ]),
                ),
              ]),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                      color: Colors.white, shape: BoxShape.circle),
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor: AppColors.tint,
                    child: Text(shownName[0].toUpperCase(),
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryPressed)),
                  ),
                ),
                const SizedBox(height: 11),
                Text(shownName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2)),
                const SizedBox(height: 5),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.mail_outline,
                      size: 15, color: Colors.white70),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(shownEmail ?? 'Admin account',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                  ),
                ]),
                const SizedBox(height: 13),
                Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _adminPill(Icons.shield_outlined, shownRole),
                      if (count > 0)
                        _adminPill(Icons.grid_view_outlined, '$count modules'),
                      _adminPill(Icons.timer_outlined, 'Session 30 min'),
                    ]),
              ]),
            ),
        ]),
      ),
    );
  }
}

class AdminSearchField extends StatelessWidget {
  const AdminSearchField(
      {super.key, required this.onChanged, this.hint = 'Search'});
  final ValueChanged<String> onChanged;
  final String hint;
  @override
  Widget build(BuildContext context) => TextField(
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: const Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
}

class AdminKpiCard extends StatelessWidget {
  const AdminKpiCard(
      {super.key,
      required this.icon,
      required this.label,
      required this.value,
      this.warn = false,
      this.onTap});
  final IconData icon;
  final String label;
  final String value;
  final bool warn;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: warn ? const Color(0xFFFFFBF0) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: warn ? const Color(0xFFF3D9A4) : AppColors.border),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0F1F2937), blurRadius: 12, offset: Offset(0, 4)),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  // Also valid outside a fixed-height grid (Analytics).
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  colors: warn
                                      ? const [
                                          Color(0xFFFFE9BE),
                                          Color(0xFFFFF3D6)
                                        ]
                                      : const [
                                          AppColors.tint,
                                          Color(0xFFD9EFE2)
                                        ]),
                              borderRadius: BorderRadius.circular(13)),
                          child: Icon(icon,
                              size: 21,
                              color: warn
                                  ? const Color(0xFFB26A00)
                                  : AppColors.primary)),
                      const Spacer(),
                      Icon(
                          warn
                              ? Icons.priority_high_rounded
                              : Icons.north_east_rounded,
                          size: 17,
                          color: warn
                              ? const Color(0xFFB26A00)
                              : AppColors.textSecondary),
                    ]),
                    const SizedBox(height: 8),
                    Text(value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4)),
                    const SizedBox(height: 2),
                    Text(label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary)),
                  ]),
            ),
          ),
        ),
      );
}

/// Vertical bar chart drawn with containers (no chart dependency).
class AdminBarChart extends StatelessWidget {
  const AdminBarChart({super.key, required this.bars, this.height = 120});
  final List<(String, num)> bars;
  final double height;
  @override
  Widget build(BuildContext context) {
    final maxV = bars.fold<num>(1, (m, b) => b.$2 > m ? b.$2 : m);
    return SizedBox(
      height: height + 12 + MediaQuery.textScalerOf(context).scale(34),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (label, value) in bars)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text('${value.toInt()}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Container(
                    height: (height * (value / maxV)).clamp(4, height),
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 10.5, color: AppColors.textSecondary)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Horizontal labelled bars (e.g. requests by category).
class AdminHBar extends StatelessWidget {
  const AdminHBar(
      {super.key, required this.label, required this.value, required this.max});
  final String label;
  final num value;
  final num max;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          SizedBox(
              width: 104,
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: max <= 0 ? 0 : (value / max).clamp(0, 1).toDouble(),
                minHeight: 12,
                backgroundColor: AppColors.tint,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
              width: 36,
              child: Text('${value.toInt()}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700))),
        ]),
      );
}

class AdminStatusChip extends StatelessWidget {
  const AdminStatusChip(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
    // Labels used only in Admin first; stored statuses share one mapping
    // with the customer and professional screens.
    final tone = switch (s) {
      'paid' || 'fee waived' || 'visible' => AppTone.success,
      'payment rejected' || 'cancelled' || 'hidden' => AppTone.danger,
      _ => statusTone(s),
    };
    final (bg, fg) = (tone.background, tone.foreground);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Text(statusLabel(status),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class AdminVerifiedLine extends StatelessWidget {
  const AdminVerifiedLine(
      {super.key,
      required this.icon,
      required this.value,
      required this.verified});
  final IconData icon;
  final String value;
  final bool verified;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(children: [
          Icon(icon, size: 15, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 12.5),
                  overflow: TextOverflow.ellipsis)),
          Icon(verified ? Icons.verified : Icons.pending_outlined,
              size: 15,
              color: verified ? AppColors.primary : const Color(0xFF9A6B00)),
          const SizedBox(width: 3),
          Text(verified ? 'Verified' : 'Not verified',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: verified
                      ? AppColors.primaryPressed
                      : const Color(0xFF9A6B00))),
        ]),
      );
}

/// Contact line for a user/worker uid, read from `users/{uid}`.
/// Rules only allow this for admins; without permission it hides
/// itself instead of erroring. Private contact details never live on
/// the public worker document.
class AdminContactLine extends StatelessWidget {
  const AdminContactLine({super.key, required this.uid});
  final String uid;
  @override
  Widget build(BuildContext context) {
    if (!adminBackendReady) return const SizedBox.shrink();
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream:
          FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        final m = snap.data?.data();
        if (m == null) return const SizedBox.shrink();
        final email = m['email'] as String?;
        final mobile = m['mobile'] as String?;
        return Column(children: [
          if (email != null && email.isNotEmpty)
            AdminVerifiedLine(
                icon: Icons.email_outlined,
                value: email,
                verified: m['emailVerified'] == true),
          if (mobile != null && mobile.isNotEmpty)
            AdminVerifiedLine(
                icon: Icons.phone_android,
                value: mobile,
                verified: m['phoneVerified'] == true),
          if ((email == null || email.isEmpty) &&
              (mobile == null || mobile.isEmpty))
            const AdminVerifiedLine(
                icon: Icons.contact_mail_outlined,
                value: 'No contact on profile',
                verified: false),
        ]);
      },
    );
  }
}

/// One Firestore document as a plain map (with its `id` merged in),
/// the row shape every admin list renders.
typedef AdminRow = Map<String, dynamic>;

/// Genuine load-failure state for an admin module: plain message,
/// the real error code when known, and a Retry action. Shown instead
/// of any placeholder content when a stream/query fails or the
/// backend is not configured.
class AdminLoadError extends StatelessWidget {
  const AdminLoadError({
    super.key,
    this.title = 'Could not load',
    this.message,
    this.error,
    this.onRetry,
  });
  final String title;
  final String? message;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => FriendlyEmpty(
        icon: Icons.cloud_off_outlined,
        title: title,
        subtitle: [
          message ??
              'This data could not be loaded from the server. '
                  'Check your connection and try again.',
          if (error != null) friendlyAdminError(error!),
        ].join('\n'),
        actionLabel: onRetry == null ? null : 'Retry',
        onAction: onRetry,
      );
}

/// State shown when Firebase is not configured in this build, so no
/// real admin data can be read at all.
class AdminBackendUnavailable extends StatelessWidget {
  const AdminBackendUnavailable({super.key, this.onRetry});
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => AdminLoadError(
        title: 'Admin backend not configured',
        message: 'Firebase is not configured in this build, so live '
            'admin data cannot be loaded. Complete server setup and '
            'sign in with an admin account.',
        onRetry: onRetry,
      );
}

/// Live "Needs attention" counts for the Admin bell (dashboard
/// top bar) and the Needs attention section in Admin More:
/// worker approvals waiting, payments to review (fee payments +
/// wallet top-ups), open disputes and open support tickets.
class AdminNeedsAttention {
  const AdminNeedsAttention({
    this.approvals = 0,
    this.payments = 0,
    this.disputes = 0,
    this.tickets = 0,
  });
  final int approvals;
  final int payments;
  final int disputes;
  final int tickets;

  int get total => approvals + payments + disputes + tickets;

  /// Where tapping the bell goes: straight to the one queue that
  /// needs attention, otherwise the More section listing them all.
  String get tapRoute {
    final open = <String>[
      if (approvals > 0) '/admin/approvals',
      if (payments > 0) '/admin/payments',
      if (disputes > 0) '/admin/disputes',
      if (tickets > 0) '/admin/support',
    ];
    return open.length == 1 ? open.single : '/admin/more';
  }
}

/// Realtime needs-attention counts. Each queue is a bounded
/// (limit 99) snapshots listener, only for modules this admin may
/// open; a refused query counts as 0 instead of breaking the bell.
/// No backend (tests / unconfigured build) yields all zeros.
Stream<AdminNeedsAttention> adminNeedsAttentionCounts() {
  if (!adminBackendReady) {
    return Stream.value(const AdminNeedsAttention());
  }
  final db = FirebaseFirestore.instance;
  Stream<int> count(bool allowed, Query<Map<String, dynamic>> q) async* {
    if (!allowed) {
      yield 0;
      return;
    }
    try {
      await for (final snap in q.limit(99).snapshots()) {
        yield snap.docs.length;
      }
    } catch (e) {
      logLoadError('admin needs attention count', e);
      yield 0;
    }
  }

  final sources = <Stream<int>>[
    count(adminCan('approvals'),
        db.collection('workers').where('status', isEqualTo: 'under_review')),
    count(adminCan('payments'),
        db.collection('feePayments').where('status', isEqualTo: 'pending')),
    count(
        adminCan('payments'),
        db
            .collection('walletFundingRequests')
            .where('status', isEqualTo: 'pending')),
    count(adminCan('bookings'),
        db.collection('disputes').where('status', isEqualTo: 'open')),
    count(
        adminCan('support'),
        db
            .collection('supportTickets')
            .where('status', whereIn: ['open', 'pending', 'in_progress'])),
  ];
  final values = List<int>.filled(sources.length, 0);
  late StreamController<AdminNeedsAttention> controller;
  final subs = <StreamSubscription<int>>[];
  void emit() {
    if (!controller.isClosed) {
      controller.add(AdminNeedsAttention(
        approvals: values[0],
        payments: values[1] + values[2],
        disputes: values[3],
        tickets: values[4],
      ));
    }
  }

  controller = StreamController<AdminNeedsAttention>(
    onListen: () {
      emit();
      for (var i = 0; i < sources.length; i++) {
        subs.add(sources[i].listen((v) {
          values[i] = v;
          emit();
        }, onError: (_) {
          values[i] = 0;
          emit();
        }));
      }
    },
    onCancel: () async {
      for (final sub in subs) {
        await sub.cancel();
      }
      subs.clear();
    },
  );
  return controller.stream;
}

/// Notification bell for the Admin dashboard top bar: realtime
/// needs-attention total as a 1..9 / 9+ badge. Tap opens the one
/// open queue, or Admin More (Needs attention section) when
/// several queues — or none — need attention.
class AdminNeedsAttentionBell extends StatefulWidget {
  const AdminNeedsAttentionBell({super.key, this.counts, this.onTap});

  /// Injectable for tests; defaults to the live Firestore counts.
  final Stream<AdminNeedsAttention>? counts;

  /// Injectable for tests; defaults to routing by [tapRoute].
  final void Function(AdminNeedsAttention counts)? onTap;

  @override
  State<AdminNeedsAttentionBell> createState() =>
      _AdminNeedsAttentionBellState();
}

class _AdminNeedsAttentionBellState extends State<AdminNeedsAttentionBell> {
  late Stream<AdminNeedsAttention> _counts =
      widget.counts ?? adminNeedsAttentionCounts();

  @override
  void didUpdateWidget(AdminNeedsAttentionBell old) {
    super.didUpdateWidget(old);
    if (widget.counts != old.counts) {
      _counts = widget.counts ?? adminNeedsAttentionCounts();
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AdminNeedsAttention>(
        stream: _counts,
        builder: (context, snap) {
          final counts = snap.data ?? const AdminNeedsAttention();
          return IconButton(
            tooltip: counts.total > 0
                ? 'Needs attention (${counts.total})'
                : 'Needs attention',
            icon: Badge(
              isLabelVisible: counts.total > 0,
              label: Text(notificationBadgeLabel(counts.total)),
              child:
                  const Icon(Icons.notifications_outlined, color: Colors.white),
            ),
            onPressed: () {
              if (widget.onTap != null) {
                widget.onTap!(counts);
              } else if (counts.tapRoute == '/admin/disputes') {
                context.push(counts.tapRoute);
              } else {
                context.go(counts.tapRoute);
              }
            },
          );
        },
      );
}

/// "Needs attention" section shown in Admin More (moved off the
/// dashboard): one chip per open queue, tapping through to that
/// queue. Counts are the same realtime stream as the bell.
class AdminNeedsAttentionSection extends StatefulWidget {
  const AdminNeedsAttentionSection({super.key, this.counts});

  /// Injectable for tests; defaults to the live Firestore counts.
  final Stream<AdminNeedsAttention>? counts;

  @override
  State<AdminNeedsAttentionSection> createState() =>
      _AdminNeedsAttentionSectionState();
}

class _AdminNeedsAttentionSectionState
    extends State<AdminNeedsAttentionSection> {
  late Stream<AdminNeedsAttention> _counts =
      widget.counts ?? adminNeedsAttentionCounts();

  @override
  void didUpdateWidget(AdminNeedsAttentionSection old) {
    super.didUpdateWidget(old);
    if (widget.counts != old.counts) {
      _counts = widget.counts ?? adminNeedsAttentionCounts();
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<AdminNeedsAttention>(
        stream: _counts,
        builder: (context, snap) {
          final counts = snap.data ?? const AdminNeedsAttention();
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AdminSectionTitle('Needs attention',
                    icon: Icons.priority_high_rounded),
                if (counts.total == 0)
                  const Text('Nothing needs attention right now.',
                      style: TextStyle(color: AppColors.textSecondary))
                else
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    if (counts.approvals > 0)
                      ActionChip(
                        avatar: const Icon(Icons.how_to_reg_outlined, size: 17),
                        label: Text('${counts.approvals} approvals waiting'),
                        onPressed: () => context.go('/admin/approvals'),
                      ),
                    if (counts.payments > 0)
                      ActionChip(
                        avatar: const Icon(Icons.payments_outlined, size: 17),
                        label: Text('${counts.payments} payments to review'),
                        onPressed: () => context.go('/admin/payments'),
                      ),
                    if (counts.disputes > 0)
                      ActionChip(
                        avatar: const Icon(Icons.gavel_outlined, size: 17),
                        label: Text('${counts.disputes} open disputes'),
                        onPressed: () => context.push('/admin/disputes'),
                      ),
                    if (counts.tickets > 0)
                      ActionChip(
                        avatar: const Icon(Icons.confirmation_number_outlined,
                            size: 17),
                        label: Text('${counts.tickets} open tickets'),
                        onPressed: () => context.go('/admin/support'),
                      ),
                  ]),
              ]);
        },
      );
}

/// Module list tile used on Dashboard quick actions and More.
/// Live count of new workers waiting for approval (under_review),
/// shown as a 1, 2, 3... badge so Admin sees new workers at a glance.
Stream<int> pendingWorkerApprovalsCount() {
  if (!adminBackendReady) return Stream.value(0);
  return FirebaseFirestore.instance
      .collection('workers')
      .where('status', isEqualTo: 'under_review')
      .limit(99)
      .snapshots()
      .map((s) => s.docs.length);
}

/// Live count of trade applications waiting for a decision (FR-ADM-005).
Stream<int> pendingTradeApplicationsCount() {
  if (!adminBackendReady) return Stream.value(0);
  return FirebaseFirestore.instance
      .collection('tradeApplications')
      .where('status', isEqualTo: 'submitted')
      .limit(99)
      .snapshots()
      .map((s) => s.docs.length);
}

class AdminModuleTile extends StatelessWidget {
  const AdminModuleTile(
      {super.key,
      required this.icon,
      required this.title,
      this.subtitle,
      required this.route,
      this.superOnly = false,
      this.badgeCount});
  final IconData icon;
  final String title;
  final String? subtitle;
  final String route;
  final bool superOnly;

  /// Live badge (e.g. new workers); null = no badge stream.
  final Stream<int>? badgeCount;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                  color: AppColors.tint,
                  borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: subtitle == null
                ? (superOnly ? const Text('SuperAdmin only') : null)
                : Text(subtitle!),
            trailing: badgeCount == null
                ? const Icon(Icons.chevron_right,
                    color: AppColors.textSecondary)
                : StreamBuilder<int>(
                    stream: badgeCount,
                    builder: (_, snap) {
                      final count = snap.data ?? 0;
                      return Row(mainAxisSize: MainAxisSize.min, children: [
                        if (count > 0) Badge(label: Text('$count')),
                        const SizedBox(width: 6),
                        const Icon(Icons.chevron_right,
                            color: AppColors.textSecondary),
                      ]);
                    }),
            onTap: () => context.push(route),
          ),
        ),
      );
}

/// Plain profile/header label for an admin claim role: the owner
/// reads "Admin", never the raw claim value (`superAdmin`).
String adminRoleLabel(String? role) => switch (role) {
      null || '' => 'Admin',
      'superAdmin' => 'Admin',
      _ => statusLabel(
          role.replaceAllMapped(RegExp(r'(?<=[a-z])(?=[A-Z])'), (_) => ' ')),
    };

/// Registration-fee state for one worker, always visible to the
/// admin: Paid / Pending / Unpaid / Payment rejected / Fee waived,
/// with amount, method, reference and date when a payment exists.
/// Payments the server flags as simulated are labelled as such.
class AdminFeeStatusLine extends StatelessWidget {
  const AdminFeeStatusLine({super.key, required this.worker, this.payment});
  final Map<String, dynamic> worker;
  final Map<String, dynamic>? payment;

  @override
  Widget build(BuildContext context) {
    final fee = feeStatusInfo(worker, payment: payment);
    return _feeLine(fee);
  }
}

/// Same line for a feePayments row (fee review queue).
class AdminPaymentStatusLine extends StatelessWidget {
  const AdminPaymentStatusLine({super.key, required this.info});
  final FeeStatusInfo info;
  @override
  Widget build(BuildContext context) => _feeLine(info);
}

Widget _feeLine(FeeStatusInfo fee) {
  final bits = <String>[
    if (fee.amount != null) pkr(fee.amount!),
    if (fee.method.isNotEmpty) fee.method,
    if (fee.reference.isNotEmpty) 'Ref ${fee.reference}',
    if (fmtAdminDate(fee.date).isNotEmpty) fmtAdminDate(fee.date),
    if (fee.simulated) 'Simulated payment',
  ];
  return Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          const Text('Registration fee:',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          AdminStatusChip(fee.label),
          if (bits.isNotEmpty)
            Text(bits.join(' • '),
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
        ]),
  );
}

/// Fee line enriched with the worker's latest feePayments document
/// (amount/method/date). Reading payments needs the payments
/// module; without it the worker row's own fee state still shows,
/// so the admin always sees Paid/Pending/Unpaid.
class AdminWorkerFeeLine extends StatelessWidget {
  const AdminWorkerFeeLine({super.key, required this.worker});
  final Map<String, dynamic> worker;

  @override
  Widget build(BuildContext context) {
    final uid = '${worker['id'] ?? ''}';
    if (!adminBackendReady || uid.isEmpty) {
      return AdminFeeStatusLine(worker: worker, payment: null);
    }
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('feePayments')
          .where('workerId', isEqualTo: uid)
          .limit(10)
          .snapshots(),
      builder: (context, snap) {
        Map<String, dynamic>? latest;
        final docs = snap.data?.docs ?? const [];
        if (docs.isNotEmpty) {
          final rows = docs.map((d) => {...d.data(), 'id': d.id}).toList()
            ..sort((a, b) {
              final da = parseAdminDate(a['createdAt']);
              final db = parseAdminDate(b['createdAt']);
              if (da == null || db == null) return 0;
              return db.compareTo(da);
            });
          latest = rows.first;
        }
        return AdminFeeStatusLine(worker: worker, payment: latest);
      },
    );
  }
}

/// Module claim names an admin account can be granted (set by
/// Cloud Functions as `adminModules`).
const adminModuleNames = [
  'dashboard',
  'approvals',
  'payments',
  'users',
  'workers',
  'requests',
  'bookings',
  'categories',
  'locations',
  'support',
  'announcements',
  'analytics',
  'settings',
];

/// Admin role claim values (`adminRole`).
const adminRoleNames = [
  'superAdmin',
  'operations',
  'paymentsReviewer',
  'support',
  'analyst',
];

/// Whether the signed-in admin may open [module] (for menus).
bool adminCan(String module, {bool superOnly = false}) {
  if (AdminSession.role == 'superAdmin') return true;
  if (superOnly) return false;
  // Claim module names (set by Cloud Functions) and menu names for
  // the same area are accepted interchangeably, as in the rules.
  const aliases = {
    'users': 'customers',
    'customers': 'users',
    'requests': 'bookings',
    'bookings': 'requests',
    'workers': 'approvals',
    'approvals': 'workers',
    'announcements': 'support',
    'support': 'announcements',
    'analytics': 'dashboard',
    'dashboard': 'analytics',
  };
  return AdminSession.modules.contains(module) ||
      AdminSession.modules.contains(aliases[module]);
}
