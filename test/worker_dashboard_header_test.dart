import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('worker dashboard header is green like customer/admin headers', () {
    final source =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    final start = source.indexOf('class WorkerDashboardScreen');
    final end = source.indexOf('body: me == null', start);
    expect(start, isNonNegative);
    expect(end, greaterThan(start));
    final header = source.substring(start, end);

    expect(header, contains('backgroundColor: AppColors.primary'));
    expect(header, contains('foregroundColor: Colors.white'));
    expect(header, contains('LinearGradient('));
    expect(
        header,
        contains(
            'colors: [AppColors.primary, AppColors.primaryPressed]'));
    expect(header, contains("Text('Worker dashboard'"));
    expect(header, contains('style: TextStyle(color: Colors.white)'));
    expect(
        header, contains('NotificationBadgeIcon(color: Colors.white)'));
    // Layout preserved: no back button, notifications action remains.
    expect(header, contains('automaticallyImplyLeading: false'));
    expect(header, contains("context.push('/worker/notifications')"));
  });
}
