import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fees sum falls back to exact paginated sum without index', () {
    final src =
        File('lib/features/admin/admin_screens.dart').readAsStringSync();
    expect(src, contains(".aggregate(sum('amount'))"));
    expect(src, contains('startAfterDocument(snap.docs.last)'));
    expect(src, contains("failedLabels.add('fees collected')"));
    // Failed queries are named in the partial note, not anonymous.
    expect(src, contains('failedLabels.join'));
    expect(src, contains("'recent activity'"));
  });

  test('feePayments status+amount composite index is declared', () {
    final decoded =
        jsonDecode(File('firestore.indexes.json').readAsStringSync())
            as Map<String, dynamic>;
    final indexes = decoded['indexes'] as List<dynamic>;
    final found = indexes.any((i) {
      final m = i as Map<String, dynamic>;
      if (m['collectionGroup'] != 'feePayments') return false;
      final fields = (m['fields'] as List<dynamic>)
          .map((f) => (f as Map<String, dynamic>)['fieldPath'])
          .toList();
      return fields.length == 2 &&
          fields[0] == 'status' &&
          fields[1] == 'amount';
    });
    expect(found, isTrue);
  });
}
