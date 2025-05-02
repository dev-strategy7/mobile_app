import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:REPAE/model/enterprise_identification_data_model.dart';
import 'package:REPAE/widgets/elevated_button.dart';
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/widgets/custom_container_widget.dart';

import '../model/template_model.dart';


class AddSurveyScreen extends StatefulWidget {
  AddSurveyScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("data")) {
        cadastralData = args["data"];
      }
      if (args.containsKey("selectedPolygon")) {
        selectedPolygon = args["selectedPolygon"];
      }

    }
  }

  Polygon? selectedPolygon;

  CadastralData cadastralData = CadastralData();

  @override
  State<AddSurveyScreen> createState() => _AddSurveyScreenState();
}

class _AddSurveyScreenState extends State<AddSurveyScreen> {
  String? cacheDirectory;

  final _currentScreenNotifier = ValueNotifier(0);

  final _currentLocation = TextEditingController();

  ValueNotifier<String> surveyStatus = ValueNotifier("");

  int? _expandedIndex;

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
    // Return the directory path
    return cacheDir.path;
  }

@override
void initState() {
    // TODO: implement initState
    super.initState();
    showEnterpriseMarkers();

}

showEnterpriseMarkers()async{

  await getCtx()!.read<SurveyCubit>().getEnterpriseMapData(name:widget.cadastralData.name);

}


  @override
  Widget build(BuildContext context) {
    _currentLocation.text =
    "${widget.cadastralData.latitude ?? ""},${widget.cadastralData.longitude ?? ""}";
    List<String> locationParts = _currentLocation.text.split(',');
    return ValueListenableBuilder(
        valueListenable: _currentScreenNotifier,
        builder: (context, int value, _) {
          return Scaffold(
            backgroundColor: ColorHelper.white,
            appBar: AppBar(
              title: Text(
                widget.cadastralData
                    .cadastralParcel ??
                    "",
                style: getTextTheme(context)
                    .bodyLarge
                    ?.copyWith(
                  fontWeight: FontWeight.bold,
                    fontSize:
                    Responsive.fontSize(
                        context, 3)),
              ),
              centerTitle: true,
            ),
            body: BlocBuilder<SurveyCubit, SurveyState>(
                builder: (context, data) {

              List<Polygon> geoPolygons = data.geoPolygons;
              LatLng userLocation =
                  (data.currentLocation) ?? const LatLng(0, 0);

              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.3,
                    child: StreamBuilder<Position>(
                        stream: data.currentPosition,
                        builder: (context, snapshot) {
                          final Position? position =
                              snapshot.hasData
                                  ? snapshot.data
                                  : null;
                          if (!snapshot.hasData) {
                            // toast(context, 'Location not available');
                          } else {}
                          return FlutterMap(
                            options: MapOptions(
                              initialCenter: LatLng(
                                double.parse((widget.cadastralData
                                            .latitude ??
                                        '0')
                                    .toString()),
                                double.parse((widget.cadastralData
                                            .longitude ??
                                        '0')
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
                                userAgentPackageName:
                                    'com.example.app',
                                tileProvider: CachedTileProvider(
                                  store: HiveCacheStore(
                                    cacheDirectory,
                                  ), // Cache duration (optional)
                                ),
                              ),
                              PolygonLayer(
                                polygons: geoPolygons.map((polygon) {
                                  if (polygon == widget.selectedPolygon) {
                                    return Polygon(
                                      points: polygon.points,
                                      label: polygon.label,
                                      color: Colors.blue.withValues(alpha: 0.7),
                                      borderColor: Colors.black,
                                      borderStrokeWidth: 2,
                                    );
                                  }
                                  return polygon;
                                }).toList(),
                              ),
                              MarkerLayer(
                                markers: [
                                  ...(data.cadastralMapEnterpriseData?.message ?? []).map((element) {
                                    var status = getSurveyStatus(
                                        element.status ?? "");
                                    Random random = Random();

                                    double baseLat =
                                        double.tryParse(element
                                                    .cadastralParentDetails?[0]
                                                    .latitude ??
                                                '0') ??
                                            0.0;
                                    double baseLon =
                                        double.tryParse(element
                                                    .cadastralParentDetails?[0]
                                                    .longitude ??
                                                '0') ??
                                            0.0;

                                    double latOffset =
                                        (random.nextDouble() -
                                                0.5) *
                                            0.000180; // ±5 meters
                                    double lonOffset =
                                        (random.nextDouble() -
                                                0.5) *
                                            0.000180; // ±5 meters

                                    return Marker(
                                      point: LatLng(
                                          baseLat + latOffset,
                                          baseLon + lonOffset),
                                      child: CircleAvatar(
                                        backgroundColor: Colors.transparent,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color:
                                                getSurveyStatusColor(
                                                    status),
                                            borderRadius:
                                                BorderRadius
                                                    .circular(10),
                                            border: Border.all(color: (status==SurveyStatus.supervisorRejected||status==SurveyStatus.saidCheifRejected)?Colors.red:Colors.white, width: 3), // Thin white border

                                          ),
                                          height: Responsive.padding(context, 4),
                                          width: Responsive.padding(context, 4),
                                        ),
                                      ),
                                    );
                                  }),
                                  Marker(
                                    point: LatLng(
                                      double.parse((position
                                                  ?.latitude ??
                                              userLocation.latitude)
                                          .toString()),
                                      double.parse(
                                          (position?.longitude ??
                                                  userLocation
                                                      .longitude)
                                              .toString()),
                                    ),
                                    child: const Icon(
                                        Icons.location_pin,
                                        color: Colors.red),
                                  ),
                                ],
                              )
                            ],
                          );
                        }),
                  ),
                  Container(
                    padding: EdgeInsets.all(Responsive.padding(context, 4)),
                    alignment: Alignment.topLeft, // Align content to top-left
                    color: ColorHelper.biege2,     // Set background color
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start, // Align children to start horizontally
                      children: [
                        Text(
                          "Propriétés de la parcelle cadastrale",
                          style: FontHelper.titleStyle(color: Colors.black),
                        ),
                        Text(
                          widget.cadastralData.name ?? "",
                          style: FontHelper.captionStyle(
                            fontWeight: FontWeight.w500,
                            color: ColorHelper.textTitle,
                          ),
                        ),
                        Text(
                          'Section: ${widget.cadastralData.section ?? ""}',
                          style: FontHelper.captionStyle(
                            fontWeight: FontWeight.w500,
                            color: ColorHelper.textTitle,
                          ),
                        ),
                        Text(
                          'LOTS: ${widget.cadastralData.lots ?? ""}',
                          style: FontHelper.captionStyle(
                            fontWeight: FontWeight.w500,
                            color: ColorHelper.textTitle,
                          ),
                        ),
                        Text(
                          'ILOTS: ${widget.cadastralData.ilots ?? ":-"}',
                          style: FontHelper.captionStyle(
                            fontWeight: FontWeight.w500,
                            color: ColorHelper.textTitle,
                          ),
                        ),
                        Text(
                          'Parcelle cadastrale: ${widget.cadastralData.cadastralParcel ?? ""}',
                          style: FontHelper.captionStyle(
                            fontWeight: FontWeight.w500,
                            color: ColorHelper.textTitle,
                          ),
                        ),
                        Text(
                          'Date de création : ${formatDate(
                              (widget.cadastralData.creation != null && widget.cadastralData.creation!.isNotEmpty)
                                  ? DateTime.parse(widget.cadastralData.creation!)
                                  : DateTime.now()
                          )}',
                          style: FontHelper.captionStyle(
                            fontWeight: FontWeight.w500,
                            color: ColorHelper.textTitle,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: MyButton(
                            height: Responsive.boxH(context, 5),
                            width: Responsive.boxW(context, 90),
                            borderColor: ColorHelper.borderButton,
                            onPressed: () {
                              openScreen(properties,
                                  args: LinkedHashMap.from({
                                    "data": widget.cadastralData,
                                    "location": locationParts
                                  }));
                            },
                            child:  Text(tr("cadastralProperties"),style: FontHelper.titleStyle(color: ColorHelper.buttonBrown),)
                          ),
                        ),
                      ],
                    ),
                  ),
                  detailsWidget(context),
                ],
              );
            }),
          );
        });
  }

  detailsWidget(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
      builder: (context, data) {
        final nonEnterpriseItems = (data.list ?? []).where((item) => item is! EnterPriseData).toList();
        final enterpriseItems = (data.list ?? []).whereType<EnterPriseData>().toList();

        return ListView(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: Responsive.boxH(context, 3),
            ),

            Padding(
              padding:
                  EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Building Name
                  MyButton(
                    gradient: LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                    height: Responsive.boxH(context, 5),
                    width: Responsive.boxW(context, 90),
                    borderColor: ColorHelper.borderButton,
                    onPressed: () {
                      context.read<SurveyCubit>().addEnterPrise();
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.add, color: ColorHelper.white),
                        SizedBox(width: Responsive.boxW(context, 2)),
                        Text(tr("addCompany"), style: FontHelper.titleStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: ColorHelper.borderButton,
                      ),
                      borderRadius: BorderRadius.circular(Responsive.padding(context, 5)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Responsive.padding(context, 5)),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          onExpansionChanged: (expanded) {
                            setState(() {
                              _expandedIndex = expanded ? 0 : null;
                            });
                          },
                          backgroundColor: Colors.white,
                          collapsedBackgroundColor: Colors.white,
                          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                          childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Image.asset(
                            'assets/icon/enterprise_eye.png', // Update the path if different
                            width: Responsive.boxW(context, 9),
                            height:  Responsive.boxH(context, 9),
                            fit: BoxFit.contain,
                          ),
                          title: const Center(
                            child: Text(
                              'Entreprise(s) identifiée(s)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${nonEnterpriseItems.length}',
                                style: FontHelper.titleStyle(color: Colors.black),
                              ),
                              const SizedBox(width: 4),
                              AnimatedRotation(
                                turns: _expandedIndex == 0 ? 0.5 : 0.0,
                                duration: const Duration(milliseconds: 200),
                                child: const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          children: [
                            ListView.builder(
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              itemCount: nonEnterpriseItems.length,
                              itemBuilder: (context, index) {
                                final item = nonEnterpriseItems[index];
                                final detail = item?.identifyFormPostData?['detail'];
                                final hasName = detail != null && detail['name'] != null;

                                return Padding(
                                  padding: EdgeInsets.all(
                                     Responsive.padding(context, 3)),
                                  child: hasName
                                      ? InkWell(
                                    onTap: () {
                                      openScreen(
                                        verifiedEnterprise,
                                        args: LinkedHashMap.from({
                                          "data": data.identificationEnterPriseData?.data
                                              ?.firstWhere(
                                                (entry) =>
                                            entry.nameOrTradeName ==
                                                item.companyName,
                                            orElse: () => IdentificationEnterPrise(),
                                          )
                                        }),
                                      );
                                    },
                                    child: CustomContainerWidget(
                                      enterpriseModifyDate:formatDate(DateTime.parse(item.identifyFormPostData['detail']['modified'])).toString(),
                                      enterpriseCreateDate:formatDate(DateTime.parse(item.identifyFormPostData['detail']['creation'])).toString() ,
                                      color: ColorHelper.white,
                                      enterpriseName: item.companyName ?? "",
                                      enterpriseID: item.identifyFormPostData['detail']['name'] ,
                                      validated: true,
                                    ),
                                  )
                                      : Container(),
                                );
                              },
                            ),
                          ],
                        ),
                      )
                    )),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: ColorHelper.borderButton,
                      ),
                      borderRadius: BorderRadius.circular(Responsive.padding(context, 5)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Responsive.padding(context, 5)),
                      child: ExpansionTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Responsive.padding(context, 5)),
                          side: BorderSide(color: Colors.transparent),
                        ),
                        backgroundColor: Colors.white,
                        collapsedBackgroundColor: Colors.white,
                        onExpansionChanged: (expanded) {
                          setState(() {
                            _expandedIndex = expanded ? 1 : null;
                          });
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${data.list?.length ?? 0}',
                              style: FontHelper.titleStyle(color: Colors.black),
                            ),
                            SizedBox(width: 4),
                            AnimatedRotation(
                              turns: _expandedIndex == 1 ? 0.5 : 0.0,
                              duration: Duration(milliseconds: 200),
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                        leading: Image.asset(
                          'assets/icon/enterprise_icon.png',
                          width: Responsive.boxW(context, 9),
                          height:  Responsive.boxH(context, 9),
                          fit: BoxFit.contain,
                        ),
                        title: Center(
                          child: Text(
                            'Entreprise(s) contrôlée(s)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                        children: [
                          ListView.builder(
                            physics: NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: enterpriseItems.length,
                            itemBuilder: (context, index) {
                              final item = enterpriseItems[index];

                              final detail = item.formPostData?['detail'];
                              var status;
                              if (detail != null) {
                                status = getSurveyStatus(detail['status'] ?? "");
                              }

                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: Responsive.padding(context, 2),
                                ),
                                child: (item.identifyFormPostData?['detail']?['name'] != null)
                                    ? InkWell(
                                  onTap: () {
                                    openScreen(verifiedEnterprise,
                                        args: LinkedHashMap.from({
                                          "data": data.identificationEnterPriseData?.data?.firstWhere(
                                                (e) =>
                                            e.nameOrTradeName == item.companyName,
                                            orElse: () => IdentificationEnterPrise(),
                                          )
                                        }));
                                  },
                                  child: CustomContainerWidget(
                                    color: ColorHelper.white,
                                    enterpriseID: item.companyName ?? "",
                                    validated: true,
                                  ),
                                )
                                    : InkWell(
                                  onTap: () {
                                    String? access = getPermission(
                                      context.read<AuthCubit>().state.userData?.data?.name ?? "",
                                      context.read<AuthCubit>().state.userData?.data?.roles ?? [],
                                      status,
                                      detail?['name'],
                                    );

                                    if (access == 'write') {
                                      openScreen(enterpriseDetails,
                                          args: LinkedHashMap.from({
                                            "enterPriseData": item,
                                            "data": widget.cadastralData,
                                            "index": index,
                                            "status": status
                                          }));
                                    } else if (access == 'read') {
                                      openScreen(cadastralPage,
                                          args: LinkedHashMap.from({
                                            "data": data.enterPriseData?.data?.firstWhere(
                                                  (e) => e.nameOrBusinessName == item.companyName,
                                              orElse: () => EnterPrise(),
                                            )
                                          }));
                                    } else {
                                      debugPrint("NO ENTERPRISE DATA FOUND");
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: CustomContainerWidget(
                                      color: ColorHelper.white,
                                      enterpriseName: detail?['name'],
                                      status: detail?['status'] ?? tr('Pending Verification'),
                                      enterpriseCreateDate: formatDate(detail?['creation'] != null
                                          ? DateTime.parse(detail?['creation'])
                                          : DateTime.now()),
                                      enterpriseModifyDate: formatDate(detail?['modified'] != null
                                          ? DateTime.parse(detail?['modified'])
                                          : DateTime.now()),
                                      enterpriseID: item?.companyName ?? "",
                                      unSaved: item?.identifyFormPostData?['detail']?['unsaved'] ??
                                          item?.formPostData?['detail']?['unsaved'],
                                      validated: item?.identifyFormPostData?['detail']?['name'] != null,
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          color: getSurveyStatusColor(status ?? SurveyStatus.issue),
                                          borderRadius:
                                          BorderRadius.circular(Responsive.boxW(context, 5)),
                                          border: Border.all(
                                            color: (status == SurveyStatus.supervisorRejected ||
                                                status == SurveyStatus.saidCheifRejected)
                                                ? Colors.red
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                        height: 12,
                                        width: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                        ],
                      ),
                    ),
                  )

              ],
            ),
            )],
        );
      },
    );
  }
}
