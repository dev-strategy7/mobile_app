import 'package:flutter/material.dart';

class CustomMarker extends StatelessWidget {
  final Color color;

  const CustomMarker({Key? key, required this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(30, 30), // Optimized size
      painter: MarkerPainter(color),
    );
  }
}

class MarkerPainter extends CustomPainter {
  final Color color;
  MarkerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Paint innerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final double radius = size.width / 2;
    canvas.drawCircle(Offset(radius, radius), radius, paint);
    canvas.drawCircle(Offset(radius, radius), radius * 0.6, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
