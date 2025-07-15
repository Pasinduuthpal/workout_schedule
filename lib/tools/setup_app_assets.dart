import 'dart:io';

/// A simple script to set up all app assets and configurations
/// This script should be run after creating the app icon with create_app_icon.dart
/// Run with: dart run lib/tools/setup_app_assets.dart
void main() async {
  stdout.writeln('Setting up app assets and configurations...');

  // Verify app icon exists
  final iconFile = File('assets/images/app_icon.png');
  if (!await iconFile.exists()) {
    stdout.writeln('Error: App icon not found at ${iconFile.path}');
    stdout.writeln('Please run: flutter run -t lib/tools/create_app_icon.dart first');
    exit(1);
  }

  // Run flutter pub get to ensure all dependencies are available
  stdout.writeln('\n1. Running flutter pub get...');
  final pubGet = await Process.run('flutter', ['pub', 'get']);
  stdout.writeln(pubGet.stdout);
  if (pubGet.exitCode != 0) {
    stdout.writeln('Error running flutter pub get: ${pubGet.stderr}');
    exit(1);
  }

  // Generate launcher icons
  stdout.writeln('\n2. Generating launcher icons...');
  final launcherIcons = await Process.run('dart', [
    'run',
    'flutter_launcher_icons',
  ]);
  stdout.writeln(launcherIcons.stdout);
  if (launcherIcons.exitCode != 0) {
    stdout.writeln('Error generating launcher icons: ${launcherIcons.stderr}');
    exit(1);
  }

  // Generate splash screen
  stdout.writeln('\n3. Generating splash screen...');
  final splashScreen = await Process.run('dart', [
    'run',
    'flutter_native_splash:create',
  ]);
  stdout.writeln(splashScreen.stdout);
  if (splashScreen.exitCode != 0) {
    stdout.writeln('Error generating splash screen: ${splashScreen.stderr}');
    exit(1);
  }

  stdout.writeln('\nApp assets and configurations have been set up successfully!');
  stdout.writeln('\nNext steps:');
  stdout.writeln('1. Run the app with: flutter run');
  stdout.writeln('2. Test the OTA update functionality');
  exit(0);
}
