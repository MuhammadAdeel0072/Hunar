import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Mobile/desktop: save into the app documents folder.
Future<String> saveExportFile(
    String filename, List<int> bytes, String mime) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
