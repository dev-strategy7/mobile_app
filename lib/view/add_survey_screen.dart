import 'dart:collection';
import 'dart:io';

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
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/service/connectivity_service.dart';
import 'package:REPAE/widgets/bottom_sheet_action_widget.dart';
import 'package:REPAE/widgets/custom_container_widget.dart';
import 'package:REPAE/widgets/textfield_widget.dart';

class AddSurveyScreen extends StatefulWidget {
  AddSurveyScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("data")) {
        cadastralData = args["data"];
      }
    }
  }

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
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: ValueListenableBuilder(
          valueListenable: _currentScreenNotifier,
          builder: (context, int value, _) {
            var status = getSurveyStatus(
                (widget.cadastralData.status ?? "").toLowerCase());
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
                                          initialZoom: 19,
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
                                              polygons:
                                                  geoPolygons), // Add parsed polygons layer

                                          MarkerLayer(markers: [
                                            Marker(
                                                point: LatLng(
                                                  double.parse((widget
                                                              .cadastralData
                                                              .latitude ??
                                                          '0')
                                                      .toString()),
                                                  double.parse((widget
                                                              .cadastralData
                                                              .longitude ??
                                                          '0')
                                                      .toString()),
                                                ),
                                                // point:LatLng(position?.latitude??userLocation.latitude, position?.longitude??userLocation.longitude),

                                                child: CircleAvatar(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                        color:
                                                            getSurveyStatusColor(
                                                                status),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10)),
                                                    height: 20,
                                                    width: 20,
                                                  ),
                                                )),
                                            Marker(
                                              point: LatLng(
                                                double.parse((position
                                                            ?.latitude ??
                                                        userLocation.latitude)
                                                    .toString()),
                                                double.parse((position
                                                            ?.longitude ??
                                                        userLocation.longitude)
                                                    .toString()),
                                              ),
                                              child: const Icon(
                                                  Icons.location_pin,
                                                  color: Colors.red),
                                            ),
                                          ])
                                        ],
                                      );
                                    }),
                              ),
                              // Expanded(
                              //   flex: 1,
                              //   child: CustomTabWidget(
                              //     onChange: (value) {
                              //       _currentScreenNotifier.value = value;
                              //     },
                              //   ),
                              // ),
                              ValueListenableBuilder(
                                  valueListenable: surveyStatus,
                                  builder: (context, value, _) {
                                    return Padding(
                                      padding: EdgeInsets.all(
                                          Responsive.padding(context, 2)),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                      color: surveyStatus
                                                              .value.isNotEmpty
                                                          ? getSurveyStatusColor(surveyStatus
                                                                      .value ==
                                                                  "Complété"
                                                              ? SurveyStatus
                                                                  .completed
                                                              : SurveyStatus
                                                                  .inProgress)
                                                          : getSurveyStatusColor(
                                                              status),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10)),
                                                  height: 20,
                                                  width: 20,
                                                ),
                                                SizedBox(
                                                  width: Responsive.boxW(
                                                      context, 2),
                                                ),
                                                Text(
                                                  widget.cadastralData
                                                          .cadastralParcel ??
                                                      "",
                                                  style: getTextTheme(context)
                                                      .bodyMedium
                                                      ?.copyWith(
                                                          fontSize: Responsive
                                                              .fontSize(
                                                                  context, 3)),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Padding(
                                            padding: EdgeInsets.only(
                                              right:
                                                  Responsive.boxW(getCtx()!, 2),
                                            ),
                                            child: PopupMenuButton<String>(
                                              style: const ButtonStyle(),
                                              onSelected: (String value) {
                                                surveyStatus.value = value;
                                              },
                                              itemBuilder:
                                                  (BuildContext context) =>
                                                      <PopupMenuEntry<String>>[
                                                PopupMenuItem<String>(
                                                  value: 'Complété',
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        decoration: BoxDecoration(
                                                            color: getSurveyStatusColor(
                                                                SurveyStatus
                                                                    .completed),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        10)),
                                                        height: 20,
                                                        width: 20,
                                                      ),
                                                      const SizedBox(
                                                        width: 8,
                                                      ),
                                                      Text(
                                                        tr('completed'),
                                                        style: getTextTheme(
                                                                context)
                                                            .bodyMedium
                                                            ?.copyWith(
                                                                fontSize: Responsive
                                                                    .fontSize(
                                                                        context,
                                                                        2)),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                              child: const Icon(
                                                  Icons.more_vert_rounded),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                              SizedBox(
                                height: Responsive.boxW(context, 2),
                              ),

                              Flexible(flex: 3, child: detailsWidget(context))
                            ],
                          ),
                        ),
                        (data.getTemplateProcessState != ProcessState.loading)
                            ? BottomSheetActionWidget(onCancel: () {
                                back();
                              }, onSave: () async {
                                if ((data.list ?? []).isNotEmpty) {

                                    if (surveyStatus.value.isNotEmpty) {
                                      try {
                                        var createRes = await context
                                            .read<SurveyCubit>()
                                            .createSurvey(widget.cadastralData,
                                                surveyStatus.value);

                                        if (createRes) {
                                          back();
                                        }
                                      } catch (e) {
                                        debugPrint(e.toString());
                                      }
                                    } else {
                                      try {
                                        if (context
                                                .read<SurveyCubit>()
                                                .state
                                                .selectedForm ==
                                            1 ) {
                                          if ((data.list ?? []).isNotEmpty) {
                                            if ((data.list?.firstOrNull
                                                ?.identifyFormPostData?[
                                            'detail'] ??
                                                {})
                                                .isNotEmpty) {
                                              debugPrint("calling saveIdentitySurvey");
                                              var saveRes = await context
                                                  .read<SurveyCubit>()
                                                  .saveIdentitySurvey(
                                                  widget.cadastralData);

                                              if (saveRes != null && saveRes!=false) {

                                                back();
                                                toast(getCtx()!,
                                                    tr("surveyIdentificationSavedSuccessfully"),
                                                    isError: false);
                                              }
                                            }else {
                                              toast(context, tr("pleaseAddAllRequiredField"),
                                                  isError: true);
                                            }
                                          }
                                        } else {
                                          if ( (context
                                              .read<SurveyCubit>()
                                              .state
                                              .selectedForm !=null)  && (data.list?.firstOrNull
                                              ?.formPostData?[
                                          'detail'] ??
                                              {}).isNotEmpty) {
                                          var saveRes = await context
                                              .read<SurveyCubit>()
                                              .saveSurvey(widget.cadastralData,
                                                  surveyStatus.value);

                                          if (saveRes != null) {
                                            back();
                                            toast(getCtx()!,
                                                tr("surveySavedSuccessfully"),
                                                isError: false);
                                          }
                                          }else {
                                            toast(context, tr("pleaseAddAllRequiredField"),
                                                isError: true);
                                          }
                                        }

                                      } catch (e) {
                                        debugPrint(e.toString());
                                      }
                                    }

                                } else {
                                  toast(context,
                                      tr("pleaseAddAtleastOneEnterprise"),
                                      isError: true);
                                }
                              })
                            : Text(tr("dataSync"))
                      ],
                    ),
                    Visibility(
                        visible: data.createSurveyProcessState ==
                            ProcessState.loading,
                        child: buildLoader(context))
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
                    if ((data.list ?? []).isNotEmpty) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: Responsive.padding(context, 2),
                        ),
                        child:( data.list?[index]?.identifyFormPostData?['detail']!=null) && (data.list?[index]?.identifyFormPostData?['detail']?['name']!=null) ?
                        InkWell(
                            onTap: () {
                              openScreen(verifiedEnterprise,
                                  args: LinkedHashMap.from({
                                    "data": data.identificationEnterPriseData?.data?.firstWhere(
                                  (item) => item.nameOrTradeName == data.list?[index].companyName,
                                  orElse: () => IdentificationEnterPrise() )
                                  }));
                            },
                            child: CustomContainerWidget(
                              color: ColorHelper.white,
                              text: data.list![index].companyName ?? "",

                              validated: (data.list![index]
                                          .identifyFormPostData?['detail']
                                      ?['name'] !=
                                  null),
                            )):
                        InkWell(
                            onTap: () {
                              openScreen(enterpriseDetails,
                                  args: LinkedHashMap.from({
                                    "enterPriseData": data.list![index],
                                    "data": widget.cadastralData,
                                    "index": index
                                  }));
                            },
                            child: CustomContainerWidget(
                              color: ColorHelper.cyan,
                              text: data.list![index].companyName ?? "",
                              unSaved:     data.list?[index]?.identifyFormPostData?['detail']?['unsaved']  ??   data.list?[index]?.formPostData?['detail']?['unsaved'],


                              validated: (data.list![index]
                                  .identifyFormPostData?['detail']
                              ?['name'] !=
                                  null),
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
