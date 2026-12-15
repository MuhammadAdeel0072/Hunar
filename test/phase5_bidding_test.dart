import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';

void main() {
  final now = DateTime(2026, 12, 15, 12);
  Map<String, dynamic> req({String status = 'open', DateTime? exp}) => {
        'status': status,
        'customerId': 'cust1',
        'category': 'Electrician',
        'notifiedWorkerIds': ['w1', 'w2'],
        'expiresAt': exp ?? now.add(const Duration(hours: 24)),
      };
  final worker = {
    'status': 'approved',
    'mainTrade': 'Electrician',
    'categories': ['Electrician', 'Plumber'],
  };

  group('duration presets and expiry (FR-BID-010)', () {
    test('default 24h, presets sanitized', () {
      expect(bidDurationPresets(null), [24]);
      expect(bidDurationPresets([12, 24, 48, 0, 999, 'x']), [12, 24, 48]);
      expect(defaultBidHours(48, [24, 48]), 48);
      expect(defaultBidHours(7, [24, 48]), 24);
      expect(bidDeadline(now, 24), now.add(const Duration(hours: 24)));
    });
    test('expired open request is effectively expired, bidding closed', () {
      final r = req(exp: now.subtract(const Duration(minutes: 1)));
      expect(requestExpired(r, now), isTrue);
      expect(effectiveRequestStatus(r, now), 'expired');
      expect(biddingOpen(r, now), isFalse);
    });
    test('one extension only, +24h', () {
      expect(canExtendRequest(req(), now), isTrue);
      expect(canExtendRequest({...req(), 'extensionUsed': true}, now), isFalse);
      expect(canExtendRequest(req(exp: now.subtract(const Duration(hours: 1))), now),
          isFalse);
      expect(extendedDeadline(now), now.add(const Duration(hours: 24)));
    });
  });

  group('customer request validation (FR-REQ-001/002)', () {
    test('invalid inputs rejected', () {
      expect(validateRequestInput(category: '', description: 'fix fan', hasLocation: true, price: 500), isNotNull);
      expect(validateRequestInput(category: 'Electrician', description: 'hi', hasLocation: true, price: 500), isNotNull);
      expect(validateRequestInput(category: 'Electrician', description: 'fix fan', hasLocation: false, price: 500), isNotNull);
      expect(validateRequestInput(category: 'Electrician', description: 'fix fan', hasLocation: true, price: 0), isNotNull);
      expect(validateRequestInput(category: 'Electrician', description: 'fix fan', hasLocation: true, price: 500, scheduledAt: now.subtract(const Duration(days: 1)), now: now), isNotNull);
      expect(validateRequestInput(category: 'Electrician', description: 'fix fan', hasLocation: true, price: 500, now: now), isNull);
    });
  });

  group('professional bidding eligibility (FR-BID-001/002)', () {
    test('approved category-matched notified pro can bid', () {
      expect(canBid(worker: worker, request: req(), workerId: 'w1', now: now), isTrue);
    });
    test('pending/suspended/own/expired/cancelled/wrong-category cannot', () {
      expect(canBid(worker: {...worker, 'status': 'pending'}, request: req(), workerId: 'w1', now: now), isFalse);
      expect(canBid(worker: {...worker, 'status': 'suspended'}, request: req(), workerId: 'w1', now: now), isFalse);
      expect(canBid(worker: worker, request: req(), workerId: 'cust1', now: now), isFalse);
      expect(canBid(worker: worker, request: req(exp: now.subtract(const Duration(hours: 1))), workerId: 'w1', now: now), isFalse);
      expect(canBid(worker: worker, request: req(status: 'cancelled'), workerId: 'w1', now: now), isFalse);
      expect(canBid(worker: {...worker, 'mainTrade': 'Painter', 'categories': ['Painter']}, request: req(), workerId: 'w1', now: now), isFalse);
      expect(canBid(worker: worker, request: req(), workerId: 'w9', now: now), isFalse);
    });
    test('bid validation and deterministic ids prevent duplicates', () {
      expect(validateBidInput(price: 0), isNotNull);
      expect(validateBidInput(price: null), isNotNull);
      expect(validateBidInput(price: 800, message: 'x' * 1001), isNotNull);
      expect(validateBidInput(price: 800, message: 'ok'), isNull);
      expect(offerDocId('r1', 'w1'), 'r1_w1');
      expect(bookingDocId('r1'), 'booking_r1');
    });
  });

  group('counteroffer consent (FR-BID-006/007)', () {
    test('unaccepted counter never becomes booking price', () {
      expect(agreedBidPrice({'price': 1000, 'counterPrice': 700, 'status': 'countered'}), 1000);
      expect(agreedBidPrice({'price': 700, 'counterPrice': 700, 'counterAccepted': true}), 700);
    });
    test('chat only after bid, closed for losers', () {
      expect(chatAvailableForBid(null), isFalse);
      expect(chatAvailableForBid({'status': 'pending'}), isTrue);
      expect(chatAvailableForBid({'status': 'accepted'}), isTrue);
      expect(chatAvailableForBid({'status': 'not_selected'}), isFalse);
      expect(chatAvailableForBid({'status': 'withdrawn'}), isFalse);
    });
  });

  group('atomic one winner (FR-BID-008/009)', () {
    test('exactly one accepted, others not_selected', () {
      final plan = winnerSelectionPlan(offers: [
        (id: 'a', data: {'status': 'pending'}),
        (id: 'b', data: {'status': 'countered'}),
        (id: 'c', data: {'status': 'withdrawn'}),
      ], winnerOfferId: 'b');
      expect(plan, {'a': 'not_selected', 'b': 'accepted'});
    });
    test('withdrawn/unknown winner rejected', () {
      expect(() => winnerSelectionPlan(offers: [(id: 'a', data: {'status': 'withdrawn'})], winnerOfferId: 'a'), throwsStateError);
      expect(() => winnerSelectionPlan(offers: const [], winnerOfferId: 'x'), throwsStateError);
    });
  });

  group('source and rules guards', () {
    final rules = File('firestore.rules').readAsStringSync();
    test('rules enforce extension, deterministic bid/booking, expiry', () {
      expect(rules, contains("duration.value(24, 'h')"));
      expect(rules, contains("id == request.resource.data.requestId + '_' + request.auth.uid"));
      expect(rules, contains("id == 'booking_' + request.resource.data.requestId"));
      expect(rules, contains("'not_selected'"));
      expect(rules, contains('counterAccepted'));
    });
    test('no demo substitution on request publish, transaction used', () {
      final reqSrc = File('lib/features/request/request_screens.dart').readAsStringSync();
      expect(reqSrc, isNot(contains('a demo request is running')));
      expect(reqSrc, contains('bidDurationPresets'));
      final journey = File('lib/features/journey/journey_screens.dart').readAsStringSync();
      expect(journey, contains('runTransaction'));
      expect(journey, contains('agreedBidPrice'));
      final workerSrc = File('lib/features/worker/worker_screens.dart').readAsStringSync();
      expect(workerSrc, contains('MyBidsScreen'));
      expect(workerSrc, contains('offerDocId'));
    });
  });
}
