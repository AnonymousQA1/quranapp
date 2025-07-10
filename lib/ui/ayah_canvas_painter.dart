import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/ayah_box.dart';

class AyahCanvasPainter extends CustomPainter {
  final ui.Image backgroundImage;
  final List<AyahBox> boundaries;
  final int? selectedIndex;
  final double scaleFactor;
  final Offset panOffset;
  final Offset? startPoint;
  final Offset? currentPoint;
  final bool isDrawing;

  AyahCanvasPainter({
    required this.backgroundImage,
    required this.boundaries,
    this.selectedIndex,
    required this.scaleFactor,
    required this.panOffset,
    this.startPoint,
    this.currentPoint,
    required this.isDrawing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // Apply pan and zoom
    canvas.translate(panOffset.dx, panOffset.dy);
    canvas.scale(scaleFactor);

    // Draw the Quran page image
    canvas.drawImage(backgroundImage, Offset.zero, Paint());

    // Draw existing boundaries
    for (int i = 0; i < boundaries.length; i++) {
      final b = boundaries[i];

      final paint = Paint()
        ..color = (selectedIndex == i) ? Colors.red : Colors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 / scaleFactor;

      final rect = Rect.fromLTWH(b.x, b.y, b.width, b.height);
      canvas.drawRect(rect, paint);

      // Draw ayah number background
      final numberBgRect = Rect.fromLTWH(b.x, b.y - 20 / scaleFactor, 30 / scaleFactor, 20 / scaleFactor);
      canvas.drawRect(numberBgRect, Paint()..color = Colors.black54);

      // Draw ayah number text
      final textPainter = TextPainter(
        text: TextSpan(
          text: b.ayah.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 14 / scaleFactor,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(b.x + 5 / scaleFactor, b.y - 15 / scaleFactor));
    }

    // Draw the rectangle being drawn if any
    if (isDrawing && startPoint != null && currentPoint != null) {
      final rect = Rect.fromPoints(startPoint!, currentPoint!);
      final paint = Paint()
        ..color = Colors.blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0 / scaleFactor;
      canvas.drawRect(rect, paint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AyahCanvasPainter oldDelegate) {
    return oldDelegate.boundaries != boundaries ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.scaleFactor != scaleFactor ||
        oldDelegate.panOffset != panOffset ||
        oldDelegate.startPoint != startPoint ||
        oldDelegate.currentPoint != currentPoint ||
        oldDelegate.isDrawing != isDrawing ||
        oldDelegate.backgroundImage != backgroundImage;
  }
}
