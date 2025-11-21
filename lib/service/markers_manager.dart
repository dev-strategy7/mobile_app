import 'dart:math';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/marker_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:hive/hive.dart';

import '../helper/dependency.dart';

class MarkerTileStorage {
  /// Initialize marker tile database - loads markers into Hive tiles
  Future<void> initializeMarkerTileDatabase(
      {void Function(int, int)? onProgress}) async {
    try {
      print('Opening Hive box for marker tiles...');
      final tileBox = await Hive.openBox('marker_tiles');

      print('Hive box opened. Current count: ${tileBox.length}');
      // if (tileBox.length > 1000) {
      //   print('Existing marker tiles: ${tileBox.length}');
      //   return;
      // }

      await loadMarkersToHive(tileBox, onProgress: onProgress);

      print('Marker tile database initialization complete');
    } catch (e) {
      print('Error initializing marker tile database: $e');
    }
  }

  /// Load markers from your data source into Hive tiles
  Future<void> loadMarkersToHive(Box tileBox,
      {void Function(int, int)? onProgress}) async {
    // Get markers from your cubit
    var markersData =
        getCtx()?.read<SurveyCubit>().state.mapEnterpriseData?.message;

    if (markersData == null || markersData.isEmpty) {
      print('No markers data to load');
      return;
    }

    print('Loading ${markersData.length} markers to Hive tiles...');

    // Convert to MapMarkerModel list
    List<MapMarkerModel> validMarkers = [];
    for (var element in markersData) {
      final marker = element.toMarkerModel();
      if (marker != null) {
        validMarkers.add(marker);
      }
    }

    print('Found ${validMarkers.length} valid markers');

    // Group markers by tiles for different zoom levels
    final zoomLevels = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16, 17, 18, 19, 20, 21];
    Map<String, List<MapMarkerModel>> tileGroups = {};

    int processedMarkers = 0;

    for (final marker in validMarkers) {
      for (final zoom in zoomLevels) {
        final tile = getTileForMarker(marker.latitude, marker.longitude, zoom);
        final key = '$zoom-${tile['x']}-${tile['y']}';

        if (!tileGroups.containsKey(key)) {
          tileGroups[key] = [];
        }
        tileGroups[key]!.add(marker);
      }

      processedMarkers++;
      if (onProgress != null) {
        onProgress(processedMarkers, validMarkers.length);
      }
      await Future.delayed(Duration(microseconds: 1)); // or Duration.zero
    }

    // Save tile groups to Hive
    int successCount = 0;
    int totalTiles = tileGroups.length;

    for (final entry in tileGroups.entries) {
      try {
        final keyParts = entry.key.split('-');
        final z = int.parse(keyParts[0]);
        final x = int.parse(keyParts[1]);
        final y = int.parse(keyParts[2]);

        final markerTile = MarkerTile(z, x, y, entry.value);
        await tileBox.put(entry.key, markerTile);
        successCount++;
      } catch (e) {
        print('Error saving tile ${entry.key}: $e');
      }
    }

    print("Successfully inserted: $successCount tiles");
    print("Total tiles created: $totalTiles");
    print('✅ Loaded markers into ${successCount} tiles in Hive');
  }

  /// Get tile coordinates for a marker at given zoom level
  static Map<String, int> getTileForMarker(double lat, double lon, int zoom) {
    final x = ((lon + 180) / 360 * (1 << zoom)).floor();
    final y = ((1 - (log(tan(lat * pi / 180) + 1 / cos(lat * pi / 180)) / pi)) /
            2 *
            (1 << zoom))
        .floor();
    return {'x': x, 'y': y};
  }

  /// Get markers for map bounds (similar to how you get polygons)
  Future<List<MapMarkerModel>> getMarkersForBounds({
    required LatLngBounds bounds,
    required int zoomLevel,
  }) async {
    try {
      final tileBox = await Hive.openBox('marker_tiles');

      // Get tiles that intersect with bounds
      final tiles = getTilesInBounds(bounds, zoomLevel);
      List<MapMarkerModel> allMarkers = [];

      print('Getting markers for ${tiles.length} tiles at zoom $zoomLevel');

      // // Get cadastral data to check the filter
      // var cadastralData = getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data;
      //
      // // Get survey cubit for filters
      var gtx = getCtx()!.read<SurveyCubit>();
      var surveyType = gtx.state.selectedSurveyType;

      // Get filters similar to polygon manager

      for (final tile in tiles) {
        final key = '$zoomLevel-${tile.x}-${tile.y}';
        final markerTile = tileBox.get(key) as MarkerTile?;

        if (markerTile != null) {
          // Filter markers that are actually within bounds
          for (final marker in markerTile.markers) {
            if (marker.latitude >= bounds.south &&
                marker.latitude <= bounds.north &&
                marker.longitude >= bounds.west &&
                marker.longitude <= bounds.east) {

              // // Find the corresponding cadastral parcel
              // CadastralData? parcel;
              // try {
              //   parcel = cadastralData?.firstWhere(
              //         (parcel) => parcel.name == marker.cadastralParent,
              //   );
              // } catch (e) {
              //   parcel = null;
              // }
              //
              // Skip if no parcel found
              // if (parcel == null) continue;

              // Apply survey type filter
              if (surveyType != null) {
                bool shouldInclude = false;

                switch (surveyType) {
                  case SurveyType.control:
                    shouldInclude = !marker.name.contains("IDN");
                    break;
                  case SurveyType.identification:
                    shouldInclude = marker.name.contains("IDN");
                    break;
                  case SurveyType.absenceOfActivity:
                    // shouldInclude = parcel.isAbsenceOfEconomicActivity == "Yes";
                    break;
                }
                if (shouldInclude) {
                  allMarkers.add(marker);
                }

              }
              else{
                allMarkers.add(marker);

              }



            }
          }
        }
      }

      print('Found ${allMarkers.length} markers in bounds');
      return allMarkers;
    } catch (e) {
      print('Error getting markers for bounds: $e');
      return [];
    }
  }

  /// Get all tiles that intersect with bounds
  List<Tile> getTilesInBounds(LatLngBounds bounds, int zoom) {
    final southWest = getTileForMarker(bounds.south, bounds.west, zoom);
    final northEast = getTileForMarker(bounds.north, bounds.east, zoom);

    List<Tile> tiles = [];

    for (int x = southWest['x']!; x <= northEast['x']!; x++) {
      for (int y = northEast['y']!; y <= southWest['y']!; y++) {
        tiles.add(Tile(x, y));
      }
    }

    return tiles;
  }
}

class Tile {
  final int x;
  final int y;
  Tile(this.x, this.y);
}

// Usage functions following your pattern:

/// Initialize markers on app startup (call once)
Future<void> initializeMarkers({void Function(int, int)? onProgress}) async {
  final markerStorage = MarkerTileStorage();
  await markerStorage.initializeMarkerTileDatabase(onProgress: onProgress);
}
