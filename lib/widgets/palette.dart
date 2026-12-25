import 'package:flutter/material.dart';

const ink = Color(0xff073f40);
const mint = Color(0xffa4f5d9);
const gold = Color(0xffffce65);
const ocean = LinearGradient(
  colors: [ink, Color(0xff086961)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
const tide = LinearGradient(colors: [ink, Color(0xff096961)]);

class Waves extends CustomPainter {
  const Waves();
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..color = const Color(0x2497f7d7);
    for (int i = 0; i < 11; i++) {
      final start = size.width * .38 + i * 12;
      canvas.drawPath(
        Path()
          ..moveTo(start, size.height)
          ..cubicTo(
            start + 90,
            size.height - 95,
            size.width - 70 + i * 8,
            size.height + 25,
            size.width + 12,
            i * 9 - 50,
          ),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(Waves oldDelegate) => false;
}
