import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:flutter/material.dart';

class MapCardShimmerWidget extends StatefulWidget {
  final double width;
  final double height;
  final int? items;

  MapCardShimmerWidget({required this.width, required this.height, this.items});

  @override
  _MapCardShimmerWidgetState createState() => _MapCardShimmerWidgetState();
}

class _MapCardShimmerWidgetState extends State<MapCardShimmerWidget>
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
              height: Responsive.boxH(
                  context, DeviceType.isMobile(context) ? 44 : 50),
              decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(Responsive.boxH(context, 2)),
                border: Border.all(color: ColorHelper.containerBorder),
                color: ColorHelper.white,
              ),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(Responsive.boxH(context, 2)),
                      color: ColorHelper.biege2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Map Placeholder
                        Container(
                          height: widget.height,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.only(
                              topRight:
                                  Radius.circular(Responsive.boxH(context, 2)),
                              topLeft:
                                  Radius.circular(Responsive.boxH(context, 2)),
                              bottomRight:
                                  Radius.circular(Responsive.boxH(context, 1)),
                              bottomLeft:
                                  Radius.circular(Responsive.boxH(context, 1)),
                            ),
                          ),
                        ),

                        SizedBox(height: 5),
                        Flexible(
                          child: Padding(
                            padding: EdgeInsets.all(Responsive.padding(
                                context, DeviceType.isMobile(context) ? 3 : 2)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: List.generate(widget.items ?? 2, (index) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: Responsive.padding(
                                          context,
                                          DeviceType.isMobile(context)
                                              ? 1
                                              : 1.5)),
                                  child: Container(
                                    height: 10,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
