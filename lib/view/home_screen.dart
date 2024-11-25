import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/map_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:http/http.dart' as http;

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
  // Parse GeoJSON data and extract polygons
  List<Polygon> parsePolygons(Map<String, dynamic> geoJsonData) {
    List<Polygon> parsedPolygons = [];
    final features = geoJsonData['features'];

    for (var feature in features) {
      final geometry = feature['geometry'];
      final type = geometry['type'];
      final coordinates = geometry['coordinates'];

      if (type == 'Polygon') {
        // Convert Polygon coordinates into LatLng points
        List<LatLng> polygonPoints = coordinates[0]
            .map<LatLng>((coord) => LatLng(double.parse(coord[1].toString()), double.parse(coord[0].toString()))) // LatLng(lat, lng)
            .toList();

        parsedPolygons.add(
          Polygon(
            points: polygonPoints,
            color: Colors.blue.withOpacity(0.5),
            borderColor: Colors.black,
            borderStrokeWidth: 2,
          ),
        );
      }
    }

    return parsedPolygons;
  }

  // Parse GeoJSON data and extract polylines
  List<Polyline> parsePolylines(Map<String, dynamic> geoJsonData) {
    List<Polyline> parsedPolylines = [];
    final features = geoJsonData['features'];

    for (var feature in features) {
      final geometry = feature['geometry'];
      final type = geometry['type'];
      final coordinates = geometry['coordinates'];

      if (type == 'LineString' || type == 'Polyline') {
        // Convert Polyline coordinates into LatLng points
        List<LatLng> polylinePoints = coordinates
            .map<LatLng>((coord) => LatLng(coord[1], coord[0])) // LatLng(lat, lng)
            .toList();

        parsedPolylines.add(
          Polyline(
            points: polylinePoints,
            color: Colors.blue,
            strokeWidth: 2,
          ),
        );
      }
    }

    return parsedPolylines;
  }
}


class MyMapState extends State<MyMap> {
  final _mapController = MapController();
  LatLng? currentLocation = const LatLng(0, 0);
  bool isMapLoaded = false;
  late LatLng updatedPosition;
  int selectedIndex = 5;

  // late StreamSubscription<Position> positionStream;
  List<Marker> markers = [];
  Stream<Position>? positionStream;
  String? cacheDirectory;



  // final String geoJsonUrl =
  //     "https://raw.githubusercontent.com/python-visualization/folium-example-data/main/us_states.json";
  final List<String> geoJsonUrl=[
    "https://geoserver.groupstrategy7.com/geoserver/donness_app_recensement_updates/wms?service=WMS&version=1.1.0&request=GetMap&layers=donness_app_recensement_updates%3Alots&bbox=-3.9988931065645748%2C5.269779511148065%2C-3.9538879129675553%2C5.319415286624702&width=696&height=768&srs=EPSG%3A4326&styles=&format=geojson",
    "https://geoserver.groupstrategy7.com/geoserver/lots_dabou_update/wms?service=WMS&version=1.1.0&request=GetMap&layers=lots_dabou_update%3AIlot_Dabou&bbox=-4.391468731177871%2C5.3080548569289245%2C-4.347291358814732%2C5.3430173190905546&width=768&height=607&srs=EPSG%3A4326&styles=&format=geojson",
    "https://geoserver.groupstrategy7.com/geoserver/lots_abiosso_update/wms?service=WMS&version=1.1.0&request=GetMap&layers=lots_abiosso_update%3ALot_Aboisso&bbox=-3.2344213043448913%2C5.443568974296954%2C-3.1764186341133462%2C5.4919986293932315&width=768&height=641&srs=EPSG%3A4326&styles=&format=geojson"
  ];
  List<Polygon> geoJsonPolygons = [];
  List<Polyline> geoJsonPolylines = [];
  GeoJsonParser myGeoJson = GeoJsonParser();
  // Parse GeoJSON data and extract polygons


  @override
  void initState() {
    super.initState();
    getDataFromServer();
    getCacheDirectory();
    initMapLoad();
    fetchGeoJson();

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


  Future<void> fetchGeoJson() async {
    try {
      for(var url in geoJsonUrl) {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final geoJsonData = jsonDecode(response.body);

          // Parse the GeoJSON polygons and polylines
          final parsedPolygon = GeoJsonParser().parsePolygons(geoJsonData);
          geoJsonPolygons.addAll(parsedPolygon); // Append parsed polygons
          // final parsedPolyline = GeoJsonParser().parsePolylines(geoJsonData);
          // geoJsonPolylines.addAll(parsedPolyline); // Append parsed polylines
          print(geoJsonPolygons);
          // print(geoJsonPolylines);
        }
        else {
          print("Failed to fetch GeoJSON: ${response.statusCode}");
        }
      }

    } catch (e) {
      print("Error fetching GeoJSON: $e");
    }
  }


  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Stack(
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
                      onMapEvent: (mapEvent) {
                        mapEvent.camera.center;

                      },
                      onMapReady: () {
                        debugPrint("sggsg");
                        setState(() {
                          isMapLoaded = true;
                        });
                      },

                      interactionOptions:
                          const InteractionOptions(rotationThreshold: 100),

                      initialCenter: LatLng(
                          position?.latitude ?? currentLocation!.latitude,
                          position?.longitude ?? currentLocation!.longitude),
                         // initialCenter:   LatLng(5.27024, -4.00193),

                      // Set fallback if initialPosition is null
                      initialZoom: 100,
                      keepAlive: true,
                      minZoom: 2,
                      onLongPress: (position, latLong) async {
                        debugPrint("object$position");
                        debugPrint("objec111t$latLong");
                        var body = {
                          "long": latLong.longitude.toString(),
                          "lat": latLong.latitude.toString()
                        };
                        var geoRes = await context
                            .read<SurveyCubit>()
                            .getGeoSpatialData(body);

                        if (geoRes?.message?.cadastralParcel == null) {
                          toast(context, tr("cadastralDataNotFound"),
                              isError: true);
                        } else {
                          var cadData = getCtx(context)
                              ?.read<SurveyCubit>()
                              .state
                              .cadastralData;
                          await openScreen(addSurvey,
                              args: LinkedHashMap.from({"data": cadData}));
                        }
                      }

                      ),

                  children: [

                    TileLayer(


                      urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: ['a', 'b', 'c'],
                      userAgentPackageName: 'com.example.app',

                      tileProvider: CachedTileProvider(
                        store: HiveCacheStore(
                          cacheDirectory,
                        ), // Cache duration (optional)
                      ),

                    ),



                    PolygonLayer(polygons: geoJsonPolygons), // Add parsed polygons layer
                    PolylineLayer(polylines: geoJsonPolylines), // Add parsed layers (polygons and polylines)

                    MarkerLayer(markers: [
                      Marker(
                        point: LatLng(
                            position?.latitude ?? currentLocation!.latitude,
                            position?.longitude ?? currentLocation!.longitude),
                        //, // Placeholder marker for initial display
                        width: 80,
                        height: 80,
                        child:
                            const Icon(Icons.location_pin, color: Colors.red),
                      ),
                      ...markers,


                    ]),
                    // PolygonLayer with data-driven colored polygons

                    Visibility(
                        visible: !isMapLoaded,
                        child:
                            const Center(child: CircularProgressIndicator())),

                  ],
                );
              }),
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                  onPressed: () {
                    if (currentLocation != null) {
                      initMapLoad();
                      _mapController.move(currentLocation!, 17);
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
    );
  }

  void initMapLoad() {
    MapHelper().checkLocationPermission().then((_) async {
      LatLng? currentPosition = await MapHelper().getCurrentLocation();
      if (currentPosition != null) {
        setState(() {
          currentLocation =
              LatLng(currentPosition.latitude, currentPosition.longitude);
          _mapController.move(currentLocation!, 17);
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

        print(
            "New Position: ${position.latitude}, ${position.longitude}"); // Debugging
      });
      getCtx()!.read<SurveyCubit>().changeCurrentLocation(positionStream!);
    });
  }

  Future<void> getDataFromServer() async {
    var vm = getCtx()!.read<SurveyCubit>();
    await vm.getCadastralSurveyData();
    setState(() {
      vm.state.cadastralParcel?.data?.forEach((element) {
        var status = getSurveyStatus((element.status ?? "").toLowerCase());
        if (status == SurveyStatus.todo || status == SurveyStatus.completed) {
          markers.add(Marker(
            point: LatLng(double.parse(element.latitude ?? "0.0"),
                double.parse(element.longitude ?? "0.0")),
            child: InkWell(
              onTap: () async {
                if (status == SurveyStatus.todo) {
                  context.read<SurveyCubit>().getCurrentLocation();
                  context.read<SurveyCubit>().emptyData();

                  await context.read<SurveyCubit>().getTemplateData(context);
                  // if (res) {
                  openScreen(addSurvey,
                      args: LinkedHashMap.from({"data": element}));
                  // }
                } else if (status == SurveyStatus.completed) {
                  // getCtx()!
                  //     .read<SurveyCubit>()
                  //     .getEnterPriseData(filter: element.name);
                  openScreen(cadastralPage);
                }
              },
              child: CircleAvatar(
                radius: 15, // Adjust the size
                backgroundColor: Colors.white, // Marke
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
          ));
        }
      });

    });

  }
}
