import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'bidding_logic.dart';
import 'dispute_logic.dart';
import 'journey_logic.dart';
import 'lifecycle.dart';
import 'notifications.dart';
import '../widgets/states.dart' show logLoadError;
import '../widgets/widgets.dart' show pkr;
import 'wallet_logic.dart';
import 'transactions.dart';

/// Saves every change of a booking together with its request, its
/// quotation, the wallet and the ledger, or changes nothing. The
/// combinations come from lifecycle.dart and are enforced by
/// firestore.rules.
class BookingRepository {
  BookingRepository([FirebaseFirestore? db])
      : _db = db ?? FirebaseFirestore.instance;
  final FirebaseFirestore _db;

  String get _uid => FirebaseAuth.instance.currentUser?.uid ?? '';
  static Object get _now => FieldValue.serverTimestamp();

  DocumentReference<Map<String, dynamic>> _request(String id) =>
      _db.collection('requests').doc(id);
  DocumentReference<Map<String, dynamic>> _booking(String id) =>
      _db.collection('bookings').doc(id);
  DocumentReference<Map<String, dynamic>> _offer(String id) =>
      _db.collection('offers').doc(id);

  /// The customer selects one quotation (FR-CUS-023). Returns the new
  /// booking's ID. Other quotations are left alone: they are on standby
  /// while the request awaits the professional.
  Future<String> select({
    required String requestId,
    required String offerId,
  }) async {
    late Map<String, dynamic> winner;
    late String bookingId;
    await _db.runTransactionChecked((tx) async {
      final request = (await tx.get(_request(requestId))).data() ?? {};
      winner = (await tx.get(_offer(offerId))).data() ?? {};
      final settings =
          (await tx.get(_db.collection('settings').doc('system'))).data();
      final expires = request['expiresAt'];
      final block = acceptOfferBlockReason(
        request: {
          ...request,
          if (expires is Timestamp) 'expiresAt': expires.toDate(),
        },
        offer: winner,
        customerId: _uid,
        now: DateTime.now(),
      );
      if (block != null) throw StateError(block);
      final workerId = winner['workerId'] as String? ?? '';
      if (workerId.isEmpty ||
          workerId == _uid ||
          winner['requestId'] != requestId ||
          !quoteSelectable(winner, request)) {
        throw StateError('This quotation is no longer available.');
      }
      final attempt = requestAttempt(request) + 1;
      final bps = commissionBps(settings?['commissionBps']);
      final price = agreedBidPrice(winner);
      bookingId = bookingDocId(requestId, attempt);
      tx.set(
          _booking(bookingId),
          bookingDocShape(
            requestId: requestId,
            customerId: _uid,
            workerId: workerId,
            workerName: winner['workerName'] as String? ?? '',
            category: request['category'] as String? ?? '',
            agreedPrice: price,
            commissionBps: bps,
            commissionPaisa:
                commissionPaisa(agreedPricePkr: price.toInt(), bps: bps),
            offerId: offerId,
            scheduledAt: request['scheduledAt'],
            attempt: attempt,
            createdAt: _now,
          ));
      tx.update(_request(requestId), {
        'status': 'awaiting_professional',
        'statusUpdatedAt': _now,
        'bookingId': bookingId,
        'assignedWorkerId': workerId,
        'attempt': attempt,
      });
      tx.update(_offer(offerId), {'status': 'accepted'});
    });
    await sendNotification(
      userId: '${winner['workerId']}',
      type: 'offer_accepted',
      title: 'New booking received',
      body: '${winner['category'] ?? ''} • ${pkr(agreedBidPrice(winner))}. '
          'Tap to view and accept the booking.',
      requestId: requestId,
      bookingId: bookingId,
    );
    return bookingId;
  }

  /// Moves a booking. [expected] is the status on the user's screen; if
  /// it changed meanwhile, nothing is saved ('stale-booking').
  Future<void> change({
    required String bookingId,
    required String expected,
    required String to,
    String reason = '',
    bool stillNeeded = false,
  }) =>
      _db.runTransactionChecked((tx) async {
        final b = (await tx.get(_booking(bookingId))).data() ?? {};
        if (b['status'] != expected) throw StateError('stale-booking');
        final requestRef = _request('${b['requestId']}');
        final request = (await tx.get(requestRef)).data() ?? {};
        final writes = bookingChange(
          to: to,
          request: request,
          booking: b,
          byCustomer: b['customerId'] == _uid,
          reason: reason,
          stillNeeded: stillNeeded,
          now: _now,
        );
        final offerId = '${b['offerId'] ?? ''}';
        final offer = writes.offer == null || offerId.isEmpty
            ? null
            : (await tx.get(_offer(offerId))).data();
        final money = await _settle(tx, bookingId, b, to);

        tx.update(_booking(bookingId), {...writes.booking, ...money});
        if (writes.request != null) tx.update(requestRef, writes.request!);
        if (offer?['status'] == 'accepted') {
          tx.update(_offer(offerId), {'status': writes.offer});
        }
        if (to == 'disputed') {
          tx.set(_db.collection('disputes').doc(disputeDocId(bookingId)), {
            'bookingId': bookingId,
            'customerId': b['customerId'],
            'workerId': b['workerId'],
            'reason': reason,
            'status': 'open',
            'commissionState': 'deducted_frozen',
            'createdAt': _now,
          });
        }
      });

  /// Counts a completed booking once on the professional's own public
  /// profile (FR-CUS-007). Separate from the money, so it can never stop
  /// a completion; a missed one is counted when the booking is opened.
  Future<void> countJob(String bookingId) async {
    try {
      await _db.runTransactionChecked((tx) async {
        final b = (await tx.get(_booking(bookingId))).data() ?? {};
        if (!countsAsJob(b, _uid)) return;
        final profile = _db.collection('workers').doc(_uid);
        final w = (await tx.get(profile)).data();
        if (w == null) return;
        tx.update(profile, {
          'completedJobs': ((w['completedJobs'] as num?) ?? 0).toInt() + 1,
          'lastCountedBooking': bookingId,
        });
        tx.update(_booking(bookingId), {'jobCounted': true});
      });
    } catch (e) {
      logLoadError('count completed job', e);
    }
  }

  /// Wallet and ledger writes for one change. Returns the commission
  /// fields for the booking.
  Future<Map<String, dynamic>> _settle(Transaction tx, String bookingId,
      Map<String, dynamic> b, String to) async {
    if (to == 'disputed') return {'commissionState': 'deducted_frozen'};
    final reserved = b['commissionState'] == 'reserved';
    final type = switch (to) {
      'booked' => 'commission_reserve',
      'completed' => 'commission_deduction',
      'cancelled' when reserved => 'commission_release',
      _ => null,
    };
    if (type == null) return const {};
    // Never complete a booking whose commission was not reserved.
    if (to == 'completed' && !reserved) {
      throw StateError('commission-not-reserved');
    }
    final workerId = '${b['workerId']}';
    final price = ((b['agreedPrice'] as num?) ?? 0).toInt();
    var bps = ((b['commissionBps'] as num?) ?? 0).toInt();
    var commission = ((b['commissionPaisa'] as num?) ?? 0).toInt();
    if (to == 'booked') {
      final settings =
          (await tx.get(_db.collection('settings').doc('system'))).data();
      bps = commissionBps(settings?['commissionBps']);
      commission = commissionPaisa(agreedPricePkr: price, bps: bps);
    }
    final walletRef = _db.collection('wallets').doc(workerId);
    final before = WalletBalances.from((await tx.get(walletRef)).data());
    final after = switch (to) {
      'booked' => before.reserve(commission),
      'completed' => before.deduct(commission),
      _ => before.release(commission),
    };
    tx.set(
        walletRef,
        {
          'workerId': workerId,
          'availablePaisa': after.availablePaisa,
          'reservedPaisa': after.reservedPaisa,
          'currency': 'PKR',
          // The rules accept this wallet change only with the booking
          // change and ledger entry in the same transaction.
          'lastOp': type,
          'lastOpRef': bookingId,
          'updatedAt': _now,
        },
        SetOptions(merge: true));
    final ledger = _db.collection('walletTransactions');
    final entry = {
      'workerId': workerId,
      'currency': 'PKR',
      'status': 'completed',
      'reference': bookingId,
      'bookingId': bookingId,
      'actorId': _uid,
      'createdAt': _now,
    };
    tx.set(ledger.doc(ledgerDocId(bookingId, type)), {
      ...entry,
      'type': type,
      'amountPaisa': commission,
      'commissionBps': bps,
      'agreedPricePkr': price,
    });
    if (to == 'completed') {
      tx.set(ledger.doc(ledgerDocId(bookingId, 'earnings_record')), {
        ...entry,
        'type': 'earnings_record',
        'amountPaisa': price * 100,
      });
    }
    return {
      if (to == 'booked') ...{
        'commissionPaisa': commission,
        'commissionBps': bps,
        'commissionState': 'reserved',
      },
      if (to == 'completed') 'commissionState': 'deducted',
      if (to == 'cancelled') 'commissionState': 'released',
    };
  }

  /// Reopens a request after a decline or cancellation (FR-SYS-016).
  /// [matchedWorkerIds] are the professionals who match it now.
  Future<void> reopen({
    required String requestId,
    required List<String> matchedWorkerIds,
    int hours = defaultBidDurationHours,
  }) =>
      _db.runTransactionChecked((tx) async {
        final request = (await tx.get(_request(requestId))).data() ?? {};
        if (request['status'] != 'action_needed') {
          throw StateError('This request was already updated.');
        }
        tx.update(
            _request(requestId),
            reopenFields(
              request: request,
              matchedWorkerIds: matchedWorkerIds,
              expiresAt: Timestamp.fromDate(bidDeadline(DateTime.now(), hours)),
              now: _now,
            ));
      });

  /// Brings a request left behind by an older app into line with its
  /// booking, and tells the professionals who were not selected once a
  /// booking is confirmed (FR-SYS-015). Safe to repeat; failures are
  /// logged and tried again next time.
  Future<void> tidy(String bookingId, Map<String, dynamic> booking) async {
    if (countsAsJob(booking, _uid)) await countJob(bookingId);
    try {
      final requestRef = _request('${booking['requestId'] ?? ''}');
      final request = (await requestRef.get()).data();
      if (request == null) return;
      final fix = requestCorrection(
          bookingId: bookingId, request: request, booking: booking, now: _now);
      if (fix != null) await requestRef.update(fix);
      if (booking['customerId'] != _uid ||
          request['bookingId'] != bookingId ||
          requestStatusForBooking('${booking['status']}') != 'booked') {
        return;
      }
      final offers = await _db
          .collection('offers')
          .where('requestId', isEqualTo: requestRef.id)
          .limit(100)
          .get();
      for (final d in offers.docs) {
        final o = d.data();
        if (!bidActive(o) || o['workerId'] == booking['workerId']) continue;
        await d.reference.update({'status': 'not_selected'});
        await sendNotification(
          userId: '${o['workerId']}',
          type: 'offer_declined',
          title: 'Another professional was selected',
          body: 'Your quotation for ${o['category'] ?? 'this request'} '
              'was not selected.',
          requestId: requestRef.id,
          dedupeEvent: 'not_selected_$bookingId',
        );
      }
    } catch (e) {
      logLoadError('tidy request', e);
    }
  }

  /// [tidy] for the customer's recent bookings, when My requests opens.
  Future<void> tidyAll() async {
    if (_uid.isEmpty) return;
    try {
      final bookings = await _db
          .collection('bookings')
          .where('customerId', isEqualTo: _uid)
          .limit(100)
          .get();
      for (final d in bookings.docs) {
        await tidy(d.id, d.data());
      }
    } catch (e) {
      logLoadError('tidy requests', e);
    }
  }

  /// Tells professionals with an active quotation about a change
  /// (FR-CUS-019).
  Future<void> notifyQuoting(
      String requestId, String title, String body) async {
    try {
      final offers = await _db
          .collection('offers')
          .where('requestId', isEqualTo: requestId)
          .limit(100)
          .get();
      for (final d in offers.docs.where((d) => bidActive(d.data()))) {
        await sendNotification(
          userId: '${d.data()['workerId']}',
          type: 'request_updated',
          title: title,
          body: body,
          requestId: requestId,
          dedupeEvent: '${DateTime.now().millisecondsSinceEpoch}',
        );
      }
    } catch (e) {
      logLoadError('notify quoting professionals', e);
    }
  }
}
