package com.dlgn.workout_schedule

import android.app.Application
import android.util.Log
import com.adjust.sdk.Adjust
import com.adjust.sdk.AdjustAttribution
import com.adjust.sdk.AdjustConfig
import com.adjust.sdk.LogLevel
import com.adjust.sdk.AdjustLifecycleCallbacks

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
        registerActivityLifecycleCallbacks(AdjustLifecycleCallbacks())
    }
}


