package com.example.bedaca

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Build
import android.view.WindowManager
import com.bedaca.exam.ScreenshotPreventionManager
import com.bedaca.exam.AntiTranslateManager
import com.bedaca.exam.KioskModeManager
import com.bedaca.exam.AudioNotificationManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  
  private var kioskModeManager: KioskModeManager? = null
  private var screenshotPreventionManager: ScreenshotPreventionManager? = null
  private var antiTranslateManager: AntiTranslateManager? = null
  private var audioNotificationManager: AudioNotificationManager? = null

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    
    // Use the complete KioskModeManager from separate file
    kioskModeManager = KioskModeManager(this)
    kioskModeManager?.setupMethodChannel(flutterEngine)
    
    screenshotPreventionManager = ScreenshotPreventionManager(this)
    screenshotPreventionManager?.setupMethodChannel(flutterEngine)
    
    antiTranslateManager = AntiTranslateManager(this)
    antiTranslateManager?.setupMethodChannel(flutterEngine)
    
    audioNotificationManager = AudioNotificationManager(this)
    audioNotificationManager?.setupMethodChannel(flutterEngine)
  }

  override fun onResume() {
    super.onResume()
    // Reapply immersive mode when app resumes to prevent minimize
    if (kioskModeManager?.isKioskModeEnabled() == true) {
      kioskModeManager?.reapplyImmersiveMode()
      println("✅ Immersive mode reapplied on resume")
    }
  }

  override fun onBackPressed() {
    // Check if kiosk mode is enabled, if so prevent back button
    if (kioskModeManager?.handleBackPressed() == true) {
      return
    }
    super.onBackPressed()
  }
}
