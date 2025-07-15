import 'dart:io';

/// A simple script to set up all app assets and configurations
/// This script should be run after creating the app icon with create_app_icon.dart
/// Run with: dart run lib/tools/setup_app_assets.dart
void main() async {
  print('Setting up app assets and configurations...');

  // Verify app icon exists
  final iconFile = File('assets/images/app_icon.png');
  if (!await iconFile.exists()) {
    print('Error: App icon not found at ${iconFile.path}');
    print('Please run: flutter run -t lib/tools/create_app_icon.dart first');
    exit(1);
  }

  // Run flutter pub get to ensure all dependencies are available
  print('\n1. Running flutter pub get...');
  final pubGet = await Process.run('flutter', ['pub', 'get']);
  print(pubGet.stdout);
  if (pubGet.exitCode != 0) {
    print('Error running flutter pub get: ${pubGet.stderr}');
    exit(1);
  }

  // Generate launcher icons
  print('\n2. Generating launcher icons...');
  final launcherIcons = await Process.run('dart', [
    'run',
    'flutter_launcher_icons',
  ]);
  print(launcherIcons.stdout);
  if (launcherIcons.exitCode != 0) {
    print('Error generating launcher icons: ${launcherIcons.stderr}');
    exit(1);
  }

  // Generate splash screen
  print('\n3. Generating splash screen...');
  final splashScreen = await Process.run('dart', [
    'run',
    'flutter_native_splash:create',
  ]);
  print(splashScreen.stdout);
  if (splashScreen.exitCode != 0) {
    print('Error generating splash screen: ${splashScreen.stderr}');
    exit(1);
  }

  print('\nApp assets and configurations have been set up successfully!');
  print('\nNext steps:');
  print('1. Run the app with: flutter run');
  print('2. Test the OTA update functionality');
  exit(0);
}
