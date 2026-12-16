import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hunar_near_me/features/auth/session_restore.dart';
void main(){
 test('fallback never splash',(){
  expect(sessionRestoreFallbackRoute(emailVerified:true),'/home');
  expect(sessionRestoreFallbackRoute(emailVerified:false),'/verify-email');
 });
 test('bounded restore source guard',(){
  final s=File('lib/features/auth/session_restore.dart').readAsStringSync();
  expect(s,contains('Duration(seconds: 7)'));
  expect(s,contains('Duration(seconds: 5)'));
  expect(s,isNot(contains('getIdToken(true)')));
 });
}
