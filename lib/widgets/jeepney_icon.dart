import 'package:flutter/material.dart';

/// A simple monochrome jeepney silhouette (boxy body, roof rack, punched-out
/// windows) drawn to read clearly at icon sizes. Used in place of
/// Icons.directions_bus throughout the app since Material Icons has no
/// jeepney glyph.
class JeepneyIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const JeepneyIcon({super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? IconTheme.of(context).color ?? Colors.black;
    return CustomPaint(
      size: Size(size, size),
      painter: _JeepneyPainter(resolvedColor),
    );
  }
}

class _JeepneyPainter extends CustomPainter {
  final Color color;

  const _JeepneyPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fillPaint = Paint()..color = color;
    final clearPaint = Paint()..blendMode = BlendMode.clear;

    canvas.saveLayer(Offset.zero & size, Paint());

    // Body: boxy with a small radius — jeepneys are blockier than buses.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.04, h * 0.34, w * 0.92, h * 0.38),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(body, fillPaint);

    // Roof rack: the long luggage rail on top, a jeepney signature detail.
    canvas.drawRect(
      Rect.fromLTWH(w * 0.12, h * 0.28, w * 0.76, h * 0.05),
      fillPaint,
    );

    // Wheels.
    canvas.drawCircle(Offset(w * 0.24, h * 0.76), w * 0.09, fillPaint);
    canvas.drawCircle(Offset(w * 0.76, h * 0.76), w * 0.09, fillPaint);

    // Window cutouts along the side.
    const windowXs = [0.14, 0.36, 0.58, 0.78];
    for (final wx in windowXs) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * wx, h * 0.40, w * 0.16, h * 0.18),
          Radius.circular(w * 0.015),
        ),
        clearPaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _JeepneyPainter oldDelegate) =>
      oldDelegate.color != color;
}
