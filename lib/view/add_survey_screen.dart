import 'dart:collection';
import 'dart:io';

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
                    color: ColorHelper.textTitle
                      ),
                ),
                centerTitle: true,
              ),
              body: BlocBuilder<SurveyCubit, SurveyState>(

                builder: (context, data) {
                  List<Polygon> geoPolygons=data.geoPolygons;
                  LatLng userLocation = (data.currentLocation) ??  const LatLng(0, 0);

                return Stack(alignment: Alignment.center,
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
                                          snapshot.hasData ? snapshot.data : null;
                                      if (!snapshot.hasData) {
                                        // toast(context, 'Location not available');
                                      } else {}
                                      return FlutterMap(
                                        options: MapOptions(
                                          initialCenter: LatLng(
                                            double.parse(
                                                (widget.cadastralData.latitude??'0')
                                                    .toString()),
                                            double.parse(
                                                (widget.cadastralData.longitude??'0')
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
                                            userAgentPackageName: 'com.example.app',
                                            tileProvider: CachedTileProvider(
                                              store: HiveCacheStore(
                                                cacheDirectory,
                                              ), // Cache duration (optional)
                                            ),
                                          ),
                                          PolygonLayer(polygons:geoPolygons ), // Add parsed polygons layer

                                          MarkerLayer(markers: [
                                            Marker(
                                                point: LatLng(
                                                  double.parse((widget
                                                          .cadastralData.latitude??'0')
                                                      .toString()),
                                                  double.parse((widget
                                                          .cadastralData.longitude??'0')
                                                      .toString()),
                                                ),
                                                // point:LatLng(position?.latitude??userLocation.latitude, position?.longitude??userLocation.longitude),

                                                child: CircleAvatar(
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                        color: getSurveyStatusColor(
                                                            status),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                                10)),
                                                    height: 20,
                                                    width: 20,
                                                  ),
                                                )),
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
                                                      color: surveyStatus.value.isNotEmpty
                                                          ? getSurveyStatusColor(
                                                              surveyStatus.value ==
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
                                                  width:
                                                      Responsive.boxW(context, 2),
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
                                          Padding(
                                            padding: EdgeInsets.only(
                                              right: Responsive.boxW(getCtx()!, 2),
                                            ),
                                            child: PopupMenuButton<String>(
                                              style: const ButtonStyle(),
                                              onSelected: (String value) {
                                                surveyStatus.value = value;
                                              },
                                              itemBuilder: (BuildContext context) =>
                                                  <PopupMenuEntry<String>>[
                                                PopupMenuItem<String>(
                                                  value: 'Complété',
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        decoration: BoxDecoration(
                                                            color:
                                                                getSurveyStatusColor(
                                                                    SurveyStatus
                                                                        .completed),
                                                            borderRadius:

                                                                BorderRadius
                                                                    .circular(10)),
                                                        height: 20,
                                                        width: 20,
                                                      ),
                                                      const SizedBox(
                                                        width: 8,
                                                      ),
                                                      Text(
                                                        tr('completed'),
                                                        style: getTextTheme(context)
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

                       (data.getTemplateProcessState!=ProcessState.loading)?
                        BottomSheetActionWidget(onCancel: () {
                          back();
                        }, onSave: () async {
                          if ((data.list ?? []).isNotEmpty) {
                            if ((data.list?.firstOrNull?.formPostData?['detail'] ?? {})
                                .isNotEmpty) {
                              // var status= await context.read<SurveyCubit>().getCurrentStatus(widget.cadastralData.name);

                              if (surveyStatus.value.isNotEmpty) {
                                try {
                                  // var createRes;
                                  // if(status=="À faire"){
                                    var createRes = await context
                                        .read<SurveyCubit>()
                                        .createSurvey(
                                        widget.cadastralData, surveyStatus.value);
                                  // }
                                  // else{
                                  //   back();
                                  //   await getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
                                  // }


                                  if (createRes) {
                                    back();
                                  }
                                } catch (e) {
                                  debugPrint(e.toString());
                                }
                              } else {
                                try{
                                  // var saveRes;
                                  // if(status=="À faire"){
                                    var saveRes=await context.read<SurveyCubit>().saveSurvey(widget.cadastralData, surveyStatus.value);
                                  // }
                                  // else{
                                  //   back();
                                  //   await getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
                                  // }

                                  if(saveRes!=null){
                                    back();
                                    toast(getCtx()!,tr("surveySavedSuccessfully"),isError: false);
                                  }
                                }
                                catch(e){
                                  debugPrint(e.toString());
                                }
                              }
                            } else {
                              toast(context, tr("pleaseAddAllRequiredField"),
                                  isError: true);
                            }
                          } else {
                            toast(context, tr("pleaseAddAtleastOneEnterprise"),
                                isError: true);
                          }
                        }):Text(tr("dataSync"))
                      ],
                    ),
                    Visibility(
                        visible: data.createSurveyProcessState==ProcessState.loading,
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
                Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Responsive.padding(context, 3))),
                  Text(tr("regionAndMunicipality"),style: getTextTheme(context).bodySmall?.copyWith(
                    fontSize: Responsive.fontSize(context, 3),
                  ),
                    textAlign: TextAlign.start,),
                SizedBox(height: Responsive.boxH(context, 1)),

                TextFieldWidget(
                  readOnly: true,
                  fill: true,
                  fillColor: ColorHelper.white,
                  initialValue: "${widget.cadastralData.region??''} ${(widget.cadastralData.region!=null && widget.cadastralData.municipality !=null)?'-':''} ${widget.cadastralData.municipality??''}",
                ),

                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                Text("Section",style: getTextTheme(context).bodySmall?.copyWith(
                    fontSize: Responsive.fontSize(context, 3),
                  ),
                    textAlign: TextAlign.start,),
                SizedBox(height: Responsive.boxH(context, 1)),

                TextFieldWidget(
                  readOnly: true,
                  fill: true,
                  fillColor: ColorHelper.white,
                  initialValue: widget.cadastralData.section??'',
                ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                Text("Lots",style: getTextTheme(context).bodySmall?.copyWith(
                    fontSize: Responsive.fontSize(context, 3),
                  ),
                    textAlign: TextAlign.start,),
                SizedBox(height: Responsive.boxH(context, 1)),

                TextFieldWidget(
                  readOnly: true,
                  fill: true,
                  fillColor: ColorHelper.white,
                  initialValue: widget.cadastralData.lots??'',
                ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                Text(tr("Ilots"),style: getTextTheme(context).bodySmall?.copyWith(
                    fontSize: Responsive.fontSize(context, 3),
                  ),
                    textAlign: TextAlign.start,),
                SizedBox(height: Responsive.boxH(context, 1)),

                TextFieldWidget(
                  readOnly: true,
                  fill: true,
                  fillColor: ColorHelper.white,
                  initialValue: widget.cadastralData.ilots??'',
                ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                Text(tr("cadastralParcel"),style: getTextTheme(context).bodySmall?.copyWith(
                    fontSize: Responsive.fontSize(context, 3),
                  ),
                      textAlign: TextAlign.start,),
                SizedBox(height: Responsive.boxH(context, 1)),

                TextFieldWidget(
                  readOnly: true,
                  fill: true,
                  fillColor: ColorHelper.white,
                  initialValue: widget.cadastralData.cadastralParcel,
                  ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),

                Text(
                  tr("addressCadastral"),
                  style: getTextTheme(context).bodySmall?.copyWith(
                      fontSize: Responsive.fontSize(context, 3),
                      ),
                  textAlign: TextAlign.start,
                ),
                SizedBox(height: Responsive.boxH(context, 1)),
                TextFieldWidget(
                  enable: false,
                  fillColor: ColorHelper.white,
                  fill: true,
                  labelText: tr("addressCadastral"),
                  textFontSize: Responsive.fontSize(context, 4),
                  suffix: Padding(
                    padding: EdgeInsets.only(
                        left: Responsive.padding(context, 2),
                        top: Responsive.padding(context, 2)),
                    child: Row(
                      children: [
                        // Box for longitude

                        Column(
                          children: [
                            Text(
                              tr("latitude"),
                              style: getTextTheme(context).bodySmall?.copyWith(
                                    fontSize: Responsive.fontSize(context, 3),
                                  ),
                              textAlign: TextAlign.start,
                            ),
                            Container(
                              width: Responsive.padding(context, 20),
                              margin: EdgeInsets.all(
                                  Responsive.padding(context, 1)),
                              padding: EdgeInsets.all(
                                  Responsive.padding(context, 2)),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.0),
                                color: ColorHelper.latBg,
                              ),
                              child: Text(
                                textAlign: TextAlign.center,
                                  (locationParts[0].trim().isNotEmpty == true
                                      ? double.parse(locationParts[0].trim())
                                      : 0.0)
                                    .toStringAsFixed(4), // Latitude
                                style: TextStyle(color: ColorHelper.lat, fontSize:
                                Responsive.fontSize(context, 3))
                                       ),

                            ),
                          ],
                        ),
                         SizedBox(width: Responsive.boxW(context, 5)), // Space between the two boxes
                        // Box for latitude
                        Column(
                          children: [
                            Text(
                              tr("longitude"),
                              style: getTextTheme(context).bodySmall?.copyWith(
                                    fontSize: Responsive.fontSize(context, 3),
                                  ),
                              textAlign: TextAlign.start,
                            ),
                            Container(
                              width: Responsive.padding(context, 20),
                              margin: EdgeInsets.all(
                                  Responsive.padding(context, 1)),
                              padding: EdgeInsets.all(
                                  Responsive.padding(context, 2)),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.0),
                                color: ColorHelper.longBg,
                              ),
                              child: Text(
                                textAlign: TextAlign.center,
                                (locationParts[1].trim().isNotEmpty == true
                                    ? double.parse(locationParts[1].trim())
                                    : 0.0)
                                    .toStringAsFixed(4), // Latitude
                                style: TextStyle(color:ColorHelper.long , fontSize:
                                Responsive.fontSize(context, 3)),

                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),

                InkWell(
                  onTap: () {
                    context.read<SurveyCubit>().addEnterPrise();
                  },
                  child: Container(
                    padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(context,10), vertical: Responsive.padding(context, 4)), // Adjust padding as needed
                    decoration: BoxDecoration(
                      color: ColorHelper.white,
                      border: Border.all(color: ColorHelper.cyan), // Optional border color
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
                              const Icon(Icons.add, color: ColorHelper.orangeButton),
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
                    if ((data.list??[]).isNotEmpty) {
                      return Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.padding(context, 2),
                      ),
                      child: InkWell(
                          onTap: () {
                            openScreen(enterpriseDetails,
                                args: LinkedHashMap.from({
                                  "enterPriseData": data.list![index],
                                  "data": widget.cadastralData,
                                  "index": index
                                }));
                          },
                          child: CustomContainerWidget(color: ColorHelper.cyan,
                              text: data.list![index].companyName ?? "")),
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
