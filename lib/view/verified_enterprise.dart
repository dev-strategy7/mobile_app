import 'dart:collection';
import 'dart:math';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/enterprise_identification_data_model.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../bloc/survey_cubit.dart';

class VerifiedEnterprise extends StatelessWidget {
  VerifiedEnterprise(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey('data')) {
        enterPrise = args['data'];
      }
      if (args.containsKey('cadastralData')) {
        cadastralData = args['cadastralData'];
      }
      if (args.containsKey('polygons')) {
        polygons = args['polygons'];
      }
      if (args.containsKey('selectedPolygon')) {
        selectedPolygon = args['selectedPolygon'];
      }
    }
  }
  CadastralData cadastralData = CadastralData();
  List<Polygon<Object>> polygons = [];
  Polygon? selectedPolygon;
  IdentificationEnterPrise enterPrise = IdentificationEnterPrise();
  String? cacheDirectory;
  @override
  Widget build(BuildContext context) {
    LatLng userLocation =
        (getCtx()!.read<SurveyCubit>().state.currentLocation) ??
            const LatLng(0, 0);
    return SafeArea(
      bottom: true,
      top: false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
      child: Scaffold(
          appBar: AppBar(
            title: Text(cadastralData.cadastralParcel ?? "",
                style: FontHelper.bodyStyle(color: Colors.black)),
            centerTitle: true,
          ),
          body: (enterPrise.toJson().isNotEmpty)
              ? SingleChildScrollView(
                  child: Column(
                      // IdentificationEnterPrise enterPrise =
                      //     data.identificationEnterPriseData?.data?[index] ?? IdentificationEnterPrise();
                      children: [
                        Padding(
                          padding:
                              EdgeInsets.all(Responsive.padding(context, 2)),
                          child: Text(enterPrise.nameOrTradeName ?? "",
                              style:
                                  FontHelper.titleStyle(color: Colors.black)),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.3,
                          child: Stack(
                            children: [
                              StreamBuilder<Position>(
                                  stream: getCtx()!
                                      .read<SurveyCubit>()
                                      .state
                                      .currentPosition,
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
                                              (cadastralData.latitude ?? '0')
                                                  .toString()),
                                          double.parse(
                                              (cadastralData.longitude ?? '0')
                                                  .toString()),
                                        ),
                                        interactionOptions:
                                            const InteractionOptions(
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
                                              polygons: polygons,
                                            ),
                                            if (selectedPolygon != null)
                                              PolygonLayer(
                                                polygons: [
                                                  Polygon(
                                                    points:
                                                        selectedPolygon?.points ??
                                                            [],
                                                    color: ColorHelper.biege
                                                        .withValues(alpha: 0.8),
                                                    label: selectedPolygon?.label,
                                                    labelStyle: TextStyle(
                                                        color: Colors.deepPurple,
                                                        fontWeight:
                                                            FontWeight.w800),
                                                    borderColor: Colors.deepPurple,
                                                    borderStrokeWidth: 2.0,
                                                  )
                                                ],
                                              ),
                                          ],
                                        ),
                                        MarkerLayer(
                                          markers: [
                                            ...(getCtx()!
                                                        .read<SurveyCubit>()
                                                        .state
                                                        .cadastralMapEnterpriseData
                                                        ?.message ??
                                                    [])
                                                .map((element) {
                                              var status = getSurveyStatus(
                                                  element.status ?? "");
                                              Random random = Random();

                                              double baseLat = double.tryParse(element
                                                          .cadastralParentDetails?[
                                                              0]
                                                          .latitude ??
                                                      '0') ??
                                                  0.0;
                                              double baseLon = double.tryParse(element
                                                          .cadastralParentDetails?[
                                                              0]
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
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: getSurveyStatusColor(
                                                          status),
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
                                                          width:
                                                              3), // Thin white border
                                                    ),
                                                    height: Responsive.padding(
                                                        context, 4),
                                                    width: Responsive.padding(
                                                        context, 4),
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
                              Positioned(child:Padding(
                                padding: EdgeInsets.all(Responsive.padding(context, 3)),
                                child: Container(
                                      padding: EdgeInsets.symmetric( horizontal:
                                      Responsive.padding(context, DeviceType.isTablet(context)? 1.5 : 2),
                                          vertical:
                                          Responsive.padding(context, DeviceType.isTablet(context)? 1 : 1.5)),
                                      decoration: BoxDecoration(
                                        color: Colors.white, // White background for the second tag
                                        borderRadius: BorderRadius.circular(Responsive.fontSize(context, 2)),
                                      ),
                                      child: Text(
                                        'Identifié',
                                        style: FontHelper.smallStyle(
                                          color: Colors.black,
                                          isTab: DeviceType.isTablet(context),
                                          fontWeight: FontWeight.bold,
                                        ),)))
                                ),
                            ],
                          ),
                        ),
                        _buildKeyValueRow("Adresse de l'entreprise",
                            cadastralData.cadastralParcelAddress),
                        _buildKeyValueRow("Latitude", cadastralData.latitude),
                        _buildKeyValueRow("Longitude", cadastralData.longitude),
                        _buildKeyValueRow("Région", enterPrise.region),
                        _buildKeyValueRow("Commune", enterPrise.municipality),
                        _buildKeyValueRow("Section", enterPrise.section),
                        _buildKeyValueRow("Ilot", enterPrise.ilot),
                        _buildKeyValueRow("Lot", enterPrise.lot),
                        _buildKeyValueRow("Numéro de parcelle cadastrale",
                            enterPrise.cadastralParcelNumber),
                        _buildKeyValueRow("Nom ou raison sociale",
                            enterPrise.nameOrTradeName),
                        _buildKeyValueRow("Situation géographique",
                            enterPrise.geographicalLocation),
                        _buildKeyValueRow(
                            "Autres information", enterPrise.otherInformation),
                        _buildKeyValueRow(
                            "Nature du terrain", enterPrise.typeOfLand),
                        _buildKeyValueRow("Numéro PADA", enterPrise.padaNumber),
                        _buildKeyValueRow(
                            "Numéro de porte", enterPrise.doorNumber),
                        _buildKeyValueRow("Nature du local occupé",
                            enterPrise.typeOfOccupiedPremises),
                        _buildKeyValueRow("Numéro d'immeuble",
                            enterPrise.buildingNumber?.toString()),
                        _buildKeyValueRow(
                            "Niveau (RDC, R+1, ..., R+10, etc.)",
                            enterPrise.levelGroundFloor1stFloor10thFloorEtc
                                ?.toString()),
                        _buildKeyValueRow("Nom ou raison sociale",
                            enterPrise.nameOrTradeName1),
                        _buildKeyValueRow(
                            "Adresse e-mail", enterPrise.emailAddress),
                        _buildKeyValueRow("Date et heure du rendez-vous",
                            enterPrise.dateAndTimeOfTheAppointment),
                        _buildKeyValueRow("Numéro de téléphone du répondant",
                            enterPrise.respondentsPhoneNumber),
                        _buildKeyValueRow("Numéro de téléphone du dirigeant",
                            enterPrise.managersPhoneNumber),
                        _buildAttachField("Photos et images", enterPrise.files),
                      ]),
                )
              : SizedBox(
                  height: MediaQuery.of(context)
                      .size
                      .height, // Take full available height
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      // Center vertically
                      crossAxisAlignment: CrossAxisAlignment.center,
                      // Center horizontally
                      children: [
                        Text(
                          tr('noEnterpriseData'),
                          textAlign:
                              TextAlign.center, // Align text in the center
                          style: getTextTheme(context).bodyMedium?.copyWith(
                              fontSize: Responsive.fontSize(
                                  context, 3)), // Customize font size if needed
                        ),
                      ],
                    ),
                  ),
                )),
    );
  }
}

Widget _buildKeyValueRow(String title, String? value) {
  if (value == null || value.isEmpty) return const SizedBox.shrink();

  return Container(
    // padding: EdgeInsets.symmetric(),
    width: double.infinity,
    child: Padding(
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.padding(getCtx()!, 5),
          vertical: Responsive.padding(getCtx()!, 3.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr(title),
              style: FontHelper.captionStyle(
                  color: ColorHelper.editIcon, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value,
              style: FontHelper.smallStyle(
                  color: ColorHelper.editIcon,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 0.4)),
        ],
      ),
    ),
  );
}

Widget _buildAttachField(String title, List<dynamic>? files) {
  // Return empty container if no files
  if (files == null || files.isEmpty) {
    return Container();
  }

  return Padding(
    padding: EdgeInsets.symmetric(
        horizontal: Responsive.padding(getCtx()!, 5),
        vertical: Responsive.padding(getCtx()!, 3.5)),
    child: Column(
      crossAxisAlignment:
          CrossAxisAlignment.start, // Align everything to the left
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: Responsive.padding(getCtx()!, 1),
            bottom: Responsive.padding(getCtx()!, 3),
          ),
          child: Text("Médias liés",
              style: FontHelper.captionStyle(
                  color: ColorHelper.editIcon, fontWeight: FontWeight.bold)),
        ),
        // Grid layout for files
        GridView.builder(
          physics:
              NeverScrollableScrollPhysics(), // Prevents scrolling within the grid
          shrinkWrap: true, // Important to make it work inside a Column
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, // Number of items per row
            crossAxisSpacing: Responsive.padding(getCtx()!, 2),
            mainAxisSpacing: Responsive.padding(getCtx()!, 2),
            childAspectRatio: 0.8, // Adjust based on your needs (width/height)
          ),
          itemCount: files.length,
          itemBuilder: (context, index) {
            final file = files[index];
            final imageWidget = file['netImg'] != null
                ? Image.memory(
                    file['netImg'],
                    width: double.infinity,
                    height: Responsive.screenW(getCtx()!, 15),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.file_present_sharp,
                      size: 50,
                      color: Colors.grey,
                    ),
                  )
                : Image.network(
                    'https://portail.groupstrategy7.com${file['file_url']}',
                    width: double.infinity,
                    height: Responsive.screenW(getCtx()!, 15),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.file_present_sharp,
                      size: 50,
                      color: Colors.grey,
                    ),
                  );

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Card(
                    elevation: 3.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          Responsive.padding(getCtx()!, 1)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                          Responsive.padding(getCtx()!, 1)),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        child: imageWidget,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: 5,
                    left: Responsive.padding(getCtx()!, 1),
                  ),
                  child: Text(
                    file['file_name'] ?? 'Unnamed File',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: Responsive.fontSize(getCtx()!, 2.8),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    ),
  );
}
