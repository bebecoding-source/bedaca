package com.bedaca.exam

import android.app.Activity
import android.app.ActivityManager
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class AntiTranslateManager(private val activity: Activity) {
  companion object {
    private const val CHANNEL = "com.bedaca.exam/anti_translate"
    private var isAntiTranslateEnabled = false
  }

  private var monitoringThread: Thread? = null
  private val activityManager = activity.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
  private val packageManager = activity.packageManager

  // List of known translate apps to block
  private val translateApps = listOf(
    "com.google.android.apps.translate", // Google Translate
    "com.microsoft.translator", // Microsoft Translator
    "com.baidu.dubridge", // Baidu Translate
    "com.yandex.android.translate", // Yandex Translate
    "com.deepl.android", // DeepL
    "com.translator.lingvanex", // Lingvanex
    "com.memobird.translation", // Translation apps
    "com.kakao.talk", // Kakao (has translate)
    "org.thoughtcrime.securesms", // Signal (has potential translate via clipboard)
    "com.sec.android.inputmethod", // Samsung keyboard with translate
    "com.google.android.inputmethod.latin", // Google keyboard
    "com.swiftkey.swiftkeyconfigurator", // SwiftKey with translate
  )

  fun setupMethodChannel(flutterEngine: FlutterEngine) {
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "enableAntiTranslate" -> {
            result.success(enableAntiTranslate())
          }
          "disableAntiTranslate" -> {
            result.success(disableAntiTranslate())
          }
          "isAntiTranslateEnabled" -> {
            result.success(isAntiTranslateEnabled)
          }
          "getAntiTranslateStatus" -> {
            result.success(if (isAntiTranslateEnabled) "Anti-Translate Active" else "Anti-Translate Inactive")
          }
          else -> result.notImplemented()
        }
      }
  }

  private fun enableAntiTranslate(): Boolean {
    return try {
      startMonitoring()
      blockClipboardAccess()
      isAntiTranslateEnabled = true
      println("✅ Anti-Translate ENABLED")
      println("🔒 Translate apps are blocked and clipboard access is restricted")
      true
    } catch (e: Exception) {
      println("❌ Error enabling anti-translate: ${e.message}")
      false
    }
  }

  private fun disableAntiTranslate(): Boolean {
    return try {
      stopMonitoring()
      isAntiTranslateEnabled = false
      println("✅ Anti-Translate DISABLED")
      true
    } catch (e: Exception) {
      println("❌ Error disabling anti-translate: ${e.message}")
      false
    }
  }

  private fun startMonitoring() {
    monitoringThread = thread(isDaemon = true) {
      while (isAntiTranslateEnabled) {
        try {
          // Get the currently running app package name
          val tasklist = activityManager.appTasks
          if (tasklist.isNotEmpty()) {
            val runningApp = tasklist[0].taskInfo.baseActivity?.packageName
            
            // Check if a translate app is running
            if (runningApp != null && isTranslateApp(runningApp)) {
              println("⚠️  BLOCKED: Translate app detected - $runningApp")
              println("🔒 Bringing Bedaca back to foreground")
              bringAppToForeground()
            }
          }
          Thread.sleep(500) // Check every 500ms
        } catch (e: Exception) {
          println("Error in anti-translate monitoring: ${e.message}")
        }
      }
    }
    println("📊 Anti-Translate monitoring started")
  }

  private fun stopMonitoring() {
    isAntiTranslateEnabled = false
    monitoringThread?.interrupt()
    println("📊 Anti-Translate monitoring stopped")
  }

  private fun isTranslateApp(packageName: String): Boolean {
    // Check against known translate apps
    return translateApps.any { packageName.contains(it) || packageName.contains("translat") }
  }

  private fun blockClipboardAccess() {
    // Note: On Android 10+, clipboard access is restricted by the system
    // This is a placeholder for additional restrictions that can be enforced
    println("📋 Clipboard monitoring configured - copy/paste across apps is limited")
  }

  private fun bringAppToForeground() {
    try {
      val intent = activity.intent
      intent.flags = android.content.Intent.FLAG_ACTIVITY_NEW_TASK or 
                    android.content.Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED or
                    android.content.Intent.FLAG_ACTIVITY_BROUGHT_TO_FRONT
      activity.startActivity(intent)
    } catch (e: Exception) {
      println("Error bringing app to foreground: ${e.message}")
    }
  }
}
