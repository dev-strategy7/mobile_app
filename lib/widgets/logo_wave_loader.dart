import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LogoWaveFillTransparent extends StatefulWidget {
  const LogoWaveFillTransparent({super.key});

  @override
  State<LogoWaveFillTransparent> createState() =>
      _LogoWaveFillTransparentState();
}

class _LogoWaveFillTransparentState extends State<LogoWaveFillTransparent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat(); // Use .forward() for one-time fill
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: 70.w,
        height: 70.h,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return ClipPath(
              clipper: WaveClipper(animationValue: _controller.value),
              child: Image.asset(
                'assets/icon/repae_loading_icon.png',
                width: 70.w,
                height: 70.h,
                fit: BoxFit.contain,
              ),
            );
          },
        ),
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  final double animationValue;

  WaveClipper({required this.animationValue});

  @override
  Path getClip(Size size) {
    final path = Path();
    final waveHeight = size.height * (1 - animationValue);
    final waveAmplitude = 4.0; // smoother on smaller sizes
    final waveLength = size.width / 1.5;

    path.moveTo(0, waveHeight);

    for (double i = 0; i <= size.width; i++) {
      double dx = i;
      double dy = waveHeight +
          waveAmplitude *
              sin((i / waveLength * 2 * pi) + (animationValue * 2 * pi));
      path.lineTo(dx, dy);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant WaveClipper oldClipper) =>
      oldClipper.animationValue != animationValue;
}
