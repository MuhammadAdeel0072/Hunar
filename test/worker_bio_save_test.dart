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

  test('worker edit screen saves bio to workers collection', () {
    final src =
        File('lib/features/profile/profile_extras.dart').readAsStringSync();
    expect(src, contains("collection('workers')"));
    expect(src, contains("'bio': _bio.text.trim()"));
    final workerSrc =
        File('lib/features/worker/worker_screens.dart').readAsStringSync();
    expect(workerSrc, contains('/edit-profile?actor=worker'));
    // Reload after returning so completeness reflects saved bio.
    expect(workerSrc, contains('await _load()'));
    // Rescue prefill for bios previously saved to the users doc.
    expect(workerSrc, contains("um['bio']"));
  });

  testWidgets('worker edit profile shows About your work counter',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(home: EditProfileScreen(worker: true))));
    await tester.pump();
    expect(find.text('Edit worker profile'), findsOneWidget);
    expect(find.text('About your work'), findsOneWidget);
    await tester.enterText(
        find.byType(TextFormField).at(1),
        'Experienced electrician for home wiring');
    await tester.pump();
    expect(find.textContaining('complete'), findsWidgets);
  });
}
