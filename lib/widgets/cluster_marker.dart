import 'package:flutter/material.dart';


class BlueClusterMarker extends StatelessWidget {
  final double size;
  final String? label;

  const BlueClusterMarker({super.key, this.size = 30, this.label});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size * 1.4,
          height: size * 1.4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xff3672E9).withValues(alpha: 0.5),
          ),
        ),

        Container(
          width: size * 1.2,
          height: size * 1.2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xff3672E9).withValues(alpha: 0.7),
          ),
        ),

        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xff3672E9),
          ),
          alignment: Alignment.center,
          child:FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label ?? '',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
