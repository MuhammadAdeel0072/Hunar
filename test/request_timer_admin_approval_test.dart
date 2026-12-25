import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';
import 'package:hunar_near_me/core/data/request_age.dart';

void main() {
  group('waiting elapsed timer', () {
    final t0 = DateTime(2026, 12, 15, 14);
    test('counts up, then no-one-accepted state, never remaining', () {
      expect(
          waitingAgeLabel(t0, t0.add(const Duration(seconds: 30))), '30s ago');
      expect(
          waitingAgeLabel(t0, t0.add(const Duration(minutes: 1))), '1 min ago');
      expect(waitingAgeLabel(t0, t0.add(const Duration(minutes: 14))),
          '14 min ago');
      expect(waitingAgeLabel(t0, t0.add(const Duration(minutes: 15))),
          'No one accepted this request');
      expect(
          waitingAgeLabel(t0, t0.add(const Duration(hours: 23))), 'No one accepted this request');
    });
    test('bidding deadline label counts down to Expired', () {
      expect(bidTimeRemaining(null, t0), '');
      expect(
          bidTimeRemaining(
              t0.add(const Duration(days: 1, hours: 2)), t0),
          '1d 2h left');
      expect(
          bidTimeRemaining(
              t0.add(const Duration(hours: 3, minutes: 5)), t0),
          '3h 5m left');
      expect(bidTimeRemaining(t0.add(const Duration(minutes: 9)), t0),
          '9m left');
      expect(bidTimeRemaining(t0.subtract(const Duration(seconds: 1)), t0),
          'Expired');
    });
    test('customer screen shows deadline, extension and waiting age', () {
      final src =
          File('lib/features/request/request_screens.dart').readAsStringSync();
      expect(src, contains('bidTimeRemaining('));
      expect(src, contains('Extend bidding by 24 hours'));
      expect(src, contains('canExtendRequest('));
      expect(src, contains('waitingAgeLabel'));
      expect(
          src, contains('No one accepted your request — increase the amount'));
      expect(src, contains("'Increase amount'"));
    });
  });
  test('admin approval UI consistent structure', () {
    final src =
        File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(src, contains('Pending worker applications'));
    expect(src, contains('waiting for review'));
    expect(src, contains('Approve worker'));
    expect(src, contains('Request info'));
    expect(src, contains('BorderRadius.circular(18)'));
    expect(src, contains('Loading worker applications'));
  });
}
