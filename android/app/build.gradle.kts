plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties
import java.io.FileInputStream

// Load keystore properties from key.properties file
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Load local properties to source secrets like Adjust app token without committing them
val localPropertiesFile = rootProject.file("local.properties")
val localProperties = Properties()
if (localPropertiesFile.exists()) {
    localProperties.load(FileInputStream(localPropertiesFile))
}

android {
    namespace = "com.dlgn.workout_schedule"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.dlgn.workout_schedule"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Expose Adjust app token to code via BuildConfig (read from local.properties: adjustAppToken)
        val adjustToken = (localProperties["adjustAppToken"] as String?) ?: ""
        buildConfigField("String", "ADJUST_APP_TOKEN", "\"$adjustToken\"")
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = rootProject.file((keystoreProperties["storeFile"] as String).trim())
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Use the signing config we defined above
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                // Fallback to debug signing if keystore doesn't exist
                signingConfigs.getByName("debug")
            }
            
            // Enable minification and R8 optimization
            isMinifyEnabled = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

dependencies {
    // Adjust SDK and required dependencies
    implementation("com.adjust.sdk:adjust-android:4.38.5")
    implementation("com.android.installreferrer:installreferrer:2.2")
    implementation("com.google.android.gms:play-services-ads-identifier:18.0.1")
    
    // Play Core for Flutter deferred components (optional but required by R8)
    implementation("com.google.android.play:core:1.10.3")
}

configurations.all {
    resolutionStrategy {
        force("com.google.android.play:core:1.10.3")
        force("com.google.android.play:app-update:2.1.0")
        force("com.google.android.play:feature-delivery:2.1.0")
        force("com.google.android.play:review:2.0.1")
        force("com.google.android.play:core-common:2.0.3")
    }
}

flutter {
    source = "../.."
}
