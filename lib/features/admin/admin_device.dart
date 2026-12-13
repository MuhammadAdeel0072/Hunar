import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _deviceChannel = MethodChannel('hunar/device');

Future<String> adminDeviceId() async {
  final id = await _deviceChannel.invokeMethod<String>('androidId');
  if (id == null ||
      !RegExp(r'^[a-f0-9]{16}$', caseSensitive: false).hasMatch(id)) {
    throw PlatformException(
      code: 'device-id-unavailable',
      message: 'This Android device could not be identified.',
    );
  }
  return id.toLowerCase();
}

Future<dynamic> adminCallable(
  String functionName, [
  Map<String, dynamic> data = const {},
]) async {
  final id = await adminDeviceId();
  return FirebaseFunctions.instance
      .httpsCallable(functionName)
      .call({...data, 'deviceId': id}).then((result) => result.data);
}

String adminDeviceAccessErrorMessage(Object error) {
  if (error is FirebaseFunctionsException) {
    if (error.code == 'not-found' ||
        error.message?.toUpperCase() == 'NOT_FOUND') {
      return 'Admin access is not configured in Firebase yet. The project '
          'owner must enable the Blaze plan and deploy the Cloud Functions, '
          'including registerAdminDevice. Then try again.';
    }
    if (error.code == 'permission-denied') {
      return error.message ??
          'This account has not been granted administrator access.';
    }
    if (error.code == 'failed-precondition') {
      return error.message ??
          'This admin account must be enrolled or transferred to this device.';
    }
    if (error.code == 'unavailable') {
      return 'Could not reach Firebase. Check your connection and try again.';
    }
    return error.message ?? 'Could not verify admin access (${error.code}).';
  }
  return 'Could not verify admin access: $error';
}

Future<List<Map<String, dynamic>>> adminRecords(String functionName) async {
  final result = await adminCallable(functionName);
  if (result is! List) {
    throw StateError('The admin service returned an invalid list.');
  }
  return result
      .map((record) => Map<String, dynamic>.from(record as Map))
      .toList();
}

final adminDeviceAccessProvider =
    FutureProvider.family<void, String>((ref, uid) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null || user.uid != uid) {
    throw StateError('Admin sign-in is required on this device.');
  }
  await adminCallable('registerAdminDevice');
});
