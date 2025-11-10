package com.dlgn.workout_schedule

import android.app.Activity
import android.app.Application
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.util.Log
import com.adjust.sdk.Adjust
import com.adjust.sdk.AdjustAttribution
import com.adjust.sdk.AdjustConfig
import com.adjust.sdk.LogLevel
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

class MyApp : Application() {
    private var methodChannel: MethodChannel? = null
    
    fun setMethodChannel(channel: MethodChannel) {
        methodChannel = channel
    }
    
    override fun onCreate() {
        super.onCreate()

        val appToken = BuildConfig.ADJUST_APP_TOKEN
        val environment = AdjustConfig.ENVIRONMENT_PRODUCTION
        val config = AdjustConfig(this, appToken, environment)

        // Enable verbose logs on debug builds to verify integration easily
        if (BuildConfig.DEBUG) {
            config.setLogLevel(LogLevel.VERBOSE)
        }

        // Attribution listener logs to Logcat
        config.setOnAttributionChangedListener { attribution: AdjustAttribution? ->
            attribution?.let {
                Log.d("AdjustAttribution", "✅ Attribution callback fired!")
                saveAdjustAttribution(it)
            } ?: run {
                Log.d("AdjustAttribution", "⚠️ Attribution callback fired but attribution is null")
            }
        }

        Adjust.onCreate(config)
        
        // Try to request attribution again after a short delay
        // This might trigger the callback if attribution was already received
        // Also retry saving if method channel wasn't ready
        android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
            Log.d("AdjustAttribution", "🔄 Requesting attribution check...")
            // Adjust SDK doesn't have a direct method to get attribution,
            // but we can try to trigger it by requesting attribution
            try {
                val attribution = Adjust.getAttribution()
                attribution?.let {
                    Log.d("AdjustAttribution", "✅ Got attribution directly: $it")
                    saveAdjustAttribution(it)
                }
            } catch (e: Exception) {
                Log.d("AdjustAttribution", "⚠️ Could not get attribution directly: ${e.message}")
            }
        }, 2000)
        
        // Retry sending to method channel after a longer delay in case it wasn't ready
        android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
            Log.d("AdjustAttribution", "🔄 Retrying method channel setup...")
            try {
                val attribution = Adjust.getAttribution()
                attribution?.let {
                    Log.d("AdjustAttribution", "🔄 Retrying save with method channel: $it")
                    saveAdjustAttribution(it)
                }
            } catch (e: Exception) {
                Log.d("AdjustAttribution", "⚠️ Could not retry attribution: ${e.message}")
            }
        }, 5000)
        registerActivityLifecycleCallbacks(object : Application.ActivityLifecycleCallbacks {
            override fun onActivityResumed(activity: Activity) {
                Adjust.onResume()
            }

            override fun onActivityPaused(activity: Activity) {
                Adjust.onPause()
            }

            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityStarted(activity: Activity) {}
            override fun onActivityStopped(activity: Activity) {}
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        })
    }
    
    private fun saveAdjustAttribution(attribution: AdjustAttribution) {
        //step 1 -- Get data from adjust and save to shared preferences

        val source = (attribution.network ?: "").replace(" ", "")
        val campaign = attribution.campaign ?: ""
        val adgroup = attribution.adgroup ?: ""
        val creative = attribution.creative ?: ""
        val trackerName = attribution.trackerName ?: ""
        val trackerToken = attribution.trackerToken ?: ""

        Log.d(
            "AdjustAttribution",
            "source=$source, campaign=$campaign, adgroup=$adgroup, creative=$creative, trackerName=$trackerName, trackerToken=$trackerToken"
        )

        // Save to SharedPreferences (Flutter SharedPreferences format)
        val prefs: SharedPreferences = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val editor = prefs.edit()
        // Flutter SharedPreferences stores keys with "flutter." prefix
        editor.putString("flutter.adjust_source", source)
        editor.putString("flutter.adjust_campaign", campaign)
        editor.putString("flutter.adjust_adgroup", adgroup)
        editor.putString("flutter.adjust_creative", creative)
        editor.putString("flutter.adjust_trackerName", trackerName)
        editor.putString("flutter.adjust_trackerToken", trackerToken)
        val saved = editor.commit() // Use commit() instead of apply() for synchronous write
        
        Log.d("AdjustAttribution", "Adjust data saved to SharedPreferences: $saved")
        Log.d("AdjustAttribution", "Verifying saved values:")
        Log.d("AdjustAttribution", "  - flutter.adjust_source: ${prefs.getString("flutter.adjust_source", "")}")
        Log.d("AdjustAttribution", "  - flutter.adjust_trackerToken: ${prefs.getString("flutter.adjust_trackerToken", "")}")
        
        // Also send to Flutter via method channel to update Flutter's SharedPreferences cache
        if (methodChannel != null) {
            try {
                methodChannel!!.invokeMethod("adjustAttribution", mapOf(
                    "source" to source,
                    "campaign" to campaign,
                    "adgroup" to adgroup,
                    "creative" to creative,
                    "trackerName" to trackerName,
                    "trackerToken" to trackerToken
                ))
                Log.d("AdjustAttribution", "✅ Method channel called successfully")
            } catch (e: Exception) {
                Log.e("AdjustAttribution", "❌ Error calling method channel: ${e.message}")
            }
        } else {
            Log.w("AdjustAttribution", "⚠️ Method channel is null, cannot send to Flutter")
        }
    }
}


