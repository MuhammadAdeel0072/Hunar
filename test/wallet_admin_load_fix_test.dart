import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('wallet top-up uses consistent spaced AppFields, no floating labels', () {
    final s = File('lib/features/worker/wallet_screen.dart').readAsStringSync();
    expect(s.contains('labelText'), isFalse);
    expect(s.contains("hint: 'Amount (PKR)'"), isTrue);
    expect(s.contains('SizedBox(height: 12)'), isTrue);
  });
  test('admin claims re-resolve on account switch', () {
    final s = File('lib/core/data/providers.dart').readAsStringSync();
    final i = s.indexOf('adminClaimsProvider');
    expect(s.substring(i).contains('ref.watch(authStateProvider)'), isTrue);
  });
  test('admin load error is friendly, no raw code', () {
    final s = File('lib/features/admin/admin_core.dart').readAsStringSync();
    final i = s.indexOf('class AdminLoadError');
    expect(s.substring(i, i + 900).contains('describeLoadError'), isFalse);
    expect(s.substring(i, i + 900).contains('friendlyAdminError'), isTrue);
  });
}
