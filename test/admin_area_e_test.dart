import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hunar_near_me/core/branding.dart';
import 'package:hunar_near_me/core/profile_photo.dart' show photoDataUri;
import 'package:hunar_near_me/features/admin/admin_ops.dart'
    show adminBookingCard;
import 'package:hunar_near_me/features/worker/worker_screens.dart'
    show workerJobCard;

/// Area E: Spark branding logo, dispute UI wiring, fee-verification
/// binding, booking-card corners, announcement recipient filter.
void main() {
  group('branding logoData (Spark, no Storage)', () {
    final logoData =
        photoDataUri(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]))!;

    test('logoData resolves ahead of legacy logoUrl as MemoryImage', () {
      final config = BrandingConfig.resolve(
        remoteLogoData: logoData,
        remoteUrl: 'https://example.com/old-logo.jpg',
      );
      expect(config.isRemote, isTrue);
      expect(config.logoData, logoData);
      expect(config.imageProvider, isA<MemoryImage>());
      final fromDoc =
          BrandingConfig.fromFirestore({'logoData': logoData, 'logoUrl': ''});
      expect(fromDoc.imageProvider, isA<MemoryImage>());
    });

    test('invalid logoData falls through to logoUrl, then default', () {
      final bad = BrandingConfig.resolve(
        remoteLogoData: 'data:image/png;base64,AAAA',
        remoteUrl: 'https://example.com/logo.jpg',
      );
      expect(bad.logoData, isNull);
      expect(bad.imageProvider, isA<NetworkImage>());
      expect(
          BrandingConfig.fromFirestore({'logoData': '', 'logoUrl': ''})
              .isDefault,
          isTrue);
      expect(BrandingConfig.fromFirestore({'logoData': 42}).isDefault, isTrue);
    });

    test('admin save/reset write logoData and clear logoUrl', () {
      final src =
          File('lib/features/admin/admin_branding.dart').readAsStringSync();
      expect(src, isNot(contains('FirebaseStorage')));
      expect(src, contains('compressProfilePhoto(bytes)'));
      expect(src, contains('photoDataUri(jpeg)'));
      expect(src, contains("'logoData': logoData"));
      // Save clears the legacy URL; reset clears both fields.
      expect("'logoUrl': ''".allMatches(src).length, greaterThanOrEqualTo(2));
      expect(src, contains("'logoData': ''"));
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules,
          contains("photoValueOk(request.resource.data.get('logoData', ''))"));
      expect(rules, contains("'logoData', 'logoUrl', 'appName'"));
    });
  });

  group('dispute decide wiring', () {
    test('step-up + adminCall adminDecideDispute, no direct batch', () {
      final src = File('lib/features/admin/admin_ops2.dart').readAsStringSync();
      final disputes = src.substring(src.indexOf('class AdminDisputesScreen'));
      expect(disputes, contains('ensureStepUp(context)'));
      expect(disputes, contains("'adminDecideDispute'"));
      expect(disputes, contains("'reason': reason.text.trim()"));
      expect(disputes, contains('_busy.add(d.id)'));
      expect(disputes, contains('_busy.remove(d.id)'));
      expect(disputes, isNot(contains('db.batch()')));
      expect(disputes, isNot(contains("collection('auditLog')")));
    });
  });

  group('fee verification binding', () {
    test('rules bind unpaid/rejected -> verified to a fee payment only', () {
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('function feeVerifiedBound(uid, ref)'));
      expect(rules, contains("in ['unpaid', 'rejected']"));
      expect(rules, contains('feePayments/\$(ref)'));
      // A top-up is not a fee payment (rules-tests/money.test.mjs).
      expect(rules, isNot(contains('walletFundingRequests/\$(ref)')));
      final core =
          File('lib/features/admin/admin_core.dart').readAsStringSync();
      expect(core, contains("'feeVerifiedRef': paymentId"));
      final wallet =
          File('lib/features/admin/admin_wallet.dart').readAsStringSync();
      expect(wallet, isNot(contains('feeStatus')));
      expect(wallet, isNot(contains('feeVerifiedRef')));
    });

    test('announcement direct action excludes deleted recipients', () {
      final core =
          File('lib/features/admin/admin_core.dart').readAsStringSync();
      final start = core.indexOf("case 'adminSendAnnouncement':");
      final segment =
          core.substring(start, core.indexOf("case 'adminDecideDispute':"));
      expect(segment, contains("d.data()['status'] != 'suspended'"));
      expect(segment, contains("d.data()['status'] != 'deleted'"));
    });
  });

  group('booking card corners', () {
    Future<void> pump(WidgetTester tester, Widget card) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Padding(padding: const EdgeInsets.all(12), child: card)),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    void expectOppositeCorners(WidgetTester tester) {
      final price = tester.getRect(find.text('Rs. 125,000'));
      final status = tester.getRect(find.text('Completed'));
      expect(price.right, greaterThan(320 / 2), reason: 'price top-right');
      expect(status.left, lessThan(320 / 2), reason: 'status bottom-left');
      expect(status.top, greaterThan(price.bottom));
    }

    testWidgets('admin bookings: status opposite price, no overflow',
        (tester) async {
      await pump(
          tester,
          adminBookingCard(
            booking: const {
              'category': 'A very long category name that must fit here',
              'agreedPrice': 125000,
              'workerName': 'A very long professional name that must fit',
            },
            status: 'completed',
            onDetails: () {},
            onForceComplete: () {},
            onCancel: () {},
          ));
      expectOppositeCorners(tester);
    });

    testWidgets('worker My jobs: status opposite price, no overflow',
        (tester) async {
      await pump(
          tester,
          workerJobCard(
            booking: const {
              'category': 'A very long category name that must fit here',
              'agreedPrice': 125000,
              'customerName': 'A very long customer name that must fit',
              'areaLabel': 'A very long area label that must fit here too',
              'status': 'completed',
            },
            dateLabel: '17 Dec 2026, 4:00 AM',
            onTap: () {},
          ));
      expectOppositeCorners(tester);
    });
  });
}
