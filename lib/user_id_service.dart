// lib/user_id_service.dart
// ✅ FIXED: renamed 'platform' → 'devicePlatform' and 'timestamp' → 'eventTimestamp'
// These are reserved attribute names in New Relic and were being silently dropped.

import 'dart:io';
import 'package:newrelic_mobile/newrelic_mobile.dart';
import 'logger_service.dart';

class UserIdService {
  static Future<UserIdResult> setUserId(String userId) async {
    final platform = Platform.isAndroid ? 'Android' : 'iOS';

    if (userId.trim().isEmpty) {
      AppLogger.warning('setUserId | SKIPPED — userId is empty');
      return UserIdResult(
          success: false, message: 'User ID cannot be empty.', userId: userId);
    }

    AppLogger.info(
      'setUserId | ATTEMPT — devicePlatform=$platform userId="$userId"',
      extra: {'devicePlatform': platform, 'userId': userId},
    );

    try {
      // ── THE KEY CALL ──────────────────────────────────────
      NewrelicMobile.instance.setUserId(userId);
      // ─────────────────────────────────────────────────────

      AppLogger.info(
        'setUserId | SUCCESS — devicePlatform=$platform userId="$userId"',
        extra: {
          'devicePlatform': platform, // ✅ renamed from 'platform'
          'userId': userId,
          'status': 'SUCCESS',
        },
      );

      // ✅ Fixed attribute names — no more reserved name errors
      NewrelicMobile.instance.recordCustomEvent(
        'SetUserIdEvent',
        eventName: 'setUserId_success',
        eventAttributes: {
          'userId': userId,
          'devicePlatform': platform,    // ✅ was 'platform' — RESERVED
          'status': 'SUCCESS',
          'eventTimestamp': DateTime.now().toIso8601String(), // ✅ was 'timestamp' — RESERVED
          'appVersion': '1.0.0',
        },
      );

      return UserIdResult(
        success: true,
        message: 'User ID "$userId" set successfully on $platform.',
        userId: userId,
      );
    } catch (e, stack) {
      AppLogger.error(
        'setUserId | FAILED — devicePlatform=$platform userId="$userId"',
        error: e,
        stack: stack,
        extra: {
          'devicePlatform': platform,
          'userId': userId,
          'status': 'FAILED',
        },
      );

      NewrelicMobile.instance.recordCustomEvent(
        'SetUserIdEvent',
        eventName: 'setUserId_failed',
        eventAttributes: {
          'userId': userId,
          'devicePlatform': platform,    // ✅ fixed
          'status': 'FAILED',
          'errorDetail': e.toString(),
          'eventTimestamp': DateTime.now().toIso8601String(), // ✅ fixed
        },
      );

      return UserIdResult(
        success: false,
        message: 'setUserId failed on $platform:\n$e',
        userId: userId,
      );
    }
  }

  static Future<void> clearUserId() async {
    final platform = Platform.isAndroid ? 'Android' : 'iOS';
    AppLogger.info('setUserId | CLEARING userId',
        extra: {'devicePlatform': platform});
    try {
      NewrelicMobile.instance.setUserId('');
      AppLogger.info('setUserId | CLEARED successfully',
          extra: {'devicePlatform': platform});
    } catch (e) {
      AppLogger.error('setUserId | CLEAR FAILED',
          error: e, extra: {'devicePlatform': platform});
    }
  }
}

class UserIdResult {
  final bool success;
  final String message;
  final String userId;
  const UserIdResult(
      {required this.success, required this.message, required this.userId});
}