import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/db_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/map_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:http/http.dart' as http;
import 'package:REPAE/service/connectivity_service.dart';
import 'package:r_tree/r_tree.dart';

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
class GeoJsonParser {

  List<Polygon> parsePolygons(Map<String, dynamic> geoJsonData) {
    final features = geoJsonData['features'] as List;

    // Use `where` to filter for Polygon types and then map the results directly.
    return features
        .where((feature) => feature['geometry']['type'] == 'Polygon')
        .map((feature) {
      final geometry = feature['geometry'];
      final coordinates = geometry['coordinates'];
      var numParcel = feature['properties']['NUM_PARCEL'] ?? feature['properties']['NUM_PARC'];
      var section = feature['properties']['NOM_SECTIO'] ?? feature['properties']['NUMERO_SEC'] ?? feature['properties']['SECTIONS'] ;
      var label='';

       label='${section??""} ${numParcel!=null?'-':''} ${numParcel??""}';

      // Convert Polygon coordinates into LatLng points
      final List<LatLng> polygonPoints = (coordinates[0] as List)
          .map<LatLng>((coord) => LatLng(
        double.parse(coord[1].toString()),
        double.parse(coord[0].toString()),
      ))
          .toList();

      return Polygon(
        points: polygonPoints,
        label: label,
        color: Colors.purpleAccent.withOpacity(0.6),
        borderColor: Colors.black,
        borderStrokeWidth: 2,
      );
    })
        .toList(); // Convert the iterable to a list
  }

}


class MyMapState extends State<MyMap> {
  late final _mapController = MapController();
  var zoom;
  LatLng? currentLocation = const LatLng(0, 0);
  bool isMapLoaded = false;
  late LatLngBounds updatedPosition;
  int selectedIndex = 5;
  var layerData=[];

  // late StreamSubscription<Position> positionStream;
  List<Marker> markers = [];
  Stream<Position>? positionStream;
  String? cacheDirectory;
  bool _isLongPressInProgress = false;



  final List<String> geoJsonUrl=[
    "https://geoserver.portail-repae.com/geoserver/donness_app_recensement/wms?service=WMS&version=1.1.0&request=GetMap&layers=donness_app_recensement%3AMobile%20LOTS&bbox=-3.9988931065645748%2C5.269779511148065%2C-3.9538879129675544%2C5.319415286624702&width=696&height=768&srs=EPSG%3A4326&styles=&format=geojson",
    "https://geoserver.portail-repae.com/geoserver/dabou/wms?service=WMS&version=1.1.0&request=GetMap&layers=dabou%3AMobile%20lot_Dabou&bbox=-4.391468731177871%2C5.3080548569289245%2C-4.347291358814732%2C5.3430173190905546&width=768&height=607&srs=EPSG%3A4326&styles=&format=geojson",
    "https://geoserver.portail-repae.com/geoserver/aboisso/wms?service=WMS&version=1.1.0&request=GetMap&layers=aboisso%3AMobile%20Lot_Aboisso&bbox=-3.234421304344891%2C5.443568974296954%2C-3.1764186341133462%2C5.4919986293932315&width=768&height=641&srs=EPSG%3A4326&styles=&format=geojson"
  ];

  final List<String> sampleGeoJsonUrl=[
    "https://geoserver.portail-repae.com/geoserver/donness_app_recensement/wms?service=WMS&version=1.1.0&request=GetMap&layers=donness_app_recensement%3AMobile%20SECTION&bbox=-3.998893050288066%2C5.269779511350837%2C-3.952643378102213%2C5.319460655688514&width=714&height=768&srs=EPSG%3A4326&styles=&format=geojson",
    "https://geoserver.portail-repae.com/geoserver/dabou/wms?service=WMS&version=1.1.0&request=GetMap&layers=dabou%3AMobile%20Section_Dabou&bbox=-4.404918829933076%2C5.307492822223735%2C-4.34685235236303%2C5.343196803390676&width=768&height=472&srs=EPSG%3A4326&styles=&format=geojson",
    "https://geoserver.portail-repae.com/geoserver/aboisso/wms?service=WMS&version=1.1.0&request=GetMap&layers=aboisso%3AMobile%20Section_Aboisso&bbox=-3.234541758932181%2C5.440428854646875%2C-3.1763260936140765%2C5.492220636324138&width=768&height=683&srs=EPSG%3A4326&styles=&format=geojson"
  ];

  List<Polygon> geoJsonPolygonsTotal = [];
  List<Polygon> geoJsonPolygons= [];
  List<Polygon> geoJsonPolygonsSample = [];
  GeoJsonParser myGeoJson = GeoJsonParser();
  // Parse GeoJSON data and extract polygons

  RTree<Marker> spatialTree = RTree(); // R-tree for fast lookup

  Timer? _debounce;
  LatLngBounds? _previousBounds;
  double? _previousZoom;

  @override
  void initState() {
    super.initState();
    getDataFromServer();
    getCacheDirectory();
    initMapLoad();
    fetchGeoJsonSample();
    fetchGeoJson();

  }
  void updateZoomLevel(zoom) {
    setState(() {

    if(zoom<17){
        geoJsonPolygons=[];
        geoJsonPolygons=geoJsonPolygonsSample;
      }
      else{
        geoJsonPolygons=[];
        geoJsonPolygons=geoJsonPolygonsTotal;
      }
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


   fetchGeoJson() async {
    try {
      var data=getCtx()!.read<SurveyCubit>().state.geoPolygons;

      if(data.isNotEmpty && data.length>55000){
         geoJsonPolygonsTotal=getCtx()!.read<SurveyCubit>().state.geoPolygons;
        return;
      }
      List<ConnectivityResult> connectivityStatus =
      await ConnectivityService().getConnectivityStatus();
      bool hasInternet = connectivityStatus.contains(ConnectivityResult.wifi) ||
          connectivityStatus.contains(ConnectivityResult.mobile);
      // ( "https://geoserver.groupstrategy7.com/geoserver/${item['geoserver_layer_name'].split(':').first.trim()}/wms?service=WMS&version=1.1.0&request=GetMap&layers=${item['geoserver_layer_name'].split(':').first.trim()}%3A${item['geoserver_layer_name'].split(':').last.trim()}&bbox=-4.391468731177871%2C5.3080548569289245%2C-4.347291358814732%2C5.3430173190905546&width=768&height=607&srs=EPSG%3A4326&styles=&format=geojson",)
      if(hasInternet){
        if(!mounted)return;
        toast(context, tr("waitUntilMapsLoaded"));
        for(var i=0;i<geoJsonUrl.length ;i++){
          final wholeRes=await http.get(Uri.parse(geoJsonUrl[i]));
          if(wholeRes.statusCode==200 ){
            final totalGeoData=jsonDecode(wholeRes.body);
            final totalPolygons=await Isolate.run(()=>GeoJsonParser().parsePolygons(totalGeoData));
            geoJsonPolygonsTotal.addAll(totalPolygons);
            print(geoJsonPolygonsTotal.length);

          }
          else {
            print("Failed to fetch GeoJSON: ${wholeRes.statusCode}");
          }
        }

        await DbHelper().setMapPolygons("_totalPolygons", geoJsonPolygonsTotal);
        await getCtx()!.read<SurveyCubit>().getGeoPolygons();

        if(!mounted)return;
        toast(context, tr("mapLoadedSuccessfully"));


      }
      else{
        // geoJsonPolygonsTotal=await DbHelper().getMapPolygons("_totalPolygons");
        getCtx()!.read<SurveyCubit>().getGeoPolygons();
        geoJsonPolygonsTotal=getCtx()!.read<SurveyCubit>().state.geoPolygons;
        print("Total polygons fetched successfully from db");

      }


    } catch (e) {
      print("Error fetching GeoJSON: $e");
    }
  }


  Future<void> fetchGeoJsonSample() async {
     // layerData= await getCtx()!.read<SurveyCubit>().getAllLayers();

    try {
      List<ConnectivityResult> connectivityStatus =
      await ConnectivityService().getConnectivityStatus();
     bool hasInternet = connectivityStatus.contains(ConnectivityResult.wifi) ||
          connectivityStatus.contains(ConnectivityResult.mobile);
      // "https://geoserver.groupstrategy7.com/geoserver/${item['initial_geoserver_layer_name'].split(':').first.trim()}/wms?service=WMS&version=1.1.0&request=GetMap&layers=${item['initial_geoserver_layer_name'].split(":").first.trim()}%3A${item['initial_geoserver_layer_name'].split(':').last.trim()}&bbox=-4.404918829933076%2C5.307492822223735%2C-4.34685235236303%2C5.343196803390676&width=768&height=472&srs=EPSG%3A4326&styles=&format=geojson",)
      if(hasInternet){
        for(var i=0;i<sampleGeoJsonUrl.length ;i++){
          final sampleRes=await http.get(Uri.parse(sampleGeoJsonUrl[i]));
          if(sampleRes.statusCode==200){
            final sampleGeoData=jsonDecode(sampleRes.body);
            final samplePolygons=GeoJsonParser().parsePolygons(sampleGeoData);
            geoJsonPolygonsSample.addAll(samplePolygons);
          }
          else {
            print("Failed to fetch GeoJSON: ${sampleRes.statusCode}");
          }
        }
        await DbHelper().setMapPolygons("_samplePolygons", geoJsonPolygonsSample);

      }else{
        geoJsonPolygonsSample=await DbHelper().getMapPolygons("_samplePolygons");
        print("sample polygons fetched successfully from db");

      }

      // getCtx()!.read<SurveyCubit>().getGeoPolygons(geoJsonPolygonsSample);

    } catch (e) {
      print("Error fetching GeoJSON: $e");
    }
  }

  checkRole(){
    if(getCtx()!.read<AuthCubit>().state.userData?.data?.name=="Administrator")return true;
    var roles= getCtx()!.read<AuthCubit>().state.userData?.data?.roles??[];
    for(var role in roles){
      var userRole=role.role;
      if(userRole=="Investigator" || userRole=="Investigator Assessment Agent" ){
        return true;
      }
    }
    return false;
  }
  // 🚀 Fast retrieval: Load only markers inside visible bounds
  Future<void> loadMarkersInBounds(LatLngBounds bounds, double zoom) async {
    // **Debounce to prevent rapid calls**
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {

      // **Avoid redundant processing for the same bounds and zoom**
      if (_previousBounds == bounds && _previousZoom == zoom) return;

      _previousBounds = bounds;
      _previousZoom = zoom;

      final searchBounds = Rectangle<num>(
        bounds.southWest.longitude,
        bounds.southWest.latitude,
        bounds.northEast.longitude - bounds.southWest.longitude,
        bounds.northEast.latitude - bounds.southWest.latitude,
      );

      List<RTreeDatum<Marker>> searchResults = spatialTree.search(searchBounds).toList();
      List<Marker> allMarkers = searchResults.map((datum) => datum.value).toList();
      allMarkers.shuffle();

      List<Marker> newMarkers = allMarkers; // Default: Show all markers
      int markersToShowCount = 0;

      if (zoom < 12) {
        print("Zoom level is 12, clustering markers.");
        markersToShowCount = (allMarkers.length * 0.17).toInt();
      } else if (zoom < 17) {
        print("Zoom level is 17, clustering markers.");
        markersToShowCount = (allMarkers.length * 0.20).toInt();
      } else {
        // When zoom is 15 or higher, show ALL markers
        print("Zoom level is high, showing all markers.");
        markersToShowCount = allMarkers.length;
      }


      if (markersToShowCount > 0) {
        newMarkers = allMarkers.take(markersToShowCount).toList();
      }

      // **Update state only if markers have changed**
      if (!listEquals(newMarkers, markers)) {
          markers = newMarkers;
      }
    });
  }


  @override
  Widget build(BuildContext context) {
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
                          onMapEvent: (MapEvent event) {

                            event.camera.center;
                            zoom = _mapController.camera.zoom;
                            if (event is MapEventMove || event is MapEventDoubleTapZoom) {
                             updateZoomLevel(zoom);
                             var bounds = _mapController.camera.visibleBounds; // Get visible area
                             loadMarkersInBounds(bounds, zoom);  // Update markers based on zoom and bounds
                            }
                          },

                          onMapReady: () {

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
                          initialZoom: 150,
                          keepAlive: true,
                          minZoom: 2,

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
                              await getCtx()!.read<SurveyCubit>().getCurrentLocation();
                              await getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!);
                              // await hideLoading(getCtx()!);
                              await openScreen(addSurvey,
                                  args: LinkedHashMap.from({"data": cadData??[]}));

                            }

                            Future.delayed(const Duration(seconds: 0), () {
                              setState(() {
                                _isLongPressInProgress = false; // Mark the long press action as in progress
                              });
                            });

                          }:null,

                          ),

                      children: [

                        TileLayer(

                          urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                          subdomains: ['a', 'b', 'c'],
                          userAgentPackageName: 'com.example.app',
                          retinaMode: RetinaMode.isHighDensity(context),

                          tileProvider: CachedTileProvider(
                            store: HiveCacheStore(
                              cacheDirectory,
                            ), // Cache duration (optional)
                          ),

                        ),
                          PolygonLayer(polygons: geoJsonPolygons),

                        MarkerLayer(markers: [
                           Marker(
                            point:
                            LatLng(
                                position?.latitude ?? currentLocation!.latitude,
                                position?.longitude ?? currentLocation!.longitude),
                            // LatLng(5.295562, -3.976833),
                            width: 80,
                            height: 80,
                            child:
                                const Icon(Icons.location_pin, color: Colors.red),
                          ),
                          // ...markers,

                        ]),
                        // PolygonLayer with data-driven colored polygons
                        MarkerClusterLayerWidget(
                          options: MarkerClusterLayerOptions(
                            disableClusteringAtZoom: 18, // Show individual markers after zoom level 17
                            markers: markers, // Directly use markers without unnecessary copying
                            size: const Size(30, 30), // Set size for cluster icons
                            maxClusterRadius:60, // Optimize clustering behavior
                            zoomToBoundsOnClick: true, // Ensure clicking zooms to cluster
                            spiderfyCircleRadius: 30, // Improves spacing when un-clustered
                          builder: (context, clusterMarkers) {
                              return clusterMarkers.first.child;

                            },
                          ),
                        ),

                        Visibility(
                            visible: !isMapLoaded,
                            child:
                                const Center(child: CircularProgressIndicator())),

                      ],
                    );

                  }
                  ),
              Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                      onPressed: () {
                        if (currentLocation != null) {
                          initMapLoad();
                          _mapController.move(currentLocation!, 18);
                          _mapController.rotate(0);
                        } else {
                          // Handle case where initial position is still being determined
                          debugPrint('Map is still loading initial location');
                        }
                      },
                      icon: Container(
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                  Responsive.padding(context, 8))),
                          padding: EdgeInsets.all(Responsive.padding(context, 4)),
                          child: const Icon(Icons.location_searching,
                              color: Colors.blue))),
                ],
              ),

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
                      CircularProgressIndicator(color: Colors.red),
                    ],
                  ))),        ],
      ),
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
    vm.state.currentFilter = [];
    await vm.getCadastralSurveyData(pageLimit: '*', sort: 'creation desc');
    if (!mounted) return;

    setState(() {
      // Clear markers before adding new ones
      // markers.clear();

      vm.state.cadastralParcel?.data?.forEach((element) {
        var status = getSurveyStatus((element.status ?? "").toLowerCase());
        if (status == SurveyStatus.todo || status == SurveyStatus.completed) {
          LatLng markerPosition = LatLng(
            double.parse(element.latitude ?? "0.0"),
            double.parse(element.longitude ?? "0.0"),
          );

          // Create a bounding box for the marker (we're assuming a small area around each marker)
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

                if (status == SurveyStatus.todo) {
                  await context.read<SurveyCubit>().getCurrentLocation();
                  await getCtx()!.read<SurveyCubit>().emptyData();
                  await getCtx()!.read<SurveyCubit>().getTemplateData(getCtx()!);
                  await Future.delayed(const Duration(seconds: 2));
                  hideLoading(getCtx()!);

                  openScreen(addSurvey, args: LinkedHashMap.from({"data": element}));
                } else if (status == SurveyStatus.completed) {
                  await getCtx()!.read<SurveyCubit>().getEnterPriseData(
                      filter: element.name);
                  hideLoading(getCtx()!);
                  openScreen(cadastralPage);
                }
              },
              child: CircleAvatar(
                radius: 15,
                backgroundColor: Colors.white,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: getSurveyStatusColor(status),
                  ),
                  height: 20,
                  width: 20,
                ),
              ),
            ),
          );

          // Add the marker to the spatial tree with the bounds and marker
          spatialTree.add([RTreeDatum<Marker>(bounds, marker)]);
          // Store marker for display on the map
          // markers.add(marker);
        }
      });
    });
  }
}
