import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/bidding_logic.dart';

void main() {
  test('latest request first, older below in sequence', () {
    final sorted = sortRequestsLatestFirst([
      {'id': 'old', 'createdAt': DateTime(2026, 12, 15, 10)},
      {'id': 'newest', 'createdAt': DateTime(2026, 12, 16, 2)},
      {'id': 'middle', 'createdAt': DateTime(2026, 12, 15, 20)},
      {'id': 'no-date'},
    ]);
    expect(sorted.map((r) => r['id']), ['newest', 'middle', 'old', 'no-date']);
  });
}
