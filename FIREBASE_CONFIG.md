# Firebase Remote Config Setup Guide

This document provides step-by-step instructions for setting up Firebase Remote Config in the Workout Schedule app.

## Prerequisites

1. A Google account
2. Flutter SDK installed
3. Firebase CLI installed (for FlutterFire configuration)
4. The Workout Schedule app codebase

## Step 1: Create a Firebase Project

1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter a project name (e.g. "Workout Schedule App")
4. Configure Google Analytics (recommended)
5. Click "Create project"

## Step 2: Register Your App with Firebase

### For Android:

1. In the Firebase console, click the Android icon to add an Android app
2. Enter your app's package name (e.g. `com.example.workout_schedule`)
   - You can find this in `android/app/build.gradle.kts` file under `applicationId`
3. Enter a nickname (optional)
4. Enter the SHA-1 key (optional, but recommended for production apps)
5. Click "Register app"
6. Download the `google-services.json` file
7. Place it in the `android/app` directory

### For iOS:

1. In the Firebase console, click the iOS icon to add an iOS app
2. Enter your app's bundle ID (e.g. `com.example.workoutSchedule`)
   - You can find this in your Xcode project settings
3. Enter a nickname (optional)
4. Enter the App Store ID (optional)
5. Click "Register app"
6. Download the `GoogleService-Info.plist` file
7. Add this file to your Xcode project using Xcode

## Step 3: Configure FlutterFire

Using the Firebase CLI, generate the configuration files for Flutter:

```bash
# Install FlutterFire CLI if you haven't already
dart pub global activate flutterfire_cli

# Run the configure command in your project directory
flutterfire configure --project=your-firebase-project-id
```

This will automatically create the `firebase_options.dart` file in your project.

## Step 4: Initialize Firebase Remote Config

1. Go to the Firebase Console
2. Select your project
3. In the left sidebar, click "Remote Config"
4. Click "Create configuration"

## Step 5: Define Remote Config Parameters

Add the following parameters to match those defined in our `RemoteConfigService` class:

1. `workout_intensity_level`
   - Type: String
   - Default value: "medium"
   - Description: Determines the difficulty of workouts

2. `max_workout_duration_minutes`
   - Type: Number
   - Default value: 60
   - Description: Maximum duration for workout sessions in minutes

3. `enable_advanced_features`
   - Type: Boolean
   - Default value: false
   - Description: Enables advanced workout features

4. `workout_reminder_message`
   - Type: String
   - Default value: "Time to workout and reach your goals!"
   - Description: Message shown for workout reminders

5. `onboarding_tips`
   - Type: String
   - Default value: "Welcome to Workout Schedule App! Track workouts and monitor progress."
   - Description: Tips shown during onboarding

## Step 6: Add Conditions (Optional)

You can add conditions to serve different parameter values to specific user segments:

1. Click "Add condition" in the Remote Config console
2. Define a condition name (e.g. "Advanced Users")
3. Add condition expressions (e.g. `app.user_property.workout_count > 20`)
4. Apply different parameter values for this user segment

## Step 7: Publishing Changes

After making any changes to the Remote Config parameters:

1. Click "Publish changes" in the Remote Config console
2. Confirm the publication
3. Your changes will now propagate to users according to the fetching strategy

## Testing Remote Config

### Using the Remote Config Demo Screen

The app includes a dedicated demo screen to showcase Remote Config values:

1. Navigate to Settings
2. Scroll to the "Remote Features" section
3. Click "View Demo Screen"
4. Use the refresh button to fetch the latest values

### Testing Different Values

1. Change parameter values in the Firebase Console
2. Publish the changes
3. In the app, use the refresh button in the Remote Config section
4. The updated values should appear (subject to fetch interval constraints)

## Troubleshooting

### App Crashes on Startup

Ensure that:
- The `firebase_options.dart` file is correctly generated
- The package name/bundle ID in Firebase console matches your app
- `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) is correctly placed

### Remote Config Values Not Updating

- Check that the parameters in Firebase console match those in the code
- Verify that the fetch interval allows for immediate updates in debug mode
- Use `flutter run --debug` to see logs for fetch operations

## Additional Resources

- [Firebase Remote Config Documentation](https://firebase.google.com/docs/remote-config)
- [FlutterFire Remote Config Package](https://firebase.flutter.dev/docs/remote-config/overview)
- [Firebase Console](https://console.firebase.google.com/) 