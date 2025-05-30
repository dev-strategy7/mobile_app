import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomShimmerWidget extends StatefulWidget {
  final double width;
  final double height;

  CustomShimmerWidget({required this.width, required this.height});

  @override
  _CustomShimmerWidgetState createState() => _CustomShimmerWidgetState();
}

class _CustomShimmerWidgetState extends State<CustomShimmerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -1.0, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: 1.0,
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100.r),
                gradient: LinearGradient(
                  begin: Alignment(-1.0 + _animation.value, 0.0),
                  end: Alignment(1.0 + _animation.value, 0.0),
                  colors: [
                    Colors.grey[300]!, // Base color
                    Colors.grey[100]!, // Highlight color
                    Colors.grey[300]!, // Base color
                  ],
                  stops: const [0.4, 0.5, 0.6],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
