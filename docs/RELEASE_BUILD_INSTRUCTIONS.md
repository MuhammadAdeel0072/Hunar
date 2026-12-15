# Release Build Instructions

No credentials in repo. Owner performs builds/signing locally.

## Android (Windows)
1. `cd D:\Hunar; git checkout fix/hunar-lib-test-stabilization; git pull; flutter pub get`
2. Create release keystore outside repo with `keytool`; create `android/key.properties` locally (never commit) and wire release signing in `android/app/build.gradle.kts` replacing debug signing — requires owner approval/code change.
3. Verify app ID `pk.hunarnearme.hunar_near_me`, version in `pubspec.yaml` (`5.1.11+17`), Firebase `google-services.json`, permissions, FCM channel `hunar_default`.
4. `flutter build apk --release` and/or `flutter build appbundle --release`; install on physical device; test auth/Firestore/FCM/location.
5. Backend URL if demo: `--dart-define=HUNAR_BACKEND_URL=<tunnel-url>`.

## iOS (macOS/Xcode required)
1. Open `ios/Runner.xcworkspace` after `flutter pub get` + `pod install` (Podfile generation needed).
2. Bundle `com.adeel.hunar`, deployment target 15.0, `GoogleService-Info.plist` present.
3. Add Push Notifications capability + APNs key in Firebase Console; signing team/provisioning by owner.
4. Archive in Xcode; TestFlight only after owner approval.

## Backend demo
See PHASE_7_FREE_DEMO_SETUP.md. Sandbox keys only in local `.env`; service-account JSON outside repo.
