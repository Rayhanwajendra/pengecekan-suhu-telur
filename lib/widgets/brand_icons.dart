import 'package:flutter/material.dart';

/// Geometric folded ribbon logo shown on the empty welcome screen.
class BrandRibbonLogo extends StatelessWidget {
  final double size;
  final Color color;

  const BrandRibbonLogo({
    super.key,
    this.size = 44,
    this.color = const Color(0xFF181818),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BrandRibbonPainter(color: color),
      ),
    );
  }
}

class _BrandRibbonPainter extends CustomPainter {
  final Color color;

  const _BrandRibbonPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Upper slanted L-ribbon
    final upperPath = Path()
      ..moveTo(w * 0.28, h * 0.14)
      ..lineTo(w * 0.56, h * 0.14)
      ..lineTo(w * 0.38, h * 0.48)
      ..lineTo(w * 0.68, h * 0.48)
      ..lineTo(w * 0.56, h * 0.66)
      ..lineTo(w * 0.10, h * 0.66)
      ..close();

    // Lower offset L-ribbon creating the layered geometric effect
    final lowerPath = Path()
      ..moveTo(w * 0.68, h * 0.34)
      ..lineTo(w * 0.88, h * 0.34)
      ..lineTo(w * 0.72, h * 0.62)
      ..lineTo(w * 0.92, h * 0.62)
      ..lineTo(w * 0.76, h * 0.86)
      ..lineTo(w * 0.30, h * 0.86)
      ..lineTo(w * 0.42, h * 0.68)
      ..lineTo(w * 0.54, h * 0.68)
      ..close();

    canvas.drawPath(upperPath, fillPaint);
    canvas.drawPath(lowerPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _BrandRibbonPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Minimalist incognito hat-and-glasses icon matching the top-right app bar button.
class IncognitoIcon extends StatelessWidget {
  final double size;
  final Color color;

  const IncognitoIcon({
    super.key,
    this.size = 20,
    this.color = const Color(0xFF1F1F1F),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IncognitoPainter(color: color),
      ),
    );
  }
}

class _IncognitoPainter extends CustomPainter {
  final Color color;

  const _IncognitoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Hat crown
    final crown = Path()
      ..moveTo(w * 0.27, h * 0.44)
      ..lineTo(w * 0.35, h * 0.18)
      ..lineTo(w * 0.50, h * 0.22)
      ..lineTo(w * 0.65, h * 0.18)
      ..lineTo(w * 0.73, h * 0.44);
    canvas.drawPath(crown, stroke);

    // Hat brim
    canvas.drawLine(
      Offset(w * 0.12, h * 0.46),
      Offset(w * 0.88, h * 0.46),
      stroke,
    );

    // Glasses lenses
    final r = w * 0.145;
    final leftCenter = Offset(w * 0.32, h * 0.72);
    final rightCenter = Offset(w * 0.68, h * 0.72);
    canvas.drawCircle(leftCenter, r, stroke);
    canvas.drawCircle(rightCenter, r, stroke);

    // Bridge between glasses
    canvas.drawLine(
      Offset(w * 0.465, h * 0.70),
      Offset(w * 0.535, h * 0.70),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _IncognitoPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
