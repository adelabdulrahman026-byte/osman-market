package com.osmanmarket.osman_market

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.app.NotificationManager
import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth needs a FragmentActivity host to show the biometric prompt.
//
// The power channel exists for one reason: a location share only survives the
// driver leaving the app if the phone lets it, and every manufacturer hides that
// switch in a different place. Each intent below is a known component name for
// that manufacturer's own screen. Nothing is gated on resolveActivity: from
// Android 11 package visibility filters that call, so a phone that does have the
// screen would report that it does not, and the driver would be sent to the app
// settings page while the app believed it had opened the right one. The intent
// is started inside the try instead, and ActivityNotFoundException means "not
// this phone", so the next candidate or the app's own settings page is used.
class MainActivity : FlutterFragmentActivity() {

    // The ringing screen owns its sound. A notification channel keeps the sound
    // it was created with, and a channel pointed at the phone's own ringtone
    // plays nothing on some phones; playing the default ringtone from here,
    // while the screen is up, works the same everywhere and stops the moment
    // the screen goes.
    private var ringtone: Ringtone? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Android 14 and later let the customer refuse the full-screen ringing
        // screen. There is no prompt to show: the switch lives in the app's own
        // settings page, so this reports the real state and opens that page.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "osman/fsi")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(canUseFullScreenIntent())
                    "open" -> result.success(openFullScreenIntentSetting())
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "osman/ringtone")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> result.success(playRingtone())
                    "stop" -> {
                        stopRingtone()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "osman/power")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "info" -> result.success(
                        mapOf(
                            "manufacturer" to Build.MANUFACTURER,
                            "brand" to Build.BRAND,
                            "model" to Build.MODEL,
                            "sdk" to Build.VERSION.SDK_INT
                        )
                    )
                    "batteryExempt" -> result.success(isBatteryExempt())
                    "openBattery" -> result.success(openBattery())
                    "openAutoStart" -> result.success(openAutoStart())
                    else -> result.notImplemented()
                }
            }
    }

    /** True when a notification may take the whole screen (Android 14+). */
    private fun canUseFullScreenIntent(): Boolean {
        if (Build.VERSION.SDK_INT < 34) return true
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        return nm.canUseFullScreenIntent()
    }

    private fun openFullScreenIntentSetting(): Boolean {
        if (Build.VERSION.SDK_INT < 34) return true
        return tryStart(
            Intent(
                Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT,
                Uri.parse("package:$packageName")
            )
        )
    }

    /** The phone's own ringtone, looping while the ringing screen is up. */
    private fun playRingtone(): Boolean {
        stopRingtone()
        return try {
            val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                ?: return false
            val sound = RingtoneManager.getRingtone(applicationContext, uri) ?: return false
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) sound.isLooping = true
            sound.audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            sound.play()
            ringtone = sound
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun stopRingtone() {
        try {
            ringtone?.stop()
        } catch (_: Exception) {
        }
        ringtone = null
    }

    override fun onDestroy() {
        stopRingtone()
        super.onDestroy()
    }

    private fun isBatteryExempt(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) return true
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    /** Start it, and let the failure be the answer. Never ask first. */
    private fun tryStart(intent: Intent): Boolean = try {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
        true
    } catch (e: Exception) {
        false
    }

    private fun appDetails(): Boolean = tryStart(
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
    )

    private fun openBattery(): Boolean {
        if (tryStart(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))) return true
        return appDetails()
    }

    private fun openAutoStart(): Boolean {
        val candidates = when (Build.MANUFACTURER.lowercase()) {
            "xiaomi", "redmi", "poco" -> listOf(
                ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity")
            )
            "oppo", "realme", "oneplus" -> listOf(
                ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
                ComponentName("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity")
            )
            "vivo", "iqoo" -> listOf(
                ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity")
            )
            "huawei", "honor" -> listOf(
                ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity")
            )
            "samsung" -> listOf(
                ComponentName("com.samsung.android.lool", "com.samsung.android.sm.ui.battery.BatteryActivity")
            )
            "infinix", "tecno", "itel" -> listOf(
                ComponentName("com.transsion.phonemaster", "com.transsion.phonemaster.ui.powersaving.PowerSavingActivity")
            )
            else -> emptyList()
        }
        for (c in candidates) {
            if (tryStart(Intent().setComponent(c))) return true
        }
        return appDetails()
    }
}
