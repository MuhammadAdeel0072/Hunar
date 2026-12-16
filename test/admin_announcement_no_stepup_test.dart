import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('announcement send does not ask step-up password again', () {
    final src = File('lib/features/admin/admin_ops.dart').readAsStringSync();
    final start = src.indexOf('class AdminAnnouncementsScreen');
    expect(start, greaterThanOrEqualTo(0));
    final screen = src.substring(start);
    expect(screen.contains('ensureStepUp'), isFalse,
        reason: 'unlocked admin session must not re-ask password to announce');
    // Sensitive actions elsewhere keep step-up.
    expect(src.contains('ensureStepUp'), isTrue);
    final core = File('lib/features/admin/admin_core.dart').readAsStringSync();
    expect(core.contains('Future<bool> ensureStepUp'), isTrue);
  });
}
