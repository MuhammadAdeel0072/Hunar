/// APK download configuration for the "Install Hunar" button.
///
/// The APK is hosted as a GitHub Release asset. The `latest/download`
/// URL always resolves to the newest release's `hunar.apk`, so publishing
/// a new release updates the download without an app code change.
/// Override at build time with:
///   --dart-define=APK_DOWNLOAD_URL=https://example.com/hunar.apk
class ApkDownload {
  static const String defaultUrl =
      'https://github.com/tcintern-007/Hunar/releases/latest/download/hunar.apk';

  static const String _override =
      String.fromEnvironment('APK_DOWNLOAD_URL', defaultValue: '');

  /// Effective download URL (build-time override wins when valid).
  static String get url => resolveUrl(_override);

  static String resolveUrl(String override) {
    final candidate = override.trim();
    return isValidApkUrl(candidate) ? candidate : defaultUrl;
  }

  static bool isValidApkUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme) return false;
    if (uri.scheme != 'https') return false;
    return uri.path.toLowerCase().endsWith('.apk');
  }
}
