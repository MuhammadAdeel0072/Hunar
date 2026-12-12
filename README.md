# Hunar Near Me – Flutter app (Android Studio) + Firebase backend

Built from SRS v5.1 and the approved prototype.

**Status**
- **All 176 screens exist as Flutter code** in `lib/screens/` (one file per SCR id, same design as the prototype). They are static UI.
- **15 screens are also wired to Firebase** (auth, location, home/search, request flow, admin) in `lib/features/`.
- The app opens on a **gallery of all 176 screens** (`kBrowseAllScreens = true` in `lib/core/router/app_router.dart`). Tap one to open it.
  Set it to `false` to start on the Welcome screen like a real user.
- `docs/SCREEN_MAP.md` lists every screen: UI yes, Firebase yes or todo.

> Not compiled here. The 193 Dart files pass a syntax check, but I could not run `flutter analyze`.
> Expect a few small errors on the first run (package versions, one or two type issues). Android Studio shows them in red.
> The screen files are one long list of nested widgets; press Ctrl+Alt+L (Reformat Code) in Android Studio to tidy them.

**Known differences from the prototype**
- Text drawn inside SVG maps (street names) does not show; the maps are vector drawings, not live maps.
- Bars, rings and charts are drawn, not data-driven. Buttons on the 161 generated screens do nothing yet.
- Dashed borders and gradients are supported; blur effects are not.

## 1. Create the Android project files
```bash
cd hunar_near_me
flutter create --org pk.hunarnearme --project-name hunar_near_me --platforms=android .
```
`flutter create .` adds the `android/` folder and keeps the existing `lib/`, `pubspec.yaml` and `assets/`.
Then run `flutter pub get`.

### App icon
After `flutter pub get` run `dart run flutter_launcher_icons`. It creates the Android launcher icons (round, adaptive and themed) from `assets/logo/`.
The logo files (SVG and PNG) are in `assets/logo/`. Play Store icon: `playstore_icon_512.png`.

## 2. Firebase (Spark plan is enough to start; Cloud Functions need Blaze)
1. Create a Firebase project. Add an Android app with package `pk.hunarnearme.hunar_near_me`.
2. Download `google-services.json` into `android/app/`.
3. Install tools: `npm i -g firebase-tools` and `dart pub global activate flutterfire_cli`, then `flutterfire configure`.
4. Enable **Authentication → Phone** and **Email/Password** (the app links a password to the verified phone).
   Add your SHA-1 and SHA-256 (`cd android && ./gradlew signingReport`) in Project settings, or phone OTP will fail.
5. Create **Firestore** (production mode), then `firebase deploy --only firestore:rules`.
6. `cd functions && npm install && npm run deploy`.
7. Android Gradle: in `android/settings.gradle(.kts)` and `android/app/build.gradle(.kts)` add the
   `com.google.gms.google-services` plugin (FlutterFire CLI shows the exact lines). Set `minSdk` to 23.

## 3. Maps and location
- Enable **Maps SDK for Android** in Google Cloud, create a key restricted to the package name and SHA-1,
  and put it in `AndroidManifest.xml` (`android_snippets/AndroidManifest_additions.xml`).
- Search uses the `geocoding` package. For production autocomplete use Places API through a Cloud Function (key stays on the server, SRS FR-MAP-06).
- The picker accepts any point in Pakistan; no address means the pin is kept and flagged "address unverified" (FR-LOC-06).

## 4. First admin (SuperAdmin) – do this once, by hand
Admin roles are Firebase **custom claims**. Nobody can grant themselves a role from the app.
1. Register a normal account in the app. Copy its UID from Firebase Console → Authentication.
2. In Cloud Shell or a local script with a service account:
```js
require('firebase-admin').auth().setCustomUserClaims('<UID>', { adminRole: 'superAdmin', adminModules: [] });
```
3. Sign out and in again. After that, SuperAdmin creates other admins with the `setAdminRole` function
   (role `operations`, `paymentsReviewer`, `supportAgent`, with modules such as `approvals`, `payments`, `customers`).
4. Copy `android_snippets/MainActivity.kt` so Admin screens use FLAG_SECURE (no screenshots).

## 5. How SRS features map to Firebase
| SRS | Firebase |
|---|---|
| OTP + password login | Phone Auth + linked email/password |
| Roles, admin modules, SuperAdmin only | Custom claims + checks inside every Cloud Function + Firestore rules |
| Server-side permission on every admin call | `requireModule()` in `functions/src/index.ts` |
| Audit log (immutable) | `auditLog` collection, client write = false |
| Step-up confirmation | Password re-entry before the call (TOTP MFA can be added with Identity Platform) |
| New request → alert workers | `onRequestCreated` function: eligibility, notifications, FCM |
| Chat, offers, tracking (todo) | Firestore subcollections + FCM; tracking later with a foreground service |
| 60-second content refresh | `categories`, `content` collections read through snapshots |

## 6. Honest limits of this Firebase version
- The SRS stack was Node + PostgreSQL/PostGIS. Firestore has no spatial index: nearby search here reads approved workers of a
  category and filters by Haversine. For many thousands of workers add geohash fields (`ngeohash` is already in `functions`).
- Phone+password is simulated with a synthetic e-mail. Document this in your report.
- Firebase Auth SMS costs money after the free quota; the SRS "SMS fallback" needs a separate provider.
- Calls (WebRTC + TURN) are not part of Firebase. They need extra services.

## 7. Folder layout
```
lib/core        theme, shared widgets, router, models, providers, screen catalogue
lib/features    auth, location, home(search), request, admin (add chat, booking, worker... here)
functions/      Cloud Functions (TypeScript)
firestore.rules security rules
docs/           SCREEN_MAP.md (176 screens, BUILT / todo)
android_snippets/  manifest additions, FLAG_SECURE channel
```
Add a screen: create the widget, add a `GoRoute` in `app_router.dart`, change its row in `docs/SCREEN_MAP.md`.
