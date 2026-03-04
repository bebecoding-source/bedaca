import 'package:flutter/services.dart';

class KioskModeService {
  static const platform = MethodChannel('com.bedaca.exam/kiosk');

  /// Enable Kiosk Mode - locks app and prevents switching
  static Future<bool> enableKioskMode() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('enableKiosk') ?? false;

      if (result) {
        print('✅ Kiosk Mode ENABLED - App is now locked');
        print('⚠️  Student CANNOT switch to other apps');
      } else {
        print('❌ Kiosk Mode failed to enable');
      }
      return result;
    } on PlatformException catch (e) {
      print('❌ Kiosk Mode Error: ${e.message}');
      print('ℹ️  This requires Device Admin privileges or Kiosk setup');
      return false;
    }
  }

  /// Disable Kiosk Mode - unlocks app
  static Future<bool> disableKioskMode() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('disableKiosk') ?? false;

      if (result) {
        print('✅ Kiosk Mode DISABLED - App is now unlocked');
      }
      return result;
    } on PlatformException catch (e) {
      print('❌ Kiosk Mode Disable Error: ${e.message}');
      return false;
    }
  }

  /// Check if app is in Kiosk Mode
  static Future<bool> isKioskModeEnabled() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('isKioskEnabled') ?? false;
      return result;
    } on PlatformException catch (e) {
      print('❌ Error checking Kiosk status: ${e.message}');
      return false;
    }
  }

  /// Get status message
  static Future<String?> getKioskStatus() async {
    try {
      final String? status = await platform.invokeMethod<String>(
        'getKioskStatus',
      );
      return status;
    } on PlatformException catch (e) {
      return 'Error: ${e.message}';
    }
  }
}
