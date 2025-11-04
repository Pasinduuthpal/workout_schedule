# Flutter specific rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase rules
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Adjust SDK
-keep class com.adjust.sdk.** { *; }

# Play Core classes (referenced by Flutter deferred components but not used in this app)
# Using -dontwarn to tell R8 it's OK if these classes are missing (deferred components not used)
-dontwarn com.google.android.play.core.**
# Don't keep these classes since we don't use deferred components

# Hive database
-keep class com.dlgn.workout_schedule.models.** { *; }

# Keep custom model classes that are used in the app
-keepclassmembers class * {
    @androidx.annotation.Keep <methods>;
}
-keep class * extends java.util.ListResourceBundle {
    protected Object[][] getContents();
}

# Prevents warnings about missing constructor in generated code
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}

# General optimization
-optimizationpasses 5
-dontusemixedcaseclassnames
-dontskipnonpubliclibraryclasses
-dontpreverify
-verbose 