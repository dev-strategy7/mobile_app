import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/map_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/loc_data.dart';
import 'package:survey_app/view_model/map_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // late SimpleMapController controller;
  // GeoPoint? initialPosition;

  // @override
  // void initState() {
  //   super.initState();
  //   checkLocationPermission().then((_) {
  //     getCurrentLocation().then((geoPoint) {
  //       setState(() {
  //         initialPosition = geoPoint;
  //         controller = SimpleMapController(
  //           initPosition: initialPosition!,
  //           markerHome: const MarkerIcon(icon: Icon(Icons.location_pin)),
  //         );
  //
  //         controller.listenerMapLongTapping.addListener(() {
  //           debugPrint(controller.listenerMapLongTapping);
  //         });
  //       });
  //     });
  //   });
  // }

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
  final _mapController = MapController();
  LatLng? currentLocation;
  bool isMapLoaded = false;

  late StreamSubscription<Position> positionStream;
  List<Marker> markers = [];

  @override
  void initState() {
    super.initState();
    var data = LocData.fromJson(mockData);
    // for (var e in data.data) {
    //   markers.add(
    //     Marker(
    //       point: LatLng(e.latitude, e.longitude),
    //       child: InkWell(
    //         onTap: () {
    //           showCustomSheet(context, e);
    //         },
    //         child: ClipOval(
    //           child: Container(
    //             height: 10,
    //             width: 10,
    //             color: e.status == "pending"
    //                 ? Colors.orange
    //                 : e.status == "completed"
    //                     ? Colors.green
    //                     : Colors.grey,
    //           ),
    //         ),
    //       ),
    //     ),
    //   );
    // }
initMapLoad();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomRight,
        children: [
          FlutterMap(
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
                initialCenter: currentLocation ?? const LatLng(0, 0),
                // Set fallback if initialPosition is null
                initialZoom: 17,
                keepAlive: true,
                minZoom: 3,
                onLongPress: (position, latLong) async {
                  debugPrint("object$position");
                  debugPrint("objec111t$latLong");
                  var place = await MapHelper().getAddressFromLatLng(
                      latLong.latitude, latLong.longitude);
                  debugPrint(
                      "place ${place?.name}, ${place?.locality}, ${place?.street}, ${place?.administrativeArea}, ${place?.subAdministrativeArea}, ${place?.country}, ${place?.postalCode},");
                }),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.app',
              ),
              // TileLayer(
              //   urlTemplate: 'https://842006cdf2134d211be68b027bf07ef7.serveo.net/geoserver/ERPNext/wms?service=WMS&version=1.1.0&request=GetMap&layers=ERPNext%3Aindia_st&bbox=68.35859%2C6.733651%2C97.46212%2C37.03473&width=737&height=768&srs=EPSG%3A404000&styles=&format=image%2Fpng',
              //   userAgentPackageName: 'com.example.app',
              //   additionalOptions: {
              //     'transparent': 'true',
              //   },
              // ),
              // PolylineLayer(
              //   polylines: [
              //     Polyline(
              //       points: [  LatLng(8.4, 68.7),
              //         LatLng(37.6, 97.25),],
              //       color: Colors.blue,
              //     ),
              //   ],
              // ),
              MarkerLayer(markers: [
                Marker(
                  point: currentLocation ?? const LatLng(0, 0),
                  //, // Placeholder marker for initial display
                  width: 80,
                  height: 80,
                  child: const Icon(Icons.location_pin, color: Colors.red),
                ),
                ...markers
              ]),
              Visibility(
                  visible: !isMapLoaded,
                  child: const Center(child: CircularProgressIndicator())),
            ],
          ),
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
              IconButton(
                  onPressed: () async {
                    showLoader(context);
                    context.read<SurveyViewModel>().getCurrentLocation();
                    context.read<SurveyViewModel>().emptyData();
                   var res= await    context.read<SurveyViewModel>().getTemplateData(context);
                   hideLoading(getCtx(context)!);
                    if(res) {
                      openScreen(addSurvey);
                    }

                  },
                  icon: Container(
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                              Responsive.padding(context, 8))),
                      padding: EdgeInsets.all(Responsive.padding(context, 4)),
                      child: const Icon(Icons.add, color: Colors.blue)))
            ],
          ),
        ],
      ),
    );
  }

  void initMapLoad() {
    MapHelper(). checkLocationPermission().then((_) async {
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
      positionStream = Geolocator.getPositionStream().listen((location) {
        currentLocation = LatLng(location.latitude, location.longitude);
      });
    });
  }
}

var mockData = {
  "data": [
    {
      "location": [13.0827, 80.2707],
      "status": "pending",
      "data": {
        "buildingName": "SSPDL",
        "street": "Anna Salai",
        "survey details": "Survey done on 2024-09-15"
      }
    },
    {
      "location": [13.0358, 80.2083],
      "status": "completed",
      "data": {
        "buildingName": "DLF IT Park",
        "street": "Ramapuram",
        "survey details": "Survey done on 2024-09-10"
      }
    },
    {
      "location": [13.0981, 80.2864],
      "status": "pending",
      "data": {
        "buildingName": "Ascendas Tech Park",
        "street": "Taramani",
        "survey details": "Survey done on 2024-10-05"
      }
    },
    {
      "location": [13.0674, 80.2376],
      "status": "pending",
      "data": {
        "buildingName": "One Indiabulls",
        "street": "Nungambakkam",
        "survey details": "Survey scheduled for 2024-10-12"
      }
    },
    {
      "location": [13.0561, 80.2577],
      "status": "progress",
      "data": {
        "buildingName": "Prince Info Park",
        "street": "Ambattur",
        "survey details": "Survey started on 2024-10-07"
      }
    }
  ]
};
