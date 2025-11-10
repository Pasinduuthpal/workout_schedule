package com.dlgn.workout_schedule

import android.content.Context
import android.content.SharedPreferences
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.dlgn.workout_schedule/adjust"
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Set up method channel to send Adjust attribution to Flutter
        val methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        
        // Store reference in MyApp
        (application as? MyApp)?.setMethodChannel(methodChannel)
        
        // Set up method call handler to read Adjust attribution from native SharedPreferences
        methodChannel.setMethodCallHandler { call, result ->
            if (call.method == "getAdjustAttribution") {
                // Read directly from native SharedPreferences
                val prefs: SharedPreferences = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                val attribution = mapOf(
                    "source" to (prefs.getString("flutter.adjust_source", "") ?: ""),
                    "campaign" to (prefs.getString("flutter.adjust_campaign", "") ?: ""),
                    "adgroup" to (prefs.getString("flutter.adjust_adgroup", "") ?: ""),
                    "creative" to (prefs.getString("flutter.adjust_creative", "") ?: ""),
                    "trackerName" to (prefs.getString("flutter.adjust_trackerName", "") ?: ""),
                    "trackerToken" to (prefs.getString("flutter.adjust_trackerToken", "") ?: "")
                )
                result.success(attribution)
            } else {
                result.notImplemented()
            }
        }
    }
} 