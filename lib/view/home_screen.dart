import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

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
            .map<LatLng>((coord) => LatLng(coord[1], coord[0])) // LatLng(lat, lng)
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
  LatLng? currentLocation = LatLng(0, 0);
  bool isMapLoaded = false;
  late LatLng updatedPosition;
  int selectedIndex = 5;

  // late StreamSubscription<Position> positionStream;
  List<Marker> markers = [];
  Stream<Position>? positionStream;
  String? cacheDirectory;
  // final String geoJsonUrl =
  //     "https://raw.githubusercontent.com/python-visualization/folium-example-data/main/us_states.json";
  final String geoJsonUrl ="https://geoserver.groupstrategy7.com/geoserver/marcory/wfs?service=WFS&version=1.0.0&request=GetFeature&typeName=marcory:LOTS%20NET&outputFormat=application/json";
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
      final response = await http.get(Uri.parse(geoJsonUrl));
      if (response.statusCode == 200) {
        final geoJsonData = jsonDecode(response.body);
        setState(() {
          geoJsonPolygons = GeoJsonParser().parsePolygons(geoJsonData);
          geoJsonPolylines = GeoJsonParser().parsePolylines(geoJsonData);
        });
      } else {
        print("Failed to fetch GeoJSON: ${response.statusCode}");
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

                      // Set fallback if initialPosition is null
                      initialZoom: 17,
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

                    //
                    // TileLayer(
                    //   urlTemplate: "https://geoserver.groupstrategy7.com/geoserver/marcory/wms?service=WMS&version=1.1.0&request=GetMap&layers=marcory%3ALOTS%20NET&bbox=389318.1550159744%2C582574.051204608%2C394296.992421971%2C588053.7373378754&width=697&height=768&srs=EPSG%3A32630&styles=&format=image%2Fpng%3B%20mode%3D8bit",
                    //
                    //   userAgentPackageName: 'com.example.app',
                    //   tileProvider: CachedTileProvider(
                    //     store: HiveCacheStore(
                    //       cacheDirectory,
                    //     ), // Cache duration (optional)
                    //   ),
                    //
                    // ),
                    // PolygonLayer(polygons: geoJsonPolygons), // Add parsed polygons layer
                    // PolylineLayer(polylines: geoJsonPolylines), // Add parsed layers (polygons and polylines)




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
      context.read<SurveyCubit>().changeCurrentLocation(positionStream!);
    });
  }

  Future<void> getDataFromServer() async {
    var vm = getCtx()!.read<SurveyCubit>();
    await vm.getCadastralSurveyData();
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
    setState(() {});
  }
}
