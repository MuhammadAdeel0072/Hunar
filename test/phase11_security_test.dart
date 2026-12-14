import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final rules = File('firestore.rules').readAsStringSync();
  group('Phase 11 rules hardening guards', () {
    test('deny-by-default catch-all and server-only collections', () {
      expect(rules, contains('match /{document=**} { allow read, write: if false; }'));
      expect(rules, contains('match /adminSecrets/{uid} { allow read, write: if false; }'));
      expect(rules, contains('match /transactions/{id} { allow read, write: if false; }'));
      expect(rules.contains('allow read, write: if true'), isFalse);
      expect(rules.contains('allow write: if true'), isFalse);
    });
    test('email-only verification and claim-only admin', () {
      expect(rules, contains('function contactVerified() { return emailVerified(); }'));
      expect(rules, contains("request.auth.token.adminRole"));
      expect(rules, contains("hasAny(['adminRole', 'adminModules', 'isAdmin'])"));
    });
    test('phase 11 validation caps present', () {
      expect(rules, contains('commissionBps <= 5000'));
      expect(rules, contains("hasOnly(['token', 'platform', 'updatedAt'])"));
      expect(rules, contains('amountPaisa <= 1000000000'));
      expect(rules, contains("request.resource.data.get('createdAt', null) == request.time"));
      expect(rules, contains('description\', \'\').size() <= 3000'));
    });
    test('financial integrity guards', () {
      expect(rules, contains('availablePaisa + request.resource.data.reservedPaisa'));
      expect(rules, contains("status == 'pending_verification'"));
      expect(rules, contains('allow update, delete: if false;'));
    });
  });
  test('App Check bootstrap present, enforcement documented off', () {
    final src = File('lib/core/app_check_bootstrap.dart').readAsStringSync();
    expect(src, contains('AndroidProvider.playIntegrity'));
    expect(src, contains('AppleProvider.appAttest'));
    expect(src, contains('Enforcement is'));
  });
}
