import 'package:flutter/material.dart';

class CustomMarker extends StatelessWidget {
  final Color color;
  final bool? isRejected;
  final bool showEye; // 👈 Option to show eye
  final int? markerNumber;

  const CustomMarker({
    Key? key,
    required this.color,
    this.isRejected = false,
    this.showEye = false, this.markerNumber,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        CustomPaint(
          size: const Size(30, 30),
          // 👇 Pass showEye to painter so it knows when to draw grey bg
          painter: MarkerPainter(color, isRejected, showEye),
        ),
        if (showEye)
          const Icon(
            Icons.remove_red_eye,
            size: 14,
            color: Colors.black,
          ),
        // Text(markerNumber.toString(),style: TextStyle(color:showEye?Colors.white: Colors.black87),)
      ],
    );
  }
}

class MarkerPainter extends CustomPainter {
  final Color color;
  final bool? isRejected;
  final bool showEye;
  MarkerPainter(this.color, this.isRejected, this.showEye);

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;

    // Outer circle
    final Paint paint = Paint()
      ..color = isRejected == true ? Colors.red : Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(radius, radius), radius, paint);

    // Inner circle
    final Paint innerPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(radius, radius), radius * 0.6, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
