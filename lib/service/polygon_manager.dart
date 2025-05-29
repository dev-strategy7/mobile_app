import 'dart:async';
import 'package:REPAE/model/polygon_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math' as math;

class PolygonManager {
  final Box _tileBox; // Hive tile box
  final Map<String, PolygonCacheEntry> _polygonCache = {};

  LatLngBounds? _currentBounds;
  double _currentZoom = 0;
  Timer? _throttleTimer;

  // Track if we're currently in a fast zoom transition
  bool _inFastZoomTransition = false;
  double _lastZoom = 0;

  // Keep track of loaded simple polygons for smooth transitions
  // List<Polygon> _lastSimplePolygons = [];

  final _polygonsController = StreamController<List<Polygon>>.broadcast();
  Stream<List<Polygon>> get polygonsStream => _polygonsController.stream;

  final Color defaultFillColor;
  final Color defaultBorderColor;
  final double defaultStrokeWidth;



  PolygonManager({
    required Box tileBox,
    this.defaultFillColor = const Color(0x4DB388FF),
    this.defaultBorderColor = Colors.black,
    this.defaultStrokeWidth = 1.0,
  }) : _tileBox = tileBox;

  void dispose() {
    _throttleTimer?.cancel();
    _polygonsController.close();
  }

  /// Called whenever map viewport or zoom changes.
  void updateVisibleRegion(LatLngBounds bounds, double zoom) {
    // Detect fast zoom transitions
    bool isFastZoom = _currentZoom > 0 && (zoom - _currentZoom).abs() > 2;

    _currentBounds = bounds;
    _lastZoom = _currentZoom;
    _currentZoom = zoom;

    // Set the fast zoom transition flag
    _inFastZoomTransition = isFastZoom;

    // Handle fast zoom case
    if (isFastZoom) {
      // Show a reduced set of polygons during transition
      _throttleTimer?.cancel();

      // Use longer throttle for big zoom changes (600ms instead of 300ms)
      _throttleTimer = Timer(const Duration(milliseconds: 600), () async {
        _inFastZoomTransition = false;
        _loadPolygonsForBounds(bounds, zoom);
      });

      // Immediately show simplified polygons
      _showSimplifiedPolygons(bounds, zoom);
    } else {
      // Normal throttled update for small movements or zoom changes
      _throttleTimer?.cancel();
      _throttleTimer = Timer(const Duration(milliseconds: 300), () {
        _loadPolygonsForBounds(bounds, zoom);
      });
    }
  }

  /// Show a simplified version of polygons during fast transitions
  void _showSimplifiedPolygons(LatLngBounds bounds, double zoom) {
    // During fast zoom, we can:
    // 1. Show a very small subset of polygons
    // 2. Show cached polygons from nearby zoom level
    // 3. Or show nothing at all

    // if (_lastSimplePolygons.isNotEmpty) {
    //   // Option 1: Show last known simplified polygons
    //   _polygonsController.add(_lastSimplePolygons);
    // } else {
      // Option 2: Load a very minimal set
      final simplifiedZoom = math.max(zoom.round() - 2, 6);
      final tiles = _calculateVisibleTiles(bounds, simplifiedZoom);

      // Limit to very few tiles during transition
      final limitedTiles = tiles.take(4).toList();
      final List<String> regions = ['korhogo', 'dabou', 'marcory', 'aboisso'];
      for (final region in regions) {
        _fetchPolygonsForTiles(region, limitedTiles).then((polygons) {
          if (_inFastZoomTransition) {
            // _lastSimplePolygons = polygons.take(50).toList();
            _polygonsController.add(polygons);
          }
        });
      }

    // }
  }

  /// Load full polygons for the current bounds and zoom
  void _loadPolygonsForBounds(LatLngBounds bounds, double zoom) async {
    final zoomLevel = zoom.round();

    // Check cache first
    final cacheKey = _getCacheKey(bounds, zoomLevel);
    final cachedEntry = _polygonCache[cacheKey];

    if (cachedEntry != null) {
      // Cache hit - use cached polygons
      _polygonsController.add(cachedEntry.polygons);
      return;
    }

    // Calculate visible tiles
    final tiles = _calculateVisibleTiles(bounds, zoomLevel);

    // List of region names
    final List<String> regions = ['korhogo', 'dabou', 'marcory', 'aboisso'];

    // Container to collect all polygons
    List<Polygon> allPolygons = [];

    for (final region in regions) {
      final regionPolygons = await _fetchPolygonsForTiles(region, tiles);
      allPolygons.addAll(regionPolygons);
    }
    // Apply polygon limits based on zoom level
    // final limitedPolygons = _limitPolygonsForZoom(polygons, zoomLevel);

    // Cache the result
    // _updateCache(cacheKey, polygons);

    // Only update if this is still the current request
    if (_currentZoom == zoom) {
      print("At zoom level $zoom - ${allPolygons.length}");
      _polygonsController.add(allPolygons);

      // Update our simplified polygons cache with a subset
      // _lastSimplePolygons = polygons.take(50).toList();
    }
  }
  //
  // /// Limit the number of polygons based on zoom level
  // List<Polygon> _limitPolygonsForZoom(List<Polygon> polygons, int zoomLevel) {
  //   // // Find the appropriate limit for this zoom level
  //   // int limit = 200; // Default
  //   //
  //   // // Find the nearest defined zoom level
  //   // int closestZoom = _maxPolygonsByZoom.keys.reduce((a, b) {
  //   //   return (a - zoomLevel).abs() < (b - zoomLevel).abs() ? a : b;
  //   // });
  //   //
  //   // limit = _maxPolygonsByZoom[closestZoom] ?? limit;
  //
  //   // Apply limit if needed
  //   if (polygons.length > limit) {
  //     // TODO: For better results, sort by importance if you have that data
  //     return polygons.take(limit).toList();
  //   }
  //
  //   return polygons;
  // }

  /// Generate a cache key for the given bounds and zoom
  String _getCacheKey(LatLngBounds bounds, int zoom) {
    // Reduce precision to improve cache hits
    final sw = bounds.southWest;
    final ne = bounds.northEast;

    return "${sw.latitude.toStringAsFixed(2)},${sw.longitude.toStringAsFixed(2)}_"
        "${ne.latitude.toStringAsFixed(2)},${ne.longitude.toStringAsFixed(2)}_$zoom";
  }

  /// Update the cache with new polygons
  // void _updateCache(String key, List<Polygon> polygons) {
  //   // Limit cache size (simple LRU eviction)
  //   if (_polygonCache.length > 15) {
  //     // Find oldest entry
  //     String? oldestKey;
  //     DateTime oldestTime = DateTime.now();
  //
  //     _polygonCache.forEach((k, v) {
  //       if (v.timestamp.isBefore(oldestTime)) {
  //         oldestTime = v.timestamp;
  //         oldestKey = k;
  //       }
  //     });
  //
  //     if (oldestKey != null) {
  //       _polygonCache.remove(oldestKey);
  //     }
  //   }
  //
  //   // Add new entry
  //   _polygonCache[key] = PolygonCacheEntry(polygons, DateTime.now());
  // }

  /// Calculate tile keys (zoom/x/y) for the visible map bounds
  /// Using Web Mercator tiling scheme like your upload code.
  // List<_Tile> _calculateVisibleTiles(LatLngBounds bounds, int zoom) {
  //   final tiles = <_Tile>[];
  //
  //   int lon2tileX(double lon, int zoom) {
  //     return ((lon + 180.0) / 360.0 * math.pow(2, zoom)).floor();
  //   }
  //
  //   int lat2tileY(double lat, int zoom) {
  //     final latRad = lat * math.pi / 180.0;
  //     return ((1.0 -
  //         (math.log(math.tan(latRad) + 1 / math.cos(latRad)) / math.pi)) /
  //         2.0 *
  //         math.pow(2, zoom)).floor();
  //   }
  //
  //   final xStart = lon2tileX(bounds.west, zoom);
  //   final xEnd = lon2tileX(bounds.east, zoom);
  //
  //   final yStart = lat2tileY(bounds.north, zoom); // north is top (min y)
  //   final yEnd = lat2tileY(bounds.south, zoom);   // south is bottom (max y)
  //
  //   // Calculate total tiles
  //   final totalTiles = (xEnd - xStart + 1) * (yEnd - yStart + 1);
  //
  //   // Limit tiles if there are too many
  //   int maxTiles = 36; // Default max tiles
  //
  //   // If we have too many tiles, get a representative sample
  //   if (totalTiles > maxTiles) {
  //     // Calculate step sizes to evenly sample the area
  //     final xStep = math.max(1, ((xEnd - xStart + 1) / math.sqrt(maxTiles)).floor());
  //     final yStep = math.max(1, ((yEnd - yStart + 1) / math.sqrt(maxTiles)).floor());
  //
  //     for (int x = xStart; x <= xEnd; x += xStep) {
  //       for (int y = yStart; y <= yEnd; y += yStep) {
  //         tiles.add(_Tile(zoom, x, y));
  //
  //         // Stop if we've reached max tiles
  //         if (tiles.length >= maxTiles) break;
  //       }
  //       if (tiles.length >= maxTiles) break;
  //     }
  //   } else {
  //     // Add all tiles if within reasonable bounds
  //     for (int x = xStart; x <= xEnd; x++) {
  //       for (int y = yStart; y <= yEnd; y++) {
  //         tiles.add(_Tile(zoom, x, y));
  //       }
  //     }
  //   }
  //
  //   return tiles;
  // }

  List<_Tile> _calculateVisibleTiles(LatLngBounds bounds, int zoom) {
    final tiles = <_Tile>[];

    int lon2tileX(double lon, int zoom) {
      return ((lon + 180.0) / 360.0 * math.pow(2, zoom)).floor();
    }

    int lat2tileY(double lat, int zoom) {
      final latRad = lat * math.pi / 180.0;
      return ((1.0 -
          (math.log(math.tan(latRad) + 1 / math.cos(latRad)) / math.pi)) /
          2.0 *
          math.pow(2, zoom)).floor();
    }

    final xStart = lon2tileX(bounds.west, zoom);
    final xEnd = lon2tileX(bounds.east, zoom);
    final yStart = lat2tileY(bounds.north, zoom); // north is top (min y)
    final yEnd = lat2tileY(bounds.south, zoom);   // south is bottom (max y)

    // Calculate total tiles
    final totalTiles = (xEnd - xStart + 1) * (yEnd - yStart + 1);
    int maxTiles = 36; // Default max tiles

    if (totalTiles <= maxTiles) {
      // Add all tiles if within reasonable bounds
      for (int x = xStart; x <= xEnd; x++) {
        for (int y = yStart; y <= yEnd; y++) {
          tiles.add(_Tile(zoom, x, y));
        }
      }
    } else {
      // Better sampling strategy for large tile counts
      final xRange = xEnd - xStart + 1;
      final yRange = yEnd - yStart + 1;

      // Calculate how many tiles we want in each dimension
      // Try to maintain aspect ratio while staying under maxTiles
      final aspectRatio = xRange / yRange;
      int tilesX, tilesY;

      if (aspectRatio >= 1) {
        // Wider than tall
        tilesY = math.sqrt(maxTiles / aspectRatio).ceil();
        tilesX = (maxTiles / tilesY).floor();
      } else {
        // Taller than wide
        tilesX = math.sqrt(maxTiles * aspectRatio).ceil();
        tilesY = (maxTiles / tilesX).floor();
      }

      // Ensure we don't exceed the actual range
      tilesX = math.min(tilesX, xRange);
      tilesY = math.min(tilesY, yRange);

      // Calculate the step size for even distribution
      final xStep = (xRange - 1) / math.max(1, tilesX - 1);
      final yStep = (yRange - 1) / math.max(1, tilesY - 1);

      // Generate evenly distributed tiles
      for (int i = 0; i < tilesX && tiles.length < maxTiles; i++) {
        for (int j = 0; j < tilesY && tiles.length < maxTiles; j++) {
          final x = xStart + (i * xStep).round();
          final y = yStart + (j * yStep).round();

          // Ensure we don't go out of bounds due to rounding
          final clampedX = x.clamp(xStart, xEnd);
          final clampedY = y.clamp(yStart, yEnd);

          tiles.add(_Tile(zoom, clampedX, clampedY));
        }
      }

      // If we still have room and want better coverage, add edge tiles
      if (tiles.length < maxTiles) {
        final edgeTiles = <_Tile>[];

        // Add corner tiles if not already included
        final corners = [
          _Tile(zoom, xStart, yStart),
          _Tile(zoom, xEnd, yStart),
          _Tile(zoom, xStart, yEnd),
          _Tile(zoom, xEnd, yEnd),
        ];

        for (final corner in corners) {
          if (!tiles.any((t) => t.x == corner.x && t.y == corner.y && t.zoom == corner.zoom)) {
            edgeTiles.add(corner);
            if (tiles.length + edgeTiles.length >= maxTiles) break;
          }
        }

        tiles.addAll(edgeTiles);
      }
    }

    return tiles;
  }
  Future<List<Polygon>> _fetchPolygonsForTiles(String regionPrefix, List<_Tile> tiles) async {
    final List<Polygon> allPolygons = [];

    for (final tile in tiles) {
      final key = '$regionPrefix-${tile.zoom}-${tile.x}-${tile.y}';

      if (!_tileBox.containsKey(key)) continue;

      final tileData = _tileBox.get(key) as PolygonTile;

      for (final labeledPolygon in tileData.polygons) {
        final points = labeledPolygon.points.map((pt) => pt.toLatLng()).toList();
        if (points.length < 3) continue; // Skip invalid polygons

        final polygon = Polygon(
          points: points,
          color: defaultFillColor,
          borderColor: defaultBorderColor,
          borderStrokeWidth: defaultStrokeWidth,
          label: labeledPolygon.label, // Optional: depends on your Polygon class
        );

        allPolygons.add(polygon);
      }
    }

    return allPolygons;
  }
  Color? _parseColor(String hex) {
    try {
      hex = hex.replaceAll("#", "");
      if (hex.length == 6) hex = "FF$hex"; // Add full opacity if missing
      return Color(int.parse("0x$hex"));
    } catch (_) {
      return null;
    }
  }

  // /// Get the simplification factor for a given zoom level
  // int _getSimplificationFactorForZoom(int zoom) {
  //   // Higher number = more simplification (fewer points)
  //   if (zoom >= 16) return 1;      // No simplification at high zoom
  //   if (zoom >= 14) return 2;      // Minimal simplification
  //   if (zoom >= 12) return 4;      // Medium simplification
  //   if (zoom >= 10) return 6;      // More simplification
  //   return 8;                     // Maximum simplification at low zoom
  // }

  // /// Simple polygon simplification - take every Nth point
  // List<LatLng> _simplifyPolygon(List<LatLng> points, int factor) {
  //   if (factor <= 1) return points;
  //
  //   // Always include first and last point
  //   final result = <LatLng>[points.first];
  //
  //   // Add every Nth point
  //   for (int i = 1; i < points.length - 1; i += factor) {
  //     result.add(points[i]);
  //   }
  //
  //   // Add last point if not already added
  //   if (points.last != points.first) {
  //     result.add(points.last);
  //   }
  //
  //   return result;
  // }

  void refreshPolygons() {
    _polygonCache.clear();
    // _lastSimplePolygons = [];
    if (_currentBounds != null) {
      updateVisibleRegion(_currentBounds!, _currentZoom);
    }
  }
}

class _Tile {
  final int zoom;
  final int x;
  final int y;

  _Tile(this.zoom, this.x, this.y);
}

// Optional cache class
class PolygonCacheEntry {
  final List<Polygon> polygons;
  final DateTime timestamp;

  PolygonCacheEntry(this.polygons, this.timestamp);
}