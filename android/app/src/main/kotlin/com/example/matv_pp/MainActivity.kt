package com.example.matv_pp

import android.content.Context
import android.os.Build
import android.provider.Settings
import android.telephony.TelephonyManager
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.redcloud.matv_app/channel"
    private val tag = "MainActivity"
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDeviceIMEI" -> {
                        executor.execute {
                            val deviceId = getDeviceIMEI()
                            runOnUiThread {
                                result.success(deviceId)
                            }
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    @Suppress("DEPRECATION", "HardwareIds")
    private fun getDeviceIMEI(): String? {
        return try {
            Log.i(tag, ">> Getting device IMEI")
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                val telephonyManager =
                    getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
                val imei = telephonyManager?.deviceId
                if (!imei.isNullOrBlank()) {
                    Log.i(tag, ">> Got IMEI from TelephonyManager")
                    return imei
                }
            }
            Log.i(tag, ">> Got device ID from Settings.Secure.ANDROID_ID")
            Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
        } catch (e: Exception) {
            Log.d(tag, ">> Error retrieving IMEI: ${e.message}")
            null
        }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }
}
