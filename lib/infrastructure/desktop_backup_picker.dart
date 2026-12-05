import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:file_selector_windows/file_selector_windows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final desktopBackupPickerProvider = Provider<DesktopBackupPicker>(
  (_) => const DesktopBackupPicker(),
);

/// The native Open and Save dialogs return paths on desktop. In particular,
/// macOS does not populate the in-memory bytes in a pick result.
class DesktopBackupPicker {
  const DesktopBackupPicker();

  Future<File?> open({required String title}) async {
    if (Platform.isWindows) {
      // The Windows shell ties this dialog to the actual Flutter view.
      final file = await FileSelectorWindows().openFile();
      return file == null ? null : File(file.path);
    }
    // Some save dialogs allow custom extensions. Accept any filename here
    // and let the portable backup parser inspect the actual contents.
    final result = await FilePicker.pickFiles(
      dialogTitle: title,
      lockParentWindow: true,
    );
    final path = result?.files.firstOrNull?.path;
    return path == null ? null : File(path);
  }

  Future<File?> save({required String title, required String fileName}) async {
    if (Platform.isWindows) {
      // FilePicker configures its legacy Save As dialog to require an existing
      // file. Use the Windows shell's IFileSaveDialog for new backups.
      final path = await FileSelectorWindows().getSavePath(
        suggestedName: fileName,
      );
      return path == null ? null : File(path);
    }
    final path = await FilePicker.saveFile(
      dialogTitle: title,
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: const ['json'],
      lockParentWindow: true,
    );
    return path == null ? null : File(path);
  }
}
