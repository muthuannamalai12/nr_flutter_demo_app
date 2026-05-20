// lib/logger_service.dart
//
// Thin wrapper around the `logger` package.
// Every log line is:
//   1. Printed to the Flutter console (visible in `flutter run` output)
//   2. Forwarded to New Relic as a custom event so you can query it in NRQL
//
// Usage:
//   AppLogger.info('something happened');
//   AppLogger.error('setUserId failed', error: e);

import 'package:logger/logger.dart';
import 'package:newrelic_mobile/newrelic_mobile.dart';

class AppLogger {
  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 1,
      errorMethodCount: 5,
      lineLength: 100,
      colors: true,
      printEmojis: true,
    ),
  );

  // ── Public helpers ────────────────────────────────────────

  static void info(String message, {Map<String, dynamic>? extra}) {
    _logger.i(message);
    _sendToNewRelic('INFO', message, extra: extra);
  }

  static void warning(String message, {Map<String, dynamic>? extra}) {
    _logger.w(message);
    _sendToNewRelic('WARNING', message, extra: extra);
  }

  static void error(String message,
      {Object? error, StackTrace? stack, Map<String, dynamic>? extra}) {
    _logger.e(message, error: error, stackTrace: stack);
    _sendToNewRelic('ERROR', message, extra: {
      if (extra != null) ...extra,
      if (error != null) 'errorDetail': error.toString(),
    });
  }

  static void debug(String message, {Map<String, dynamic>? extra}) {
    _logger.d(message);
    // debug logs stay local only — don't send noise to NR
  }

  // ── Internal ──────────────────────────────────────────────

  static void _sendToNewRelic(String level, String message,
      {Map<String, dynamic>? extra}) {
    final attrs = <String, dynamic>{
      'logLevel': level,
      'message': message,
      'source': 'AppLogger',
      if (extra != null) ...extra,
    };
    // recordCustomEvent keeps every log line visible in:
    //   NRQL → SELECT * FROM FlutterAppLog
    NewrelicMobile.instance.recordCustomEvent(
      'FlutterAppLog',
      eventName: message,
      eventAttributes: attrs,
    );
  }
}