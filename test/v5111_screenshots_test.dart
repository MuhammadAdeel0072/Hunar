import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/core/profile_photo.dart';
import 'package:hunar_near_me/core/theme/app_theme.dart';
import 'package:hunar_near_me/features/home/home_screens.dart';
import 'package:hunar_near_me/features/profile/profile_extras.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 740);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Uses the bundled mascot logo as a stand-in profile photo so the
/// synced-photo avatar is visible in the golden render.
Future<void> _seedPhoto() async {
  SharedPreferences.setMockInitialValues({});
  await LocalProfile.instance.resetForTest();
  LocalProfile.instance.name = 'Muhammad Yasir';
  final logo = File('assets/logo/hunar_logo.png').readAsBytesSync();
  final jpeg = compressProfilePhoto(logo)!;
  LocalProfile.instance.photoData = photoDataUri(jpeg);
  await LocalProfile.instance.save();
}

Future<void> _shot(WidgetTester tester, Widget home, String golden) async {
  _phoneSize(tester);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(theme: buildTheme(), home: home),
  ));
  await tester.runAsync(() async {
    await precacheImage(const AssetImage('assets/logo/hunar_logo.png'),
        tester.element(find.byType(MaterialApp)));
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  expect(tester.takeException(), isNull);
  await expectLater(
      find.byType(MaterialApp), matchesGoldenFile('goldens/$golden'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(_seedPhoto);

  testWidgets('v5.1.11 home header shows synced profile photo 360x740',
      (tester) async {
    await _shot(tester, const HomeScreen(), 'v5111_home_photo_360.png');
    expect(find.byType(ProfileAvatar), findsOneWidget);
  });

  testWidgets('v5.1.11 edit profile shows synced photo 360x740',
      (tester) async {
    await _shot(
        tester, const EditProfileScreen(), 'v5111_edit_profile_photo_360.png');
    expect(find.text('Add profile photo'), findsOneWidget);
  });
}
