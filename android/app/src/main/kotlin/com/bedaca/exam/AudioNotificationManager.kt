package com.bedaca.exam

import android.app.Activity
import android.content.Context
import android.media.AudioManager
import android.media.MediaPlayer
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class AudioNotificationManager(private val activity: Activity) {
  companion object {
    private const val CHANNEL = "com.bedaca.exam/audio"
  }

  private var mediaPlayer: MediaPlayer? = null
  private val vibrator = activity.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
  private val audioManager = activity.getSystemService(Context.AUDIO_SERVICE) as? AudioManager

  fun setupMethodChannel(flutterEngine: FlutterEngine) {
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "playExitNotification" -> {
            result.success(playExitNotification())
          }
          "playAlarm" -> {
            result.success(playAlarm())
          }
          else -> result.notImplemented()
        }
      }
  }

  private fun playExitNotification(): Boolean {
    return try {
      // Set volume to MAXIMUM
      audioManager?.setStreamVolume(
        AudioManager.STREAM_ALARM,
        audioManager?.getStreamMaxVolume(AudioManager.STREAM_ALARM) ?: 15,
        0
      )

      // Play alarm tone
      playAlarmTone()

      // Vibrate 3 times
      vibratePattern()

      println("🔔 Exit notification played at FULL VOLUME")
      true
    } catch (e: Exception) {
      println("❌ Error playing notification: ${e.message}")
      false
    }
  }

  private fun playAlarm(): Boolean {
    return try {
      playAlarmTone()
      println("🔊 Alarm played")
      true
    } catch (e: Exception) {
      println("❌ Error playing alarm: ${e.message}")
      false
    }
  }

  private fun playAlarmTone() {
    try {
      mediaPlayer?.release()
      
      // Use system alarm tone (RINGTONE_TYPE_ALARM)
      val ringtoneUri = android.media.RingtoneManager.getDefaultUri(
        android.media.RingtoneManager.TYPE_ALARM
      )

      mediaPlayer = MediaPlayer().apply {
        setAudioStreamType(AudioManager.STREAM_ALARM)
        setDataSource(activity, ringtoneUri)
        prepare()
        start()
      }

      println("✅ System alarm tone playing")
    } catch (e: Exception) {
      println("❌ Error in playAlarmTone: ${e.message}")
      // Fallback to vibration
      vibratePattern()
    }
  }

  private fun vibratePattern() {
    try {
      // Vibration pattern: 3 strong vibrations (200ms pause between)
      val pattern = longArrayOf(0, 200, 200, 200, 200, 200, 200)

      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        val amplitudes = intArrayOf(0, 255, 0, 255, 0, 255, 0)
        val effect = VibrationEffect.createWaveform(pattern, amplitudes, -1)
        vibrator?.vibrate(effect)
      } else {
        @Suppress("DEPRECATION")
        vibrator?.vibrate(pattern, -1)
      }

      println("📳 Vibration pattern executed")
    } catch (e: Exception) {
      println("❌ Error vibrating: ${e.message}")
    }
  }

  fun stop() {
    try {
      mediaPlayer?.stop()
      mediaPlayer?.release()
      mediaPlayer = null
      println("⏹️  Audio playback stopped")
    } catch (e: Exception) {
      println("Error stopping audio: ${e.message}")
    }
  }

  fun dispose() {
    stop()
  }
}
