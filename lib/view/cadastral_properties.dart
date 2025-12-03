import 'dart:collection';
import 'dart:math';

import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/widgets/network_video_player.dart';
import 'package:REPAE/widgets/thumbnail_widget.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../helper/color_helper.dart';
import '../helper/dependency.dart';
import '../helper/responsive_helper.dart';
import '../model/cadestral_survey_model.dart';
import '../widgets/textfield_widget.dart';
import 'full_screen_image_slider.dart';

class CadastralProperties extends StatefulWidget {
  CadastralProperties(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("data")) {
        cadastralData = args["data"];
        locationParts = args['location'];
      }
      if (args.containsKey("selectedPolygon")) {
        selectedPolygon = args["selectedPolygon"];
      }
      if (args.containsKey("polygons")) {
        polygons = args["polygons"];
      }
      if(args.containsKey("files"))
        {
          files=args['files'];
        }
    }
  }
  List<String> locationParts = [];
  CadastralData cadastralData = CadastralData();
  Polygon? selectedPolygon;
  List<dynamic>?files;
  List<Polygon<Object>> polygons = [];

  @override
  State<CadastralProperties> createState() => _CadastralPropertiesState();
}

class _CadastralPropertiesState extends State<CadastralProperties> {
  String? cacheDirectory;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, data) {
      LatLng userLocation = (data.currentLocation) ?? const LatLng(0, 0);
      return Scaffold(
        appBar: AppBar(
          title: Text(tr("cadastralProperties"),
              style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(Responsive.padding(context, 2)),
                child: Text(widget.cadastralData.cadastralParcel ?? "",
                    style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black)),
              ),
              Stack(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.3,
                    child: StreamBuilder<Position>(
                        stream: data.currentPosition,
                        builder: (context, snapshot) {
                          final Position? position =
                              snapshot.hasData ? snapshot.data : null;
                          if (!snapshot.hasData) {
                            // toast(context, 'Location not available');
                          } else {}
                          return FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(
                                double.parse(
                                    (widget.cadastralData.latitude ?? '0')
                                        .toString()),
                                double.parse(
                                    (widget.cadastralData.longitude ?? '0')
                                        .toString()),
                              ),
                              interactionOptions: const InteractionOptions(
                                  flags: InteractiveFlag.none),
                              initialZoom: 20,
                              keepAlive: true,
                              minZoom: 2,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: "com.example.REPAE",
                                additionalOptions: {
                                  'User-Agent': 'com.example.REPAE/1.0 (phanindra.softsuave@gmail.com)',
                                },
                                tileProvider: CachedTileProvider(
                                  store: HiveCacheStore(
                                    cacheDirectory,
                                  ), // Cache duration (optional)
                                ),
                              ),
                              Stack(
                                children: [
                                  PolygonLayer(
                                    polygons: widget.polygons,
                                  ),
                                  if (widget.selectedPolygon != null)
                                    PolygonLayer(
                                      polygons: [
                                        Polygon(
                                          points:
                                              widget.selectedPolygon?.points ??
                                                  [],
                                          color: ColorHelper.biege
                                              .withValues(alpha: 0.8),
                                          label: widget.selectedPolygon?.label,
                                          labelStyle: TextStyle(
                                              color: Colors.deepPurple,
                                              fontWeight: FontWeight.w800),
                                          borderColor: Colors.deepPurple,
                                          borderStrokeWidth: 2.0,
                                        )
                                      ],
                                    ),
                                ],
                              ),
                              MarkerLayer(
                                markers: [
                                  ...(data.cadastralMapEnterpriseData
                                              ?.message ??
                                          [])
                                      .map((element) {
                                    var status =
                                        getSurveyStatus(element.status ?? "");
                                    Random random = Random();

                                    double baseLat = double.tryParse(element
                                                .cadastralParentDetails?[0]
                                                .latitude ??
                                            '0') ??
                                        0.0;
                                    double baseLon = double.tryParse(element
                                                .cadastralParentDetails?[0]
                                                .longitude ??
                                            '0') ??
                                        0.0;

                                    double latOffset =
                                        (random.nextDouble() - 0.5) *
                                            0.000180; // ±5 meters
                                    double lonOffset =
                                        (random.nextDouble() - 0.5) *
                                            0.000180; // ±5 meters

                                    return Marker(
                                      point: LatLng(baseLat + latOffset,
                                          baseLon + lonOffset),
                                      child: CircleAvatar(
                                        backgroundColor: Colors.transparent,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: getSurveyStatusColor(status),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                                color: (status ==
                                                            SurveyStatus
                                                                .supervisorRejected ||
                                                        status ==
                                                            SurveyStatus
                                                                .saidCheifRejected)
                                                    ? Colors.red
                                                    : Colors.white,
                                                width: 3), // Thin white border
                                          ),
                                          height:
                                              Responsive.padding(context, 4),
                                          width: Responsive.padding(context, 4),
                                        ),
                                      ),
                                    );
                                  }),
                                  Marker(
                                    point: LatLng(
                                      double.parse((position?.latitude ??
                                              userLocation.latitude)
                                          .toString()),
                                      double.parse((position?.longitude ??
                                              userLocation.longitude)
                                          .toString()),
                                    ),
                                    child: const Icon(Icons.location_pin,
                                        color: Colors.red),
                                  ),
                                ],
                              )
                            ],
                          );
                        }),
                  ),
                  Padding(
                    padding: EdgeInsets.all(Responsive.padding(context, 3)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: Responsive.padding(context, DeviceType.isTablet(context)? 1.7: 2),
                              vertical: Responsive.padding(context, DeviceType.isTablet(context)? 1.3:1.5)),
                          decoration: BoxDecoration(
                            color: ColorHelper
                                .biege,
                            borderRadius: BorderRadius.circular(
                                Responsive.fontSize(context, 2)),
                          ),
                          child: Text(
                              (widget.cadastralData.enterpriseIdentificationCount ?? 0) > 0 || (widget.cadastralData.enterpriseCount ?? 0) > 0 || (widget.cadastralData.isAbsenceOfEconomicActivity?.toLowerCase() =="yes") ?tr("visited"):tr("toVisit"),
                              style: FontHelper.smallStyle(
                                isTab: DeviceType.isTablet(context),
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  )
                ],
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: Responsive.padding(context, 4),
                    vertical: Responsive.padding(context, 4)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 📍 Geolocation Section
                    Row(
                      children: [
                        Icon(Icons.my_location, color: ColorHelper.textTitle),
                        SizedBox(width: 8),
                        Text(tr("addressCadastral"),
                            style: FontHelper.captionStyle(
                              isTab: DeviceType.isTablet(context),
                                color: Colors.black,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: Responsive.boxH(context, 2)),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr("latitude"),
                              style: getTextTheme(context).bodyMedium?.copyWith(
                                    color: Colors.black,
                                    fontSize: Responsive.fontSize(context,DeviceType.isTablet(context) ? 2.7: 3),
                                  ),
                            ),
                            Text(
                                (widget.locationParts[0].trim().isNotEmpty
                                        ? double.parse(
                                            widget.locationParts[0].trim())
                                        : 0.0)
                                    .toStringAsFixed(4),
                                textAlign: TextAlign.center,
                                style: FontHelper.captionStyle(
                                  isTab: DeviceType.isTablet(context),
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                        SizedBox(width: Responsive.boxW(context, 35)),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr("longitude"),
                              style: getTextTheme(context).bodyMedium?.copyWith(
                                    color: Colors.black,
                                    fontSize: Responsive.fontSize(context,DeviceType.isTablet(context) ? 2.7 :3),
                                  ),
                            ),
                            Text(
                                (widget.locationParts[1].trim().isNotEmpty
                                        ? double.parse(
                                            widget.locationParts[1].trim())
                                        : 0.0)
                                    .toStringAsFixed(4),
                                textAlign: TextAlign.center,
                                style: FontHelper.captionStyle(
                                  isTab: DeviceType.isTablet(context),
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: Responsive.boxH(context,DeviceType.isTablet(context)? 2: 4)),

                    /// 📄 Parcel Info Section
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: ColorHelper.textTitle),
                        SizedBox(width: 8),
                        Text("Informations de la parcelle Cadastrale",
                            style: FontHelper.captionStyle(
                              isTab: DeviceType.isTablet(context),
                                color: Colors.black,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: Responsive.boxH(context, 2)),

                    Text(
                      tr("cadastralParcel"),
                      style: getTextTheme(context).bodyMedium?.copyWith(
                            color: Colors.black,
                            fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 2.7 :3),
                          ),
                    ),
                    SizedBox(height: 4),
                    Text(widget.cadastralData.cadastralParcel ?? "-",
                        style: FontHelper.captionStyle(
                          isTab: DeviceType.isTablet(context),
                            color: Colors.black, fontWeight: FontWeight.bold)),

                    SizedBox(height: Responsive.boxH(context,DeviceType.isTablet(context)? 2.5: 3)),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                               "Region",
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.black,
                                      fontSize: Responsive.fontSize(context,DeviceType.isTablet(context)? 2.7 : 3),
                                    ),
                              ),
                              SizedBox(height: 4),
                              Text(widget.cadastralData.region ?? "-",
                                  style: FontHelper.captionStyle(
                                    isTab: DeviceType.isTablet(context),
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        SizedBox(width: Responsive.boxW(context, 4)),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Commune",
                                  style: getTextTheme(context)
                                      .bodyMedium
                                      ?.copyWith(
                                        color: Colors.black,
                                        fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 2.7: 3),
                                      ),
                                ),
                                SizedBox(height: 4),
                                Text(widget.cadastralData.municipality ?? "-",
                                    style: FontHelper.captionStyle(
                                        isTab: DeviceType.isTablet(context),
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: Responsive.boxH(context, DeviceType.isTablet(context) ? 2.5 : 3)),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Section",
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.black,
                                      fontSize: Responsive.fontSize(context,DeviceType.isTablet(context) ? 2.7 : 3),
                                    ),
                              ),
                              SizedBox(height: 4),
                              Text(widget.cadastralData.section ?? "-",
                                  style: FontHelper.captionStyle(
                                    isTab: DeviceType.isTablet(context),
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        SizedBox(width: Responsive.boxW(context, 4)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Lots",
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.black,
                                      fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 2.7 : 3),
                                    ),
                              ),
                              SizedBox(height: 4),
                              Text(widget.cadastralData.lots ?? "-",
                                  style: FontHelper.captionStyle(
                                      isTab: DeviceType.isTablet(context),
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: Responsive.boxH(context,DeviceType.isTablet(context) ? 2.5 : 3)),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr("Ilots"),
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.black,
                                      fontSize: Responsive.fontSize(context,DeviceType.isTablet(context) ? 2.7 : 3),
                                    ),
                              ),
                              SizedBox(height: 4),
                              Text(widget.cadastralData.ilots ?? "-",
                                  style: FontHelper.captionStyle(
                                    isTab: DeviceType.isTablet(context),
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),

                        SizedBox(width: Responsive.boxW(context, 4)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr("creation"),
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                      color: Colors.black,
                                      fontSize: Responsive.fontSize(context,DeviceType.isTablet(context)? 2.7 : 3),
                                    ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                  formatDate(DateTime.parse(widget
                                          .cadastralData.creation ??
                                      "")), // replace if you want this dynamic
                                  style: FontHelper.captionStyle(
                                    isTab: DeviceType.isTablet(context),
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),

                      ],
                    ),
                    SizedBox(height: Responsive.boxH(context,DeviceType.isTablet(context)? 3: 4)),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr("SAID"),
                                style: getTextTheme(context)
                                    .bodyMedium
                                    ?.copyWith(
                                  color: Colors.black,
                                  fontSize: Responsive.fontSize(context,DeviceType.isTablet(context)? 2.7: 3),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(widget.cadastralData.said ??"",
                                  style: FontHelper.captionStyle(
                                    isTab: DeviceType.isTablet(context),
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        SizedBox(width: Responsive.boxW(context, 4)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Médias liés",
                          style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black)
                        ),
                        if(getCtx()!.read<SurveyCubit>().state.connectionStatus==ConnectivityStatus.online)
                        GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: Responsive.padding(getCtx()!, 2),
                            mainAxisSpacing: Responsive.padding(getCtx()!, 2),
                            childAspectRatio: 0.8,
                          ),
                          itemCount: widget.files?.length ?? 0,
                          itemBuilder: (context, index) {
                            final file = widget.files![index];
                            final String fullUrl = 'https://portail.groupstrategy7.com$file';

                            final bool isVideo = file.toLowerCase().endsWith('.mp4') ||
                                file.toLowerCase().endsWith('.mov') ||
                                file.toLowerCase().endsWith('.avi') ||
                                file.toLowerCase().endsWith('.mkv');

                            return GestureDetector(
                              onTap: () {
                                openScreen(
                                  fullScreenSlider,
                                  args: LinkedHashMap.from({
                                    "images": widget.files,  // pass entire list
                                    "index": index,
                                    "isBase64": false,
                                  }),
                                );
                              },
                              child: isVideo
                                  ? VideoThumbnailWidget(videoUrl: fullUrl, radius: BorderRadius.circular(10),)
                                  : Image.network(fullUrl, fit: BoxFit.cover),
                            );
                          }
                          ,
                        )


                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
