import 'package:flutter/material.dart';

import '../../core/theme/brew_colors.dart';

/// Hand-drawn (CustomPaint) top-down cup with latte art. No image assets, so it
/// always renders and follows the active theme.
class CoffeeCupArt extends StatelessWidget {
  const CoffeeCupArt({super.key, this.size = 280});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Illustration of a cup of coffee with latte art',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _CupPainter(context.brew)),
      ),
    );
  }
}

class _CupPainter extends CustomPainter {
  _CupPainter(this.c);

  final BrewColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = Offset(size.width / 2, size.height / 2);

    Paint fill(Color color) => Paint()..color = color;
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    // Soft backdrop disc.
    canvas.drawCircle(center, r, fill(c.surfaceAlt));

    // Saucer.
    canvas.drawCircle(center, r * 0.86, fill(c.surface));
    canvas.drawCircle(center, r * 0.86, line(c.border, 1.2));
    canvas.drawCircle(center, r * 0.66, line(c.border, 1));

    // Spoon on the saucer.
    final spoonStart = center + Offset(-r * 0.52, r * 0.50);
    final spoonEnd = center + Offset(-r * 0.78, r * 0.74);
    canvas.drawLine(
      spoonStart,
      spoonEnd,
      line(c.accent, 3)..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(center: spoonStart, width: r * 0.14, height: r * 0.09),
      fill(c.accent),
    );

    // Handle.
    final handle = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center + Offset(r * 0.62, 0),
        width: r * 0.34,
        height: r * 0.2,
      ),
      Radius.circular(r * 0.1),
    );
    canvas.drawRRect(handle, fill(c.surface));
    canvas.drawRRect(handle, line(c.border, 1.2));

    // Cup body.
    canvas.drawCircle(center, r * 0.54, fill(c.surface));
    canvas.drawCircle(center, r * 0.54, line(c.border, 1.2));

    // Coffee + crema ring.
    canvas.drawCircle(center, r * 0.46, fill(c.coffee));
    canvas.drawCircle(center, r * 0.44, line(tint(c.crema, 0.55), r * 0.05));

    // Latte-art heart.
    final w = r * 0.17;
    final heart = Path()
      ..moveTo(center.dx, center.dy + w * 0.85)
      ..cubicTo(
        center.dx - w * 1.5,
        center.dy - w * 0.2,
        center.dx - w * 0.6,
        center.dy - w * 1.1,
        center.dx,
        center.dy - w * 0.35,
      )
      ..cubicTo(
        center.dx + w * 0.6,
        center.dy - w * 1.1,
        center.dx + w * 1.5,
        center.dy - w * 0.2,
        center.dx,
        center.dy + w * 0.85,
      )
      ..close();
    canvas.drawPath(heart, fill(c.crema));
    canvas.drawPath(
      Path()
        ..moveTo(center.dx, center.dy + w * 0.1)
        ..lineTo(center.dx, center.dy + w * 1.4),
      line(c.crema, r * 0.018)..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CupPainter oldDelegate) => oldDelegate.c != c;
}
