import 'package:flutter/foundation.dart';

class AppLogger {
  static void d(String message, [dynamic error]) {
    if (kDebugMode) {
      print('\x1B[34m[DEBUG] $message\x1B[0m');
      if (error != null) {
        print('\x1B[34m[DEBUG ERROR] $error\x1B[0m');
      }
    }
  }

  static void i(String message) {
    if (kDebugMode) {
      print('\x1B[32m[INFO] $message\x1B[0m');
    }
  }

  static void e(String message, [dynamic error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('\x1B[31m[ERROR] $message\x1B[0m');
      if (error != null) {
        print('\x1B[31m[ERROR] $error\x1B[0m');
      }
      if (stackTrace != null) {
        print('\x1B[31m[ERROR] $stackTrace\x1B[0m');
      }
    }
  }

  static void w(String message) {
    if (kDebugMode) {
      print('\x1B[33m[WARNING] $message\x1B[0m');
    }
  }
}
