import 'dart:io';
import 'package:intl/intl.dart';
import 'file_storage_helper.dart';

/// Service to handle application logging to files for development and debugging
class AppLogger {
  static File? _logFile;
  static bool _initialized = false;

  /// Initialize the logger and create the log file for today
  static Future<void> init() async {
    if (_initialized) return;
    try {
      final logsDir = await FileStorageHelper.getLogsDirectory();
      
      // Create a log file for each day
      final date = DateFormat('yyyy-MM-dd').format(DateTime.now());
      _logFile = File('${logsDir.path}/log_$date.txt');
      
      _initialized = true;
      log('--- Logger Initialized ---');
    } catch (e) {
      // Fallback to console if file logging fails
      print('Failed to initialize logger: $e');
    }
  }

  /// Log a message with a specific level
  static void log(String message, {String level = 'INFO', Object? error, StackTrace? stackTrace}) {
    final timestamp = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    
    // Format the log entry
    String logEntry = '[$timestamp] [$level] $message';
    if (error != null) {
      logEntry += '\nError: $error';
    }
    if (stackTrace != null) {
      logEntry += '\nStackTrace: $stackTrace';
    }
    logEntry += '\n' + ('-' * 50) + '\n';
    
    // Print to console (standard behavior)
    print(logEntry);
    
    // Write to file asynchronously
    _writeToLogFile(logEntry);
  }

  /// Log an error message
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    log(message, level: 'ERROR', error: error, stackTrace: stackTrace);
  }

  /// Log a warning message
  static void warning(String message) {
    log(message, level: 'WARNING');
  }

  /// Log an info message
  static void info(String message) {
    log(message, level: 'INFO');
  }

  /// Internal method to write entry to the log file
  static Future<void> _writeToLogFile(String entry) async {
    if (_logFile == null) return;
    try {
      await _logFile!.writeAsString(entry, mode: FileMode.append, flush: true);
    } catch (e) {
      print('Failed to write to log file: $e');
    }
  }

  /// Get the current log file path
  static String? get currentLogPath => _logFile?.path;
}
