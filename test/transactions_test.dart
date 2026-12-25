import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/data/transactions.dart';

void main() {
  /// Behaves like the web plugin: any error inside becomes a generic one.
  Future<int> web(Future<int> Function(int) body) async {
    try {
      return await body(1);
    } catch (_) {
      throw Exception('converted Future');
    }
  }

  test('the reason for a refusal survives the web plugin', () {
    expect(keepRefusal<int, int>(web, (_) => throw StateError('stale-booking')),
        throwsA(isA<StateError>()));
  });

  test('database errors and results pass through', () async {
    expect(await keepRefusal<int, int>(web, (x) async => x + 1), 2);
    final denied = FirebaseException(plugin: 'x', code: 'permission-denied');
    expect(
        keepRefusal<int, int>((body) async {
          await body(1);
          throw denied;
        }, (x) async => x),
        throwsA(denied));
  });

  test('a retry that succeeds forgets the earlier refusal', () async {
    var calls = 0;
    final result = await keepRefusal<int, int>((body) async {
      try {
        await body(1);
      } catch (_) {}
      return body(2);
    }, (x) async => ++calls == 1 ? throw StateError('first') : x);
    expect(result, 2);
  });
}
