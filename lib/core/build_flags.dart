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
///
/// Stage 5: the default is FALSE (fail-closed). A build that forgets
/// the define is a public build with no admin code, never the other
/// way round. Public CI also passes ADMIN_BUILD=false explicitly;
/// the private Admin build must pass ADMIN_BUILD=true explicitly.
const bool kAdminBuild =
    bool.fromEnvironment('ADMIN_BUILD', defaultValue: false);

/// The generated prototype gallery (/gallery, /screen/:id) is removed
/// from production routing: no route references the `lib/screens`
/// registry, and this flag is permanently false — a
/// `--dart-define=SHOW_GALLERY=true` no longer re-enables it. Kept
/// only so existing callers/tests compile during the staged removal.
@Deprecated('Prototype gallery removed from routing; always false')
const bool kShowGallery = false;

/// Launcher / app-bar label for this build.
String get appLabel => 'Hunar';
