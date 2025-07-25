import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapCameraAnimator {
  final MapController mapController;
  final TickerProvider vsync;

  MapCameraAnimator({
    required this.mapController,
    required this.vsync,
  });

  void animatedMove(LatLng dest, double zoom) {
    final latTween = Tween<double>(
      begin: mapController.camera.center.latitude,
      end: dest.latitude,
    );
    final lngTween = Tween<double>(
      begin: mapController.camera.center.longitude,
      end: dest.longitude,
    );
    final zoomTween = Tween<double>(
      begin: mapController.camera.zoom,
      end: zoom,
    );

    final controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: vsync,
    );

    final animation = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    );

    controller.addListener(() {
      mapController.move(
        LatLng(
          latTween.evaluate(animation),
          lngTween.evaluate(animation),
        ),
        zoomTween.evaluate(animation),
      );
    });

    controller.forward().whenComplete(() => controller.dispose());
  }
}
