import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'notification_logic.dart';

/// Background/terminated push handler (FCM receiving only).
/// Automated sending is DEFERRED — SPARK LIMITATION: no trusted
/// sender exists, so this only handles pushes if a future
/// owner-approved backend sends them.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Already initialised in this isolate.
  }
  debugPrint('FCM background message: ${message.messageId}');
}

/// FCM receiving: permission, token registration/refresh under
/// users/{uid}/deviceTokens (owner-only rules), foreground
/// messages, tap routing, sign-out invalidation.
class FcmService {
  FcmService._();
  static final instance = FcmService._();

  StreamSubscription<User?>? _authSub;
  StreamSubscription<String>? _tokenSub;
  String? _registeredUid;
  String? _registeredToken;

  /// Called with a deep-link route when a push is tapped or a
  /// foreground push arrives.
  void Function(String route, RemoteMessage message)? onOpen;

  Future<void> init() async {
    if (kIsWeb) return; // Web push needs VAPID config; not in pilot.
    try {
      FirebaseMessaging.onBackgroundMessage(
          firebaseMessagingBackgroundHandler);
      FirebaseMessaging.onMessage.listen((m) {
        onOpen?.call(notificationDeepLink(m.data), m);
      });
      FirebaseMessaging.onMessageOpenedApp.listen((m) {
        onOpen?.call(notificationDeepLink(m.data), m);
      });
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        onOpen?.call(notificationDeepLink(initial.data), initial);
      }
      await _authSub?.cancel();
      _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user == null) {
          unawaited(_invalidate());
        } else {
          unawaited(_register(user.uid));
        }
      });
    } catch (e) {
      debugPrint('FCM init skipped: $e');
    }
  }

  /// Cancels auth/token subscriptions (app teardown / tests).
  Future<void> dispose() async {
    await _authSub?.cancel();
    _authSub = null;
    await _tokenSub?.cancel();
    _tokenSub = null;
  }

  Future<void> _register(String uid) async {
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      final granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;
      final token = granted
          ? await FirebaseMessaging.instance.getToken()
          : null;
      if (!shouldRegisterToken(
          signedIn: true, permissionGranted: granted, token: token)) {
        return;
      }
      await _save(uid, token!);
      await _tokenSub?.cancel();
      _tokenSub = FirebaseMessaging.instance.onTokenRefresh.listen((t) {
        if (_registeredUid != null) unawaited(_save(_registeredUid!, t));
      });
    } catch (e) {
      debugPrint('FCM register skipped: $e');
    }
  }

  Future<void> _save(String uid, String token) async {
    _registeredUid = uid;
    _registeredToken = token;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('deviceTokens')
        .doc(deviceTokenDocId(token))
        .set({
      'token': token,
      'platform': defaultTargetPlatform.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Sign-out stops delivery: remove token record + invalidate.
  Future<void> _invalidate() async {
    final uid = _registeredUid;
    final token = _registeredToken;
    _registeredUid = null;
    _registeredToken = null;
    try {
      if (uid != null && token != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('deviceTokens')
            .doc(deviceTokenDocId(token))
            .delete();
      }
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {
      // Best effort; rules also bind tokens to the owner account.
    }
  }
}
