import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final src =
      File('lib/features/worker/worker_screens.dart').readAsStringSync();

  test('worker profile header: circle photo, name, contact, approved', () {
    expect(src, contains('PhotoAvatar('));
    expect(src, contains('radius: 46'));
    expect(src, contains('Worker application approved'));
    expect(src, contains('Contact number not added'));
    expect(src, contains("'/edit-profile?actor=worker'"));
    // Exact order: circle pic, name, contact, email, approved.
    final pic = src.indexOf('PhotoAvatar(');
    final contact = src.indexOf('Contact number not added');
    final email = src.indexOf('Email not added');
    final approved = src.indexOf('Worker application approved');
    expect(pic, lessThan(contact));
    expect(contact, lessThan(email));
    expect(email, lessThan(approved));
    // Header is not hidden behind the loading spinner.
    expect(src, isNot(contains('body: !_loaded')));
    // Header sits above the managed sections.
    expect(src.indexOf('Worker application approved'),
        lessThan(src.indexOf("'Profile details'")));
  });

  test('worker profile managed sections preserved', () {
    for (final title in [
      'Profile details',
      'Trade & service area',
      'About & services',
      'Account',
    ]) {
      expect(src, contains(title), reason: title);
    }
    for (final kept in [
      'Save profile',
      'Notifications',
      'Wallet',
      'Order history',
      'Registration fee',
      'Log out',
      'Set your service location on map',
    ]) {
      expect(src, contains(kept), reason: kept);
    }
  });
}
