> **Legacy document (pre-v5.1 architecture).** This describes the older NestJS backend / Next.js web admin / `flutter_app/` bundle, which is out of scope for v5.1 (SRS CR-02). The v5.1 app is the Flutter app at the repo root with Firebase; see the root `README.md`, `docs/TRACEABILITY.md` and `docs/OTP-SETUP-ROMAN-URDU.md`.

# Build and preservation status (reorganized bundle)

- Original Dart widget bodies: unchanged; split verbatim into `lib/src/` Dart part files.
- Original Next.js admin, NestJS API, and data models: unchanged.
- Android Gradle/manifest/Kotlin host scaffold: added.
- Missing `assets/images` declaration: removed (folder absent and no code uses bundled assets).
- Flutter/Android build test: **NOT RUN**, required SDK tools unavailable in packaging environment.
- Full services smoke/integration testing: **NOT RUN**, dependency installation and database unavailable.
- The source contains more than 10 screen classes; preserved rather than deleting behavior. Proposal UI screenshots are visual references, not a pixel-perfect match guarantee.
- Complete first-time Android setup by running `scripts/setup-flutter.bat` on a Flutter-enabled Windows computer.
