import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/dispute_logic.dart';

void main() {
  final completed = DateTime.utc(2026, 12, 15, 10);
  test('dispute timing + authorization', () {
    expect(canRaiseDispute(status: 'completed', isCustomer: true, completedAt: completed, now: completed.add(const Duration(hours: 11, minutes: 59)), reason: 'bad'), isTrue);
    expect(canRaiseDispute(status: 'completed', isCustomer: true, completedAt: completed, now: completed.add(const Duration(hours: 12, minutes: 1)), reason: 'bad'), isFalse);
    expect(canRaiseDispute(status: 'completed', isCustomer: false, completedAt: completed, now: completed, reason: 'bad'), isFalse);
    expect(canRaiseDispute(status: 'disputed', isCustomer: true, completedAt: completed, now: completed, reason: 'again'), isFalse);
    expect(validDisputeReason('  '), isFalse);
  });
  test('deterministic ids prevent duplicates', () {
    expect(disputeDocId('b1'), 'dispute_b1');
    expect(reviewDocId('b1'), 'review_b1');
  });
  test('admin decision validation', () {
    expect(canDecideDispute('open', 'customer_upheld', 'evidence'), isTrue);
    expect(canDecideDispute('decided', 'customer_upheld', 'evidence'), isFalse);
    expect(canDecideDispute('open', 'refund', 'evidence'), isFalse);
    expect(canDecideDispute('open', 'no_action', ''), isFalse);
  });
  test('review eligibility + validation + aggregate', () {
    expect(reviewEligible(status: 'completed', isCustomer: true, alreadyReviewed: false), isTrue);
    expect(reviewEligible(status: 'completed', isCustomer: true, alreadyReviewed: true), isFalse);
    expect(reviewEligible(status: 'booked', isCustomer: true, alreadyReviewed: false), isFalse);
    expect(reviewEligible(status: 'completed', isCustomer: false, alreadyReviewed: false), isFalse);
    expect(validReview(5, 'great'), isTrue);
    expect(validReview(0, 'x'), isFalse);
    expect(validReview(6, 'x'), isFalse);
    expect(averageRating([5, 4, 4]), 4.3);
  });
  test('rules guards', () {
    final r = File('firestore.rules').readAsStringSync();
    expect(r, contains("id == 'dispute_' + request.resource.data.bookingId"));
    expect(r, contains("id == 'review_' + request.resource.data.bookingId"));
    expect(r, contains("hasModule('bookings')"));
    expect(r, contains("'customer_upheld', 'professional_upheld', 'no_action'"));
    expect(r, isNot(contains('match /disputes/{id} { allow read, write: if false; }')));
  });
}
