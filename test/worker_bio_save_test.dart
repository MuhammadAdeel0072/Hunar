import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/profile/profile_extras.dart';
import 'package:hunar_near_me/features/worker/profile_completeness.dart';

Map<String, dynamic> workerDoc(String bio) => {
      'displayName': 'Ali Worker',
      'categories': ['Electrician'],
      'mainTrade': 'Electrician',
      'areaLabel': 'G-11, Islamabad',
      'base': 'a rounded point',
      'bio': bio,
      'experienceYears': 5,
      'radiusKm': 10,
      'baseFee': 500,
      'services': [
        {'name': 'Fan repair', 'price': 500}
      ],
    };

void main() {
  test('bio saved only to users doc does not complete worker profile', () {
    // The reported bug: >20 chars typed via edit-photo screen landed
    // in users/{uid}.bio while completeness reads workers/{uid}.bio.
    final missing = missingWorkerFieldsFromDocs(
      workerDoc(''),
      {'mobile': '03001234567', 'bio': 'Experienced electrician, 10 years'},
    );
    expect(missing.join(' '), contains('About your work'));
  });

  test('bio over 20 chars on worker doc clears the item', () {
    final missing = missingWorkerFieldsFromDocs(
      workerDoc('Experienced electrician for home wiring and repairs'),
      {'mobile': '03001234567'},
    );
    expect(missing, isEmpty);
  });

  test('worker profile screen saves bio to workers collection', () {
    final src =
        File('lib/features/profile/profile_extras.dart').readAsStringSync();
    expect(src, contains("collection('workers')"));
    // Photo screen must not duplicate name/area/about fields.
    expect(src, contains('if (!widget.worker)'));
    final workerSrc =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(workerSrc, contains('/edit-profile?actor=worker'));
    // Reload after returning so completeness reflects saved bio.
    expect(workerSrc, contains('await _load()'));
    // Rescue prefill for bios previously saved to the users doc.
    expect(workerSrc, contains("um['bio']"));
    expect(workerSrc, contains("'bio': _bio.text.trim()"));
  });

  testWidgets('worker photo screen has no name/area/about fields',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: EditProfileScreen(worker: true))));
    await tester.pump();
    expect(find.text('Worker profile photo'), findsOneWidget);
    expect(find.text('Add profile photo'), findsOneWidget);
    expect(find.text('Save photo'), findsOneWidget);
    expect(find.text('Display name'), findsNothing);
    expect(find.text('About your work'), findsNothing);
    expect(find.text('Bio'), findsNothing);
    expect(find.text('Your area'), findsNothing);
    expect(find.text('City'), findsNothing);
  });

  testWidgets('customer edit profile keeps name/bio/city fields',
      (tester) async {
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: EditProfileScreen())));
    await tester.pump();
    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Display name'), findsOneWidget);
    expect(find.text('Bio'), findsOneWidget);
    expect(find.text('City'), findsOneWidget);
    expect(find.text('Save profile'), findsOneWidget);
  });
}
