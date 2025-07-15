import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
// import 'package:flutter/rendering.dart';

void main() async {
  // Initialize Flutter binding
  WidgetsFlutterBinding.ensureInitialized();

  // Create the directory if it doesn't exist
  final directory = Directory('assets/icons');
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  // Create a simple colored circle with a dumbbell icon
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = Size(1024, 1024);

  // Draw background
  final bgPaint = Paint()..color = const Color(0xFF6200EE);
  canvas.drawCircle(
    Offset(size.width / 2, size.height / 2),
    size.width / 2,
    bgPaint,
  );

  // Create a text painter to draw a dumbbell emoji
  final textPainter = TextPainter(
    text: const TextSpan(text: '💪', style: TextStyle(fontSize: 512)),
    textDirection: TextDirection.ltr,
  );
  textPainter.layout();
  textPainter.paint(
    canvas,
    Offset(
      size.width / 2 - textPainter.width / 2,
      size.height / 2 - textPainter.height / 2,
    ),
  );

  // Convert to image
  final picture = recorder.endRecording();
  final img = await picture.toImage(size.width.toInt(), size.height.toInt());
  final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

  if (byteData != null) {
    final buffer = byteData.buffer.asUint8List();
    File('assets/icons/app_icon.png').writeAsBytesSync(buffer);
    debugPrint('App icon created successfully at assets/icons/app_icon.png');
  } else {
    debugPrint('Failed to create app icon');
  }

  // Exit the application
  exit(0);
}
