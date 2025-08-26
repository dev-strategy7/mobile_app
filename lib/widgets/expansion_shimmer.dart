import 'package:flutter/material.dart';

class ShimmerRow extends StatefulWidget {
  const ShimmerRow({super.key});

  @override
  _ShimmerRowState createState() => _ShimmerRowState();
}

class _ShimmerRowState extends State<ShimmerRow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (rect) {
            return LinearGradient(
              colors: [
                Colors.grey.shade300,
                Colors.grey.shade100,
                Colors.grey.shade300,
              ],
              stops: const [0.1, 0.3, 0.4],
              begin: Alignment(-1 - 2 * _controller.value, -0.3),
              end: Alignment(1 + 2 * _controller.value, 0.3),
            ).createShader(rect);
          },
          blendMode: BlendMode.srcATop,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        height: 16,
                        width: 100, // mimic region text
                        color: Colors.white,
                      ),
                      Container(
                        height: 14,
                        width: 40, // mimic count text
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10,),
                Icon(Icons.keyboard_arrow_down),
              ],
            ),
          ),
        );
      },
    );
  }
}
