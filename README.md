<<<<<<< HEAD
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
3. Sign out and back in through the app's regular **Login** using the verified, dedicated admin
   email and password. Accounts with the admin dashboard claim open `/admin`; regular accounts go
   to the customer app and never see an admin entry on the welcome screen.
4. After that, SuperAdmin creates other admins with the `setAdminRole` function
   (role `operations`, `paymentsReviewer`, `supportAgent`, with modules such as `dashboard`,
   `approvals`, `payments`, `customers`, and `bookings`).
5. Copy `android_snippets/MainActivity.kt` so Admin screens use FLAG_SECURE (no screenshots).

The in-app admin dashboard currently provides live Firebase overview counts, worker approvals,
payment review, customer listing, and service-request listing. Each section is separately
permission-gated; assigning a module claim is not the same as implementing every SRS admin screen.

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
=======
# Hunar Near Me — Android App + Admin Panel

**Release type:** reorganized Android Studio source bundle / functional MVP foundation (NOT a production-certified or independently device-tested release).

One Flutter app with **Customer** and **Worker** roles, a separate **Next.js 15** web administration interface, **NestJS 10** API, and **PostgreSQL 16 + PostGIS** for location calculations.

## What is included

| Component | Folder | Description |
|---|---|---|
| Android Flutter app | `flutter_app/` | Welcome, dual registration, OTP, login, service grid, locations, worker onboarding/fee submission, worker/customer dashboards, directory, profiles, booking negotiation, chat, reviews, notifications |
| Admin panel | `admin/` | Secure admin sign-in, worker approval/suspension, transaction verification, customers, services, locations, label/image/fee settings, moderation, notices, bookings and audit history |
| Backend | `backend/` | NestJS role-aware API, DTO validation, password hashing, JWT, OTP, private payment receipts, WebP upload conversion, booking/review guards, PostGIS geo-distance |
| PostGIS database | `docker-compose.yml` | Local PostgreSQL + PostGIS development service |
| Setup | `scripts/` | Windows helper scripts for generating secrets, starting services and initializing the Flutter Android host |
| Documentation | `docs/` | Features, security, manual testing, API/architecture and operational limitations |

## Minimum Windows development requirements

- **Node.js 22 LTS** and npm (NestJS/Next.js).
- **Docker Desktop** with Docker Compose (PostgreSQL/PostGIS). Start Docker Desktop first.
- **Flutter stable SDK** added to PATH, plus **Android Studio**, Android SDK, Android emulator (for Android build/run).
- Visual Studio Code with Dart + Flutter extensions.
- Internet connection *on your computer* for first-time `npm install`, `flutter pub get` and Android SDK setup.

> Without Flutter and Android SDK installed, a Windows laptop cannot compile an Android APK. These are source files, not a ready-built APK. The bundle intentionally excludes `node_modules`, Flutter engine, Android SDK, and build artifacts, which must be downloaded for your computer/OS.

## Quick start in VS Code (Windows)

**1.** Extract ZIP to e.g. `C:\Projects\HunarNearMe`. Open the `HunarNearMe` folder in VS Code.

**2.** Open PowerShell at the extracted folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup-env.ps1
```

Choose a Pakistani admin number and a unique 12+ character password. The script generates a cryptographically random JWT signing key. Keep `backend/.env` private.

**3.** Start PostgreSQL using Docker Desktop, then:

```powershell
docker compose up -d db
```

Wait for the database to become healthy (`docker compose ps`).

**4.** Open a second terminal and start the API:

```powershell
cd backend
npm install
npm run dev
```

The API should respond at **http://localhost:4000/api/public/services**. On the first run it creates tables in development mode, seeds the 12 service types and sample Pakistani geography, and creates the initial administrator from `.env`.

**5.** Open a third terminal:

```powershell
cd admin
npm install
npm run dev
```

Open **http://localhost:3000**. Log in with your admin number/password from step 2. Open *App Content & Branding* and set the EasyPaisa / JazzCash receiving details and the worker fee.

**6.** Back in the project root, initialize the standard Android Gradle/manifest files (requires Flutter SDK):

```powershell
.\scripts\setup-flutter.bat
cd flutter_app
flutter pub get
flutter doctor
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api
```

`10.0.2.2` is the Android **emulator** alias for your laptop. For a physical Android phone on the same Wi-Fi, replace `10.0.2.2` with the laptop's Wi-Fi IP address; allow port 4000 through your dev firewall only as necessary. The API binds to 0.0.0.0 by default. For a live deployed server, use **HTTPS** and pass its URL with `--dart-define=API_BASE_URL=https://your-domain/api`.

Android project starter files are included. Run `scripts/setup-flutter.bat` once to generate the missing Flutter-owned Gradle wrapper and launcher artifacts, then analyze/build locally. See `docs/ANDROID_STUDIO_SETUP.md`.

**7.** Build an APK *after* Flutter/Android SDK are configured and tests pass:

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://your-real-secure-api.example/api
```

Release builds will not permit the local insecure HTTP connection; use a trusted TLS backend. Release signing, package name and Play Console account setup are separate production tasks.

## Initial admin account

There is **no shared demo admin password**. Administrator credentials come from `backend/.env` created by `setup-env.ps1` and are seeded once (first run). Change existing admin passwords by an approved credential rotation process, not by changing `.env` after account creation.

## Testing OTP without SMS gateway (LOCAL DEV ONLY)

In development when `SMS_API_URL` is unset, the API writes the 6-digit OTP to its **backend terminal**. Register a customer/worker in the app and read the code there. In production, the API requires a real SMS delivery integration (`SMS_API_URL`, `SMS_API_KEY`) and you must test the provider payload for your chosen Pakistani SMS vendor. OTP expires in 5 minutes; resend is throttled, and verification attempts are limited.

## Admin approval + fee workflow

1. Worker enters name, phone, password → verifies via OTP.
2. Worker selects one or more categories, city, area and GPS coordinates.
3. Admin defines the registration fee in **PKR** (`0` means no fee) and official EasyPaisa/JazzCash receiving details.
4. Worker transfers money **outside the app** and submits the transaction reference; an image screenshot may optionally be attached.
5. Admin checks payment in the real receiving account, marks it VERIFIED/REJECTED and reviews profile.
6. API blocks worker approval if an enabled fee is not verified, worker GPS/city/skills are missing, or phone is unverified.
7. Approved worker becomes searchable; a separately verified badge must not be granted without real verification. Worker can choose whether their phone appears publicly.

**IMPORTANT:** This is manual transfer and admin reconciliation, **not direct EasyPaisa/JazzCash gateway payment**. Automated debit, payment webhooks, refunds and escrow require agreements and live merchant credentials from the respective providers. Do not claim payment success based solely on uploaded screenshots.

## Distance calculation

- Customer optionally shares live device GPS latitude/longitude; worker saves GPS coordinates and may refresh them when approved.
- `GET /api/public/workers?lat=...&lng=...&radiusKm=...` calculates **geodesic straight-line distance in kilometers** using PostGIS `ST_DistanceSphere`. Ranking can prioritize review-weighted score, number of reviews, highest star rating or nearest distance.
- Province > City > Area > Sub-area hierarchy is admin-managed; starter dataset covers selected Pakistani cities/areas only. Expand from Admin > Pakistan Locations.
- Distance is **not road travel distance/ETA**. Routing/traffic needs Google Maps Routes API or another provider, billing setup, credentials and permission-aware location policies.
- GPS can be inaccurate indoors, and distances update when coordinates and directory results refresh. This is not continuous background tracking.
- Precise worker coordinates are used server-side but omitted from public profile responses. Worker may opt to show their phone.

## Images and text

- Main language dictionaries (`en`,`ur`), service labels, Urdu names, category icons, display order, brand name, fee amount, merchant numbers, and app hero/logo images are managed from Admin.
- Uploaded files are decoded and converted into WebP with bounded size; fee proof screenshots are stored in a **private** folder accessed only through the admin endpoint.
- The Flutter `AppText` widget supports admin overrides using the English source phrase as a dictionary key. The seeded label catalog exposes most static screen strings in the admin editor; runtime/generated strings and a few platform labels still require engineering for full translation/template support.
- Admin changes become visible on next app content refresh / app restart, not always instantly to every open device.

## Security included and outstanding

See `docs/SECURITY_AND_RELEASE.md`. Included: hashed passwords, OTP with rate limits, JWT verification, server-side roles, DTO field validation, private fee screenshots, safe WebP conversion, upload limits, restricted admin proxy cookies, reviews restricted to completed bookings, audit trail, CORS, helmet, strict prod secret checks, and a review/verification workflow.

**Not complete yet:** penetration testing, SMS provider certification, refresh token rotation, advanced anti-fraud/ID verification, permanent data deletion policy, product/legal review of registration fees, mobile background push notification setup, database migrations/backup/restore, cloud object storage + malware screening, public scaling, comprehensive E2E tests, formal threat modeling and Play Store production compliance.

Never deploy this starter publicly as if it were production-certified. It is for iterative development and a local MVP trial.

## Local test scripts

```powershell
node backend/tests/check-contracts.cjs
cd backend && npm run build
cd ..\admin && npm run build
cd ..\flutter_app && flutter analyze && flutter test
```

A larger manual scenario checklist is in `docs/TESTING.md`.
>>>>>>> e2f7e6373ac07e15e3901f995144c879e6d2b01b
