import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/app_config.dart';
import 'package:hunar_near_me/core/profile_photo.dart';
import 'package:hunar_near_me/features/chat/chat_models.dart';
import 'package:hunar_near_me/features/profile/local_profile.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

/// A noisy (hard to compress) test photo, wider than tall.
Uint8List _noisyPng({int width = 1200, int height = 900}) {
  final image = img.Image(width: width, height: height);
  final rng = Random(42);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      image.setPixelRgb(x, y, rng.nextInt(256), rng.nextInt(256),
          rng.nextInt(256));
    }
  }
  return Uint8List.fromList(img.encodePng(image));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('v5.1.11 profile photo sync codec', () {
    test('version is 5.1.11', () {
      expect(AppConfig.appVersion, '5.1.11');
    });

    test('cap matches firestore.rules (204823 chars = 150 KB JPEG)', () {
      expect(maxPhotoBytes, 150 * 1024);
      expect(maxPhotoDataLength, 204823);
      final rules = File('firestore.rules').readAsStringSync();
      expect(rules, contains('204823'));
      expect(rules, contains('photoDataOk'));
    });

    test('large noisy photo compresses to a capped square JPEG', () {
      final jpeg = compressProfilePhoto(_noisyPng());
      expect(jpeg, isNotNull);
      expect(jpeg!.length, lessThanOrEqualTo(maxPhotoBytes));
      expect(jpeg[0], 0xFF);
      expect(jpeg[1], 0xD8); // JPEG magic
      final decoded = img.decodeJpg(jpeg);
      expect(decoded, isNotNull);
      expect(decoded!.width, decoded.height); // centre-cropped square
      expect(decoded.width, lessThanOrEqualTo(512));
    });

    test('data URI round-trips and stays within the rules cap', () {
      final jpeg = compressProfilePhoto(_noisyPng(width: 640, height: 640))!;
      final uri = photoDataUri(jpeg)!;
      expect(uri, startsWith(photoDataPrefix));
      expect(uri.length, lessThanOrEqualTo(maxPhotoDataLength));
      expect(decodePhotoData(uri), jpeg);
      expect(isValidPhotoData(uri), isTrue);
    });

    test('unreadable bytes are refused, not stored', () {
      expect(compressProfilePhoto(Uint8List.fromList([1, 2, 3, 4])), isNull);
      expect(compressProfilePhoto(Uint8List(0)), isNull);
    });

    test('decode rejects missing, cleared, oversized and non-JPEG values',
        () {
      expect(decodePhotoData(null), isNull);
      expect(decodePhotoData(''), isNull);
      expect(decodePhotoData('https://example.com/p.jpg'), isNull);
      // Valid base64 but PNG magic, not JPEG.
      final pngUri =
          '$photoDataPrefix${base64Encode(_noisyPng(width: 8, height: 8))}';
      expect(decodePhotoData(pngUri), isNull);
      // Oversized string.
      final big = '$photoDataPrefix${'A' * maxPhotoDataLength}';
      expect(decodePhotoData(big), isNull);
      // Corrupt base64.
      expect(decodePhotoData('$photoDataPrefix!!!not-base64!!!'), isNull);
    });
  });

  group('v5.1.11 LocalProfile photo state', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await LocalProfile.instance.resetForTest();
    });

    test('picked photo is compressed and kept as photoData', () async {
      final ok =
          await LocalProfile.instance.setPhotoFromBytes(_noisyPng());
      expect(ok, isTrue);
      expect(isValidPhotoData(LocalProfile.instance.photoData), isTrue);
      expect(LocalProfile.instance.photoBytes, isNotNull);
      expect(LocalProfile.instance.photoBytes!.length,
          lessThanOrEqualTo(maxPhotoBytes));
      expect(LocalProfile.instance.hasPhoto, isTrue);
    });

    test('server photo is adopted; cleared server photo clears local',
        () async {
      await LocalProfile.instance.setPhotoFromBytes(_noisyPng());
      final other = photoDataUri(
          compressProfilePhoto(_noisyPng(width: 300, height: 300))!)!;
      expect(LocalProfile.instance.adoptRemotePhotoData(other), isTrue);
      expect(LocalProfile.instance.photoData, other);
      // Same value again: no change.
      expect(LocalProfile.instance.adoptRemotePhotoData(other), isFalse);
      // Invalid server value never replaces a good local photo.
      expect(LocalProfile.instance.adoptRemotePhotoData('garbage'), isFalse);
      expect(LocalProfile.instance.photoData, other);
      // Removal on another device travels as ''.
      expect(LocalProfile.instance.adoptRemotePhotoData(''), isTrue);
      expect(LocalProfile.instance.hasPhoto, isFalse);
      expect(LocalProfile.instance.photoData, isNull);
    });
  });

  group('v5.1.11 chat participant photos', () {
    test('chatDocShape carries both photos when present', () {
      final uri = photoDataUri(
          compressProfilePhoto(_noisyPng(width: 200, height: 200))!)!;
      final d = chatDocShape(
          me: 'aaa', otherUid: 'bbb', myPhotoData: uri, otherPhotoData: uri);
      expect(d['participantPhotos'], {'aaa': uri, 'bbb': uri});
      final bare = chatDocShape(me: 'aaa', otherUid: 'bbb');
      expect(bare['participantPhotos'], isEmpty);
    });
  });

  group('v5.1.11 PhotoAvatar', () {
    testWidgets('shows the synced photo when present', (tester) async {
      final uri = photoDataUri(
          compressProfilePhoto(_noisyPng(width: 200, height: 200))!)!;
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: PhotoAvatar(name: 'Yasir', photoData: uri, radius: 30))));
      final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
      expect(avatar.backgroundImage, isA<MemoryImage>());
      expect(find.text('Y'), findsNothing);
    });

    testWidgets('falls back to the initial without a photo', (tester) async {
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(body: PhotoAvatar(name: 'Yasir', radius: 30))));
      final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
      expect(avatar.backgroundImage, isNull);
      expect(find.text('Y'), findsOneWidget);
    });
  });
}
