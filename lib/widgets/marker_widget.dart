import 'package:flutter/material.dart';

class CustomMarker extends StatelessWidget {
  final Color color;
  final bool? isRejected;
  const CustomMarker({Key? key, required this.color, this.isRejected = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(30, 30), // Optimized size
      painter: MarkerPainter(color, isRejected),
    );
  }
}

class MarkerPainter extends CustomPainter {
  final Color color;
  final bool? isRejected;
  MarkerPainter(this.color, this.isRejected);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = isRejected == true ? Colors.red : Colors.white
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
