import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:math' as math;
import 'dart:ui';

import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/db_helper.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/enterprise_identification_data_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/view/map_bottom_sheet.dart';
import 'package:REPAE/view/map_route_planner_sheet.dart';
import 'package:REPAE/view/new_screen.dart';
import 'package:REPAE/view/path_distance_time.dart';
import 'package:REPAE/widgets/cluster_marker.dart';
import 'package:REPAE/widgets/map_style_widget.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:flutter_map_compass/flutter_map_compass.dart';
import 'package:flutter_map_tile_caching/flutter_map_tile_caching.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/map_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:rxdart/rxdart.dart';
import '../generated/assets.dart';
import '../helper/map_layer_constants.dart';
import '../model/enterprise_data_model.dart';
import '../model/marker_model.dart';
import '../service/markers_manager.dart';
import '../service/polygon_manager.dart';
import '../widgets/follow_location_map.dart';
import '../widgets/logo_wave_loader.dart';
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


class MyMapState extends State<MyMap> with TickerProviderStateMixin {
  late final _mapController = MapController();
  var zoom;
  LatLng? currentLocation = const LatLng(0, 0);
  bool isMapLoaded = false;
  late LatLngBounds updatedPosition;
  int selectedIndex = 5;
  var layerData = [];
  Polygon? selectedPolygon; // Track the currently selected polygon
  List<Polygon>? currentPolygons = [];


  // late StreamSubscription<Position> positionStream;
  List<Marker> finalMarkers = [];
  List<Marker> errorMarkers=[];
  Stream<Position>? positionStream;
  String? cacheDirectory;
  bool _isLongPressInProgress = false;
  double startupProgress = 0;

  // ✅ Use BehaviorSubject for reactive state management
  final _mapEvents = BehaviorSubject<MapEvent>();
  bool hasInternet = false;
  DraggableScrollableController _controller = DraggableScrollableController();
  DraggableScrollableController routeController = DraggableScrollableController();
  ScrollController innerScrollController=ScrollController();
  bool? isRouteBottomSheetVisible=false;
  Map<String, List<Polygon>> polygonGrid = {}; // Spatial grid for polygons
  bool isProcessingPolygons = false;
  bool isAssignedParcelsLoaded = false; // Track if assigned parcels are loaded
  PolygonManager? _polygonManager;
  bool _isManagerReady = false;
  Timer? _debounce;
  Timer? _gpsUpdateTimer; // Timer for custom GPS updates
  double _lastZoom = 6.0; // Track the last zoom level
  bool _isZooming = false; // Track if we're currently zooming
  Position? myLocation;
  LatLng? _destination;
  List<LatLng> _routePoints = [];
  String? destinationDuration;
  String? destinationDistance;
  bool routeAlreadyUpdated=false;
  late MapCameraAnimator _cameraAnimator;
  MapStyleType _currentMapStyle = MapStyleType.defaultMap;
  MapStyleType? _previousMapStyle;
  bool _isTransitioning = false;
  
  // Smooth marker animation variables
  LatLng? _previousLocation;
  LatLng? _currentAnimatedLocation;
  Timer? _animationTimer;
  double _animationProgress = 0.0;
  static const Duration _animationDuration = Duration(milliseconds: 100); // Reduced to 100ms for more responsive movement

  // Polygon opacity control
  final ValueNotifier<double> _polygonOpacity = ValueNotifier<double>(0.9);
  bool _showOpacitySlider = false;

  // Split parcel polygons - map of parcel name to split polygons for persistence
  Map<String, List<Polygon>> _allSplitParcelPolygons = {};
  List<Polygon> _currentSplitPolygons = [];

  Widget _buildBaseTileLayer() {
    final layer = MapLayer.tileLayers[_currentMapStyle]!;
    return TileLayer(
      urlTemplate: layer['url'],
      userAgentPackageName: 'com.example.REPAE',
      // tileProvider: CachedTileProvider(
      //   store: HiveCacheStore(cacheDirectory),
      // ),
      tileProvider: FMTCStore('mapStore').getTileProvider(),

      keepBuffer: 5,
      tileDisplay: TileDisplay.fadeIn(duration: const Duration(milliseconds: 200)),
    );
  }


  @override
  void initState() {
    super.initState();
    getSectionLayers();
    // showUnsavedErrorMarkers();
    getDataFromServer();
    getCacheDirectory();
    initMapLoad();
    _listenToMapEvents();
    showRegionscount();
    getCtx()!.read<AuthCubit>().getUserRole(
      getCtx()!.read<AuthCubit>().state.userData?.data?.email ?? '',
    );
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

    // Load all saved split polygons from local storage
    _loadAllSavedSplitPolygons();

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
    _cameraAnimator = MapCameraAnimator(
      mapController: _mapController,
      vsync: this,
    );

  }
  Future<void>_handleErrorMarkerTap(marker) async{
    showLoader(getCtx()!);
    print(DateTime.now());
    var vm = getCtx()!.read<SurveyCubit>();

    var cadastralName = marker['cadastral_parent']; // You'll need to add this to MapMarkerModel

    await getCtx()!.read<SurveyCubit>().emptyData();
    await getCtx()!.read<SurveyCubit>().getTemplatesForEnterprise();
    getCtx()!.read<SurveyCubit>().getCurrentLocation();
    getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!);

    await getCtx()!.read<SurveyCubit>().getMarkerCadastralDetails(cadastralName);

    // getCtx()!.read<SurveyCubit>().getEnterpriseMapData(name: cadastralName);

    await Future.delayed(const Duration(seconds: 2));
    hideLoading(getCtx()!);
    //
    // find index in the state list
    // int index = vm.state.list?.indexWhere((item) {
    //   final detail = item.formPostData?['detail'] as Map<String, dynamic>?;
    //   return detail?['cadastral_parent'] == cadastralName;
    // }) ?? -1;

    // if (index == -1) {
    //   return; // no match found
    // }

// get the enterprise data at that index
    final enterpriseData = EnterPriseData(
      companyName: marker['name_or_business_name'],
      formPostData: {"doctype": "Enterprise", "detail": marker},
       identifyFormPostData: {
    "doctype": "Enterprise Identification",
    "detail": {}
    },
    );
    vm.state.list=[];
    vm.state.list?.add(enterpriseData);

// then open the screen
    openScreen(
        enterpriseDetails,
        args: LinkedHashMap.from({
        "enterPriseData": enterpriseData,
        "data": vm.state.markerCadastralDetails,
        "index": 0,
        "status": SurveyStatus.pendingVerification,
        }));
    // } else if (access == 'read') {
    //   openScreen(cadastralPage,
    //       args: LinkedHashMap.from({
    //         "cadastralData": vm.state.markerCadastralDetails,
    //         "status": marker.status,
    //         "data": vm.state.enterPriseData?.data?.firstWhere(
    //               (item) => item.nameOrBusinessName == vm.state.list?[index].companyName,
    //           orElse: () => EnterPrise(),
    //         ),
    //         "polygons": currentPolygons
    //       }));
    // } else {
    //   debugPrint("NO ENTERPRISE DATA FOUND");
    // }


  }

  Future<void> showUnsavedErrorMarkers() async {
    final enterprise = await DbHelper().getAllUnsavedEnterprises();


    // Flatten the Map into a single List of "detail"
    final List<Map<String, dynamic>> details = [];
    enterprise.forEach((_, entries) {
      for (final entry in entries) {
        final detail = Map<String, dynamic>.from(entry['detail']);
        details.add(detail);
      }
    });
    // Convert to models
    final markerModels = details.map((detail) {
      return detail;
    }).toList();

    // Step 2: Convert to Marker widgets
    final markers = markerModels.map((marker) {
      final position = LatLng(
        double.parse(marker["latitude"]),
        double.parse(marker["longitude"]),
      );

      return Marker(
        point: position,
        child: InkWell(
          onTap: () async {
            await _handleErrorMarkerTap(marker);
          },
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Center(
              child: Icon(
                Icons.close,
                color: Colors.white,
                size: 24,
              ),
            ),
          )


        ),
      );
    }).toList();

    // Step 3: Update state
    setState(() {
      errorMarkers = markers;
    });
  }

  getSectionLayers() async {
    var data= [
      "https://geoserver.groupstrategy7.com/geoserver/aboisso_31_07_25/wms?service=WMS&version=1.1.0&request=GetMap&layers=aboisso_31_07_25%3Aaboisso_31_07_25_mobile_sections&bbox=-3.234541758932181%2C5.440428854646875%2C-3.1763260936140765%2C5.492220636324138&width=768&height=683&srs=EPSG%3A4326&styles=&format=geojson",
      "http://geoserver.groupstrategy7.com/geoserver/dabou_07_07_25/wms?service=WMS&version=1.1.0&request=GetMap&layers=dabou_07_07_25%3Adabou_07_07_25_mobile_sections&bbox=-4.404918829933076%2C5.307492822223735%2C-4.34685235236303%2C5.343196803390676&width=768&height=472&srs=EPSG%3A4326&styles=&format=geojson",
      "https://geoserver.groupstrategy7.com/geoserver/korhogo_07_07_25/wms?service=WMS&version=1.1.0&request=GetMap&layers=korhogo_07_07_25%3Akorhogo_07_07_25_mobile_sections&bbox=-5.726025922469238%2C9.378387323120359%2C-5.537406305129311%2C9.545130216643564&width=768&height=678&srs=EPSG%3A4326&styles=&format=geojson",
      "https://geoserver.groupstrategy7.com/geoserver/marcory_07_07_25/wms?service=WMS&version=1.1.0&request=GetMap&layers=marcory_07_07_25%3Amarcory_07_07_25_mobile_sections&bbox=-3.998893050288066%2C5.269779511350837%2C-3.952643378102213%2C5.319460655688514&width=714&height=768&srs=EPSG%3A4326&styles=&format=geojson"
    ];
    if(getCtx()!.read<SurveyCubit>().state.connectionStatus==ConnectivityStatus.online && getCtx()!.read<SurveyCubit>().state.sectionLayerPolygons.isEmpty) {
      try{
      for(var url in data){
        var parsedUrl=Uri.parse(url);
        var response = await http.get(parsedUrl);
        if (response.statusCode == 200) {
          var geoJsonData=json.decode(response.body);
          final features = geoJsonData['features'];

          for (var feature in features) {
            final geometry = feature['geometry'];
            final type = geometry['type'];
            final coordinates = geometry['coordinates'];
            final numParcel=feature['properties']['SECTIONS']??feature['properties']['SECTION'];

            if ( type == 'Polygon') {
              // Convert Polyline coordinates into LatLng points
              List<LatLng> polygonPoints = coordinates[0]
                  .map<LatLng>((coord) => LatLng(double.parse(coord[1].toString()), double.parse(coord[0].toString()))) // LatLng(lat, lng)
                  .toList();

              print(polygonPoints);


              getCtx()!.read<SurveyCubit>().state.sectionLayerPolygons.add(
                Polygon(
                  points: polygonPoints,
                  label: numParcel,
                  color: Colors.purpleAccent.withValues(alpha: 0.3),
                  borderColor: Colors.black,
                  borderStrokeWidth: 2,
                ),
              );
            }
          }
          print("✅ Success: $url");
          print(  getCtx()!.read<SurveyCubit>().state.sectionLayerPolygons.length);
        } else {
          print("❌ Failed (${response.statusCode}): $url");
        }

      }

    }
    catch(e){
      print(e);
        }
    }
  }

  showRegionscount() async {
    getCtx()!.read<SurveyCubit>().getMunicipalitiesRegion();
    var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator' ? getCtx()?.read<AuthCubit>().state.userData?.data?.name : getCtx()?.read<AuthCubit>().state.userData?.data?.email;

    getCtx()!.read<SurveyCubit>().getRegionCount(user);
  }

  void _updateVisibleBounds() async {
    if (!_isManagerReady || _polygonManager == null || _isZooming) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Give it one more microtask turn to stabilize the camera
      Future.delayed(Duration(milliseconds: 20), () async {
        final bounds = _mapController.camera.visibleBounds;
        final currentZoom = _mapController.camera.zoom;
        print(currentZoom);
        // Optional zoom adjustment to prefetch more detail
        double adjustedZoom = currentZoom < 18 ? currentZoom + 2 : 20;

        _polygonManager?.updateVisibleRegion(bounds, adjustedZoom);

        // 3. Load markers from Hive based on current tile
        await loadMarkersForMapView(
          bounds: bounds,
          zoomLevel: currentZoom,
        );
        showUnsavedErrorMarkers();
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _animationTimer?.cancel();
    _gpsUpdateTimer?.cancel(); // Cancel GPS update timer
    _polygonManager?.dispose();
    _mapEvents.close(); //  Dispose stream to preven// t memory leaks✅
    innerScrollController.dispose();
    _polygonOpacity.dispose(); // Dispose ValueNotifier

    super.dispose();
  }

  /// Load all saved split polygons from local storage
  Future<void> _loadAllSavedSplitPolygons() async {
    try {
      List<String> parcelNames = await DbHelper().getAllSplitPolygonParcelNames();

      for (String parcelName in parcelNames) {
        List<Polygon> savedPolygons = await getCtx()!.read<SurveyCubit>().getSplitPolygons(parcelName);
        if (savedPolygons.isNotEmpty) {
          _allSplitParcelPolygons[parcelName] = savedPolygons;
        }
      }

      // Build combined list of all split polygons for display
      _updateCurrentSplitPolygons();

      if (mounted) {
        setState(() {});
      }

      debugPrint("Loaded split polygons for ${_allSplitParcelPolygons.length} parcels");
    } catch (e) {
      debugPrint("Error loading all split polygons: $e");
    }
  }

  /// Update the current split polygons list from all saved splits
  void _updateCurrentSplitPolygons() {
    _currentSplitPolygons = [];
    for (var polygons in _allSplitParcelPolygons.values) {
      _currentSplitPolygons.addAll(polygons);
    }
  }

  /// Load saved split polygons for a parcel from local storage
  Future<void> _loadSplitPolygonsForParcel(String? parcelName) async {
    if (parcelName == null || parcelName.isEmpty) return;

    try {
      // Check if already loaded in memory
      if (_allSplitParcelPolygons.containsKey(parcelName)) {
        return; // Already loaded
      }

      List<Polygon> savedPolygons = await getCtx()!.read<SurveyCubit>().getSplitPolygons(parcelName);

      if (savedPolygons.isNotEmpty && mounted) {
        setState(() {
          _allSplitParcelPolygons[parcelName] = savedPolygons;
          _updateCurrentSplitPolygons();
        });
      }
    } catch (e) {
      debugPrint("Error loading split polygons: $e");
    }
  }

  void _listenToMapEvents() {
    _mapEvents
        .debounceTime(const Duration(milliseconds: 500)) // ✅ Debounce rapid updates
        .distinct((prev, next) => prev.camera.zoom == next.camera.zoom) // ✅ Avoid redundant updates
        .listen((event) {});
  }

  /// Smoothly animate marker from previous position to new position
  void _animateMarkerToNewPosition(LatLng newPosition) {
    if (_previousLocation == null) {
      _previousLocation = newPosition;
      _currentAnimatedLocation = newPosition;
      return;
    }

    // Calculate distance between previous and new position
    final distance = Geolocator.distanceBetween(
      _previousLocation!.latitude,
      _previousLocation!.longitude,
      newPosition.latitude,
      newPosition.longitude
    );

    // Skip animation for very small movements (less than 0.1 meter) and update immediately
    if (distance < 0.1) {
      _currentAnimatedLocation = newPosition;
      _previousLocation = newPosition;
      setState(() {});
      return;
    }

    // Cancel any existing animation
    _animationTimer?.cancel();

    final startPosition = _currentAnimatedLocation ?? _previousLocation!;
    _animationProgress = 0.0;

    // Use faster animation for better responsiveness
    _animationTimer = Timer.periodic(const Duration(milliseconds: 8), (timer) {
      _animationProgress += 8 / _animationDuration.inMilliseconds;

      if (_animationProgress >= 1.0) {
        _animationProgress = 1.0;
        timer.cancel();
      }

      // Use linear interpolation for smoother, more responsive movement
      _currentAnimatedLocation = LatLng(
        startPosition.latitude + (newPosition.latitude - startPosition.latitude) * _animationProgress,
        startPosition.longitude + (newPosition.longitude - startPosition.longitude) * _animationProgress,
      );

      setState(() {});
    });

    _previousLocation = newPosition;
  }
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

    await getCtx()!.read<SurveyCubit>().getMarkerCadastralDetails(cadastralName);

    getCtx()!.read<SurveyCubit>().getEnterpriseMapData(name: cadastralName);

    await Future.delayed(const Duration(seconds: 2));
    hideLoading(getCtx()!);

    int index = vm.state.enterPriseData?.data?.indexWhere(
          (item) => item.name == marker.name,
    ) ??
        -1;

    if (index == -1) {
      return;
    }

    String? access = getPermission((getCtx()!.read<AuthCubit>().state.userData?.data?.name) ?? "", getCtx()!.read<AuthCubit>().state.userData?.data?.roles ?? [], status, vm.state.list?[index]?.formPostData?['detail']['name']);

    if (access == 'write') {
      openScreen(enterpriseDetails, args: LinkedHashMap.from({"enterPriseData": vm.state.list![index], "data": vm.state.markerCadastralDetails, "index": index, "status": status}));
    } else if (access == 'read') {
      openScreen(cadastralPage,
          args: LinkedHashMap.from({
            "cadastralData": vm.state.markerCadastralDetails,
            "status": marker.status,
            "data": vm.state.enterPriseData?.data?.firstWhere(
                  (item) => item.nameOrBusinessName == vm.state.list?[index].companyName,
              orElse: () => EnterPrise(),
            ),
            "polygons": currentPolygons
          }));
    } else {
      debugPrint("NO ENTERPRISE DATA FOUND");
    }

    print(DateTime.now());
  }

  /// Handle marker tap with your original logic
  Future<void> _handleIdentificationMarkerTap(MapMarkerModel marker) async {
    showLoader(getCtx()!);
    print(DateTime.now());
    var vm = getCtx()!.read<SurveyCubit>();
    var status = getSurveyStatus(marker.status);

    var cadastralName = marker.cadastralParent; // You'll need to add this to MapMarkerModel

    await getCtx()!.read<SurveyCubit>().emptyData();
    await getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!, cadastralName);
    getCtx()!.read<SurveyCubit>().getCurrentLocation();
    getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!);

    await getCtx()!.read<SurveyCubit>().getMarkerCadastralDetails(cadastralName);

    getCtx()!.read<SurveyCubit>().getEnterpriseIdentificationMapData(name: cadastralName);

    await Future.delayed(const Duration(seconds: 2));
    hideLoading(getCtx()!);

    int index = vm.state.list?.indexWhere(
          (item) => item.identifyFormPostData['detail']['name'] == marker.name,
        ) ??
        -1;

    if (index == -1) {
      return;
    }

    String? access = getPermission((getCtx()!.read<AuthCubit>().state.userData?.data?.name) ?? "", getCtx()!.read<AuthCubit>().state.userData?.data?.roles ?? [], status, vm.state.list?[index]?.identifyFormPostData?['detail']['name']);

    // if (access == 'write') {
      // openScreen(enterpriseDetails, args: LinkedHashMap.from({"enterPriseData": vm.state.list![index], "data": vm.state.markerCadastralDetails, "index": index, "status": status}));
    // } else if (access == 'read') {
      openScreen(verifiedEnterprise,
          args: LinkedHashMap.from({
            "cadastralData": vm.state.markerCadastralDetails,
            // "status": marker.status,
            "data": vm.state.identificationEnterPriseData?.data?.firstWhere(
              (item) => item.nameOrTradeName == vm.state.list?[index].companyName,
              orElse: () => IdentificationEnterPrise(),
            ),
            "polygons": currentPolygons
          }));
    // } else {
    //   debugPrint("NO ENTERPRISE DATA FOUND");
    // }

    print(DateTime.now());
  }

  List<MapMarkerModel> reduceMarkersRandomly(List<MapMarkerModel> markers, int zoom) {
    if (zoom >=19) return markers;

    final random = Random();
    final reductionFactor = 0.1 ; // Show 40% at zoom 17, 20% at zoom 18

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
      cadastralParentCount[marker.cadastralParent ?? ""] = (cadastralParentCount[marker.cadastralParent] ?? 0) + 1;

      double latOffset = 0.0;
      double lonOffset = 0.0;

      double baseOffset = 0.00005; // 5m
      int count = cadastralParentCount[marker.cadastralParent] ?? 1;

      if (zoomLevel > 20) {
        double scaleFactor = 1.0;

        if (count > 15 && count <= 50) {
          scaleFactor = 2.0; // ~10m
        } else if (count > 50 && count <= 100) {
          scaleFactor = 4.0; // ~20m
        } else if (count > 100) {
          scaleFactor = 8.0; // ~40m
        }

        latOffset = (random.nextDouble() - 0.5) * 2 * baseOffset * scaleFactor;
        lonOffset = (random.nextDouble() - 0.5) * 2 * baseOffset * scaleFactor;
      }

      var status = getSurveyStatus((marker.status ?? ""));
      final position = LatLng(marker.latitude + latOffset, marker.longitude + lonOffset);
      if(marker.name.contains("IDN")){
        final markerWidget = Marker(
          point: position,
          child: InkWell(
            onTap: () async {
              await _handleIdentificationMarkerTap(marker);
            },
            child: CustomMarker(markerNumber:cadastralParentCount[marker.cadastralParent],color:Colors.grey,showEye: true),
          ),
        );
        finalMarkers.add(markerWidget);
      }else{
        final markerWidget = Marker(
          point: position,
          child: InkWell(
            onTap: () async {
              await _handleMarkerTap(marker);
            },
            child: CustomMarker(markerNumber:cadastralParentCount[marker.cadastralParent],color: getSurveyStatusColor(status), isRejected: status == SurveyStatus.supervisorRejected || status == SurveyStatus.saidCheifRejected),
          ),

        );
        finalMarkers.add(markerWidget);
      }


    }

    setState(() {
      // finalMarkers updated above
      finalMarkers;
    });

    print('Loaded ${finalMarkers.length} markers for map view');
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

  bool isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int j = 0; j < polygon.length - 1; j++) {
      LatLng a = polygon[j];
      LatLng b = polygon[j + 1];

      if ((a.latitude > point.latitude) != (b.latitude > point.latitude)) {
        double atLng = (b.longitude - a.longitude) * (point.latitude - a.latitude) / (b.latitude - a.latitude) + a.longitude;
        if (point.longitude < atLng) {
          intersectCount++;
        }
      }
    }
    return (intersectCount % 2) == 1;
  }

  void _swipeHideBottomSheet(controller) {
    if (controller.isAttached) {
      controller.animateTo(
        0.16, // Collapse to initial position
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _showBottomSheet(controller) {
    if (controller.isAttached) {
      controller.animateTo(
        0.8, // Expand to max height
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _handleTabChange(int index) {
    switch (index) {
      case 0:
        context.read<SurveyCubit>().state.isVisited = null;
        break;
      case 1:
        context.read<SurveyCubit>().state.isVisited = true;
        break;
      case 2:
        context.read<SurveyCubit>().state.isVisited = false;
        break;
    }
  }

  bool isUserOnRoute(LatLng current, List<LatLng> route, {double threshold = 20}) {
    for (int i = 0; i < route.length - 1; i++) {
      final start = route[i];
      final end = route[i + 1];

      // Check distance from current location to the route segment
      double distance = _distanceToSegment(current, start, end);
      if (distance <= threshold) return true;
    }
    return false;
  }

  double _distanceToSegment(LatLng p, LatLng v, LatLng w) {
    double l2 = _distanceSquared(v, w);
    if (l2 == 0) return Geolocator.distanceBetween(p.latitude, p.longitude, v.latitude, v.longitude);
    double t = ((p.latitude - v.latitude) * (w.latitude - v.latitude) +
        (p.longitude - v.longitude) * (w.longitude - v.longitude)) / l2;
    t = max(0, min(1, t));
    double latProj = v.latitude + t * (w.latitude - v.latitude);
    double lonProj = v.longitude + t * (w.longitude - v.longitude);
    return Geolocator.distanceBetween(p.latitude, p.longitude, latProj, lonProj);
  }

  double _distanceSquared(LatLng v, LatLng w) {
    double dLat = v.latitude - w.latitude;
    double dLon = v.longitude - w.longitude;
    return dLat * dLat + dLon * dLon;
  }



  Future<void> getRoute(Position start, LatLng end,String profile,isUpdateCamera) async {

    await getCtx()!.read<SurveyCubit>().getRouteForMap(profile, start, end);
    final coords = getCtx()!.read<SurveyCubit>().state.routesResponses?.features[0].geometry.coordinates;
    final summary = getCtx()!.read<SurveyCubit>().state.routesResponses?.features[0].properties.summary;

    if(coords == null)return;
    setState(() {
      _routePoints = coords.map<LatLng>((c) => LatLng(c[1], c[0])).toList();
      final durationSeconds = summary?.duration.round() ?? 0;

      if (durationSeconds >= 3600) {
        final hours = durationSeconds ~/ 3600;
        final minutes = (durationSeconds % 3600) ~/ 60;
        destinationDuration = "${hours}h ${minutes}min";
      } else {
        final minutes = durationSeconds ~/ 60;
        destinationDuration = "${minutes}min";
      }

      final distanceMeters = summary?.distance ?? 0.0;

      if (distanceMeters >= 1000) {
        destinationDistance = "${(distanceMeters / 1000).toStringAsFixed(1)} km";
      } else {
        destinationDistance = "${distanceMeters.round()} m";
      }
      if(isUpdateCamera){
        final coordinates = _routePoints; // List<LatLng>
        final cameraFit = CameraFit.coordinates(
          coordinates: coordinates,
          padding: EdgeInsets.all(100),  // Optional: for spacing around the route
          maxZoom: 17,                  // Optional: prevent zooming in too much
        );

        _mapController.fitCamera(cameraFit);

      }

    });
  }




  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, state) {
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
                      final Position? position = snapshot.hasData ? snapshot.data : null;
                      // currentLocation=(LatLng((position?.latitude??0.0),(position?.longitude??0.0)));

                      bool onPath = isUserOnRoute(LatLng((position?.latitude??0.0), (position?.longitude??0.0)), _routePoints, threshold: 25); // 25 meters tolerance
                      if (!onPath) {
                        // Trigger route recalculation only once when off path
                        if (!routeAlreadyUpdated) {
                          routeAlreadyUpdated = true;
                          if(position!=null) {
                            getRoute(position,_destination??LatLng(0.0, 0.0), state.routesResponses?.metadata?.query.profile??"",false);
                          }
                        }
                      } else {
                        routeAlreadyUpdated = false; // Reset for future detection
                      }

                      return FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          onTap: (tapPosition, latlng)  async {
                            if(state.connectionStatus==ConnectivityStatus.offline){
                              Polygon? tappedPolygon = findTappedPolygon(latlng);
                              final minLat = tappedPolygon?.points.map((p) => p.latitude).reduce(math.min);
                              final maxLat = tappedPolygon?.points.map((p) => p.latitude).reduce(math.max);
                              final minLng = tappedPolygon?.points.map((p) => p.longitude).reduce(math.min);
                              final maxLng = tappedPolygon?.points.map((p) => p.longitude).reduce(math.max);

                              var bounds= math.Rectangle<num>(
                                minLng??0, // x (left)
                                minLat??0, // y (top)
                                (maxLng??0) - (minLng??0), // width
                                (maxLat??0) - (minLat??0), // height
                              );

                              var cadData=getCtx()!.read<SurveyCubit>().state.spatialTree.search(bounds);
                              final filtered = cadData.where((candidate) {
                                final cadData = candidate.value;
                                final lat = double.tryParse(cadData.latitude ?? "") ?? 0.0;
                                final lon = double.tryParse(cadData.longitude ?? "") ?? 0.0;

                                return isPointInPolygon(LatLng(lat, lon), tappedPolygon?.points??[]);
                              }).toList();
                              print(filtered);
                              await getCtx()!.read<SurveyCubit>().emptyData();
                              getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!, filtered[0].value.name);
                              getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!);
                              await openScreen(addSurvey, args: LinkedHashMap.from({"data": filtered[0].value, "selectedPolygon": selectedPolygon, "polygonManager": _polygonManager}));

                            }


                            if (_isLongPressInProgress) return;
                            // Check if a polygon was tapped
                            Polygon? tappedPolygon = findTappedPolygon(latlng);
                            if (tappedPolygon != null) {
                              setState(() {
                                selectedPolygon = tappedPolygon;
                                isRouteBottomSheetVisible = false;
                                _destination=null;
                                _routePoints=[];
                                // Don't clear split polygons - they persist across selections
                              });

                              // Load saved split polygons for this parcel if any exist
                              _loadSplitPolygonsForParcel(tappedPolygon.label);
                              // Show a toast with the polygon label
                              toast(context, "${tr("cadastral")} : ${tappedPolygon.label}");
                              // You can add additional handling here
                            }
                            else{
                              debugPrint("NO POLYGONS FOUNDS IN THIS LOCATION");
                              return;
                            }
                            setState(() {
                              _isLongPressInProgress = true;
                            });
                            var body = {"long": latlng.longitude.toString(), "lat": latlng.latitude.toString()};
                            var res = await context.read<SurveyCubit>().getTouchCadastralData(body);
                            if (res?.message?.cadastralParcel == null) {
                              setState(() {
                                _isLongPressInProgress = false; // Mark the long press action as in progress
                                isRouteBottomSheetVisible = false;
                              });
                              toast(context, tr("noCadastralParcelFound"));

                              return;
                            }
                            if( getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.firstOrNull==null)
                             {

                               setState(() {
                                 _isLongPressInProgress = false; // Mark the long press action as in progress
                                 isRouteBottomSheetVisible = false;

                               });
                               toast(context, tr("noCadastralParcelFound"));

                             }
                            else{
                              setState(() {
                                _isLongPressInProgress = false; // Mark the long press action as in progress
                                isRouteBottomSheetVisible = true;
                                _destination=latlng;

                                myLocation= position;
                              });
                            }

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

                          interactionOptions: const InteractionOptions(rotationThreshold: 100),

                          initialCenter: LatLng(position?.latitude ?? currentLocation!.latitude, position?.longitude ?? currentLocation!.longitude),

                          initialZoom: 9,
                          keepAlive: true,
                          minZoom: 1,
                          maxZoom: 21,


                          onLongPress: (getCtx()!.read<AuthCubit>().state.userData?.data?.name == 'Administrator' || ((getCtx()!.read<AuthCubit>().state.userData?.data?.roles??[]).any((r)=> r.role == "Investigator" || r.role == "Survey Admin") )  )
                              ? (position, latLong) async {
                                  if (_isLongPressInProgress) return;
                                  setState(() {
                                    _isLongPressInProgress = true; // Mark the long press action as in progress
                                  });

                                  var body = {"long": latLong.longitude.toString(), "lat": latLong.latitude.toString()};
                                  getCtx(getCtx())?.read<SurveyCubit>().state.cadastralData=null;
                                  var geoRes = await context.read<SurveyCubit>().getGeoSpatialData(body);

                                  if (geoRes?.message?.cadastralParcel == null )  {
                                    toast(getCtx()!, tr("cadastralDataNotFound"), isError: true);
                                  } else {
                                    // showLoader(getCtx()!);
                                    var cadData = getCtx(getCtx())?.read<SurveyCubit>().state.cadastralData;
                                    if (cadData == null) {
                                      setState(() {
                                        _isLongPressInProgress = false; // Mark the long press action as in progress
                                      });
                                      return;
                                    }
                                    await getCtx()!.read<SurveyCubit>().emptyData();
                                    getCtx()!.read<SurveyCubit>().getCurrentLocation();
                                    await getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!);
                                    await getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!);
                                    // var queryParameters = {
                                    //   'fields': jsonEncode(['*']),
                                    //   'filters': jsonEncode([['name','=',cadData.name]]),
                                    //   // Add the filters to query parameters
                                    // };
                                    // await getCtx()!.read<SurveyCubit>().getCadastralSurveyData(
                                    //     params: queryParameters,isMap: true);
                                    await openScreen(addSurvey, args: LinkedHashMap.from({"data": cadData, "polygonManager": _polygonManager}));
                                  }

                                  Future.delayed(const Duration(seconds: 0), () {
                                    setState(() {
                                      _isLongPressInProgress = false; // Mark the long press action as in progress
                                    });
                                  });
                                }
                              : null,
                        ),
                        children: [

                          // Base tile layer (switchable styles)
                          _buildBaseTileLayer(),
                          // Custom animated location marker

                          if (_isManagerReady)
                            StreamBuilder<List<Polygon>>(
                              stream: _polygonManager!.polygonsStream,
                              builder: (context, snapshot) {
                                // Always provide a default empty list
                                final List<Polygon<Object>> sourcePolygons = snapshot.data ?? [];

                                // Skip rendering polygons during rapid zoom changes
                                if (_isZooming && (_lastZoom - _mapController.camera.zoom).abs() > 2) {
                                  return const SizedBox(); // Don't render polygons during rapid zoom
                                }

                                return ValueListenableBuilder<double>(
                                  valueListenable: _polygonOpacity,
                                  builder: (context, opacityValue, child) {
                                    // Apply opacity to all polygons
                                    final List<Polygon<Object>> polygons = sourcePolygons.map((polygon) {
                                      return Polygon(
                                        points: polygon.points,
                                        color: polygon.color!.withValues(alpha: opacityValue),
                                        borderColor: polygon.borderColor!.withValues(alpha: opacityValue),
                                        borderStrokeWidth: polygon.borderStrokeWidth,
                                        label: polygon.label,
                                        labelStyle: polygon.labelStyle,
                                      );
                                    }).toList();

                                    currentPolygons = polygons;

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
                                                points: selectedPolygon?.points ?? [],
                                                color: Colors.indigoAccent.withValues(alpha: 0.5),
                                                borderColor: ColorHelper.biege2,
                                                label: selectedPolygon?.label,
                                                labelStyle: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w800),
                                                borderStrokeWidth: 2.0,
                                              )
                                            ],
                                          ),
                                        if(_mapController.camera.zoom<16)
                                          PolygonLayer(
                                            polygons: getCtx()!.read<SurveyCubit>().state.sectionLayerPolygons.map((polygon) {
                                              return Polygon(
                                                points: polygon.points,
                                                color: polygon.color!.withValues(alpha: opacityValue > 0.44 ? 0.44 : opacityValue),
                                                borderColor: polygon.borderColor!.withValues(alpha: opacityValue),
                                                borderStrokeWidth: polygon.borderStrokeWidth,
                                                label: polygon.label,
                                                labelStyle: polygon.labelStyle,
                                              );
                                            }).toList(),
                                          )
                                      ]
                                    );
                                  },
                                );
                              },
                            ),

                          if (_routePoints.isNotEmpty)
                            PolylineLayer(
                              polylines: [
                                Polyline(
                                  points: _routePoints,
                                  color: ColorHelper.mapRoute,
                                  strokeWidth: 8,
                                  pattern: state.routesResponses?.metadata?.query.profile=="driving-car"?StrokePattern.solid():StrokePattern.dotted(),
                                ),
                                Polyline(
                                  points: [_routePoints.last, _destination??LatLng(0.0, 0.0)], // your two LatLng points
                                  strokeWidth: 5.0,
                                  color: Colors.black45,
                                  pattern: StrokePattern.dotted(), // this enables dotted line
                                ),
                              ],
                            ),
                          // Split parcel polygons (displayed as separate parcels - persisted across selections)
                          // Apply opacity to split polygons using ValueListenableBuilder
                          if (_currentSplitPolygons.isNotEmpty)
                            ValueListenableBuilder<double>(
                              valueListenable: _polygonOpacity,
                              builder: (context, opacityValue, child) {
                                return PolygonLayer(
                                  polygons: _currentSplitPolygons.map((polygon) {
                                    return Polygon(
                                      points: polygon.points,
                                      color: polygon.color?.withValues(alpha: opacityValue) ?? Colors.green.withValues(alpha: opacityValue),
                                      borderColor: polygon.borderColor.withValues(alpha: opacityValue),
                                      borderStrokeWidth: polygon.borderStrokeWidth,
                                      label: polygon.label,
                                      labelStyle: polygon.labelStyle,
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          // Current location marker
                          MarkerLayer(markers: [
                            // Marker(
                            //   point: LatLng(position?.latitude ?? currentLocation!.latitude, position?.longitude ?? currentLocation!.longitude),
                            //   width: 80,
                            //   height: 80,
                            //   child: const Icon(Icons.location_pin, color: Colors.red),
                            // ),
                            if(_routePoints.isNotEmpty)
                              Marker(
                                point: _routePoints.last,
                                width: 20,
                                height: 20,
                                child: Container(
                                  width: 15,
                                  height: 15,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha:1),
                                        blurRadius: 6,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                            if(_destination!=null)
                              Marker(
                                point: _destination ?? LatLng(0.0, 0.0),
                                width: 60,
                                height: 60,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Material(
                                      elevation: 6,
                                      shape: CircleBorder(),
                                      color: Colors.transparent,
                                      shadowColor: Colors.black54,
                                      child: Icon(
                                        Icons.location_pin,
                                        color: ColorHelper.locationPin,
                                        size: 40,
                                      ),
                                    ),
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: Colors.black26,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if(_routePoints.isNotEmpty)
                              Marker(
                                point: _routePoints.first,
                                width: 20,
                                height: 20,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: Colors.grey,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha:1),
                                        blurRadius: 6,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                              ),


                            // ...finalMarkers,
                            // ...errorMarkers,
                            if (_currentAnimatedLocation != null)
                              Marker(
                                point: _currentAnimatedLocation!,
                                width: 25,
                                height: 25,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.blue.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.circle_rounded,
                                    color: Colors.blue,
                                    size: 10,
                                  ),
                                ),
                              ),
                            // In your MarkerLayer

                          ]),
                          // Enterprise markers with clustering
                          //
                          MarkerClusterLayerWidget(
                            options: MarkerClusterLayerOptions(
                              disableClusteringAtZoom: 20,
                              maxClusterRadius:150,
                              size: const Size(40, 40),
                              markers: [...finalMarkers, ...errorMarkers],
                              builder: (context, clusterMarkers) {
                                print("zoom --- level :${zoom}, cluster count : ${clusterMarkers.length}");
                                return BlueClusterMarker(
                                  label:  (zoom<18?clusterMarkers.length * 10:clusterMarkers.length).toString(),
                                );
                              },
                            ),
                          ),

                          Positioned(
                            top: DeviceType.isMobile(context) ? 90 : 140,
                            right: 10,
                            child: // use the default compass that is based on the cupertino compass icon
                                Column(
                                  children: [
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
                                     Container(
                                        padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, 2)),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(Responsive.boxH(context, 10)),
                                        ),
                                        child: Column(
                                          children: [
                                            FloatingActionButton(
                                              elevation: 0,
                                              heroTag: 'zoomIn',
                                              backgroundColor: Colors.transparent,
                                              // <-- Change this to any color you want
                                              mini: true,
                                              child: Icon(
                                                Icons.add,
                                                color: Colors.black,
                                              ),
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
                                              backgroundColor: Colors.transparent,
                                              // <-- Change this to any color you want
                                              mini: true,
                                              child: Icon(
                                                Icons.remove,
                                                color: Colors.black,
                                              ),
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

                                      Padding(
                                        padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, 2)),
                                        child: GestureDetector(
                                          onTap: () async {
                                            if(state.cadState!=ProcessState.loading){
                                              var time = DateFormat("yyyy-MM-dd HH:mm:ss").format(DateTime.parse(state.lastPolygonsUpdatedTime??""));
                                              CadestralSurveyData? newPolygons=await getCtx()!.read<SurveyCubit>().getCadastralParcelsForMapView(filter: time);
                                              _polygonManager?.buildParcelRTree(newPolygons?.data ?? []);
                                              _updateVisibleBounds();
                                            }
                                          },
                                          child: Container(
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
                                              Icons.refresh, // or use a custom compass icon
                                              color: Colors.black,
                                              size: 28,
                                            ),
                                          ),
                                        ),
                                      ),

                                    // Map style selector
                                    Container(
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
                                        child: GestureDetector(
                                          onTap: () async {
                                            await showModalBottomSheet(
                                              context: context,
                                              backgroundColor: Colors.white,
                                              shape: const RoundedRectangleBorder(
                                                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                                              ),
                                              builder: (context) {
                                                return SafeArea(
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(20),
                                                    child: SizedBox(
                                                      width: double.infinity,
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          const Text("Type de carte", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                                          const SizedBox(height: 20),
                                                          Wrap(
                                                            spacing: 20,
                                                            runSpacing: 14,
                                                            children: MapLayer.tileLayers.entries.map((entry) {
                                                              final type = entry.key;
                                                              final data = entry.value;
                                                              return MapStyleWidget(
                                                                imagePath: data['image'],
                                                                label: data['name'],
                                                                isSelected: _currentMapStyle == type,
                                                                onTap: () {
                                                                  setState(() => _currentMapStyle = type);
                                                                  Navigator.pop(context);
                                                                },
                                                              );
                                                            }).toList(),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                            );

                                          },

                                          child: const Icon(
                                            Icons.layers,
                                            color: Colors.black,
                                            size: 28,
                                          ),
                                        ),
                                      ),

                                  Padding(
                                    padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, 1)),
                                    child: GestureDetector(
                                          onTap: () {
                                            setState(() {
                                              _showOpacitySlider = !_showOpacitySlider;
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: _showOpacitySlider ? Colors.orange : Colors.white,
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
                                              Icons.opacity,
                                              color: _showOpacitySlider ? Colors.white : Colors.black,
                                              size: 28,
                                            ),
                                          ),
                                        ),
                                  ),
                                    Padding(
                                      padding: const EdgeInsets.all(1),
                                      child: IconButton(
                                        onPressed: () async {
                                          if (currentLocation != null) {
                                            await initMapLoad();
                                            _mapController.move(currentLocation!, 1);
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
                                          padding: EdgeInsets.all(Responsive.padding(context, DeviceType.isMobile(context) ? 3 : 2.3)),
                                          child: const Icon(Icons.location_searching, color: Colors.black),
                                        ),
                                      ),
                                    ),

                                  ],
                                ),
                          ),
                          // Option 6: Material Design with Elevation
                          Positioned(
                            bottom: DeviceType.isMobile(context)?130:180,
                            left:10,

                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Scalebar(
                                  lineColor: Colors.black87,
                                  textStyle: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                                ),
                              ),
                            ),
                          ),

                          // Opacity control button


                          // Opacity slider
                          if (_showOpacitySlider)
                            Positioned(
                              top: DeviceType.isMobile(context) ? 390 : 515,
                              right: 100,
                              child: Container(
                                width:  DeviceType.isMobile(context) ? 200 : 400,
                                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ValueListenableBuilder<double>(
                                  valueListenable: _polygonOpacity,
                                  builder: (context, opacityValue, child) {
                                    return Column(
                                      children: [
                                        Text('visibilité', style: TextStyle(fontSize:  DeviceType.isMobile(context) ?20 : 24),),
                                        Row(
                                          children: [
                                            Text(
                                              '${(opacityValue * 100).round()}',
                                              style: TextStyle(
                                                fontSize:  DeviceType.isMobile(context) ?14 : 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Expanded(
                                              child: Slider(
                                                value: opacityValue,
                                                min: 0.0,
                                                max: 1.0,
                                                divisions: 100,
                                                activeColor: Colors.orange,
                                                onChanged: (value) {
                                                  _polygonOpacity.value = value;
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          isRouteBottomSheetVisible==true ?
                          Positioned(
                            top: DeviceType.isMobile(context) ? 20 : 35,
                            left: 30,
                            child: Container(
                              // padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, 1)),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Column(
                                children: [
                                  FloatingActionButton(
                                    elevation: 0,
                                    heroTag: 'back_button',
                                    backgroundColor: Colors.transparent,
                                    // <-- Change this to any color you want
                                    mini: true,
                                    child: Icon(
                                      Icons.arrow_back,
                                      color: Colors.black,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        selectedPolygon=null;
                                        _routePoints=[];
                                        isRouteBottomSheetVisible=false;
                                        _destination=null;
                                        // Don't clear split polygons - they persist
                                      });
                                    },
                                  ),

                                ],
                              ),
                            ),
                          ):SizedBox.shrink( ),
                          Visibility(
                            visible: !isMapLoaded,
                            child: Center(child: LogoWaveFillTransparent()),
                          ),
                        ],
                      );
                    }),

                // Positioned(
                //   bottom: DeviceType.isMobile(context)?130:180,
                //   right: Responsive.boxW(context, 3), // Adjust for right-side placement
                //   child: IconButton(
                //     onPressed: () async {
                //       if (currentLocation != null) {
                //         await initMapLoad();
                //         _mapController.move(currentLocation!, 1);
                //         _mapController.rotate(0);
                //       } else {
                //         debugPrint('Map is still loading initial location');
                //       }
                //     },
                //     icon: Container(
                //       decoration: BoxDecoration(
                //         color: Colors.white,
                //         borderRadius: BorderRadius.circular(Responsive.padding(context, 8)),
                //       ),
                //       padding: EdgeInsets.all(Responsive.padding(context, DeviceType.isMobile(context) ? 3 : 2)),
                //       child: const Icon(Icons.location_searching, color: Colors.black),
                //     ),
                //   ),
                // ),

                GestureDetector(
                  onVerticalDragUpdate: (details) {
                    if (details.primaryDelta! < -5) {
                      _showBottomSheet(_controller); // Detect swipe up
                    } else if (details.primaryDelta! > 5) {
                      _swipeHideBottomSheet(_controller); // Detect swipe down
                    }
                  },
                  child: DraggableScrollableSheet(
                    controller: _controller,
                    snapAnimationDuration: Duration(milliseconds: 500),
                    snap: true,
                    initialChildSize: getBottomSheetFraction(context),
                    minChildSize: getBottomSheetFraction(context),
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
                              final ValueNotifier<int> tabIndexNotifier = ValueNotifier(controller.index);
                              controller.addListener(() {
                                if (!controller.indexIsChanging) {
                                  _handleTabChange(controller.index);
                                  tabIndexNotifier.value = controller.index;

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
                                    padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, DeviceType.isMobile(context) ? 2 : 2)),
                                    child: Text(
                                      'Parcelle(s) cadastrale(s)',
                                      style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black),
                                    ),
                                  ),
                                  // Tab bar with fixed height
                                  BlocBuilder<SurveyCubit,SurveyState>(
                                    builder: (context, state) {
                                      return TabBar(
                                        dividerColor: ColorHelper.containerBorder,
                                        labelColor: ColorHelper.buttonBrown,
                                        indicatorColor: ColorHelper.buttonBrown,
                                        unselectedLabelColor: Colors.grey,
                                        labelStyle: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.buttonBrown, fontWeight: FontWeight.bold),
                                        unselectedLabelStyle: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.buttonBrown, fontWeight: FontWeight.bold),
                                        tabs: [
                                          Tab(text: 'Toutes (${(state.cpTotalCount ?? state.reportData?['cp_assigned'] ?? 0).toString()})'),
                                          Tab(text: 'Visitées (${(state.visitedCount ?? state.reportData?['cp_visited'] ?? 0).toString()})'),
                                          Tab(text: 'À visiter (${((state.toVisitCount ?? (state.reportData?['cp_assigned'] ?? 0) - (context.read<SurveyCubit>().state.reportData?['cp_visited'] ?? 0))).toString()})'),
                                        ],
                                      );
                                    }
                                  ),
                                  // Tab Views with Expanded
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: TabBarView(
                                        physics: const ClampingScrollPhysics(), // Explicitly set physics to ensure swipe works
                                        children: [
                                          NewScreen(
                                            polygonManager: _polygonManager,
                                            tabIndex: tabIndexNotifier,
                                            scrollController: scrollController,
                                          ),
                                          NewScreen(
                                            polygonManager: _polygonManager,
                                            tabIndex: tabIndexNotifier,
                                            scrollController: scrollController,
                                          ),
                                          NewScreen(
                                            polygonManager: _polygonManager,
                                            tabIndex: tabIndexNotifier,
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
        if(isRouteBottomSheetVisible==true)
        DraggableScrollableSheet(
            controller: routeController,
            snapAnimationDuration: Duration(milliseconds: 500),
            snap: true,
            initialChildSize: 0.6,
            minChildSize: getBottomSheetFraction(context),
            maxChildSize: 0.6,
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
                child: SingleChildScrollView(
                  controller: scrollController,
                  child:
                  LocationDetailsSheet(
                    isRoute: _routePoints.isNotEmpty,
                      duration:destinationDuration,
                    distance: destinationDistance,
                    cadastralData: getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.firstOrNull,
                    position: _destination??LatLng(0.0, 0.0),
                    selectedPolygon: selectedPolygon,
                    hasSplitPolygons: _allSplitParcelPolygons.containsKey(
                      getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.firstOrNull?.name ?? ""
                    ),
                    onViewCadastralParcelClick: (position) async {
                      var cadData = getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.firstOrNull;
                      if (cadData == null) {
                        setState(() {
                          _isLongPressInProgress = false; // Mark the long press action as in progress
                        });
                        return;
                      }
                      await getCtx()!.read<SurveyCubit>().emptyData();
                      getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!, cadData.name);
                      getCtx()!.read<SurveyCubit>().getCurrentLocation();
                      getCtx()?.read<SurveyCubit>().getIdentificationTemplateData(getCtx()!);
                      await openScreen(addSurvey, args: LinkedHashMap.from({"data": cadData, "selectedPolygon": selectedPolygon, "polygonManager": _polygonManager}));
                      Future.delayed(const Duration(seconds: 0), () {
                        setState(() {
                          _isLongPressInProgress = false; // Mark the long press action as in progress
                        });
                      });
                    },
                    onGetRouteMapClick: (latlng,profile) {
                      getRoute(myLocation!, latlng,profile,true);
                      _swipeHideBottomSheet(routeController);
                      setState(() {
                        scrollController.animateTo(0.0, duration: Duration(milliseconds: 500), curve: Curves.easeIn);

                        _mapController.move(LatLng((myLocation?.latitude??0.0),(myLocation?.longitude??0.0)), 17);
                        _mapController.rotate(0);
                      });

                    },
                    onParcelSplit: (splitPolygons, numberOfSplits) {
                      // Get the parcel name to use as key
                      String? parcelName = getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.firstOrNull?.name;

                      setState(() {
                        // Add new split polygons to the persistent map
                        if (parcelName != null && parcelName.isNotEmpty) {
                          _allSplitParcelPolygons[parcelName] = splitPolygons;
                        }
                        // Update the combined list
                        _updateCurrentSplitPolygons();
                        selectedPolygon = null; // Clear selected polygon to show split ones
                      });
                    },
                    onCloseBottomSheet: () {
                      setState(() {
                        selectedPolygon = null;
                        isRouteBottomSheetVisible = false; // Close the bottom sheet
                        _destination = null;
                        _routePoints = [];
                      });
                    },
                    onRemoveSplit: () {
                      // Get the parcel name
                      String? parcelName = getCtx()!.read<SurveyCubit>().state.mapCadastralParcel?.data?.firstOrNull?.name;

                      setState(() {
                        // Remove split polygons from the map
                        if (parcelName != null && parcelName.isNotEmpty) {
                          _allSplitParcelPolygons.remove(parcelName);
                        }
                        // Update the combined list
                        _updateCurrentSplitPolygons();
                      });
                    },
                  )

                ),

              );
            }),
                /// Floating button positioned at the bottom right
                if(isRouteBottomSheetVisible!=true)
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: Responsive.boxH(context, 2)), // Spacing from top
                    Center(
                      child: SizedBox(
                        height: Responsive.boxH(context, DeviceType.isMobile(context) ? 9 : 9),
                        width: Responsive.boxW(context, 90),
                        child: Card(
                          color: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 5), vertical: Responsive.padding(context, DeviceType.isMobile(context) ? 2 : 1)),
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
                                      children: [
                                        Image.asset('assets/icon/Vector.png', height: Responsive.boxH(context, DeviceType.isTablet(context)?2.5: 3), width: Responsive.boxW(context, DeviceType.isTablet(context) ? 2.5:3)),
                                        SizedBox(width: Responsive.boxW(context, 1)),
                                        Text(
                                          "Enquêtes réalisées",
                                          style: FontHelper.smallStyle(isTab:  DeviceType.isTablet(context),color: Color(0xff625B71), fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
                                      child: Text(
                                        (context.read<SurveyCubit>().state.conductedCadastralsCount ?? 0).toString(),
                                        style: FontHelper.smallStyle(isTab:  DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                // Arrow icon
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(top: Responsive.padding(context, 5), bottom: DeviceType.isTablet(context) ? 12 : 4 ),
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
                                      children: [
                                        Image.asset('assets/icon/Vector_flag.png', height: Responsive.boxH(context, DeviceType.isTablet(context)? 2.5: 3), width: Responsive.boxW(context, DeviceType.isTablet(context)? 2.5:3)),
                                        SizedBox(width: Responsive.boxW(context, 1)),
                                        Text(
                                          "Parcelles visitées",
                                          style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: Color(0xff625B71), fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
                                      child: Text(
                                        (context.read<SurveyCubit>().state.reportData?['cp_visited'] ?? 0).toString(),
                                        style: FontHelper.smallStyle(isTab:  DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                // Grid icon
                                Padding(
                                  padding: EdgeInsets.only(top: Responsive.padding(context, 5), bottom: DeviceType.isTablet(context) ? 12 : 0),
                                  child: Image.asset('assets/icon/grid.png', height: Responsive.boxH(context, 3.3), width: Responsive.boxW(context, 3.3)),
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
                    color: ColorHelper.biege2.withValues(alpha: 0.3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LogoWaveFillTransparent(),
                      ],
                    ))),
            // 🔼 Loader overlay (full screen center)
            if (state.getTemplateProcessState == ProcessState.loading)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: false, // So user can still interact with bottom sheet if needed
                  child: Container(
                    alignment: Alignment.center,
                    color: ColorHelper.biege2.withValues(alpha: 0.3), // Optional: use Colors.black26 for dim effect
                    child: LogoWaveFillTransparent(),
                  ),
                ),
              ),
            BlocBuilder<SurveyCubit, SurveyState>(
              builder: (context, state) {
                if (state.status == MarkerLoading.loading) {
                  return Center(
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.73,
                      child: Card(
                        margin: EdgeInsets.all(30),
                        elevation: 6,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        color: Colors.white.withValues(alpha: 0.95),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.map, color: Colors.green, size: 28),
                                  SizedBox(width: 8),
                                  Text(
                                    "Loading...",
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
                    ),
                  );
                }
                return const SizedBox();
              },
            )
          ],
        ),
      );
    });
  }

  Future<void> initMapLoad() async {
    MapHelper().checkLocationPermission().then((_) async {
      LatLng? currentPosition = await MapHelper().getCurrentLocation();
      print(currentPosition);
      if (currentPosition != null) {
        if (!mounted) return;

        setState(() {
          currentLocation = LatLng(currentPosition.latitude, currentPosition.longitude);
          _currentAnimatedLocation = currentLocation;
          _mapController.move(currentLocation!, 17);

          // _mapController.move(currentLocation!, 19);
        });
      } else {
        // Handle case where location cannot be obtained (e.g., permission denied)
        debugPrint('Error: Could not get current location');
      }
      // Create a custom GPS update mechanism for real-time tracking
      _gpsUpdateTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
        try {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
            ),
          );
          
          final newPosition = LatLng(position.latitude, position.longitude);
          print("GPS Update: ${position.latitude}, ${position.longitude} at ${DateTime.now().millisecondsSinceEpoch}");
          
          // Update marker position immediately for real-time movement
          if (mounted) {
            setState(() {
              _currentAnimatedLocation = newPosition;
              _previousLocation = newPosition;
            });
          }
          
          if(_routePoints.isNotEmpty) {
            _mapController.move(newPosition, _mapController.camera.zoom);
          }
        } catch (e) {
          print("GPS Error: $e");
        }
      });
      
      // Also keep the stream for compatibility
      positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          distanceFilter: 0,
        ),
      );
      getCtx()!.read<SurveyCubit>().changeCurrentLocation(positionStream!);
    });
  }

  Future<void> getDataFromServer() async {
    var vm = getCtx()!.read<SurveyCubit>();

    var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator' ? getCtx()?.read<AuthCubit>().state.userData?.data?.name : getCtx()?.read<AuthCubit>().state.userData?.data?.email;
    vm.showAllCount(user);
    await getCtx()!.read<SurveyCubit>().showReportMenu(user, "", DateFormat('yyyy-MM-dd').format(DateTime.now()));

    if ((vm.state.mapCadastralParcel?.data ?? []).isEmpty || (vm.state.mapEnterpriseData?.message ?? []).isEmpty) {
      vm.showMarkersLoading(MarkerLoading.loading);

      await getCtx()!.read<SurveyCubit>().getCadastralParcelsForMapView();

      _polygonManager?.buildParcelRTree(vm.state.mapCadastralParcel?.data ?? []);
      await vm.getEnterpriseMapData();
      await vm.getEnterpriseIdentificationMapData();
      await initializeMarkers(onProgress: (processed, total) {
        final progress = total == 0 ? 0.0 : processed / total;
        vm.updateMarkerProgress(progress); // NEW: Update BLoC state
      });

      vm.showMarkersLoading(MarkerLoading.done);
    }
  }

  // Add this method to find the tapped polygon
  Polygon? findTappedPolygon(LatLng tapPoint) {
    for (var polygon in currentPolygons ?? []) {
      if (isPointInPolygon(tapPoint, polygon.points)) {
        return polygon;
      }
    }
    return null;
  }
}
