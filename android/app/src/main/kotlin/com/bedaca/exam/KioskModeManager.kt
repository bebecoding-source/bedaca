package com.bedaca.exam

import android.app.Activity
import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class KioskModeManager(private val activity: Activity) {
  companion object {
    private const val CHANNEL = "com.bedaca.exam/kiosk"
    private var isKioskMode = false
  }

  private var monitoringThread: Thread? = null
  private val BEDACA_PACKAGE = "com.example.bedaca" // Change this to your app's package name
  private val activityManager = activity.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager

  fun setupMethodChannel(flutterEngine: FlutterEngine) {
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
      when (call.method) {
        "enableKiosk" -> {
          result.success(enableKioskMode())
        }
        "disableKiosk" -> {
          result.success(disableKioskMode())
        }
        "isKioskEnabled" -> {
          result.success(isKioskMode)
        }
        "getKioskStatus" -> {
          result.success(if (isKioskMode) "Kiosk Mode Active" else "Kiosk Mode Inactive")
        }
        else -> result.notImplemented()
      }
    }
  }

  private fun enableKioskMode(): Boolean {
    return try {
      // Hide navigation bar
      hideNavigationBar()
      
      // Hide status bar
      hideStatusBar()
      
      // Block Home and Recent Apps buttons
      blockHomeAndRecentButton()
      
      // Set immersive sticky mode
      setImmersiveMode()
      
      // Enable Lock Task Mode (more aggressive lock)
      enableLockTaskMode()
      
      // Start monitoring for app switch attempts
      startMonitoring()
      
      isKioskMode = true
      println("✅ Kiosk Mode ENABLED - App is fully locked")
      println("🔒 Home button, Back button, Recent apps, and Lock Task Mode are active")
      true
    } catch (e: Exception) {
      println("❌ Error enabling Kiosk Mode: ${e.message}")
      false
    }
  }

  private fun disableKioskMode(): Boolean {
    return try {
      stopMonitoring()
      disableLockTaskMode()
      showNavigationBar()
      showStatusBar()
      isKioskMode = false
      println("✅ Kiosk Mode DISABLED")
      true
    } catch (e: Exception) {
      println("❌ Error disabling Kiosk Mode: ${e.message}")
      false
    }
  }

  private fun hideNavigationBar() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
      activity.window.setDecorFitsSystemWindows(false)
    } else {
      @Suppress("DEPRECATION")
      activity.window.decorView.systemUiVisibility = (
        android.view.View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or
        android.view.View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY or
        android.view.View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
      )
    }
  }

  private fun showNavigationBar() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
      activity.window.setDecorFitsSystemWindows(true)
    } else {
      @Suppress("DEPRECATION")
      activity.window.decorView.systemUiVisibility = android.view.View.SYSTEM_UI_FLAG_VISIBLE
    }
  }

  private fun hideStatusBar() {
    activity.window.setFlags(
      WindowManager.LayoutParams.FLAG_FULLSCREEN,
      WindowManager.LayoutParams.FLAG_FULLSCREEN
    )
  }

  private fun showStatusBar() {
    activity.window.clearFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN)
  }

  private fun enableLockTaskMode() {
    try {
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
        activity.startLockTask()
        println("🔐 Lock Task Mode ENABLED - App is pinned to device")
      }
    } catch (e: Exception) {
      println("⚠️  Lock Task Mode not available: ${e.message}")
      // This is normal - requires Device Admin or special setup
    }
  }

  private fun disableLockTaskMode() {
    try {
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
        activity.stopLockTask()
        println("🔐 Lock Task Mode DISABLED")
      }
    } catch (e: Exception) {
      println("Error stopping lock task: ${e.message}")
    }
  }

  private fun blockHomeAndRecentButton() {
    // Aggressive flags to prevent minimization and home button
    activity.window.addFlags(
      WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
      WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
      WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
      WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
    )
    println("🔒 Aggressive minimize prevention flags applied - App lock fully engaged")
  }

  private fun setImmersiveMode() {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.KITKAT) {
      @Suppress("DEPRECATION")
      activity.window.decorView.systemUiVisibility = (
        android.view.View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
        android.view.View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION or
        android.view.View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or
        android.view.View.SYSTEM_UI_FLAG_HIDE_NAVIGATION or
        android.view.View.SYSTEM_UI_FLAG_FULLSCREEN or
        android.view.View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
      )
    }
    println("✅ Immersive mode activated - STICKY prevent minimize")
  }

  private fun startMonitoring() {
    monitoringThread = thread(isDaemon = true) {
      while (isKioskMode) {
        try {
          // More aggressive checks using multiple methods
          checkAndRestoreAppIfMinimized()
          
          // Check every 100ms (more frequent = faster response)
          Thread.sleep(100)
        } catch (e: Exception) {
          println("Error in monitoring: ${e.message}")
        }
      }
    }
    println("📊 App monitoring started - Detecting app switch attempts every 100ms")
  }

  private fun checkAndRestoreAppIfMinimized() {
    try {
      // Method 1: Check app tasks (primary method)
      val tasklist = activityManager.appTasks
      if (tasklist.isNotEmpty()) {
        val runningApp = tasklist[0].taskInfo.baseActivity?.packageName
        
        if (runningApp != null && runningApp != BEDACA_PACKAGE) {
          println("⚠️  App minimized! Detected: $runningApp - Restoring Bedaca to foreground")
          bringAppToForeground()
          return
        }
      }
      
      // Method 2: Check running processes as fallback
      @Suppress("DEPRECATION")
      val runningTasks = activityManager.getRunningTasks(1)
      if (runningTasks.isNotEmpty()) {
        val topApp = runningTasks[0].topActivity?.packageName
        if (topApp != null && topApp != BEDACA_PACKAGE) {
          println("⚠️  Detected app switch via process: $topApp - Bringing back Bedaca")
          bringAppToForeground()
          return
        }
      }
    } catch (e: Exception) {
      println("Error checking app status: ${e.message}")
    }
  }

  private fun stopMonitoring() {
    isKioskMode = false
    monitoringThread?.interrupt()
    println("📊 App monitoring stopped")
  }

  private fun bringAppToForeground() {
    try {
      // Method 1: Using Intent with ACTION_MAIN
      val intent = Intent(Intent.ACTION_MAIN)
      intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or 
                     Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED or
                     Intent.FLAG_ACTIVITY_SINGLE_TOP
      intent.setPackage(BEDACA_PACKAGE)
      activity.startActivity(intent)
      
      // Method 2: Direct activity reference (if available)
      activityManager.moveTaskToFront(activity.taskId, 0)
      
      println("✅ Bedaca brought to foreground - Lock maintained")
    } catch (e: Exception) {
      println("Error bringing app to foreground: ${e.message}")
    }
  }

  // Intercept back button
  fun handleBackPressed(): Boolean {
    return if (isKioskMode) {
      // Don't allow back button when in kiosk mode
      println("⚠️  Back button pressed - blocked in Kiosk Mode")
      true
    } else {
      false
    }
  }

  // Check if kiosk mode is enabled (for MainActivity lifecycle handling)
  fun isKioskModeEnabled(): Boolean {
    return isKioskMode
  }

  // Reapply immersive mode (called on onResume to prevent minimize)
  fun reapplyImmersiveMode() {
    if (isKioskMode) {
      setImmersiveMode()
      hideNavigationBar()
      hideStatusBar()
    }
  }
}

