import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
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
    test('customer request screens show no countdown', () {
      final src =
          File('lib/features/request/request_screens.dart').readAsStringSync();
      expect(src, isNot(contains('bidTimeRemaining')));
      expect(src, isNot(contains('Extend bidding')));
      expect(src, isNot(contains('h left')));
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
