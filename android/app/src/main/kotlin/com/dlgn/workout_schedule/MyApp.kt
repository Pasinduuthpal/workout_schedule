package com.dlgn.workout_schedule

import android.app.Activity
import android.app.Application
import android.os.Bundle
import android.util.Log
import com.adjust.sdk.Adjust
import com.adjust.sdk.AdjustAttribution
import com.adjust.sdk.AdjustConfig
import com.adjust.sdk.LogLevel

class MyApp : Application() {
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
                val source = it.network
                val campaign = it.campaign
                val adgroup = it.adgroup
                val creative = it.creative
                val trackerName = it.trackerName
                val trackerToken = it.trackerToken

                Log.d(
                    "AdjustAttribution",
                    "source=$source, campaign=$campaign, adgroup=$adgroup, creative=$creative, trackerName=$trackerName, trackerToken=$trackerToken"
                )
            }
        }

        Adjust.onCreate(config)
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
}


