import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// Helper class to manage file storage paths for the app
class FileStorageHelper {
  static const String appFolderName = 'poscashier';
  static const String exportsFolderName = 'Exports';
  static const String importsFolderName = 'Imports';
  static const String backupsFolderName = 'Backups';
  static const String logsFolderName = 'Logs';

  /// Get the app's main folder in external storage (accessible to user)
  static Future<Directory> getAppDirectory() async {
    // On Android, we aim for the root of external storage
    if (Platform.isAndroid) {
      // Check for Manage External Storage permission (Android 11+)
      var status = await Permission.manageExternalStorage.status;
      if (!status.isGranted) {
        status = await Permission.manageExternalStorage.request();
      }

      // If still not granted, try the legacy storage permission
      if (!status.isGranted) {
        var storageStatus = await Permission.storage.status;
        if (!storageStatus.isGranted) {
          storageStatus = await Permission.storage.request();
        }
      }

      // Try to use the root of external storage first
      final List<String> possiblePaths = [
        '/storage/emulated/0',
        '/sdcard',
      ];

      for (String path in possiblePaths) {
        final dir = Directory('$path/$appFolderName');
        try {
          if (!await dir.exists()) {
            await dir.create(recursive: true);
          }
          if (await dir.exists()) {
            return dir;
          }
        } catch (e) {
          // Continue to next path or fallback
          continue;
        }
      }

      // Fallback to external storage directory from path_provider
      try {
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          final dir = Directory('${externalDir.path}/$appFolderName');
          if (!await dir.exists()) {
            await dir.create(recursive: true);
          }
          return dir;
        }
      } catch (e) {
        // Fallback to documents
      }
    }

    // iOS or Fallback: Use documents directory
    final docsDir = await getApplicationDocumentsDirectory();
    final appDir = Directory('${docsDir.path}/$appFolderName');
    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }
    return appDir;
  }

  /// Get the exports folder
  static Future<Directory> getExportsDirectory() async {
    final appDir = await getAppDirectory();
    final exportsDir = Directory('${appDir.path}/$exportsFolderName');
    if (!await exportsDir.exists()) {
      await exportsDir.create(recursive: true);
    }
    return exportsDir;
  }

  /// Get the imports folder
  static Future<Directory> getImportsDirectory() async {
    final appDir = await getAppDirectory();
    final importsDir = Directory('${appDir.path}/$importsFolderName');
    if (!await importsDir.exists()) {
      await importsDir.create(recursive: true);
    }
    return importsDir;
  }

  /// Get the backups folder
  static Future<Directory> getBackupsDirectory() async {
    final appDir = await getAppDirectory();
    final backupsDir = Directory('${appDir.path}/$backupsFolderName');
    if (!await backupsDir.exists()) {
      await backupsDir.create(recursive: true);
    }
    return backupsDir;
  }

  /// Get the logs folder
  static Future<Directory> getLogsDirectory() async {
    final appDir = await getAppDirectory();
    final logsDir = Directory('${appDir.path}/$logsFolderName');
    if (!await logsDir.exists()) {
      await logsDir.create(recursive: true);
    }
    return logsDir;
  }

  /// Generate a unique filename with timestamp
  static String generateFileName(String baseName, String extension) {
    final timestamp = DateTime.now();
    final formattedDate = '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
    final formattedTime = '${timestamp.hour.toString().padLeft(2, '0')}-${timestamp.minute.toString().padLeft(2, '0')}';
    return '${baseName}_${formattedDate}_$formattedTime.$extension';
  }

  /// Get full path for an export file
  static Future<String> getExportFilePath(String baseName, String extension) async {
    final exportsDir = await getExportsDirectory();
    final fileName = generateFileName(baseName, extension);
    return '${exportsDir.path}/$fileName';
  }

  /// Get full path for a specific exported file
  static Future<File> createExportFile(String baseName, String extension) async {
    final filePath = await getExportFilePath(baseName, extension);
    return File(filePath);
  }

  /// Get all files in exports folder
  static Future<List<FileSystemEntity>> getExportedFiles() async {
    final exportsDir = await getExportsDirectory();
    if (!await exportsDir.exists()) return [];
    return exportsDir.listSync()
      ..sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
  }

  /// Get the readable path for user display
  static Future<String> getReadablePath() async {
    final appDir = await getAppDirectory();
    return appDir.path.replaceFirst('/storage/emulated/0/', '');
  }
}
