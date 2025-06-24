import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import '../service/polygon_manager.dart';

class PolygonMap extends StatefulWidget {
  const PolygonMap({super.key});

  @override
  State<PolygonMap> createState() => _PolygonMapState();
}

class _PolygonMapState extends State<PolygonMap> {
  late final MapController _mapController;
  PolygonManager? _polygonManager;
  bool _isManagerReady = false;
  Timer? _debounce;
  String? cacheDirectory;
  double _lastZoom = 6.0; // Track the last zoom level
  bool _isZooming = false; // Track if we're currently zooming

  @override
  void initState() {
    super.initState();
    getCacheDirectory();
    _mapController = MapController();

    // Initialize Hive box and PolygonManager
    Hive.openBox('polygon_tiles').then((box) {
      _polygonManager = PolygonManager(tileBox: box);
      _isManagerReady = true;
      _updateVisibleBounds(); // load initial visible area
    });

    // Listen to map events with improved debouncing
    _mapController.mapEventStream.listen((event) {
      // Set zooming flag for MapEventMove events
      if (event is MapEventMove) {
        _isZooming = true;
      }

      // Handle zoom end events
      if (event is MapEventMoveEnd || event is MapEventDoubleTapZoom) {
        _isZooming = false;
        final currentZoom = event.camera.zoom;

        // Cancel existing debounce timer
        if (_debounce?.isActive ?? false) {
          _debounce!.cancel();
        }

        // Different debounce times based on zoom level change magnitude
        int debounceMs = 300; // default debounce
        if ((currentZoom - _lastZoom).abs() > 2) {
          debounceMs = 600; // longer debounce for large zoom changes
        }

        // Debounce the update
        _debounce = Timer(Duration(milliseconds: debounceMs), () {
          _lastZoom = currentZoom;
          _updateVisibleBounds();
        });
      }
    });
  }

  // void _updateVisibleBounds() {
  //   if (!_isManagerReady || _polygonManager == null || _isZooming) return;
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     // Use the actual map bounds directly from the controller
  //     final bounds = _mapController.camera.visibleBounds;
  //     final currentZoom = _mapController.camera.zoom;
  //
  //     print(currentZoom);
  //
  //     // Send the current visible bounds to the polygon manager
  //     _polygonManager?.updateVisibleRegion(bounds, currentZoom<18?currentZoom+2:20);
  //   });
  // }

  void _updateVisibleBounds() {
    if (!_isManagerReady || _polygonManager == null || _isZooming) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Give it one more microtask turn to stabilize the camera
      Future.delayed(Duration(milliseconds: 20), () {
        final bounds = _mapController.camera.visibleBounds;
        final currentZoom = _mapController.camera.zoom;

        // Optional zoom adjustment to prefetch more detail
        double adjustedZoom = currentZoom < 18 ? currentZoom + 2 : 20;

        _polygonManager?.updateVisibleRegion(bounds, adjustedZoom);
      });
    });
  }

  Future<String> getCacheDirectory() async {
    // Get the application's document directory
    final directory = await getApplicationDocumentsDirectory();

    // Construct a subdirectory (e.g., for storing cache data)
    final cacheDir = Directory('${directory.path}/flutter_map_cache');

    // Check if the directory exists, and create it if necessary
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    cacheDirectory = cacheDir.path;
    setState(() {});
    // Return the directory path
    return cacheDir.path;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _polygonManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: LatLng(5.3, -4.0),
        initialZoom: 4,
        minZoom: 3,
        maxZoom: 21,
        onMapReady: _updateVisibleBounds,
        // Add additional map options to improve performance
        // interactionOptions: const InteractionOptions(
        //   flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        // ),
      ),
      children: [
        TileLayer(
          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          tileProvider: cacheDirectory == null
              ? NetworkTileProvider()
              : CachedTileProvider(
                  store: HiveCacheStore(cacheDirectory!),
                ),
          // Increase tile buffer sizes to improve panning/zooming performance
          keepBuffer: 5, // Keep more tiles in memory (default is 2)
          panBuffer: 2, // Load more tiles when panning (default is 1)
          // Use fade-in display for smoother visual transitions
          tileDisplay: TileDisplay.fadeIn(
            duration: Duration(milliseconds: 800),
            // startOpacity: 1.0,
            // reloadStartOpacity: 1.0
          ),
        ),
        if (_isManagerReady)
          StreamBuilder<List<Polygon>>(
            stream: _polygonManager!.polygonsStream,
            builder: (context, snapshot) {
              // Always provide a default empty list
              final List<Polygon<Object>> polygons = snapshot.data ?? [];

              // Skip rendering polygons during rapid zoom changes
              if (_isZooming &&
                  (_lastZoom - _mapController.camera.zoom).abs() > 2) {
                return const SizedBox(); // Don't render polygons during rapid zoom
              }

              return PolygonLayer(
                polygons: polygons,
                // Optional: use PolygonLayerOptions for more control
                polygonCulling: true, // Enable polygon culling if available
              );
            },
          ),
      ],
    );
  }
}
