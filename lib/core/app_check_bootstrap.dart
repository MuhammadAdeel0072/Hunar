import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Phase 1 App Check foundation (Spark pilot).
///
/// Activation is best-effort and never blocks app startup. Enforcement is
/// NOT enabled here: it is a Firebase Console setting that must only be
/// turned on after the owner's Spark project is configured and debug
/// tokens / Play Integrity / App Attest are verified (see
/// docs/PHASE_1_FIREBASE_FOUNDATION.md). Web is skipped until the owner
/// provides a reCAPTCHA site key for the new project.
Future<void> activateAppCheck() async {
  if (kIsWeb) return;
  try {
    await FirebaseAppCheck.instance.activate(
      androidProvider:
          kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
      appleProvider:
          kDebugMode ? AppleProvider.debug : AppleProvider.appAttest,
    );
  } catch (error) {
    debugPrint('App Check activation skipped: $error');
  }
}
