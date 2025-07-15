import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../theme/app_theme.dart';

/// Utility class to generate app logo for icon and splash screen
class LogoGenerator {
  static GlobalKey logoKey = GlobalKey();

  /// Builds the logo widget that's used in the welcome screen
  static Widget buildLogo() {
    return RepaintBoundary(
      key: logoKey,
      child: Container(
        height: 512,
        width: 512,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(120),
        ),
        child: Center(
          child: Icon(
            Icons.fitness_center,
            size: 320,
            color: AppTheme.gradientLight[0],
          ),
        ),
      ),
    );
  }

  /// Captures the logo widget and saves it as a PNG file
  static Future<String> saveLogoToFile() async {
    try {
      RenderRepaintBoundary boundary =
          logoKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData != null) {
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/app_logo.png');
        await file.writeAsBytes(byteData.buffer.asUint8List());
        return file.path;
      } else {
        throw Exception('Failed to get byte data from image');
      }
    } catch (e) {
      debugPrint('Error saving logo: $e');
      rethrow;
    }
  }
}
