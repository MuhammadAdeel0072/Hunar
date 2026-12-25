import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../auth/profile_sync.dart' show SharedPrefsPendingProfileStore;
import 'local_profile.dart';

/// Account deletion, order-safe on Spark (no server cascade):
///
/// 1. Reauthenticate (password) — abort before touching anything.
/// 2. Block while money/work is live: active booking, open
///    request, pending offer, non-zero wallet balance.
/// 3. Deactivate FIRST: workers/{uid} -> status 'deleted',
///    available false (leaves public search immediately), then
///    users/{uid} -> status 'deleted' (rules block every new
///    marketplace/financial write for a deleted account).
/// 4. Delete device tokens + presence, then the worker/user docs
///    (rules allow self-delete only from the deleted state).
/// 5. Clear on-device profile/pending-profile data.
/// 6. Delete the Firebase Auth user LAST.
///
/// A failure after step 3 leaves a non-discoverable, non-writing
/// account that can sign in and retry — never a live approved
/// worker with no login (the old flow deleted Auth while the
/// approved worker document stayed public). Chats, booking/wallet
/// history and reviews are retained for the counterparty and
/// audit; deleting those needs a trusted server (Blaze) and the
/// UI says so.
const activeBookingStatuses = [
  'awaiting_acceptance',
  'booked',
  'on_the_way',
  'in_progress',
  'disputed',
];

/// Pure blocker check, unit-testable.
String? deletionBlocker({
  required int activeBookings,
  required int openRequests,
  required int pendingOffers,
  required int walletAvailablePaisa,
  required int walletReservedPaisa,
}) {
  if (activeBookings > 0) {
    return 'You have an active booking. Finish or cancel it before '
        'deleting your account.';
  }
  if (openRequests > 0) {
    return 'You have an open request. Cancel it before deleting '
        'your account.';
  }
  if (pendingOffers > 0) {
    return 'You have pending offers. Withdraw them before deleting '
        'your account.';
  }
  if (walletReservedPaisa != 0) {
    return 'Commission is reserved for a booking. It must settle '
        'before your account can be deleted.';
  }
  if (walletAvailablePaisa != 0) {
    return 'Your wallet balance is not zero. Please contact support '
        'so the balance is settled before deletion.';
  }
  return null;
}

class AccountDeletionException implements Exception {
  AccountDeletionException(this.message);
  final String message;
  @override
  String toString() => message;
}

Future<void> deleteMyAccount({required String password}) async {
  final user = FirebaseAuth.instance.currentUser;
  final email = user?.email;
  if (user == null || email == null || email.isEmpty) {
    throw AccountDeletionException(
        'Please log in again, then delete your account.');
  }
  // 1. Prove the password before anything is touched.
  try {
    await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password));
  } on FirebaseAuthException catch (e) {
    throw AccountDeletionException(e.code == 'too-many-requests'
        ? 'Too many attempts. Please wait a while and try again.'
        : e.code == 'network-request-failed'
            ? 'No internet connection. Nothing was deleted.'
            : 'Wrong password. Nothing was deleted.');
  }
  final uid = user.uid;
  final db = FirebaseFirestore.instance;

  // 2. Live work / money blocks deletion.
  Future<int> countWhere(
      String collection, String field, List<String> statuses) async {
    final snap = await db
        .collection(collection)
        .where(field, isEqualTo: uid)
        .where('status', whereIn: statuses)
        .limit(1)
        .get();
    return snap.docs.length;
  }

  final wallet = (await db.collection('wallets').doc(uid).get()).data();
  final blocker = deletionBlocker(
    activeBookings: await countWhere(
            'bookings', 'customerId', activeBookingStatuses) +
        await countWhere('bookings', 'workerId', activeBookingStatuses),
    openRequests:
        await countWhere('requests', 'customerId', ['open', 'offered']),
    pendingOffers:
        await countWhere('offers', 'workerId', ['pending', 'countered']),
    walletAvailablePaisa:
        ((wallet?['availablePaisa'] as num?) ?? 0).toInt(),
    walletReservedPaisa: ((wallet?['reservedPaisa'] as num?) ?? 0).toInt(),
  );
  if (blocker != null) throw AccountDeletionException(blocker);

  // 3. Deactivate first (worker leaves search at once).
  final workerRef = db.collection('workers').doc(uid);
  final worker = (await workerRef.get()).data();
  if (worker != null && worker['status'] != 'deleted') {
    await workerRef.update({
      'status': 'deleted',
      'available': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
  final userRef = db.collection('users').doc(uid);
  final profile = (await userRef.get()).data();
  if (profile != null && profile['status'] != 'deleted') {
    await userRef.update({
      'status': 'deleted',
      'statusUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  // 4. Tokens, presence, then the profile documents.
  final tokens = await userRef.collection('deviceTokens').get();
  for (final t in tokens.docs) {
    await t.reference.delete();
  }
  await db.collection('presence').doc(uid).delete().catchError((_) {});
  if (worker != null) {
    for (final d in ['location', 'requests', 'identity']) {
      await workerRef.collection('private').doc(d).delete();
    }
    final trades = await db
        .collection('tradeApplications')
        .where('workerId', isEqualTo: uid)
        .get();
    for (final t in trades.docs) {
      await t.reference.delete();
    }
    await workerRef.delete();
  }
  if (profile != null) await userRef.delete();

  // 5. On-device data.
  await SharedPrefsPendingProfileStore().clear();
  await LocalProfile.instance.resetForTest();

  // 6. Auth user last.
  try {
    await user.delete();
  } on FirebaseAuthException {
    throw AccountDeletionException(
        'Your profile has been removed and is no longer visible. '
        'Please log in once more to finish deleting the login.');
  }
}
