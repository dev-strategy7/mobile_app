import 'dart:async';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/model/polygon_tile.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math' as math;

import 'package:r_tree/r_tree.dart';

import '../model/cadestral_survey_model.dart';

class PolygonManager {
  final Box _tileBox; // Hive tile box
  final Map<String, PolygonCacheEntry> _polygonCache = {};

  LatLngBounds? _currentBounds;
  double _currentZoom = 0;
  Timer? _throttleTimer;

  // Track if we're currently in a fast zoom transition
  bool _inFastZoomTransition = false;
  double _lastZoom = 0;



  final _polygonsController = StreamController<List<Polygon>>.broadcast();
  Stream<List<Polygon>> get polygonsStream => _polygonsController.stream;

  final Color defaultFillColor;
  final Color defaultBorderColor;
  final double defaultStrokeWidth;

  PolygonManager({
    required Box tileBox,
    this.defaultFillColor = const Color(0xffdb87ea),
    this.defaultBorderColor = Colors.black,
    this.defaultStrokeWidth = 1.0,
  }) : _tileBox = tileBox;

  void dispose() {
    _throttleTimer?.cancel();
    _polygonsController.close();
  }

  /// Called whenever map viewport or zoom changes.
  void updateVisibleRegion(LatLngBounds bounds, double zoom) {
    print("updatevisibleregion");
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
      // _showSimplifiedPolygons(bounds, zoom);
    } else {
      // Normal throttled update for small movements or zoom changes
      _throttleTimer?.cancel();
      _throttleTimer = Timer(const Duration(milliseconds: 300), () {
        _loadPolygonsForBounds(bounds, zoom);
      });
    }
  }
  //
  // /// Show a simplified version of polygons during fast transitions
  // void _showSimplifiedPolygons(LatLngBounds bounds, double zoom) {
  //   final simplifiedZoom = math.max(zoom.round() - 2, 6);
  //   final tiles = _calculateVisibleTiles(bounds, simplifiedZoom);
  //
  //   // Limit to very few tiles during transition
  //   final limitedTiles = tiles.take(4).toList();
  //   final List<String> regions = ['korhogo', 'dabou', 'marcory', 'aboisso'];
  //   for (final region in regions) {
  //     _fetchPolygonsForTiles(region, limitedTiles).then((polygons) {
  //       if (_inFastZoomTransition) {
  //         _polygonsController.add(polygons);
  //       }
  //     });
  //   }
  //
  //   // }
  // }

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

    // Only update if this is still the current request
    if (_currentZoom == zoom) {
      print("At zoom level $zoom - ${allPolygons.length}");
      _polygonsController.add(allPolygons);

    }
  }

  /// Generate a cache key for the given bounds and zoom
  String _getCacheKey(LatLngBounds bounds, int zoom) {
    // Reduce precision to improve cache hits
    final sw = bounds.southWest;
    final ne = bounds.northEast;

    return "${sw.latitude.toStringAsFixed(2)},${sw.longitude.toStringAsFixed(2)}_"
        "${ne.latitude.toStringAsFixed(2)},${ne.longitude.toStringAsFixed(2)}_$zoom";
  }

  List<_Tile> _calculateVisibleTiles(LatLngBounds bounds, int zoom) {
    final tiles = <_Tile>[];

    int lon2tileX(double lon, int zoom) {
      return ((lon + 180.0) / 360.0 * math.pow(2, zoom)).floor();
    }

    int lat2tileY(double lat, int zoom) {
      final latRad = lat * math.pi / 180.0;
      return ((1.0 -
                  (math.log(math.tan(latRad) + 1 / math.cos(latRad)) /
                      math.pi)) /
              2.0 *
              math.pow(2, zoom))
          .floor();
    }

    final xStart = lon2tileX(bounds.west, zoom);
    final xEnd = lon2tileX(bounds.east, zoom);
    final yStart = lat2tileY(bounds.north, zoom); // north is top (min y)
    final yEnd = lat2tileY(bounds.south, zoom); // south is bottom (max y)

    // Calculate total tiles
    final totalTiles = (xEnd - xStart + 1) * (yEnd - yStart + 1);
    int maxTiles = 350; // Default max tiles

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
          if (!tiles.any((t) =>
              t.x == corner.x && t.y == corner.y && t.zoom == corner.zoom)) {
            edgeTiles.add(corner);
            if (tiles.length + edgeTiles.length >= maxTiles) break;
          }
        }

        tiles.addAll(edgeTiles);
      }
    }

    return tiles;
  }

  Future<List<Polygon>> _fetchPolygonsForTiles(
      String regionPrefix, List<_Tile> tiles) async {
    final List<Polygon> allPolygons = [];
    var key;
    var points;
    for (final tile in tiles) {
      var regionFilter = getCtx()!.read<SurveyCubit>().state.currentFilter?.firstWhere(
            (filter) => filter[0].contains('municipality'),
            orElse: () => null,
          );
      if(regionFilter!=null) {
        key = regionFilter[2].toString().toLowerCase().contains(regionPrefix)?'$regionPrefix-${tile.zoom}-${tile.x}-${tile.y}':'';
      }
      else{
        key='$regionPrefix-${tile.zoom}-${tile.x}-${tile.y}';
      }



      if (!_tileBox.containsKey(key)) continue;

      final tileData = _tileBox.get(key) as PolygonTile;

      for (final labeledPolygon in tileData.polygons) {
        var sectionFilter = getCtx()!.read<SurveyCubit>().state.currentFilter?.firstWhere(
              (filter) => filter[0].contains('section'),
          orElse: () => null,
        );

        var parcelNumber=getCtx()!.read<SurveyCubit>().state.currentFilter?.firstWhere((filter)=>filter[0].contains("cadastral_parcel_number"),orElse: ()=>null);
      if(sectionFilter!=null) {
        points = sectionFilter[2].any((f) =>
            labeledPolygon.label.toLowerCase().contains(
                f.toString().toLowerCase())) ?
        labeledPolygon.points.map((pt) => pt.toLatLng()).toList() : <LatLng>[];
        if (parcelNumber != null) {
          final labelParts = labeledPolygon.label.split('-');
          if (labelParts.length == 2) {
            final section = labelParts[0];
            final number = labelParts[1];

            final matchesSection = sectionFilter[2].any(
                  (f) => section.toLowerCase().trim() == f.toString().toLowerCase().trim(),
            );

            final matchesNumber = parcelNumber[2].any(
                  (n) => number.trim() == n.toString().toLowerCase().trim(),
            );
            if(matchesNumber && matchesSection){
              print('$section,$number');
            }

            points = (matchesSection && matchesNumber)
                ? labeledPolygon.points.map((pt) => pt.toLatLng()).toList()
                : <LatLng>[];

          }
        }

      }
         else{
        points=labeledPolygon.points.map((pt) => pt.toLatLng()).toList();
      }

        if (points.length < 3) continue; // Skip invalid polygons

        // Compute bounding box
        final bounds = getBoundingBox(points);

        // Search spatial index
        final searchRect = math.Rectangle<num>(
          bounds.left,
          bounds.top,
          bounds.width,
          bounds.height,
        );

        final candidateParcels = getCtx()!.read<SurveyCubit>().state.spatialTree?.search(searchRect);
        // Filter parcels inside polygon
        final parcelsInPolygon = <CadastralData>[];
        bool? isAbsentOfActivity;
        var gtx = getCtx()!.read<SurveyCubit>();
        var surveyType = gtx.state.selectedSurveyType;
        var surveyStatus= gtx.state.selectedSurveyStatus;
        for (final datum in candidateParcels??[]) {
          final data = datum.value;
          final lat = double.tryParse(data.latitude ?? "");
          final lon = double.tryParse(data.longitude ?? "");
          if (lat == null || lon == null) continue;

          final point = LatLng(lat, lon);
          if (_isPointInPolygon(point, points)) {
            parcelsInPolygon.add(data);
          }
        }

        if(surveyType != null) {
          if(surveyType==SurveyType.absenceOfActivity){

              bool hasAbsentOfActivity = parcelsInPolygon.any(
                      (parcel) => parcel.isAbsenceOfEconomicActivity == "Yes"
              );
              if (!hasAbsentOfActivity) {
                continue; // Skip this polygon
              }
          }

        }
        // if((surveyStatus??"").isEmpty || surveyStatus!="Toutes"){
        //   if(surveyStatus=="Visitees"){
        //     bool isVisited = parcelsInPolygon.any(
        //             (parcel) => ((parcel.enterpriseIdentificationCount??0)>0 || (parcel.enterpriseCount??0)>0 || parcel.isAbsenceOfEconomicActivity == "Yes")
        //     );
        //     if(isVisited)continue;
        //   }
        //   else{
        //       bool isVisited = parcelsInPolygon.any(
        //               (parcel) => ((parcel.enterpriseIdentificationCount??0)>0 || (parcel.enterpriseCount??0)>0 || parcel.isAbsenceOfEconomicActivity == "Yes")
        //       );
        //       if(!isVisited)continue;
        //
        //   }
        //
        // }

        Color polygonColor;

        if (parcelsInPolygon.isEmpty) {
          // No parcels inside - use default color
          polygonColor = defaultFillColor;
        } else {
          // Parcels exist inside - check absence of economic activity
          // Check if ALL parcels have absence of economic activity as "Yes"
          bool allAbsentOfActivity = parcelsInPolygon.any(
                  (parcel) => parcel.isAbsenceOfEconomicActivity == "Yes"
          );

          polygonColor = allAbsentOfActivity ? ColorHelper.text : Color(0xff87eaa2);
        }


        // Step 4: Create polygon with color based on whether it contains parcels
        final polygon = Polygon(
          points: points,
          color: polygonColor,
          borderColor: defaultBorderColor,
          borderStrokeWidth: defaultStrokeWidth,
          label: labeledPolygon.label,
        );

        allPolygons.add(polygon);
      }
    }

    return allPolygons;
  }

  math.Rectangle<num> getBoundingBox(List<LatLng> points) {
    double minLat = double.infinity, maxLat = double.negativeInfinity;
    double minLng = double.infinity, maxLng = double.negativeInfinity;

    for (final pt in points) {
      minLat = math.min(minLat, pt.latitude);
      maxLat = math.max(maxLat, pt.latitude);
      minLng = math.min(minLng, pt.longitude);
      maxLng = math.max(maxLng, pt.longitude);
    }

    return math.Rectangle<num>(
      minLng,
      minLat,
      maxLng - minLng,
      maxLat - minLat,
    );
  }

// Point-in-polygon test using ray casting algorithm
  bool _isPointInPolygon(LatLng point, List<LatLng> polygon) {
    bool inside = false;
    int j = polygon.length - 1;
    for (int i = 0; i < polygon.length; j = i++) {
      if ((polygon[i].latitude > point.latitude) !=
              (polygon[j].latitude > point.latitude) &&
          (point.longitude <
              (polygon[j].longitude - polygon[i].longitude) *
                      (point.latitude - polygon[i].latitude) /
                      (polygon[j].latitude - polygon[i].latitude) +
                  polygon[i].longitude)) {
        inside = !inside;
      }
    }
    return inside;
  }

  void buildParcelRTree(List<CadastralData> parcels) {
    for (final element in parcels) {
      final lat = double.tryParse(element.latitude ?? "") ?? 0.0;
      final lon = double.tryParse(element.longitude ?? "") ?? 0.0;
      if (lat == 0.0 && lon == 0.0) continue;

      final point = LatLng(lat, lon);
      // Create a bounding box for the parcel
      final bounds = math.Rectangle<num>(
          point.longitude -
              0.0001, // Slightly adjust bounds for better indexing
          point.latitude - 0.0001, // Slightly adjust bounds for better indexing
          0.0002, // Width of the bounding box
          0.0002 // Height of the bounding box
          );

      // final rect = Rect.fromLTWH(lon, lat, 0.000001, 0.000001); // Tiny bounding box

        getCtx()!.read<SurveyCubit>().state.spatialTree.add([RTreeDatum<CadastralData>(bounds, element)]);
    }
    print("data added to spatial tree");
  }

  void refreshPolygons() {
    _polygonCache.clear();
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
