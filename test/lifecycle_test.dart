// Request, booking and quotation states (FR-SYS-014 to 018, FR-CUS-020,
// 023 to 025, 034, FR-PRO-020, 027). The same expected writes are
// checked against the database rules in rules-tests/lifecycle.test.mjs.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/booking_logic.dart';
import 'package:hunar_near_me/core/data/lifecycle.dart';

void main() {
  final cases =
      (jsonDecode(File('test-vectors/lifecycle.json').readAsStringSync())
          as Map<String, dynamic>)['cases'] as List;

  for (final c in cases.cast<Map<String, dynamic>>()) {
    test('writes: ${c['name']}', () {
      final byCustomer = c['actor'] == 'customer';
      final writes = bookingChange(
        to: c['to'] as String,
        request: (c['request'] as Map).cast(),
        booking: {'status': c['booking'], 'workerId': 'w1'},
        byCustomer: byCustomer,
        reason: c['reason'] as String? ?? '',
        stillNeeded: c['stillNeeded'] == true,
        now: r'$now',
      );
      final expected = c['writes'] as Map;
      expect(writes.request, expected['request']);
      expect(writes.booking, expected['booking']);
      expect(writes.offer, expected['offer']);
      expect(
          bookingTransitionAllowed(
              from: c['booking'] as String,
              to: c['to'] as String,
              isCustomer: byCustomer,
              isWorker: !byCustomer),
          isTrue);
    });
  }

  test('the professional declines; only the customer withdraws a selection',
      () {
    bool allowed(bool customer) => bookingTransitionAllowed(
        from: 'awaiting_acceptance',
        to: 'cancelled',
        isCustomer: customer,
        isWorker: !customer);
    expect(allowed(true), isTrue);
    expect(allowed(false), isFalse);
  });

  test('booking IDs: the first attempt keeps the old form', () {
    expect(bookingDocId('r1'), 'booking_r1');
    expect(bookingDocId('r1', 2), 'booking_r1_2');
    expect(requestAttempt({}), 0);
    expect(requestAttempt({'bookingId': 'booking_r1'}), 1);
    expect(requestAttempt({'bookingId': 'x', 'attempt': 3}), 3);
  });

  test('quotations: standby, not selected and selectable again', () {
    const quote = {'status': 'pending'};
    String seen(String request, {int round = 1}) =>
        quoteStatusFor(quote, {'status': request, 'round': round});
    expect(seen('open'), 'pending');
    expect(seen('awaiting_professional'), 'standby');
    expect(seen('booked'), 'not_selected');
    expect(seen('completed'), 'not_selected');
    expect(seen('cancelled'), 'cancelled');
    expect(seen('action_needed'), 'pending');
    expect(seen('action_needed', round: 2), 'not_selected');
    expect(quoteStatusFor({'status': 'withdrawn'}, {'status': 'booked'}),
        'withdrawn');

    bool can(String request, {int round = 1}) =>
        quoteSelectable(quote, {'status': request, 'round': round});
    expect(can('open'), isTrue);
    expect(can('action_needed'), isTrue);
    expect(can('action_needed', round: 2), isFalse);
    expect(can('awaiting_professional'), isFalse);
    expect(can('booked'), isFalse);
  });

  test('a request left behind by an older app is corrected', () {
    Map<String, dynamic>? fix(String request, String booking,
            {String commission = 'none'}) =>
        requestCorrection(
          bookingId: 'booking_r1',
          request: {'status': request, 'bookingId': 'booking_r1'},
          booking: {'status': booking, 'commissionState': commission},
          now: 'now',
        );
    expect(fix('booked', 'completed')?['status'], 'completed');
    expect(fix('booked', 'declined'),
        {'status': 'action_needed', 'statusUpdatedAt': 'now'});
    expect(fix('booked', 'cancelled', commission: 'released')?['round'], 2);
    expect(fix('completed', 'disputed')?['status'], 'disputed');
    expect(fix('booked', 'in_progress'), isNull);
    expect(fix('booked', 'awaiting_acceptance'), isNull);
    expect(fix('cancelled', 'cancelled'), isNull);
    expect(fix('open', 'declined'), isNull);
  });

  test('reopening leaves out everyone who declined', () {
    final f = reopenFields(
      request: {
        'declinedWorkerIds': ['w1'],
      },
      matchedWorkerIds: ['w1', 'w2'],
      expiresAt: 'later',
      now: 'now',
    );
    expect(f['notifiedWorkerIds'], ['w2']);
    expect(f['notifiedCount'], 1);
    expect(f['status'], 'open');
    expect(f.containsKey('description'), isFalse);
  });

  test('My requests shows the true state once', () {
    final now = DateTime(2027);
    String label(String s) => myRequestStatusLabel({'status': s}, now);
    expect(label('awaiting_professional'), 'Awaiting professional');
    expect(label('action_needed'), 'Action needed');
    expect(label('booked'), 'Booked');
    expect(label('completed'), 'Done');
    for (final s in [
      'open',
      'awaiting_professional',
      'action_needed',
      'booked',
      'completed',
      'disputed',
      'cancelled',
      'expired',
    ]) {
      final tabs = myRequestTabs
          .skip(1)
          .where((t) => myRequestTabMatches(t, {'status': s}, now));
      expect(tabs.length, 1, reason: s);
    }
  });
}
