/// Compile-time build flavours (v5.1.2).
///
/// Two APKs are built from this one codebase:
///
/// * Public build — `flutter build apk --flavor public`
///   [kAdminBuild] is `false`, so every admin route, screen and entry
///   point sits behind a const-false branch and is tree-shaken out of
///   the binary. A customer downloading the public app has no admin
///   code on the phone at all.
/// * Private Admin build — owner only:
///   `flutter build apk --flavor admin --dart-define=ADMIN_BUILD=true`
///   Same applicationId (same Firebase config / SHA), launcher label
///   "Hunar Admin", and the admin dashboard is compiled in.
///
/// These MUST stay `const bool.fromEnvironment(...)`: a runtime bool
/// would keep the admin code in the public binary.
const bool kAdminBuild = bool.fromEnvironment('ADMIN_BUILD');

/// Dev-only gallery of the 176 generated design screens (/gallery,
/// /screen/:id — including the generated admin SCRs). Off in both
/// release builds so the registry tree-shakes out; enable only for
/// design review with `--dart-define=SHOW_GALLERY=true`.
const bool kShowGallery = bool.fromEnvironment('SHOW_GALLERY');

/// Launcher / app-bar label for this build.
String get appLabel => kAdminBuild ? 'Hunar Admin' : 'Hunar Near Me';
