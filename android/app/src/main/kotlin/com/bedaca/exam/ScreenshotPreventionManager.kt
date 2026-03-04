package com.bedaca.exam

import android.app.Activity
import android.view.WindowManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class ScreenshotPreventionManager(private val activity: Activity) {
  companion object {
    private const val CHANNEL = "com.bedaca.exam/screenshot"
    private var isScreenshotPrevented = false
  }

  fun setupMethodChannel(flutterEngine: FlutterEngine) {
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "enableScreenshotPrevention" -> {
            result.success(enableScreenshotPrevention())
          }
          "disableScreenshotPrevention" -> {
            result.success(disableScreenshotPrevention())
          }
          "isScreenshotPrevented" -> {
            result.success(isScreenshotPrevented)
          }
          else -> result.notImplemented()
        }
      }
  }

  private fun enableScreenshotPrevention(): Boolean {
    return try {
      // Prevent screenshot by setting FLAG_SECURE
      activity.window.setFlags(
        WindowManager.LayoutParams.FLAG_SECURE,
        WindowManager.LayoutParams.FLAG_SECURE
      )
      isScreenshotPrevented = true
      println("✅ Screenshot Prevention ENABLED - Screenshots are now blocked")
      true
    } catch (e: Exception) {
      println("❌ Error enabling screenshot prevention: ${e.message}")
      false
    }
  }

  private fun disableScreenshotPrevention(): Boolean {
    return try {
      // Remove FLAG_SECURE to allow screenshots
      activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
      isScreenshotPrevented = false
      println("✅ Screenshot Prevention DISABLED - Screenshots are now allowed")
      true
    } catch (e: Exception) {
      println("❌ Error disabling screenshot prevention: ${e.message}")
      false
    }
  }
}
