import 'package:flutter/services.dart';

class AntiTranslateService {
  static const platform = MethodChannel('com.bedaca.exam/anti_translate');

  /// Block translate app attempts - native Android implementation
  static Future<bool> enableAntiTranslate() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('enableAntiTranslate') ?? false;

      if (result) {
        print('✅ Anti-Translate ENABLED - Translate apps are blocked');
      } else {
        print('⚠️  Anti-Translate activation may have limited support');
      }
      return result;
    } on PlatformException catch (e) {
      print('ℹ️  Anti-Translate info: ${e.message}');
      return false;
    }
  }

  /// Disable anti-translate restrictions
  static Future<bool> disableAntiTranslate() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('disableAntiTranslate') ?? false;

      if (result) {
        print('✅ Anti-Translate DISABLED');
      }
      return result;
    } on PlatformException catch (e) {
      print('❌ Error disabling anti-translate: ${e.message}');
      return false;
    }
  }

  /// Check if anti-translate is active
  static Future<bool> isAntiTranslateEnabled() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('isAntiTranslateEnabled') ?? false;
      return result;
    } on PlatformException catch (e) {
      print('❌ Error checking anti-translate status: ${e.message}');
      return false;
    }
  }

  /// Get anti-translate status
  static Future<String?> getAntiTranslateStatus() async {
    try {
      final String? status = await platform.invokeMethod<String>(
        'getAntiTranslateStatus',
      );
      return status;
    } on PlatformException catch (e) {
      return 'Error: ${e.message}';
    }
  }
}
