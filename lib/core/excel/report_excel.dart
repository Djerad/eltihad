import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

/// Builds a one-sheet .xlsx file for a report (CLAUDE.md Phase 6:
/// "export PDF and Excel").
Uint8List buildReportExcel({
  required String title,
  required List<String> headers,
  required List<List<String>> rows,
  List<String>? totalsRow,
}) {
  final excel = Excel.createExcel();
  // Excel sheet names are capped at 31 characters and can't contain
  // / \ ? * [ ] : — report titles here are plain French words, but trim
  // defensively in case that changes.
  final sheetName = title.length > 31 ? title.substring(0, 31) : title;
  final defaultSheet = excel.getDefaultSheet();
  if (defaultSheet != null && defaultSheet != sheetName) {
    excel.rename(defaultSheet, sheetName);
  }

  excel.appendRow(sheetName, [for (final h in headers) TextCellValue(h)]);
  for (final row in rows) {
    excel.appendRow(sheetName, [for (final cell in row) TextCellValue(cell)]);
  }
  if (totalsRow != null) {
    excel.appendRow(sheetName, [for (final cell in totalsRow) TextCellValue(cell)]);
  }

  final bytes = excel.encode();
  if (bytes == null) {
    throw StateError('Erreur lors de la génération du fichier Excel.');
  }
  return Uint8List.fromList(bytes);
}

/// Lets the user pick a folder, then saves [bytes] there as
/// `<fileNamePrefix>_<timestamp>.xlsx`. Returns the full path, or null if
/// the user cancelled the folder picker.
Future<String?> saveReportExcel({required String fileNamePrefix, required Uint8List bytes}) async {
  final folderUri = await FilePicker.pickDirectory(dialogTitle: "Choisir le dossier d'export");
  if (folderUri == null) return null;
  final folder = folderUri.toFilePath();

  final timestamp = DateFormat('yyyy-MM-dd_HH-mm').format(DateTime.now());
  final fullPath = p.join(folder, '${fileNamePrefix}_$timestamp.xlsx');
  await File(fullPath).writeAsBytes(bytes);
  return fullPath;
}
