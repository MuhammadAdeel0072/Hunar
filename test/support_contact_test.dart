import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/support_contact.dart';

void main() {
  group('SupportContact', () {
    test('fallback is current number', () {
      expect(SupportContact.fallback.phoneDisplay, '0326 2630381');
      expect(SupportContact.fallback.phoneIntl, '+923262630381');
      expect(SupportContact.fallback.whatsappUrl, 'https://wa.me/923262630381');
    });

    test('parses all accepted forms to derived trio', () {
      for (final input in [
        '0300 1234567',
        '03001234567',
        '0300-1234567',
        '+92 300 1234567',
        '+923001234567',
        '923001234567',
      ]) {
        final c = SupportContact.tryParse(input)!;
        expect(c.phoneDisplay, '0300 1234567', reason: input);
        expect(c.phoneIntl, '+923001234567', reason: input);
        expect(c.whatsappUrl, 'https://wa.me/923001234567', reason: input);
      }
    });

    test('rejects invalid numbers', () {
      for (final input in [
        '',
        '12345',
        '042 35712345', // landline
        '0300 123456', // short
        '0300 12345678', // long
        'abcdefghijk',
        '+1 555 1234567',
      ]) {
        expect(SupportContact.tryParse(input), isNull, reason: input);
        expect(SupportContact.isValid(input), isFalse, reason: input);
      }
    });

    test('fromMap re-derives and falls back on bad data', () {
      final c = SupportContact.fromMap({'phoneDisplay': '0333 9876543'});
      expect(c.phoneIntl, '+923339876543');
      expect(SupportContact.fromMap(null).phoneDisplay, '0326 2630381');
      expect(SupportContact.fromMap({'phoneDisplay': 'junk'}).phoneDisplay,
          '0326 2630381');
      expect(SupportContact.fromMap({'phoneDisplay': 42}).phoneDisplay,
          '0326 2630381');
    });

    test('wiring: provider, Help live, Admin edit + step-up, rules', () {
      final providers = File('lib/core/data/providers.dart').readAsStringSync();
      expect(providers, contains('supportContactProvider'));
      expect(providers, contains(".doc('support')"));
      final help =
          File('lib/features/profile/profile_screen.dart').readAsStringSync();
      expect(help, contains('ref.watch(supportContactProvider)'));
      expect(help, contains('support.phoneDisplay'));
      final admin =
          File('lib/features/admin/admin_ops2.dart').readAsStringSync();
      expect(admin, contains('Help & support number'));
      expect(admin, contains('SupportContact.tryParse'));
      expect(admin, contains('ensureStepUp'));
      expect(admin, contains("doc('support')"));
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('match /settings/support'));
      expect(rules, contains("hasModule('settings')"));
      expect(rules, contains("id != 'support'"));
    });
  });
}
