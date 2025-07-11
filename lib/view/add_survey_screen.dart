import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:REPAE/model/enterprise_identification_data_model.dart';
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

    return DefaultTabController(
      length: 2, // Number of tabs
      child: ValueListenableBuilder(
          valueListenable: _currentScreenNotifier,
          builder: (context, int value, _) {
            return Scaffold(
              backgroundColor: ColorHelper.limeGreen,
              appBar: AppBar(
                title: Text(
                  tr("addSurvey"),
                  style: getTextTheme(context).bodyLarge?.copyWith(
                      fontSize: Responsive.fontSize(getCtx()!, 4),
                      color: ColorHelper.textTitle),
                ),
                centerTitle: true,
              ),
              body: BlocBuilder<SurveyCubit, SurveyState>(
                  builder: (context, data) {

                List<Polygon> geoPolygons = data.geoPolygons;
                LatLng userLocation =
                    (data.currentLocation) ?? const LatLng(0, 0);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                flex: 2,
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
                                          // initialCenter:LatLng(position?.latitude??userLocation.latitude, position?.longitude??userLocation.longitude),
                                          interactionOptions:
                                              const InteractionOptions(
                                                  flags: InteractiveFlag.none),
                                          // Set fallback if initialPosition is null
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
                                          PolygonLayer(
                                            polygons: geoPolygons.map((polygon) {
                                              // Highlight the selected polygon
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
                                          ),// Add parsed polygons layer

                                          MarkerLayer(
                                            markers: [
                                              ...(data.cadastralMapEnterpriseData?.message ?? []).map((element) {
                                                var status = getSurveyStatus(
                                                    element.status ?? "");
                                                Random random = Random();

                                                // Convert latitude & longitude to double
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

                                                // Generate small random offset (~5 meters, converted to lat/lon degrees)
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
                              Padding(
                                padding: EdgeInsets.all(
                                    Responsive.padding(context, 2)),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: Responsive.boxW(context, 2),
                                          ),
                                          Text(
                                            widget.cadastralData
                                                    .cadastralParcel ??
                                                "",
                                            style: getTextTheme(context)
                                                .bodyMedium
                                                ?.copyWith(
                                                    fontSize:
                                                        Responsive.fontSize(
                                                            context, 3)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                height: Responsive.boxW(context, 2),
                              ),
                              Flexible(flex: 3, child: detailsWidget(context))
                            ],
                          ),
                        ),
                        // (data.getTemplateProcessState != ProcessState.loading)
                        //     ? BottomSheetActionWidget(onCancel: () {
                        //         back();
                        //       }, onSave: () async {
                        //         if ((data.list ?? []).isNotEmpty) {
                        //
                        //               // try {
                        //               //   var createRes = await context
                        //               //       .read<SurveyCubit>()
                        //               //       .createSurvey(widget.cadastralData,
                        //               //           surveyStatus.value);
                        //               //
                        //               //   if (createRes) {
                        //               //     back();
                        //               //   }
                        //               // } catch (e) {
                        //               //   debugPrint(e.toString());
                        //               // }
                        //
                        //               try {
                        //                 if (context
                        //                         .read<SurveyCubit>()
                        //                         .state
                        //                         .selectedForm ==
                        //                     1 ) {
                        //                   if ((data.list ?? []).isNotEmpty) {
                        //                     if ((data.list?.firstOrNull
                        //                         ?.identifyFormPostData?[
                        //                     'detail'] ??
                        //                         {})
                        //                         .isNotEmpty) {
                        //
                        //                       var saveRes = await context
                        //                           .read<SurveyCubit>()
                        //                           .saveIdentitySurvey(
                        //                           widget.cadastralData);
                        //
                        //                       if (saveRes != null && saveRes!=false) {
                        //
                        //                         back();
                        //                         toast(getCtx()!,
                        //                             tr("surveyIdentificationSavedSuccessfully"),
                        //                             isError: false);
                        //                       }
                        //                     }else {
                        //                       toast(context, tr("pleaseAddAllRequiredField"),
                        //                           isError: true);
                        //                     }
                        //                   }
                        //                 } else {
                        //                   if ( (context
                        //                       .read<SurveyCubit>()
                        //                       .state
                        //                       .selectedForm !=null)  && (data.list?.firstOrNull
                        //                       ?.formPostData?[
                        //                   'detail'] ??
                        //                       {}).isNotEmpty) {
                        //                   var saveRes = await context
                        //                       .read<SurveyCubit>()
                        //                       .saveSurvey(widget.cadastralData,
                        //                           surveyStatus.value);
                        //
                        //                   if (saveRes != null) {
                        //                     back();
                        //                     toast(getCtx()!,
                        //                         tr("surveySavedSuccessfully"),
                        //                         isError: false);
                        //                   }
                        //                   }else {
                        //                     toast(context, tr("pleaseAddAllRequiredField"),
                        //                         isError: true);
                        //                   }
                        //                 }
                        //
                        //               } catch (e) {
                        //                 debugPrint(e.toString());
                        //               }
                        //
                        //
                        //         } else {
                        //           toast(context,
                        //               tr("pleaseAddAtleastOneEnterprise"),
                        //               isError: true);
                        //         }
                        //       })
                        //     : Text(tr("dataSync"))
                      ],
                    ),
                  ],
                );
              }),
            );
          }),
    );
  }

  detailsWidget(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
      builder: (context, data) {
        _currentLocation.text =
            "${widget.cadastralData.latitude ?? ""},${widget.cadastralData.longitude ?? ""}";
        List<String> locationParts = _currentLocation.text.split(',');

        return Padding(
          padding:
              EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Building Name
                InkWell(
                    onTap: () {
                      openScreen(properties,
                          args: LinkedHashMap.from({
                            "data": widget.cadastralData,
                            "location": locationParts
                          }));
                    },
                    child: CustomContainerWidget(
                        color: ColorHelper.white,
                        text: tr("cadastralProperties"))),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),

                InkWell(
                  onTap: () {
                    context.read<SurveyCubit>().addEnterPrise();
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: Responsive.padding(context, 10),
                        vertical: Responsive.padding(
                            context, 4)), // Adjust padding as needed
                    decoration: BoxDecoration(
                      color: ColorHelper.white,
                      border: Border.all(
                          color: ColorHelper.cyan), // Optional border color
                      borderRadius: BorderRadius.circular(8), // Rounded corners
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            // mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add,
                                  color: ColorHelper.orangeButton),
                              SizedBox(width: Responsive.boxW(context, 2)),
                            ],
                          ),
                          Text(
                            tr("addCompany"),
                            style: getTextTheme(context).bodyLarge?.copyWith(
                                  fontSize: Responsive.fontSize(context, 3),
                                  color: ColorHelper.text,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: data.list?.length,
                  shrinkWrap: true,
                  // Ensure ListView adapts to its content size
                  itemBuilder: (context, index) {
                    var status;
                    if (data.list?[index]?.formPostData?['detail'] != null) {
                      status = getSurveyStatus(data.list?[index]
                              ?.formPostData?['detail']?['status'] ??
                          "");
                    }

                    if ((data.list ?? []).isNotEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: Responsive.padding(context, 2),
                        ),
                        child: (data.list?[index]
                                        ?.identifyFormPostData?['detail'] !=
                                    null) &&
                                (data.list?[index]
                                            ?.identifyFormPostData?['detail']
                                        ?['name'] !=
                                    null)
                            ? InkWell(
                                onTap: () {
                                  openScreen(verifiedEnterprise,
                                      args: LinkedHashMap.from({
                                        "data": data
                                            .identificationEnterPriseData?.data
                                            ?.firstWhere(
                                                (item) =>
                                                    item.nameOrTradeName ==
                                                    data.list?[index]
                                                        .companyName,
                                                orElse: () =>
                                                    IdentificationEnterPrise())
                                      }));
                                },
                                child: CustomContainerWidget(
                                  color: ColorHelper.white,
                                  text: data.list![index].companyName ?? "",
                                  validated: (data.list![index]
                                              .identifyFormPostData?['detail']
                                          ?['name'] !=
                                      null),
                                ))
                            : InkWell(
                                onTap: () {
                                  String? access = getPermission(
                                      (context
                                              .read<AuthCubit>()
                                              .state
                                              .userData
                                              ?.data
                                              ?.name) ??
                                          "",
                                      context
                                              .read<AuthCubit>()
                                              .state
                                              .userData
                                              ?.data
                                              ?.roles ??
                                          [],
                                      status, data.list?[index]?.formPostData?['detail']['name']);

                                  if (access == 'write') {
                                    openScreen(enterpriseDetails,
                                        args: LinkedHashMap.from({
                                          "enterPriseData": data.list![index],
                                          "data": widget.cadastralData,
                                          "index": index,
                                          "status": status
                                        }));
                                  } else if (access == 'read') {
                                    openScreen(cadastralPage,
                                        args: LinkedHashMap.from({
                                          "data": data.enterPriseData?.data
                                              ?.firstWhere(
                                                  (item) =>
                                                      item.nameOrBusinessName ==
                                                      data.list?[index]
                                                          .companyName,
                                                  orElse: () => EnterPrise())
                                        }));
                                  } else {
                                    debugPrint("NO ENTERPRISE DATA FOUND");
                                  }
                                },
                                child: CustomContainerWidget(
                                  isEnterprise: true,
                                  color: ColorHelper.cyan,
                                  enterpriseName:  data.list?[index]?.formPostData?['detail']['name'],
                                  status: data.list?[index]?.formPostData?['detail']['status']??tr('Pending Verification'),
                                  enterpriseCreateDate: formatDate((data.list?[index]?.formPostData?['detail']['creation'] != null) ? DateTime.parse(data.list?[index]?.formPostData?['detail']['creation'] ?? "") : DateTime.now()),
                                  enterpriseModifyDate:  formatDate((data.list?[index]?.formPostData?['detail']['modified'] != null) ? DateTime.parse(data.list?[index]?.formPostData?['detail']['modified'] ?? "") : DateTime.now()),
                                  text: data.list![index].companyName ?? "",
                                  unSaved: data.list?[index]
                                              ?.identifyFormPostData?['detail']
                                          ?['unsaved'] ??
                                      data.list?[index]?.formPostData?['detail']
                                          ?['unsaved'],
                                  validated: (data.list![index]
                                              .identifyFormPostData?['detail']
                                          ?['name'] !=
                                      null),
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      color: getSurveyStatusColor(status??SurveyStatus.issue),
                                      borderRadius: BorderRadius.circular(Responsive.boxW(context, 5)),
                                      border: Border.all(color: (status==SurveyStatus.supervisorRejected||status==SurveyStatus.saidCheifRejected)?Colors.red:Colors.transparent, width: 2), // Thin white border
                                    ),
                                    height: 12,
                                    width: 12,
                                  ),
                                )),
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  },
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
