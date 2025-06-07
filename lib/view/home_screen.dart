import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/view/new_screen.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:flutter_map_compass/flutter_map_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/map_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:r_tree/r_tree.dart';
import 'package:rxdart/rxdart.dart';

import '../model/enterprise_data_model.dart';
import '../model/marker_model.dart';
import '../service/markers_manager.dart';
import '../service/polygon_manager.dart';
import '../widgets/marker_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {

    return const Scaffold(
      body: MyMap(),
    );
  }
}

class MyMap extends StatefulWidget {
  const MyMap({super.key});

  @override
  MyMapState createState() => MyMapState();
}



class MyMapState extends State<MyMap> {
  late final _mapController = MapController();
  var zoom;
  LatLng? currentLocation = const LatLng(0, 0);
  bool isMapLoaded = false;
  late LatLngBounds updatedPosition;
  int selectedIndex = 5;
  var layerData=[];
  Polygon? selectedPolygon; // Track the currently selected polygon
  List<Polygon>? currentPolygons=[];


  // late StreamSubscription<Position> positionStream;
  List<Marker> finalMarkers = [];
  Stream<Position>? positionStream;
  String? cacheDirectory;
  bool _isLongPressInProgress = false;
   double startupProgress=0;

  // ✅ Use BehaviorSubject for reactive state management
  final _mapEvents = BehaviorSubject<MapEvent>();





  bool hasInternet = false;
  DraggableScrollableController _controller = DraggableScrollableController();

  Map<String, List<Polygon>> polygonGrid = {}; // Spatial grid for polygons
  bool isProcessingPolygons = false;
  bool isAssignedParcelsLoaded = false; // Track if assigned parcels are loaded
  PolygonManager? _polygonManager;
  bool _isManagerReady = false;
  Timer? _debounce;
  double _lastZoom = 6.0; // Track the last zoom level
  bool _isZooming = false; // Track if we're currently zooming

  @override
  void initState() {
    super.initState();

    getDataFromServer();
    getCacheDirectory();
    initMapLoad();
    _listenToMapEvents();
    _controller = DraggableScrollableController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.isAttached) {
        _controller.animateTo(0.0, duration: Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });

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

  void _updateVisibleBounds() async{
    if (!_isManagerReady || _polygonManager == null || _isZooming) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Give it one more microtask turn to stabilize the camera
      Future.delayed(Duration(milliseconds: 20), () async {
        final bounds = _mapController.camera.visibleBounds;
        final currentZoom = _mapController.camera.zoom;

        // Optional zoom adjustment to prefetch more detail
        double adjustedZoom = currentZoom < 18 ? currentZoom + 2 : 20;

        _polygonManager?.updateVisibleRegion(bounds, adjustedZoom);


        // 3. Load markers from Hive based on current tile
        await loadMarkersForMapView(
        bounds: bounds,
        zoomLevel: currentZoom,
        );

      });
    });
  }
  @override
  void dispose() {
    _debounce?.cancel();
    _polygonManager?.dispose();
    _mapEvents.close(); // ✅ Dispose stream to prevent memory leaks

    super.dispose();
  }


  void _listenToMapEvents() {
    _mapEvents
        .debounceTime(const Duration(milliseconds: 500)) // ✅ Debounce rapid updates
        .distinct((prev, next) => prev.camera.zoom == next.camera.zoom) // ✅ Avoid redundant updates
        .listen((event) {
    });

  }

  // void _handleMapUpdate( { MapEvent? event}) async{
  //   double zoom = _mapController.camera.zoom;
  //   LatLngBounds bounds = _mapController.camera.visibleBounds;
  //
  //   // print("Processing Map Update: Zoom = $zoom");
  //
  //   final searchBounds = Rectangle<num>(
  //     bounds.southWest.longitude,
  //     bounds.southWest.latitude,
  //     bounds.northEast.longitude - bounds.southWest.longitude,
  //     bounds.northEast.latitude - bounds.southWest.latitude,
  //   );
  //   // Search the entire RTree space to count all markers
  //
  //     List<RTreeDatum<Marker>> searchResults = spatialTree.search(searchBounds).toList();
  //   List<Marker> allMarkers = searchResults.map((datum) => datum.value).toList();
  //   allMarkers.shuffle();
  //   List<Marker> newMarkers;
  //
  //   if (zoom < 12 && allMarkers.length>1000) {
  //     // print("Zoom level is 12, clustering markers.");
  //     newMarkers = allMarkers.take((allMarkers.length * 0.17).toInt()).toList();
  //   } else if (zoom < 17 && allMarkers.length>1000) {
  //     // print("Zoom level is 15, clustering markers.");
  //     newMarkers = allMarkers.take((allMarkers.length * 0.20).toInt()).toList();
  //   } else {
  //     // print("Zoom level is high, showing all markers.");
  //     newMarkers = allMarkers; // ✅ Show all markers for zoom >= 15
  //   }
  //
  //   // ✅ Only update UI if marker list has changed
  //   if (!listEquals(newMarkers, markers)) {
  //     // setState(() {
  //       markers = newMarkers;
  //     // });
  //   }
  // }

  /// Handle marker tap with your original logic
  Future<void> _handleMarkerTap(MapMarkerModel marker) async {
    showLoader(getCtx()!);
    print(DateTime.now());
    var vm = getCtx()!.read<SurveyCubit>();
    var status = getSurveyStatus(marker.status);


    var cadastralName = marker.cadastralParent; // You'll need to add this to MapMarkerModel

    await getCtx()!.read<SurveyCubit>().emptyData();
    await getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!, cadastralName);
    getCtx()!.read<SurveyCubit>().getCurrentLocation();
    getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!);

    var queryParameters = {
      'fields': jsonEncode(['*']),
      'filters': jsonEncode([['name','=', cadastralName]]),
    };

    await getCtx()!.read<SurveyCubit>().getCadastralSurveyData(
        params: queryParameters,
        isMap: true
    );

    getCtx()!.read<SurveyCubit>().getEnterpriseMapData(name: cadastralName);

    await Future.delayed(const Duration(seconds: 2));
    hideLoading(getCtx()!);

    int index = vm.state.enterPriseData?.data?.indexWhere(
          (item) => item.name == marker.name,
    ) ?? -1;

    if(index==-1){
      return;
    }

    String? access = getPermission(
        (getCtx()!.read<AuthCubit>().state.userData?.data?.name) ?? "",
        getCtx()!.read<AuthCubit>().state.userData?.data?.roles ?? [],
        status,
        vm.state.list?[index]?.formPostData?['detail']['name']
    );

    if (access == 'write') {
      openScreen(enterpriseDetails, args: LinkedHashMap.from({
        "enterPriseData": vm.state.list![index],
        "data": vm.state.mapCadastralParcel?.data?.firstOrNull,
        "index": index,
        "status": status
      }));
    } else if (access == 'read') {
      openScreen(cadastralPage, args: LinkedHashMap.from({
        "cadastralData": vm.state.mapCadastralParcel?.data?.firstOrNull,
        "status": marker.status,
        "data": vm.state.enterPriseData?.data?.firstWhere(
                (item) => item.nameOrBusinessName == vm.state.list?[index].companyName,
            orElse: () => EnterPrise()
        ),
      }));
    } else {
      debugPrint("NO ENTERPRISE DATA FOUND");
    }

    print(DateTime.now());
  }

  List<MapMarkerModel> reduceMarkersRandomly(List<MapMarkerModel> markers, int zoom) {
    if (zoom != 17 && zoom != 18) return markers;

    final random = Random();
    final reductionFactor = zoom == 17 ? 0.1 : 0.1; // Show 40% at zoom 17, 20% at zoom 18

    final countToKeep = (markers.length * reductionFactor).floor();
    markers.shuffle(random);

    return markers.take(countToKeep).toList();
  }
  /// Get markers for your map view with your custom onTap functionality
  Future<void> loadMarkersForMapView({
    required LatLngBounds bounds,
    required double zoomLevel,
  }) async {
    Random random = Random();
    Map<String, int> cadastralParentCount = {}; // Tracks occurrences of each cadastralParent
    final markerStorage = MarkerTileStorage();
    final markers = await markerStorage.getMarkersForBounds(
      bounds: bounds,
      zoomLevel: zoomLevel.round(),
    );
    final List<MapMarkerModel> visibleMarkers = reduceMarkersRandomly(markers, zoomLevel.round());


    // Clear existing markers
    finalMarkers.clear();

    // Convert to map markers with your onTap functionality
    for (final marker in visibleMarkers) {
      // Apply offset only if there are duplicates
      cadastralParentCount[marker.cadastralParent??""] = (cadastralParentCount[marker.cadastralParent] ?? 0) + 1;

      double latOffset = 0.0;
      double lonOffset = 0.0;

      if (cadastralParentCount[marker.cadastralParent]! > 1) {
        latOffset = (random.nextDouble() - 1) * 0.000090; // ±5 meters in latitude
        lonOffset = (random.nextDouble() - 1) * 0.000090; // ±5 meters in longitude
      }


      // // Create a bounding box for the marker
      // final bounds = Rectangle<num>(
      //     markerPosition.longitude - 0.0001,  // Slightly adjust bounds for better indexing
      //     markerPosition.latitude - 0.0001,   // Slightly adjust bounds for better indexing
      //     0.0002, // Width of the bounding box
      //     0.0002  // Height of the bounding box
      // );

      var status = getSurveyStatus((marker.status ?? ""));
      final position = LatLng(marker.latitude + latOffset, marker.longitude  + lonOffset);

      final markerWidget = Marker(
        point: position,
        child: InkWell(
          onTap: () async {
            await _handleMarkerTap(marker);
          },
          child: CustomMarker(
              color: getSurveyStatusColor(status),
              isRejected: status == SurveyStatus.supervisorRejected ||
                  status == SurveyStatus.saidCheifRejected
          ),
        ),
      );

      finalMarkers.add(markerWidget);
    }

    setState(() {
      // finalMarkers updated above
      finalMarkers;
    });

    print('Loaded ${finalMarkers.length} markers for map view');
  }

  // void updateZoomLevel(zoom) {
  //   setState(() {
  //
  //   if(zoom<17){
  //       geoJsonPolygons=[];
  //       geoJsonPolygons=geoJsonPolygonsSample;
  //     }
  //     else{
  //       geoJsonPolygons=[];
  //       geoJsonPolygons=geoJsonPolygonsTotal;
  //     }
  //   });
  //
  // }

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

bool isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int j = 0; j < polygon.length - 1; j++) {
      LatLng a = polygon[j];
      LatLng b = polygon[j + 1];

      if ((a.latitude > point.latitude) != (b.latitude > point.latitude)) {
        double atLng = (b.longitude - a.longitude) *
            (point.latitude - a.latitude) /
            (b.latitude - a.latitude) + a.longitude;
        if (point.longitude < atLng) {
          intersectCount++;
        }
      }
    }
    return (intersectCount % 2) == 1;
  }



  void _swipeHideBottomSheet() {
    if (_controller.isAttached) {
      _controller.animateTo(
        0.1, // Collapse to initial position
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showBottomSheet() {

    if (_controller.isAttached) {
      _controller.animateTo(
        0.8, // Expand to max height
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
  void _handleTabChange(int index) {
    getCtx()!.read<SurveyCubit>().getRegionCount(isEmpty: true);
    switch (index) {
      case 0:
        context.read<SurveyCubit>().state.currentFilter=[];
        break;
      case 1:
        var user=context.read<AuthCubit>().state.userData?.data?.email;
        context.read<SurveyCubit>().state.currentFilter=[["_seen", "Like", "%$user%"]];
        break;
      case 2:
        var user=context.read<AuthCubit>().state.userData?.data?.email;
        context.read<SurveyCubit>().state.currentFilter=[["_seen", "Not Like", "%$user%"]];
        break;
    }
  }




  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit,SurveyState>(
      builder: (context,state) {
        return Scaffold(
          body: Stack(
            alignment: Alignment.center,
            children: [

              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  StreamBuilder<Position>(
                      stream: positionStream,
                      builder: (context, snapshot) {
                        final Position? position =
                            snapshot.hasData ? snapshot.data : null;

                        if (!snapshot.hasData) {
                        } else {}

                        return FlutterMap(

                          mapController: _mapController,

                          options: MapOptions(
                            onTap: (tapPosition, latlng) async{
                              if (_isLongPressInProgress) return;
                              // Check if a polygon was tapped


                              Polygon? tappedPolygon = findTappedPolygon(latlng);
                              if (tappedPolygon != null ) {
                                setState(() {
                                  selectedPolygon = tappedPolygon;
                                });
                                // Show a toast with the polygon label
                                toast(context, "${tr("cadastral")} : ${tappedPolygon.label}");
                                // You can add additional handling here

                              }

                              setState(() {
                                _isLongPressInProgress = true;
                              });
                              var body = {
                                "long": latlng.longitude.toString(),
                                "lat": latlng.latitude.toString()
                              };
                              print(DateTime.now());
                           var res=await context
                                  .read<SurveyCubit>()
                                  .getTouchCadastralData(body);
                               if(res?.message?.cadastralParcel==null){
                                 setState(() {
                                   _isLongPressInProgress = false; // Mark the long press action as in progress
                                 });
                                 return;
                               }
                              print(DateTime.now());

                              var cadData = getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.firstOrNull;
                              if(cadData==null){
                                setState(() {
                                  _isLongPressInProgress = false; // Mark the long press action as in progress
                                });
                                return;
                              }
                              await getCtx()!.read<SurveyCubit>().emptyData();
                              getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!,cadData.name);

                              getCtx()!.read<SurveyCubit>().getCurrentLocation();
                                    getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!);

                              await openScreen(addSurvey,
                                    args: LinkedHashMap.from({"data": cadData,"selectedPolygon":selectedPolygon}));
                              Future.delayed(const Duration(seconds: 0), () {
                                setState(() {
                                  _isLongPressInProgress = false; // Mark the long press action as in progress
                                });
                              });
                            },
                              onMapEvent: (MapEvent event) {
                                event.camera.center;
                                _mapEvents.add(event);
                                zoom = _mapController.camera.zoom;
                              },

                              onMapReady: () {
                                _updateVisibleBounds();
                                setState(() {
                                  isMapLoaded = true;
                                });
                              },

                              interactionOptions:
                                  const InteractionOptions(rotationThreshold: 100),

                              initialCenter: LatLng(
                                  position?.latitude ?? currentLocation!.latitude,
                                  position?.longitude ?? currentLocation!.longitude),
                              //    initialCenter:   LatLng(5.27024, -4.00193),

                              // Set fallback if initialPosition is null
                              initialZoom: 9,
                              keepAlive: true,
                              minZoom: 2,
                              maxZoom: 21,

                              onLongPress: getCtx()!.read<AuthCubit>().state.userData?.data?.name=='Administrator'? (position, latLong) async {
                                if (_isLongPressInProgress) return;
                                  setState(() {
                                    _isLongPressInProgress = true; // Mark the long press action as in progress

                                  });

                                var body = {
                                  "long": latLong.longitude.toString(),
                                  "lat": latLong.latitude.toString()
                                };
                                var geoRes = await context
                                    .read<SurveyCubit>()
                                    .getGeoSpatialData(body);

                                if (geoRes?.message?.cadastralParcel == null) {
                                  toast(getCtx()!, tr("cadastralDataNotFound"),
                                      isError: true);

                                } else {
                                  // showLoader(getCtx()!);
                                  var cadData = getCtx(getCtx())
                                      ?.read<SurveyCubit>()
                                      .state
                                      .cadastralData;
                                  if(cadData==null){
                                    setState(() {
                                      _isLongPressInProgress = false; // Mark the long press action as in progress
                                    });
                                    return;
                                  }
                                  await getCtx()!.read<SurveyCubit>().emptyData();
                                   getCtx()!.read<SurveyCubit>().getCurrentLocation();
                                  await getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!);
                                  await getCtx()
                                      ?.read<SurveyCubit>()
                                      .getIdentificationTemplateData(
                                      getCtx()!);
                                  var queryParameters = {
                                    'fields': jsonEncode(['*']),
                                    'filters': jsonEncode([['name','=',cadData.name]]),
                                    // Add the filters to query parameters
                                  };
                                  await getCtx()!.read<SurveyCubit>().getCadastralSurveyData(
                                      params: queryParameters,isMap: true);

                                  await openScreen(addSurvey,
                                      args: LinkedHashMap.from({"data": cadData}));

                                }

                                Future.delayed(const Duration(seconds: 0), () {
                                  setState(() {
                                    _isLongPressInProgress = false; // Mark the long press action as in progress
                                  });
                                });

                              }:null,

                              ),

                          children: [
                            // Base tile layer
                            TileLayer(
                              urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                              // subdomains: ['a', 'b', 'c'],
                              userAgentPackageName: 'com.example.app',
                              tileProvider: CachedTileProvider(
                                store: HiveCacheStore(
                                  cacheDirectory,
                                ),

                              ),
                              keepBuffer: 5,  // Keep more tiles in memory (default is 2)
                              panBuffer: 2,
                              tileDisplay: TileDisplay.fadeIn(
                                duration: Duration(milliseconds: 200),
                                // startOpacity: 1.0,
                                // reloadStartOpacity: 1.0
                              ),
                            ),
                            // Main polygons layer
                            Positioned(
                              top: DeviceType.isMobile(context)?90:140,
                              right: 20,
                              child:  // use the default compass that is based on the cupertino compass icon
                              MapCompass(
                                icon: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black26,
                                        blurRadius: 6,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  padding: EdgeInsets.all(Responsive.padding(context, 2)),
                                  child: Icon(
                                    Icons.explore, // or use a custom compass icon
                                    color: Colors.black,
                                    size: 28,
                                  ),
                                ),
                                hideIfRotatedNorth: false,
                              ),
                            ),
                            Positioned(
                              top: DeviceType.isMobile(context)?150:220,
                              right: 30,
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical:Responsive.padding(context,2)),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(Responsive.boxH(context, 10)),
                                ),

                                child: Column(
                                  children: [
                                    FloatingActionButton(
                                      elevation: 0,
                                      heroTag: 'zoomIn',
                                      backgroundColor: Colors.transparent, // <-- Change this to any color you want
                                      mini: true,
                                      child: Icon(Icons.add,color: Colors.black,),
                                      onPressed: () {
                                        setState(() {
                                          zoom += 1;
                                          _mapController.move(_mapController.camera.center, zoom);
                                        });
                                      },
                                    ),
                                    SizedBox(height: Responsive.boxH(context, 0.5)),
                                    FloatingActionButton(
                                      elevation: 0,
                                      heroTag: 'zoomOut',
                                      backgroundColor: Colors.transparent, // <-- Change this to any color you want
                                      mini: true,
                                      child: Icon(Icons.remove,color: Colors.black,),
                                      onPressed: () {
                                        setState(() {
                                          zoom -= 1;
                                          _mapController.move(_mapController.camera.center, zoom);
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_isManagerReady)
                              StreamBuilder<List<Polygon>>(
                                stream: _polygonManager!.polygonsStream,
                                builder: (context, snapshot) {
                                  // Always provide a default empty list
                                  final List<Polygon<Object>> polygons = snapshot.data ?? [];
                                  currentPolygons=polygons;

                                  // Skip rendering polygons during rapid zoom changes
                                  if (_isZooming && (_lastZoom - _mapController.camera.zoom).abs() > 2) {
                                    return const SizedBox(); // Don't render polygons during rapid zoom
                                  }

                                  return Stack(
                                    children: [
                                      PolygonLayer(
                                        polygons: polygons,
                                        polygonCulling: true,
                                      ),
                                      if (selectedPolygon != null)
                                        PolygonLayer(
                                          polygons: [
                                            Polygon(
                                              points: selectedPolygon?.points??[],
                                              color: Color(0xffabbcec).withValues(alpha: 0.5),
                                              borderColor: Colors.black,
                                              borderStrokeWidth: 1.0,
                                            )
                                          ],
                                        ),
                                    ],
                                  );
                                },
                              ),
                            // Circle layer for assigned parcels

                            // Current location marker
                            MarkerLayer(markers: [
                              Marker(
                                point: LatLng(
                                    position?.latitude ?? currentLocation!.latitude,
                                    position?.longitude ?? currentLocation!.longitude),
                                width: 80,
                                height: 80,
                                child: const Icon(Icons.location_pin, color: Colors.red),
                              ),...finalMarkers
                            ]),
                            // Enterprise markers with clustering

                            // MarkerClusterLayerWidget(
                            //   options: MarkerClusterLayerOptions(
                            //     disableClusteringAtZoom: 20,
                            //     markers: finalMarkers,
                            //     builder: (context, clusterMarkers) {
                            //       return clusterMarkers.first.child;
                            //     },
                            //   ),
                            // ),

                            Visibility(
                              visible: !isMapLoaded,
                              child: const Center(child: CircularProgressIndicator()),
                            ),
                          ],

                        );


                      }
                      ),

                  Positioned(
                    bottom: Responsive.boxH(context, 13), // Adjust to place it above the draggable sheet
                    right:  Responsive.boxW(context, 3),   // Adjust for right-side placement
                    child: IconButton(
                      onPressed: () {
                        if (currentLocation != null) {
                          initMapLoad();
                          _mapController.move(currentLocation!, 18);
                          _mapController.rotate(0);
                        } else {
                          debugPrint('Map is still loading initial location');
                        }
                      },
                      icon: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(Responsive.padding(context, 8)),
                        ),
                        padding: EdgeInsets.all(Responsive.padding(context, DeviceType.isMobile(context)?3:2)),
                        child: const Icon(Icons.location_searching, color: Colors.black),
                      ),
                    ),
                  ),

                    GestureDetector(
                      onVerticalDragUpdate: (details) {
                        if (details.primaryDelta! < -5) {
                          _showBottomSheet(); // Detect swipe up
                        } else if (details.primaryDelta! > 5) {
                          _swipeHideBottomSheet(); // Detect swipe down
                        }
                      },
                      child: DraggableScrollableSheet(

                        controller: _controller,
                        snapAnimationDuration: Duration(milliseconds: 500),
                        snap: true,
                        initialChildSize: DeviceType.isMobile(context)?0.16:0.14,
                        minChildSize: DeviceType.isMobile(context)?0.16:0.14,
                        maxChildSize: 0.8,
                        builder: (context, scrollController) {
                          return Container(
                            decoration: const BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 5,
                                  offset: Offset(0, -2),
                                ),
                              ],
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                            ),
                            child: DefaultTabController(
                              length: 3,
                              child: Builder(
                                builder: (BuildContext context) {
                                  final TabController controller = DefaultTabController.of(context);
                                  controller.addListener(() {
                                    if (!controller.indexIsChanging) {
                                      _handleTabChange(controller.index);
                                      // add code to be executed on TabBar change
                                    }
                                  });

                                  return Column(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      // Drag handle

                                      Container(
                                        height: 5,
                                        width: 50,
                                        margin: EdgeInsets.only(top: 10, bottom: 0),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[400],
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                      Padding(
                                        padding:  EdgeInsets.symmetric(vertical:Responsive.padding(context, DeviceType.isMobile(context)?2:1)),
                                        child: Text('Parcelle (s) cadastrale (s)', style: FontHelper.bodyStyle(color: Colors.black),),
                                      ),
                                      // Tab bar with fixed height
                                      TabBar(
                                        dividerColor: ColorHelper.containerBorder,
                                        labelColor: ColorHelper.buttonBrown,
                                        indicatorColor: ColorHelper.buttonBrown,
                                        unselectedLabelColor: Colors.grey,
                                        labelStyle: FontHelper.smallStyle(color: ColorHelper.buttonBrown,fontWeight: FontWeight.bold),
                                        unselectedLabelStyle: FontHelper.smallStyle(color: ColorHelper.buttonBrown,fontWeight: FontWeight.bold),

                                        tabs: [
                                          Tab(text:'Toutes (${(context.read<SurveyCubit>().state.reportData?['cp_assigned']??0).toString()})'),
                                          Tab(text:'Visitées (${(context.read<SurveyCubit>().state.reportData?['cp_visited']??0).toString()})'),
                                          Tab(text:'À visiter (${((context.read<SurveyCubit>().state.reportData?['cp_assigned']??0)-(context.read<SurveyCubit>().state.reportData?['cp_visited']??0)).toString()})'),
                                        ],
                                      ),
                                      // Tab Views with Expanded
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: TabBarView(
                                            physics: const ClampingScrollPhysics(), // Explicitly set physics to ensure swipe works
                                            children: [
                                              NewScreen(
                                                scrollController: scrollController,
                                              ),
                                              NewScreen(
                                                scrollController: scrollController,
                                              ),
                                              NewScreen(
                                                scrollController: scrollController,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),



                                    ],
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  /// Floating button positioned at the bottom right
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                       SizedBox(height: Responsive.boxH(context, 2)), // Spacing from top
                      Center(
                        child: SizedBox(
                          height: Responsive.boxH(context, DeviceType.isMobile(context)?8:9),
                          width: Responsive.boxW(context, 90),
                          child: Card(
                            color: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(context, 5), vertical:  Responsive.padding(context, DeviceType.isMobile(context)?2:1)),
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Left side (Enquêtes réalisées)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        children:  [
                                          Image.asset('assets/icon/Vector.png',height: Responsive.boxH(context, 3),width:Responsive.boxW(context, 3)),
                                          SizedBox(width: Responsive.boxW(context, 1)),

                                          Text(
                                            "Enquêtes réalisées",
                                            style:  FontHelper.smallStyle(color: Color(0xff625B71),fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),

                                      Padding(
                                        padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
                                        child: Text(
                                          (context.read<SurveyCubit>().state.conductedCadastralsCount??0).toString(),
                                          style:FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Arrow icon
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Padding(
                                        padding:  EdgeInsets.only(top:Responsive.padding(context, 5),bottom: DeviceType.isTablet(context)?12:0),
                                        child: Icon(Icons.arrow_forward, size: Responsive.boxH(context, 2), color: Colors.orange),
                                      ),
                                    ],
                                  ),
                                  // Right side (Parcelles visitées)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        children:  [
                                          Image.asset('assets/icon/Vector_flag.png',height: Responsive.boxH(context, 3),width:Responsive.boxW(context, 3)),
                                          SizedBox(width: Responsive.boxW(context, 1)),
                                          Text(
                                            "Parcelles visitées",
                                            style:  FontHelper.smallStyle(color: Color(0xff625B71),fontWeight:FontWeight.bold),
                                          ),
                                        ],
                                      ),

                                      Padding(
                                        padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),

                                        child: Text(
                                            (context.read<SurveyCubit>().state.cadastralsVisitedCount??0).toString(),
                                          style:FontHelper.smallStyle(color: Colors.black,fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Grid icon
                                   Padding(
                                     padding:  EdgeInsets.only(top:Responsive.padding(context, 5),bottom: DeviceType.isTablet(context)?12:0),
                                     child: Image.asset('assets/icon/grid.png',height: Responsive.boxH(context, 3.3),width:Responsive.boxW(context, 3.3)),
                                   ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),


                    ],
                  )

                ],
              ),
              Visibility(
                  visible: _isLongPressInProgress,
                  child: Container(
                      height: MediaQuery.sizeOf(context).height,
                      width: MediaQuery.sizeOf(context).width,
                      color: Colors.transparent,
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: ColorHelper.buttonBrown),
                        ],
                      ))),
              BlocBuilder<SurveyCubit, SurveyState>(
                builder: (context, state) {
                  if (state.status == MarkerLoading.loading) {
                    return Center(
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        color: Colors.white.withOpacity(0.95),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.map, color: Colors.green, size: 28),
                                  SizedBox(width: 8),
                                  Text(
                                    "Loading map data...",
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: 220,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: state.startupProgress,
                                    minHeight: 6,
                                    backgroundColor: Colors.grey[300],
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "${(state.startupProgress * 100).toStringAsFixed(0)}% complete",
                                style: const TextStyle(fontSize: 14, color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                },
              )


            ],
          ),
            );
      }
    );

  }



  void initMapLoad() async{
    MapHelper().checkLocationPermission().then((_) async {

      LatLng? currentPosition = await MapHelper().getCurrentLocation();
      print(currentPosition);
      if (currentPosition != null) {
        if(!mounted) return;

        setState(() {
          currentLocation =
              LatLng(currentPosition.latitude, currentPosition.longitude);
          _mapController.move(currentLocation!, 17);
          // currentLocation =
          //     const LatLng(5.295562, -3.976833);
          _mapController.move(currentLocation!, 19);
        });
      } else {
        // Handle case where location cannot be obtained (e.g., permission denied)
        debugPrint('Error: Could not get current location');
      }
      positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          // Highest accuracy setting
          distanceFilter:
              1, // Minimum distance (in meters) to trigger location update
        ),
      );
      positionStream?.listen((Position position) {
        // Update current location here

        print("New Position: ${position.latitude}, ${position.longitude}"); // Debugging
      });
      getCtx()!.read<SurveyCubit>().changeCurrentLocation(positionStream!);
    });
  }

  Future<void> getDataFromServer() async {


    var vm = getCtx()!.read<SurveyCubit>();
    var filterParams = {
      'fields': jsonEncode(['*']),
      'filters': jsonEncode([]),
      'limit_start': '0',
      'limit_page_length':'*',
      'order_by': 'creation desc',
      // Add the filters to query parameters
    };
    await getCtx()!.read<SurveyCubit>().getCadastralSurveyData(params: filterParams,isMap: true);



    vm.showAllCount(getCtx()?.read<AuthCubit>().state.userData?.data?.name=='Administrator'?getCtx()?.read<AuthCubit>().state.userData?.data?.name:getCtx()?.read<AuthCubit>().state.userData?.data?.email);
    await getCtx()!.read<SurveyCubit>().showReportMenu(getCtx()?.read<AuthCubit>().state.userData?.data?.email,"",DateFormat('yyyy-MM-dd').format(DateTime.now()));

    vm.state.currentFilter = [];
    // await vm.getEnterpriseMapData();
    // if (!mounted) return;
    vm.showMarkersLoading(MarkerLoading.loading);
    _polygonManager?.buildParcelRTree(vm.state.mapCadastralParcel?.data ?? []);
    await vm.getEnterpriseMapData();
    await initializeMarkers(onProgress: (processed, total) {
      final progress = total == 0 ? 0.0 : processed / total;
      vm.updateMarkerProgress(progress); // NEW: Update BLoC state
    });

    vm.showMarkersLoading(MarkerLoading.done);
    // setState(() {
    //   mapMarkersData(context);
    //   // showAssignedParcels();
    // });
  }
  // late RTree<SpatialParcel> parcelRTree;

  // Future<void> loadAssignedParcels(List<Polygon> polygons) async {
  //   var vm = getCtx()!.read<SurveyCubit>();
  //
  //   print("🚀 loadAssignedParcels started...");
  //
  //   // Ensure grid is built
  //
  //     await buildPolygonGrid(polygons);
  //
  //
  //   // Collect valid parcel points
  //   final assignedPoints = <LatLng>[];
  //   for (final element in vm.state.mapCadastralParcel?.data ?? []) {
  //     final lat = double.tryParse(element.latitude ?? "") ?? 0.0;
  //     final lon = double.tryParse(element.longitude ?? "") ?? 0.0;
  //
  //     if (lat != 0.0 && lon != 0.0) {
  //       assignedPoints.add(LatLng(lat, lon));
  //     }
  //   }
  //
  //   if (assignedPoints.isEmpty) {
  //     print("⚠️ No valid assigned parcel coordinates found.");
  //     return;
  //   }
  //
  //   const batchSize = 1000;
  //   final assignedPolygons = <Polygon>{}; // Use a set for fast de-dupe
  //
  //   for (var i = 0; i < assignedPoints.length; i += batchSize) {
  //     final end = min(i + batchSize, assignedPoints.length);
  //
  //     for (var j = i; j < end; j++) {
  //       final point = assignedPoints[j];
  //       final gridX = (point.longitude / 0.1).floor();
  //       final gridY = (point.latitude / 0.1).floor();
  //       final gridKey = '$gridX,$gridY';
  //
  //       // Check grid cell
  //       if (polygonGrid.containsKey(gridKey)) {
  //         for (final polygon in polygonGrid[gridKey]!) {
  //           if (isPointInPolygon(point, polygon.points)) {
  //             assignedPolygons.add(polygon);
  //             // break;
  //           }
  //         }
  //       }
  //
  //     }
  //
  //     await Future.delayed(Duration(milliseconds: 5));
  //   }
  //   print("✅ loadAssignedParcels completed. Total: ${assignedPolygons.length}");
  //
  //   vm.updateAssignedPolygons(assignedPolygons);
  //   print("${vm.state.polygonsWithAssignedParcels?.length}=====vm.state.polygonsWithAssignedParcels");
  //
  //
  // }


  void mapMarkersData(BuildContext context) {
    print("mapMarkersData is in progress 1 ..................");
    var vm = getCtx()!.read<SurveyCubit>();

    Random random = Random();
    Map<String, int> cadastralParentCount = {}; // Tracks occurrences of each cadastralParent

    vm.state.mapEnterpriseData?.message?.forEach((element) async {
      var status = getSurveyStatus((element.status ?? ""));

      if (element.cadastralParentDetails != null &&
          element.cadastralParentDetails!.isNotEmpty) {

        // Get base latitude & longitude from cadastralParentDetails
        double baseLat = double.tryParse(element.cadastralParentDetails![0].latitude ?? "0.0") ?? 0.0;
        double baseLon = double.tryParse(element.cadastralParentDetails![0].longitude ?? "0.0") ?? 0.0;


        String parentKey = element.cadastralParent ?? '';

        // Track how many times this cadastralParent appears
        cadastralParentCount[parentKey] = (cadastralParentCount[parentKey] ?? 0) + 1;

        // Apply offset only if there are duplicates
        double latOffset = 0.0;
        double lonOffset = 0.0;

        if (cadastralParentCount[parentKey]! > 1) {
          latOffset = (random.nextDouble() - 1) * 0.000090; // ±5 meters in latitude
          lonOffset = (random.nextDouble() - 1) * 0.000090; // ±5 meters in longitude
        }

        LatLng markerPosition = LatLng(baseLat + latOffset, baseLon + lonOffset);

        // Create a bounding box for the marker
        final bounds = Rectangle<num>(
            markerPosition.longitude - 0.0001,  // Slightly adjust bounds for better indexing
            markerPosition.latitude - 0.0001,   // Slightly adjust bounds for better indexing
            0.0002, // Width of the bounding box
            0.0002  // Height of the bounding box
        );

        Marker marker = Marker(
          point: markerPosition,
          child: InkWell(
            onTap: () async {
              showLoader(getCtx()!);
              print(DateTime.now());
              var cadastralName = element.cadastralParent;
              await getCtx()!.read<SurveyCubit>().emptyData();
              await getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!, cadastralName);
              getCtx()!.read<SurveyCubit>().getCurrentLocation();
               getCtx()
                  ?.read<SurveyCubit>()
                  .getIdentificationTemplateData(
                  getCtx()!);
              var queryParameters = {
                'fields': jsonEncode(['*']),
                'filters': jsonEncode([['name','=',element.cadastralParent]]),
                // Add the filters to query parameters
              };
              await getCtx()!.read<SurveyCubit>().getCadastralSurveyData(
                  params: queryParameters,isMap: true);
               getCtx()!.read<SurveyCubit>().getEnterpriseMapData(name:element.cadastralParent);
              await Future.delayed(const Duration(seconds: 2));
              hideLoading(getCtx()!);
              int index = vm.state.enterPriseData?.data?.indexWhere(
                    (item) => item.name == element.name,
              )??-1;

              String? access = getPermission(
                  (getCtx()!
                      .read<AuthCubit>()
                      .state
                      .userData
                      ?.data
                      ?.name) ??
                      "",
                  getCtx()!
                      .read<AuthCubit>()
                      .state
                      .userData
                      ?.data
                      ?.roles ??
                      [],
                  status,vm.state.list?[index]?.formPostData?['detail']['name']);
            if (access == 'write') {
              openScreen(enterpriseDetails,
                  args: LinkedHashMap.from({
                    "enterPriseData": vm.state.list![index],
                    "data": vm.state.mapCadastralParcel?.data?.firstOrNull,
                    "index": index,
                    "status": status
                  }));
            } else if (access == 'read') {
              openScreen(cadastralPage,
              args: LinkedHashMap.from({
                "cadastralData": vm.state.mapCadastralParcel?.data?.firstOrNull,
               "status": element.status,
                "data": vm.state.enterPriseData?.data
                  ?.firstWhere(
              (item) =>
              item.nameOrBusinessName ==
              vm.state.list?[index]
                  .companyName,
              orElse: () => EnterPrise()),
              }));
              } else {
              debugPrint("NO ENTERPRISE DATA FOUND");
              }
              print(DateTime.now());
            },
            child: CustomMarker(color: getSurveyStatusColor(status),isRejected: status==SurveyStatus.supervisorRejected||status==SurveyStatus.saidCheifRejected),
          ),
        );

        // Add the marker to the spatial tree with the bounds and marker
        // spatialTree.add([RTreeDatum<Marker>(bounds, marker)]);

      }
    });
    print("mapMarkersData completed -----------");


  }

  // Add this method to find the tapped polygon
  Polygon? findTappedPolygon(LatLng tapPoint) {
    for (var polygon in currentPolygons??[]) {
      if (isPointInPolygon(tapPoint, polygon.points)) {
        return polygon;
      }
    }
    return null;
  }

  // Create a spatial grid for polygons
  Future<void> buildPolygonGrid(polygons) async {
    // if (isProcessingPolygons ) return;
    // isProcessingPolygons = true;
    print("🔄 buildPolygonGrid started...");

    try {
      const double gridSize = 0.1;
      const int batchSize = 1000;

      for (int i = 0; i < polygons.length; i += batchSize) {
        int end = min(i + batchSize, polygons.length);

        for (int j = i; j < end; j++) {
          final polygon = polygons[j];

          // Only tag relevant polygons
          if ((polygon.label ?? "").contains('-') && polygon.points.isNotEmpty) {
            final addedGrids = <String>{};

            for (final point in polygon.points) {
              final gridKey = _getGridKey(point.latitude, point.longitude, gridSize);

              // Prevent duplicate adds to the same grid
              if (addedGrids.add(gridKey)) {
                polygonGrid.putIfAbsent(gridKey, () => []).add(polygon);
              }
            }
          }
        }

        // Allow UI & event loop to breathe
        await Future.delayed(Duration(milliseconds: 5));
      }

      print("✅ buildPolygonGrid completed. Total grid cells: ${polygonGrid.length}");
    } catch (e, stack) {
      print("❌ Error in buildPolygonGrid: $e");
      print(stack);
    }
  }

  String _getGridKey(double lat, double lon, double gridSize) {
    final gridX = (lon / gridSize).floor();
    final gridY = (lat / gridSize).floor();
    return '$gridX,$gridY';
  }


}



