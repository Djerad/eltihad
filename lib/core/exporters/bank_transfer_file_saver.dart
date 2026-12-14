import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

/// Lets the user pick a folder, then saves [bytes] there as
/// `<fileNamePrefix>.<extension>`. Returns the full path, or null if the
/// user cancelled the folder picker. Mirrors `saveReportExcel`
/// (`core/excel/report_excel.dart`) so every export in the app follows
/// the same "pick a folder, write the file, hand back the path" flow.
Future<String?> saveBankTransferFile({
  required String fileName,
  required String extension,
  required Uint8List bytes,
}) async {
  final folderUri = await FilePicker.pickDirectory(dialogTitle: "Choisir le dossier d'export");
  if (folderUri == null) return null;
  final folder = folderUri.toFilePath();

  final fullPath = p.join(folder, '$fileName.$extension');
  await File(fullPath).writeAsBytes(bytes);
  return fullPath;
}
