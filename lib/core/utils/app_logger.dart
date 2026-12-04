import 'package:flutter/foundation.dart';

abstract final class AppLogger {
  static void info(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[Orbit][INFO][$tag] $message');
    }
  }

  static void warn(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[Orbit][WARN][$tag] $message');
    }
  }

  static void error(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[Orbit][ERROR][$tag] $message');
    }
  }
}
