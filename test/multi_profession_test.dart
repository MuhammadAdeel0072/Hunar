import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/journey_logic.dart';
import 'package:hunar_near_me/core/data/providers.dart';
import 'package:hunar_near_me/core/models/models.dart';
import 'package:hunar_near_me/features/auth/profile_sync.dart';

void main() {
  test('worker with multiple professions matches each one', () {
    final w = {
      'status': 'approved',
      'mainTrade': 'Electrician',
      'categories': ['Electrician', 'AC Repair', 'Carpenter'],
      'approvedTrades': ['Electrician', 'AC Repair', 'Carpenter'],
    };
    expect(workerOffersCategory(w, 'Electrician'), isTrue);
    expect(workerOffersCategory(w, 'AC Repair'), isTrue);
    expect(workerOffersCategory(w, 'carpenter'), isTrue);
    expect(workerOffersCategory(w, 'Plumber'), isFalse);
  });

  test('discovery search finds worker under any selected profession', () {
    final worker = Worker(
        id: 'w1', name: 'Ali', service: 'Electrician', areaLabel: 'G-9',
        rating: 4.5, lat: 0, lng: 0, radiusKm: 10, reviewCount: 3,
        baseFee: 500, available: true, verified: true,
        categories: const ['Electrician', 'AC Repair']);
    expect(searchWorkers([worker], category: 'AC Repair'), hasLength(1));
    expect(searchWorkers([worker], category: 'Plumber'), isEmpty);
  });

  test('signup data carries all picked professions, legacy trade unifies', () {
    const d = SignupData(
        role: 'worker', name: 'Ali', phone: '03', password: 'abc12345',
        trade: 'Electrician', trades: ['Electrician', 'Painter']);
    expect(d.allTrades, ['Electrician', 'Painter']);
    const legacy = SignupData(
        role: 'worker', name: 'Ali', phone: '03', password: 'abc12345',
        trade: 'Plumber');
    expect(legacy.allTrades, ['Plumber']);
  });

  test('pending profile round-trips multiple professions', () {
    const p = PendingProfile(
        uid: 'u1', name: 'Ali', role: 'worker',
        trade: 'Electrician', trades: ['Electrician', 'AC Repair']);
    final back = PendingProfile.fromJson(p.toJson())!;
    expect(back.allTrades, ['Electrician', 'AC Repair']);
  });

  test('admin categories are live Firestore data, signup is multi-select',
      () {
    final admin =
        File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(admin, contains("collection('categories')"));
    expect(admin, contains("'active': value")); // disable toggle
    final signup =
        File('lib/features/auth/auth_screens.dart').readAsStringSync();
    expect(signup, contains('ProfessionPicker'));
    expect(signup, contains('categoriesProvider'));
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains("hasModule('categories')"));
  });
}
