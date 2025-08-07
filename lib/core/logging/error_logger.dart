import 'dart:developer' as developer;
import 'package:logging/logging.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class AppLogger {
  static final AppLogger _instance = AppLogger._internal();
  factory AppLogger() => _instance;
  AppLogger._internal();
  
  late final Logger _logger;
  
  void init() {
    _logger = Logger('GasPlantMonitor');
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen(_onLogRecord);
  }
  
  void _onLogRecord(LogRecord record) {
    developer.log(
      record.message,
      time: record.time,
      level: record.level.value,
      name: record.loggerName,
      error: record.error,
      stackTrace: record.stackTrace,
    );
    
    // Send critical errors to Crashlytics
    if (record.level >= Level.SEVERE) {
      FirebaseCrashlytics.instance.recordError(
        record.error ?? record.message,
        record.stackTrace,
        fatal: record.level == Level.SHOUT,
      );
    }
  }
  
  void logInfo(String message) => _logger.info(message);
  void logWarning(String message) => _logger.warning(message);
  void logError(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.severe(message, error, stackTrace);
  }
  void logDebug(String message) => _logger.fine(message);
}