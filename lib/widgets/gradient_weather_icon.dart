import 'package:flutter/material.dart';

class GradientWeatherIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final List<Color> colors;

  const GradientWeatherIcon({
    super.key,
    required this.icon,
    required this.size,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GradientIconPainter(
        icon: icon,
        size: size,
        colors: colors,
      ),
    );
  }
}

class _GradientIconPainter extends CustomPainter {
  final IconData icon;
  final double size;
  final List<Color> colors;

  _GradientIconPainter({
    required this.icon,
    required this.size,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final gradient = LinearGradient(
      colors: colors,
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    final paint = Paint()
      ..shader = gradient.createShader(
        Rect.fromLTWH(0, 0, canvasSize.width, canvasSize.height),
      );

    final textPainter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: size,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          foreground: paint,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    // Center the glyph exactly within the canvas
    final offset = Offset(
      (canvasSize.width - textPainter.width) / 2,
      (canvasSize.height - textPainter.height) / 2,
    );

    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(_GradientIconPainter old) =>
      old.icon != icon || old.size != size || old.colors != colors;
}