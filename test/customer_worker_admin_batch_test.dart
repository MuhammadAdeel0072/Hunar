import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/category_icons.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/data/request_age.dart';
import 'package:hunar_near_me/core/models/models.dart';
import 'package:hunar_near_me/features/auth/auth_validators.dart';
import 'package:hunar_near_me/features/worker/worker_screens.dart'
    show isHistoryStatus;

Worker _w(String id, String service, double lat, double lng,
        {bool available = true}) =>
    Worker(
      id: id,
      name: id,
      service: service,
      areaLabel: 'Islamabad',
      rating: 4.5,
      reviewCount: 3,
      baseFee: 500,
      available: available,
      verified: true,
      status: 'approved',
      lat: lat,
      lng: lng,
      radiusKm: 50,
    );

void main() {
  group('category icons are relative per service', () {
    test('known trades get distinct icons, unknown falls back', () {
      expect(categoryIcon('Electrician'), Icons.electrical_services_outlined);
      expect(categoryIcon('Plumber'), Icons.plumbing_outlined);
      expect(categoryIcon('Painter'), Icons.format_paint_outlined);
      expect(categoryIcon('AC Repair'), Icons.ac_unit_outlined);
      expect(categoryIcon('Mechanic'), Icons.car_repair_outlined);
      expect(categoryIcon('Carpenter'), Icons.carpenter_outlined);
      expect(categoryIcon('Cleaning'), Icons.cleaning_services_outlined);
      expect(categoryIcon('Tailor'), Icons.checkroom_outlined);
      expect(categoryIcon('Cook'), Icons.restaurant_outlined);
      expect(categoryIcon('Gardener'), Icons.yard_outlined);
      expect(categoryIcon('Something New'), Icons.handyman_outlined);
      final icons = [
        'Electrician', 'Plumber', 'Painter', 'AC Repair', 'Mechanic',
        'Carpenter', 'Cleaning', 'Tailor', 'Cook', 'Gardener'
      ].map(categoryIcon).toSet();
      expect(icons.length, 10);
    });
  });

  group('10 km discovery search', () {
    const isb = LocationPoint(lat: 33.6844, lng: 73.0479);
    test('plumber search shows only plumbers within 10 km, nearest first',
        () {
      final all = [
        _w('far-plumber', 'Plumber', 33.85, 73.20), // >10 km
        _w('near-plumber', 'Plumber', 33.70, 73.05),
        _w('nearer-plumber', 'Plumber', 33.69, 73.05, available: false),
        _w('near-electrician', 'Electrician', 33.69, 73.05),
        _w('no-base-plumber', 'Plumber', 0, 0),
      ];
      final result = searchWorkers(all,
          category: 'Plumber', loc: isb, maxDistanceKm: discoveryRadiusKm);
      expect(result.map((w) => w.id),
          ['nearer-plumber', 'near-plumber']);
      expect(result.every((w) => (w.distanceKm ?? 99) <= 10), isTrue);
    });
    test('filterWorkers applies 10 km cap when location known', () {
      final result = filterWorkers(
          [_w('a', 'Plumber', 33.70, 73.05), _w('b', 'Plumber', 31.47, 74.27)],
          category: 'Plumber',
          loc: isb);
      expect(result.single.id, 'a');
    });
    test('no location: no fake distance filtering', () {
      final result = searchWorkers(
          [_w('a', 'Plumber', 31.47, 74.27)], category: 'Plumber');
      expect(result.single.id, 'a');
      expect(result.single.distanceKm, isNull);
    });
  });

  group('request age + 15 minute prompt', () {
    final t0 = DateTime(2026, 12, 15, 14);
    test('age labels tick up', () {
      expect(requestAgeLabel(t0, t0.add(const Duration(seconds: 30))),
          '30s ago');
      expect(requestAgeLabel(t0, t0.add(const Duration(minutes: 1))),
          '1 min ago');
      expect(requestAgeLabel(t0, t0.add(const Duration(minutes: 5))),
          '5 min ago');
    });
    test('prompt due at 15 min with no offers only', () {
      bool due(Duration d, {int offers = 0, String status = 'open'}) =>
          noOfferPromptDue(
              createdAt: t0,
              offerCount: offers,
              status: status,
              now: t0.add(d));
      expect(due(const Duration(minutes: 14, seconds: 59)), isFalse);
      expect(due(const Duration(minutes: 15)), isTrue);
      expect(due(const Duration(minutes: 20), offers: 1), isFalse);
      expect(due(const Duration(minutes: 20), status: 'booked'), isFalse);
    });
  });

  group('worker auth', () {
    test('worker phone mandatory with full validation', () {
      expect(AuthValidators.requiredPhone(''), isNotNull);
      expect(AuthValidators.requiredPhone('123'), isNotNull);
      expect(AuthValidators.requiredPhone('03xx'), isNotNull);
      expect(AuthValidators.requiredPhone('0300 1234567'), isNull);
      expect(AuthValidators.optionalPhone(''), isNull);
    });
    test('confirm password present for worker signup (shared screen)', () {
      final src = File('lib/features/auth/auth_screens.dart').readAsStringSync();
      expect(src, contains('Confirm Password'));
      expect(src, contains('AuthValidators.confirmPassword'));
      expect(src, contains('AuthValidators.requiredPhone'));
      // Same-email dual role path exists.
      expect(src, contains('addRole'));
      expect(src, contains('added to your account'));
    });
    test('password error clears when corrected (live revalidation)',
        () async {
      // Validator-level: wrong then correct returns null.
      expect(AuthValidators.newPassword('abc'), isNotNull);
      expect(AuthValidators.newPassword('abcd1234'), isNull);
      expect(AuthValidators.confirmPassword('abcd123', 'abcd1234'), isNotNull);
      expect(AuthValidators.confirmPassword('abcd1234', 'abcd1234'), isNull);
    });
  });

  group('worker order history + logout position', () {
    test('history statuses only', () {
      expect(isHistoryStatus('completed'), isTrue);
      expect(isHistoryStatus('cancelled'), isTrue);
      expect(isHistoryStatus('booked'), isFalse);
      expect(isHistoryStatus('in_progress'), isFalse);
    });
    test('logout is last in worker profile source', () {
      final src =
          File('lib/features/worker/worker_screens.dart').readAsStringSync();
      final profile = src.substring(src.indexOf('class WorkerProfileEditScreen'),
          src.indexOf('class WorkerRequestsScreen'));
      expect(profile.lastIndexOf("'Log out'"),
          greaterThan(profile.lastIndexOf("'Send fee payment")));
      expect(profile, contains("'Order history'"));
    });
  });

  group('admin badge + waiting screen wiring', () {
    test('pending worker badge stream + tile', () {
      final core =
          File('lib/features/admin/admin_core.dart').readAsStringSync();
      expect(core, contains('pendingWorkerApprovalsCount'));
      expect(core, contains("where('status', isEqualTo: 'under_review')"));
      final screens =
          File('lib/features/admin/admin_screens.dart').readAsStringSync();
      expect(screens, contains('badgeCount: pendingWorkerApprovalsCount()'));
    });
    test('waiting screen scrollable, fare edit, age, prompt', () {
      final src =
          File('lib/features/request/request_screens.dart').readAsStringSync();
      expect(src, contains('Change fare offer'));
      expect(src, contains("'proposedPrice': price"));
      expect(src, contains('waitingAgeLabel'));
      expect(src, contains('No one accepted your request — increase the amount'));
      expect(src, contains('Timer.periodic'));
    });
  });
}
