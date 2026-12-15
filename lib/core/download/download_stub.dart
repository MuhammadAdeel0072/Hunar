/// Fallback: no file export on this platform.
Future<String> saveExportFile(
    String filename, List<int> bytes, String mime) async {
  throw UnsupportedError('Export is not available on this platform.');
}
