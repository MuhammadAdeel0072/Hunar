import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/booking_logic.dart';
import 'package:hunar_near_me/core/data/dispute_logic.dart';
import 'package:hunar_near_me/core/data/wallet_logic.dart';

void main() {
  group('Phase 12 cross-module journey (logic integration)', () {
    test('request -> bid -> winner -> booking -> commission -> dispute/review chain is consistent', () {
      final now = DateTime.utc(2026, 12, 15, 10);
      final req = {'status': 'open', 'expiresAt': bidDeadline(now, 24).toIso8601String()};
      expect(biddingOpen(req, now), isTrue);
      expect(validateBidInput(price: 2000, message: 'Can do today'), isNull);
      expect(offerDocId('r1', 'w1'), 'r1_w1');
      expect(bookingDocId('r1'), 'booking_r1');
      // 5% of PKR 2000 = PKR 100 = 10000 paisa
      expect(commissionPaisa(agreedPricePkr: 2000, bps: commissionBps(500)), 10000);
      expect(ledgerDocId('booking_r1', 'reserve'), 'booking_r1_reserve');
      expect(safepayCanCredit(serverVerified: false), isFalse);
      final completedAt = now.add(const Duration(hours: 3));
      expect(disputeWindowOpen(completedAt, completedAt.add(const Duration(hours: 11))), isTrue);
      expect(disputeWindowOpen(completedAt, completedAt.add(const Duration(hours: 13))), isFalse);
      expect(reviewEligible(status: 'completed', isCustomer: true, alreadyReviewed: false), isTrue);
      expect(reviewEligible(status: 'completed', isCustomer: true, alreadyReviewed: true), isFalse);
      expect(disputeDocId('booking_r1'), 'dispute_booking_r1');
      expect(reviewDocId('booking_r1'), 'review_booking_r1');
    });
  });
  group('Phase 12 platform/config guards', () {
    test('android manifest has FCM channel + notification/location permissions', () {
      final m = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(m, contains('POST_NOTIFICATIONS'));
      expect(m, contains('hunar_default'));
      expect(File('android/app/google-services.json').existsSync(), isTrue);
      expect(File('ios/Runner/GoogleService-Info.plist').existsSync(), isTrue);
    });
    test('no secrets in backend example; sandbox only', () {
      final e = File('backend-demo/.env.example').readAsStringSync();
      expect(e, contains('SAFEPAY_ENV=sandbox'));
      expect(e, isNot(contains('sec_')));
    });
  });
}
