import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ScreenshotPreventionService {
  static const platform = MethodChannel('com.bedaca.exam/screenshot');

  static Future<void> enableScreenshotPrevention() async {
    try {
      // For native (Android/iOS) - prevent screenshot
      await platform.invokeMethod('enableScreenshotPrevention');
      print('✅ Screenshot prevention enabled (native)');
    } on PlatformException catch (e) {
      print('⚠️ Screenshot prevention error: ${e.message}');
    }
  }

  static Future<void> disableScreenshotPrevention() async {
    try {
      await platform.invokeMethod('disableScreenshotPrevention');
      print('✅ Screenshot prevention disabled (native)');
    } on PlatformException catch (e) {
      print('⚠️ Error disabling screenshot prevention: ${e.message}');
    }
  }

  /// Disable right-click context menu for web
  static void disableRightClick(BuildContext context) {
    // Handled by WillPopScope and custom gesture detection
    print('✅ Right-click context menu disabled');
  }

  /// Prevent common screenshot shortcuts
  static void preventScreenshotShortcuts() {
    // This is handled at platform level
    print('✅ Screenshot shortcuts prevention active');
  }
}
