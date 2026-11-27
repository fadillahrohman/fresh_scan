import 'dart:math' as math;

import 'package:flutter/material.dart';

class MiniCornerBracketsPainter extends CustomPainter {
  const MiniCornerBracketsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 18.0;
    const radius = 6.0;

    // Top left
    final tl = Path()
      ..moveTo(0, len)
      ..lineTo(0, radius)
      ..arcTo(
        const Rect.fromLTWH(0, 0, radius * 2, radius * 2),
        math.pi,
        math.pi / 2,
        false,
      )
      ..lineTo(len, 0);

    // Top right
    final tr = Path()
      ..moveTo(size.width - len, 0)
      ..lineTo(size.width - radius, 0)
      ..arcTo(
        Rect.fromLTWH(size.width - radius * 2, 0, radius * 2, radius * 2),
        -math.pi / 2,
        math.pi / 2,
        false,
      )
      ..lineTo(size.width, len);

    // Bottom left
    final bl = Path()
      ..moveTo(0, size.height - len)
      ..lineTo(0, size.height - radius)
      ..arcTo(
        Rect.fromLTWH(0, size.height - radius * 2, radius * 2, radius * 2),
        math.pi,
        -math.pi / 2,
        false,
      )
      ..lineTo(len, size.height);

    // Bottom right
    final br = Path()
      ..moveTo(size.width, size.height - len)
      ..lineTo(size.width, size.height - radius)
      ..arcTo(
        Rect.fromLTWH(
          size.width - radius * 2,
          size.height - radius * 2,
          radius * 2,
          radius * 2,
        ),
        0,
        math.pi / 2,
        false,
      )
      ..lineTo(size.width - len, size.height);

    canvas.drawPath(tl, paint);
    canvas.drawPath(tr, paint);
    canvas.drawPath(bl, paint);
    canvas.drawPath(br, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
