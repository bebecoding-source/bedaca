import 'package:flutter/services.dart';

class AudioNotificationService {
  static const platform = MethodChannel('com.bedaca.exam/audio');

  /// Play exit notification sound at full volume with vibration
  static Future<void> playExitNotification() async {
    try {
      // Call native Android method to play system alarm
      final bool result =
          await platform.invokeMethod<bool>('playExitNotification') ?? false;

      if (result) {
        print('🔔 Exit notification sound played at FULL VOLUME');
      } else {
        print('⚠️  Audio notification failed');
      }
    } catch (e) {
      print('❌ Error playing notification: $e');
    }
  }

  /// Play alarm sound
  static Future<void> playAlarm() async {
    try {
      final bool result =
          await platform.invokeMethod<bool>('playAlarm') ?? false;

      if (result) {
        print('🔊 Alarm sound played');
      }
    } catch (e) {
      print('Error playing alarm: $e');
    }
  }

  /// Dispose audio resources
  static Future<void> dispose() async {
    try {
      // Let Kotlin side handle cleanup
      print('Audio player disposed');
    } catch (e) {
      print('Error disposing audio player: $e');
    }
  }
}
