import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/worker/profile_completeness.dart';

void main() {
  group('contact phone', () {
    test('valid PK and international formats', () {
      expect(isValidContactPhone('03001234567'), isTrue);
      expect(isValidContactPhone('+92 300-1234567'), isTrue);
      expect(isValidContactPhone('+14155552671'), isTrue);
    });
    test('invalid formats rejected', () {
      expect(isValidContactPhone(''), isFalse);
      expect(isValidContactPhone('12345'), isFalse);
      expect(isValidContactPhone('0300123456'), isFalse);
    });
  });

  group('missingWorkerFieldsFromDocs', () {
    final worker = <String, dynamic>{
      'displayName': 'Bilal Hussain',
      'categories': ['Electrician'],
      'mainTrade': 'Electrician',
      'areaLabel': 'Johar Town',
      'base': 'a rounded point',
      'bio': 'Certified electrician with home wiring experience.',
      'experienceYears': 5,
      'radiusKm': 10,
      'baseFee': 500,
      'services': [
        {'name': 'Fan repair', 'price': 500}
      ],
    };
    test('a base location on the map is required (FR-PRO-003)', () {
      final w = {...worker}..remove('base');
      expect(missingWorkerFieldsFromDocs(w, {'mobile': '03001234567'}),
          ['Base location on the map']);
    });
    test('complete with private phone', () {
      expect(
          missingWorkerFieldsFromDocs(worker, {'mobile': '03001234567'}),
          isEmpty);
    });
    test('missing phone blocks approval', () {
      final m = missingWorkerFieldsFromDocs(worker, const {});
      expect(m.join(), contains('Contact phone'));
    });
    test('legacy mainTrade fallback', () {
      final w = {...worker}..remove('categories');
      expect(missingWorkerFieldsFromDocs(w, {'mobile': '03001234567'}),
          isEmpty);
    });
  });

  group('source guards', () {
    final workerSrc =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    final adminCore =
        File('lib/features/admin/admin_core.dart').readAsStringSync();
    final adminScreens =
        File('lib/features/admin/admin_screens.dart').readAsStringSync();
    test('phone saved to private users doc, never worker doc', () {
      expect(workerSrc, contains("collection('users').doc(me)"));
      expect(workerSrc, contains("'mobile': phone"));
      expect(workerSrc, isNot(contains("'mobile': _phone")));
    });
    test('empty phone never overwrites', () {
      expect(workerSrc, contains('if (phone.isNotEmpty)'));
    });
    test('admin approval gate + request info + notification', () {
      expect(adminCore, contains('missingWorkerFieldsFromDocs'));
      expect(adminCore, contains("'requestWorkerInfo'"));
      expect(adminCore, contains("type: 'verification_update'"));
      expect(adminScreens, contains('Request info'));
    });
    test('no raw error codes in worker/admin UI', () {
      for (final f in [
        'lib/features/worker/worker_screens.dart',
        'lib/features/worker/wallet_screen.dart',
        'lib/features/admin/admin_screens.dart',
        'lib/features/admin/admin_ops2.dart',
        'lib/features/admin/admin_wallet.dart',
      ]) {
        expect(File(f).readAsStringSync(), isNot(contains('Code: \$')),
            reason: f);
      }
    });
  });
}
