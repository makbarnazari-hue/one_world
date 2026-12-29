import 'package:flutter/material.dart';

class AquaGlobeIcon extends StatelessWidget {
  final double size;

  const AquaGlobeIcon({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.15,
      child: CustomPaint(
        painter: _WaterDropPainter(),
        child: Align(
          alignment: const Alignment(0, 0.22),
          child: Icon(
            Icons.public,
            size: size * 0.62,
            color: Colors.white.withOpacity(0.95),
          ),
        ),
      ),
    );
  }
}

class _WaterDropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path dropPath = Path();
    dropPath.moveTo(w * 0.5, 0);
    dropPath.cubicTo(
      w * 0.5, 0,
      w * 0.98, h * 0.45,
      w * 0.98, h * 0.68,
    );
    dropPath.arcToPoint(
      Offset(w * 0.02, h * 0.68),
      radius: Radius.circular(w * 0.48),
      clockwise: true,
    );
    dropPath.cubicTo(
      w * 0.02, h * 0.45,
      w * 0.5, 0,
      w * 0.5, 0,
    );
    dropPath.close();

    final Paint dropPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF00F2FE),
          Color(0xFF00B4DB),
          Color(0xFF005C97),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawShadow(dropPath, const Color(0xFF00B4DB), 6.0, true);
    canvas.drawPath(dropPath, dropPaint);

    final Paint highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.45)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(w * 0.32, h * 0.48);
    canvas.rotate(-0.4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.14, height: h * 0.24),
      highlightPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
