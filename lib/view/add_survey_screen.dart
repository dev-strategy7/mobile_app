import 'dart:collection';
import 'dart:io';
import 'dart:math';

import 'package:REPAE/bloc/auth_cubit.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/model/enterprise_data_model.dart';
import 'package:REPAE/model/enterprise_identification_data_model.dart';
import 'package:REPAE/service/polygon_manager.dart';
import 'package:REPAE/widgets/absence_card_widget.dart';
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

import '../model/absent_of_activity_model.dart';
import '../model/template_model.dart';


class AddSurveyScreen extends StatefulWidget {
  AddSurveyScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("data")) {
        cadastralData = args["data"];
      }
      if (args.containsKey("polygonManager")) {
        _polygonManager = args["polygonManager"];
      }
    }
  }

  PolygonManager? _polygonManager;

  CadastralData cadastralData = CadastralData();

  @override
  State<AddSurveyScreen> createState() => _AddSurveyScreenState();
}

class _AddSurveyScreenState extends State<AddSurveyScreen> {
  String? cacheDirectory;

  final _currentScreenNotifier = ValueNotifier(0);

  final _currentLocation = TextEditingController();

  ValueNotifier<String> surveyStatus = ValueNotifier("");
  List<Polygon<Object>> polygons = [];
  int? _expandedIndex;
  Polygon? selectedPolygon;
  late final _mapController = MapController();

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
    super.initState();
    showEnterpriseMarkers();
  }

  showEnterpriseMarkers() async {
    await getCtx()!.read<SurveyCubit>().getEnterpriseMapData(name: widget.cadastralData.name);
  }

  bool isPointInPolygon(LatLng point, List<LatLng> polygon) {
    int intersectCount = 0;
    for (int j = 0; j < polygon.length - 1; j++) {
      LatLng a = polygon[j];
      LatLng b = polygon[j + 1];

      if ((a.latitude > point.latitude) != (b.latitude > point.latitude)) {
        double atLng = (b.longitude - a.longitude) * (point.latitude - a.latitude) / (b.latitude - a.latitude) + a.longitude;
        if (point.longitude < atLng) {
          intersectCount++;
        }
      }
    }
    return (intersectCount % 2) == 1;
  }

  @override
  Widget build(BuildContext context) {
    _currentLocation.text = "${widget.cadastralData.latitude ?? ""},${widget.cadastralData.longitude ?? ""}";
    List<String> locationParts = _currentLocation.text.split(',');
    return ValueListenableBuilder(
        valueListenable: _currentScreenNotifier,
        builder: (context, int value, _) {
          return SafeArea(
            bottom: true,
            top: false,
            minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
            child: Scaffold(
              backgroundColor: ColorHelper.white,
              appBar: AppBar(
                title: Text(
                  widget.cadastralData.cadastralParcel ?? "",
                  style: getTextTheme(context).bodyLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: Responsive.fontSize(context, DeviceType.isTablet(context) ? 2.5 : 3)),
                ),
                centerTitle: true,
              ),
              body: BlocBuilder<SurveyCubit, SurveyState>(builder: (context, data) {
                LatLng userLocation = (data.currentLocation) ?? const LatLng(0, 0);

                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Stack(children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.3,
                        child: StreamBuilder<Position>(
                            stream: data.currentPosition,
                            builder: (context, snapshot) {
                              final Position? position = snapshot.hasData ? snapshot.data : null;

                              return FlutterMap(
                                mapController: _mapController,
                                options: MapOptions(
                                  onMapReady: () {
                                    if (widget._polygonManager == null) return;
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      // Give it one more microtask turn to stabilize the camera
                                      Future.delayed(Duration(milliseconds: 20), () async {
                                        final bounds = _mapController.camera.visibleBounds;
                                        widget._polygonManager?.updateVisibleRegion(bounds, 20);
                                      });
                                    });
                                  },
                                  initialCenter: LatLng(
                                    double.parse((widget.cadastralData.latitude ?? '0').toString()),
                                    double.parse((widget.cadastralData.longitude ?? '0').toString()),
                                  ),
                                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                                  initialZoom: 19,
                                  keepAlive: true,
                                  minZoom: 2,
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                                  StreamBuilder<List<Polygon>>(
                                    stream: widget._polygonManager?.polygonsStream,
                                    builder: (context, snapshot) {
                                      // Always provide a default empty list
                                      polygons = snapshot.data ?? [];

                                      for (var polygon in polygons) {
                                        if (isPointInPolygon(LatLng(double.tryParse(widget.cadastralData.latitude ?? "") ?? 0.0, double.tryParse(widget.cadastralData.longitude ?? "") ?? 0.0), polygon.points)) {
                                          selectedPolygon = polygon;
                                        }
                                        if ((polygon.label ?? "").contains(widget.cadastralData.cadastralParcelNumber ?? "")) {}
                                      }
                                      return Stack(
                                        children: [
                                          PolygonLayer(
                                            polygons: polygons,
                                            polygonCulling: true,
                                          ),
                                          if (selectedPolygon != null)
                                            PolygonLayer(
                                              polygons: [
                                                Polygon(
                                                  points: selectedPolygon?.points ?? [],
                                                  color: ColorHelper.biege.withValues(alpha: 0.9),
                                                  label: selectedPolygon?.label,
                                                  labelStyle: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w800),
                                                  borderColor: Colors.deepPurple,
                                                  borderStrokeWidth: 2.0,
                                                )
                                              ],
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                  MarkerLayer(
                                    markers: [
                                      ...(data.cadastralMapEnterpriseData?.message ?? []).map((element) {
                                        var status = getSurveyStatus(element.status ?? "");
                                        Random random = Random();

                                        double baseLat = double.tryParse(element.cadastralParentDetails?[0].latitude ?? '0') ?? 0.0;
                                        double baseLon = double.tryParse(element.cadastralParentDetails?[0].longitude ?? '0') ?? 0.0;

                                        double latOffset = (random.nextDouble() - 0.5) * 0.000180; // ±5 meters
                                        double lonOffset = (random.nextDouble() - 0.5) * 0.000180; // ±5 meters

                                        return Marker(
                                          point: LatLng(baseLat + latOffset, baseLon + lonOffset),
                                          child: CircleAvatar(
                                            backgroundColor: Colors.transparent,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: getSurveyStatusColor(status),
                                                borderRadius: BorderRadius.circular(Responsive.boxH(context, 2)),
                                                border: Border.all(color: (status == SurveyStatus.supervisorRejected || status == SurveyStatus.saidCheifRejected) ? Colors.red : Colors.white, width: 3), // Thin white border
                                              ),
                                              height: Responsive.padding(context, 4),
                                              width: Responsive.padding(context, 4),
                                            ),
                                          ),
                                        );
                                      }),
                                      Marker(
                                        point: LatLng(
                                          double.parse((position?.latitude ?? userLocation.latitude).toString()),
                                          double.parse((position?.longitude ?? userLocation.longitude).toString()),
                                        ),
                                        child: const Icon(Icons.location_pin, color: Colors.red),
                                      ),
                                    ],
                                  ),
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
                              padding: EdgeInsets.symmetric( horizontal:
                              Responsive.padding(context, DeviceType.isTablet(context)? 1.5 : 2),
                              vertical:
                              Responsive.padding(context, DeviceType.isTablet(context)? 1 : 1.5)),
                              decoration: BoxDecoration(
                                color: ColorHelper.biege, // Replace with your soft pink/biege
                                borderRadius: BorderRadius.circular(Responsive.fontSize(context, 2)),
                              ),
                              child: Text((widget.cadastralData.enterpriseIdentificationCount ?? 0) > 0 || (widget.cadastralData.enterpriseCount ?? 0) > 0 || (widget.cadastralData.isAbsenceOfEconomicActivity?.toLowerCase() =="yes") ? tr("visited") : tr("toVisit"),
                                  style: FontHelper.smallStyle(color: Colors.black, isTab: DeviceType.isTablet(context), fontWeight: FontWeight.bold)),
                            ),
                            SizedBox(width: Responsive.boxW(context, 1)),
                            widget.cadastralData.isAbsenceOfEconomicActivity=="Yes"?
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 2), vertical: Responsive.padding(context, 1.5)),
                              decoration: BoxDecoration(
                                color: Colors.white, // White background for the second tag
                                borderRadius: BorderRadius.circular(Responsive.fontSize(context, 2)),
                              ),
                              child: Text('Absence d’activité économique', style: FontHelper.smallStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                            ):
                            Container(
                              padding: EdgeInsets.symmetric( horizontal:
                Responsive.padding(context, DeviceType.isTablet(context)? 1.5 : 2),
                vertical:
                Responsive.padding(context, DeviceType.isTablet(context)? 1 : 1.5)),
                              decoration: BoxDecoration(
                                color: Colors.white, // White background for the second tag
                                borderRadius: BorderRadius.circular(Responsive.fontSize(context, 2)),
                              ),
                              child: Text(
                                '${((data.list ?? [])
                                    .where((item) => item.formPostData['detail'].isNotEmpty)
                                    .length +
                                    (data.list ?? [])
                                        .where((item) => item.identifyFormPostData['detail'].isNotEmpty)
                                        .length)} Enterprise(s)',
                                style: FontHelper.smallStyle(
                                  color: Colors.black,
                                  isTab: DeviceType.isTablet(context),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    ]),
                    Container(
                      padding: EdgeInsets.all(Responsive.padding(context, 4)),
                      alignment: Alignment.topLeft, // Align content to top-left
                      color: ColorHelper.biege2, // Set background color
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start, // Align children to start horizontally
                        children: [
                          Text(
                            "Propriétés de la parcelle cadastrale",
                            style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            widget.cadastralData.name ?? "",
                            style: FontHelper.smallStyle(
                              isTab: DeviceType.isTablet(context),
                              fontWeight: FontWeight.bold,
                              color: ColorHelper.textTitle,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Section : ${widget.cadastralData.section ?? ""}',
                                style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.w400),
                              ),
                              Text(
                                'LOTS : ${widget.cadastralData.lots ?? ""}',
                                style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.w400),
                              ),
                              Text(
                                'ILOTS : ${widget.cadastralData.ilots ?? ""}',
                                style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.w400),
                              ),
                              Text(
                                'SAID : ${widget.cadastralData.said ?? ""}',
                                style: FontHelper.smallStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.w400),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 5,
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Parcelle cadastrale : ',
                                  style: FontHelper.smallStyle(
                                    isTab: DeviceType.isTablet(context),
                                    color: ColorHelper.textTitle,
                                    fontWeight: FontWeight.bold, // Optional: make value bold
                                  ),
                                ),
                                TextSpan(
                                  text: widget.cadastralData.cadastralParcel ?? "",
                                  style: FontHelper.smallStyle(
                                    isTab: DeviceType.isTablet(context),
                                    fontWeight: FontWeight.w400,
                                    color: ColorHelper.editIcon, // Or another color/style for value
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Date de création : ',
                                  style: FontHelper.smallStyle(
                                    isTab: DeviceType.isTablet(context),
                                    fontWeight: FontWeight.bold,
                                    color: ColorHelper.textTitle,
                                  ),
                                ),
                                TextSpan(
                                  text: formatDateTime(
                                    (widget.cadastralData.creation != null && (widget.cadastralData.creation??"").isNotEmpty) ? DateTime.parse(widget.cadastralData.creation??"") : DateTime.now(),
                                  ),
                                  style: FontHelper.smallStyle(
                                    isTab: DeviceType.isTablet(context),
                                    fontWeight: FontWeight.w400,
                                    color: ColorHelper.editIcon, // Different color for the date
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Date de modification : ',
                                  style: FontHelper.smallStyle(
                                    isTab: DeviceType.isTablet(context),
                                    fontWeight: FontWeight.bold,
                                    color: ColorHelper.textTitle,
                                  ),
                                ),
                                TextSpan(
                                  text: formatDateTime(
                                    (widget.cadastralData.modified != null && (widget.cadastralData.modified??"").isNotEmpty) ? DateTime.parse(widget.cadastralData.modified??"") : DateTime.now(),
                                  ),
                                  style: FontHelper.smallStyle(
                                    isTab: DeviceType.isTablet(context),
                                    fontWeight: FontWeight.w400,
                                    color: ColorHelper.editIcon, // Different color for the date
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: MyButton(
                                height: Responsive.boxH(context, DeviceType.isTablet(context) ?4.5 : 5),
                                width: Responsive.boxW(context, 90),
                                borderColor: ColorHelper.borderButton,
                                onPressed: () {
                                  openScreen(properties,
                                      args: LinkedHashMap.from({
                                        "data": widget.cadastralData,
                                        "location": locationParts,
                                        "selectedPolygon": selectedPolygon,
                                        "polygons": polygons,
                                        "files": widget.cadastralData.attachments,
                                      }));
                                },
                                child: Text(
                                  tr("cadastralProperties"),
                                  overflow: TextOverflow.ellipsis,
                                  style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.buttonBrown),
                                )),
                          ),
                          ((widget.cadastralData.isAbsenceOfEconomicActivity??"").isEmpty)
                              ? Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: MyButton(
                                      height: Responsive.boxH(context, DeviceType.isTablet(context) ?4.5 : 5),
                                      width: Responsive.boxW(context, 90),
                                      gradient: LinearGradient(colors: [ColorHelper.biege, ColorHelper.biege]),
                                      // borderColor: ColorHelper.borderButton,
                                      onPressed: () {
                                        openScreen(absentOfParcel,
                                            args: LinkedHashMap.from({
                                              "data": widget.cadastralData,
                                              "selectedPolygon": selectedPolygon,
                                              "polygons": polygons,
                                            }));
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.cancel_outlined,
                                            color: ColorHelper.editIcon,
                                            size: Responsive.padding(context, 4),
                                          ),
                                          SizedBox(
                                            width: 5,
                                          ),
                                          Text(
                                            tr("absentOfActivity"),
                                            overflow: TextOverflow.ellipsis,
                                            style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.buttonBrown),
                                          ),
                                        ],
                                      )),
                                )
                              : SizedBox.shrink(),
                        ],
                      ),
                    ),
                    (widget.cadastralData.isAbsenceOfEconomicActivity?.toLowerCase() == "yes" || widget.cadastralData.isAbsenceOfEconomicActivity?.toLowerCase() == "oui")
                        ? Padding(
                            padding: EdgeInsets.all(Responsive.padding(context, 3)),
                            child: AbsenceCardWidget(
                              imageUrls: widget.cadastralData.attachments ?? [],
                              comment: widget.cadastralData.details ?? "",
                              creationDate: widget.cadastralData.creation ?? "",
                              modificationDate: widget.cadastralData.modified ?? "",
                              isBase64: widget.cadastralData.attachments?.any((e) => e is FileAttachment) ?? false,
                            ),
                          )
                        : detailsWidget(context),
                  ],
                );
              }),
            ),
          );
        });
  }

  detailsWidget(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
      builder: (context, data) {
        final nonEnterpriseItems = (data.list ?? []).where((item) => item.identifyFormPostData['detail'].isNotEmpty).toList();
        final enterpriseItems = (data.list ?? []).where((item)=> item.formPostData['detail'].isNotEmpty).toList();


        return ListView(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: Responsive.boxH(context, 3),
            ),
            Padding(
              padding: EdgeInsets.only(right: Responsive.padding(context, 4), left: Responsive.padding(context, 4), bottom: Responsive.padding(context, 5)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Building Name
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MyButton(
                        gradient: LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                        height: Responsive.boxH(context, DeviceType.isTablet(context)? 4.5 : 5),
                        width: Responsive.boxW(context, 45),
                        borderColor: ColorHelper.borderButton,
                        onPressed: () {
                          context.read<SurveyCubit>().state.selectedForm = 0;
                          data.subtitle?.clear();

                          context.read<SurveyCubit>().addEnterPrise();
                          openScreen(enterpriseDetails,
                              args: LinkedHashMap.from({"enterPriseData": (data.list ?? []).whereType<EnterPriseData>().toList()[0], "data": widget.cadastralData, "index": 0, "polygons": polygons, "status": getSurveyStatus('Pending Verification'), "selectedPolygon": selectedPolygon}));
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              Icons.add,
                              color: ColorHelper.white,
                              size: Responsive.boxH(context,  2),
                            ),
                            Flexible(
                              child: Text(tr("addIdentification"), softWrap: true, maxLines: 2, textScaler: TextScaler.linear(0.8), style: FontHelper.captionStyle(isTab: DeviceType.isTablet(context),color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                      MyButton(
                        gradient: LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                        height: Responsive.boxH(context, DeviceType.isTablet(context)? 4.5 : 5),
                        width: Responsive.boxW(context, 45),
                        borderColor: ColorHelper.borderButton,
                        onPressed: () {
                          context.read<SurveyCubit>().state.selectedForm = 1;
                          data.subtitle?.clear();

                          context.read<SurveyCubit>().addEnterPrise();
                          openScreen(enterpriseDetails,
                              args: LinkedHashMap.from({"enterPriseData": (data.list ?? []).whereType<EnterPriseData>().toList()[0], "data": widget.cadastralData, "index": 0, "status": getSurveyStatus('Pending Verification'), "polygons": polygons, "selectedPolygon": selectedPolygon}));
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Icon(
                              Icons.add,
                              color: ColorHelper.white,
                              size: Responsive.boxH(context,2),
                            ),
                            Flexible(
                              child: Text(tr("addCompany"),
                                  softWrap: true,
                                  textScaler: TextScaler.linear(0.8),
                                  maxLines: 2, // Allow wrapping into two lines
                                  style: FontHelper.captionStyle(isTab: DeviceType.isTablet(context), color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  Container(
                      margin: EdgeInsets.symmetric(vertical: 20),
                      padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, DeviceType.isMobile(context) ? 0 : 1)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: ColorHelper.borderButton,
                        ),
                        borderRadius: BorderRadius.circular(Responsive.padding(context, DeviceType.isMobile(context) ? 5 : 3)),
                      ),
                      child: ClipRRect(
                          borderRadius: BorderRadius.circular(Responsive.padding(context, DeviceType.isMobile(context) ? 5 : 3)),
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
                              leading: Image.asset(
                                'assets/icon/enterprise_eye.png', // Update the path if different
                                width: Responsive.boxW(context, DeviceType.isTablet(context)? 5 : 8),
                                height: Responsive.boxH(context,  DeviceType.isTablet(context)? 5: 8),
                                fit: BoxFit.contain,
                              ),
                              title: Center(
                                child: Text('Entreprise(s) identifiée(s)', style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold)),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${nonEnterpriseItems.length}',
                                    style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold),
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
                                      padding: EdgeInsets.all(Responsive.padding(context, 2)),
                                      child: hasName
                                          ? InkWell(
                                              onTap: () {

                                                openScreen(
                                                  verifiedEnterprise,
                                                  args: LinkedHashMap.from({
                                                    "data": IdentificationEnterPrise.fromJson(item.identifyFormPostData['detail']),
                                                    "cadastralData": widget.cadastralData,
                                                    "selectedPolygon": selectedPolygon,
                                                    "polygons": polygons,
                                                  }),
                                                );
                                              },
                                              child: CustomContainerWidget(
                                                isConvertToEnterprise:true,
                                                convertedToEnterprise: (item.identifyFormPostData['detail']?['converted_to_enterprise']??""),
                                                onPressed: ()async{
                                                  context.read<SurveyCubit>().state.selectedForm=1;
                                                  context.read<SurveyCubit>().addEnterPrise();

                                                  final enterprise= await getCtx()!.read<SurveyCubit>().convertIdFormToControlForm(item);
                                                  data.list?[0]=enterprise;
                                                  item.identifyFormPostData['detail']?['converted_to_enterprise']='Oui';
                                                  openScreen(enterpriseDetails,
                                                      args: LinkedHashMap.from({"enterPriseData": enterprise,
                                                        "data": widget.cadastralData, "index": 0,
                                                        "polygons": polygons,
                                                        "selectedPolygon": selectedPolygon}));
                                                },
                                                enterpriseModifyDate: formatDateTime(DateTime.parse(item.identifyFormPostData['detail']['modified'])).toString(),
                                                enterpriseCreateDate: formatDateTime(DateTime.parse(item.identifyFormPostData['detail']['creation'])).toString(),
                                                color: ColorHelper.white,
                                                enterpriseName: item.companyName ?? "",
                                                enterpriseID: item.identifyFormPostData['detail']['name'],
                                                validated: true,
                                              ),
                                            )
                                          : InkWell(
                                        /// unsaved or error enterprises
                                              onTap: () {
                                                var newIndex = data.list?.indexWhere((e) => (e.identifyFormPostData['detail']["name_or_trade_name"] == item.companyName) || (e.companyName == item.companyName));

                                                EnterPriseData enterprise=getCtx()!.read<SurveyCubit>().convertFromIdentificationToEnterprise(item);
                                                data.list?[newIndex??-1]=enterprise;
                                                openScreen(enterpriseDetails,
                                                    args: LinkedHashMap.from({"enterPriseData": enterprise,
                                                      "data": widget.cadastralData, "index": newIndex,
                                                       "polygons": polygons,
                                                      "selectedPolygon": selectedPolygon}));
                                              },
                                              child: CustomContainerWidget(
                                                color: ColorHelper.white,
                                                // enterpriseName: detail?['name'],
                                                // status: detail?['status'] ?? 'Pending Verification',
                                                enterpriseCreateDate: formatDateTime(detail?['creation'] != null ? DateTime.parse(detail?['creation']) : DateTime.now()),
                                                enterpriseModifyDate: formatDateTime(detail?['modified'] != null ? DateTime.parse(detail?['modified']) : DateTime.now()),
                                                enterpriseID: item.companyName ?? "",
                                                unSaved: item.identifyFormPostData?['detail']?['unsaved'] ?? item.formPostData?['detail']?['unsaved'],
                                                validated: item.identifyFormPostData?['detail']?['name'] != null,
                                                child: Container(
                                                  margin: const EdgeInsets.only(right: 8),

                                                  height: Responsive.boxH(context, 5),
                                                  width: Responsive.boxW(context, 5),
                                                ),
                                              ),
                                            ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ))),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: DeviceType.isMobile(context) ? 7 : 8),
                    padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, DeviceType.isMobile(context) ? 0 : 1)),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: ColorHelper.borderButton,
                      ),
                      borderRadius: BorderRadius.circular(Responsive.padding(context, DeviceType.isMobile(context) ? 5 : 3)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Responsive.padding(context, DeviceType.isMobile(context) ? 5 : 3)),
                      child: ExpansionTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Responsive.padding(context, DeviceType.isMobile(context) ? 5 : 3)),
                          side: BorderSide(color: Colors.transparent),
                        ),
                        backgroundColor: Colors.white,
                        collapsedBackgroundColor: Colors.white,
                        onExpansionChanged: (expanded) {
                          setState(() {
                            _expandedIndex = expanded ? 1 :null;
                          });
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${enterpriseItems.length}',
                              style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold),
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
                          width: Responsive.boxW(context, DeviceType.isTablet(context)? 5 : 8),
                          height: Responsive.boxH(context,  DeviceType.isTablet(context)? 5: 8),
                          fit: BoxFit.contain,
                        ),
                        title: Center(
                          child: Text('Entreprise(s) contrôlée(s)', style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context), color: Colors.black, fontWeight: FontWeight.bold)),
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
                                padding: EdgeInsets.all(Responsive.padding(context, 2)),
                                child: InkWell(
                                  onTap: () {
                                    String? access = getPermission(
                                      context.read<AuthCubit>().state.userData?.data?.name ?? "",
                                      context.read<AuthCubit>().state.userData?.data?.roles ?? [],
                                      status,
                                      detail?['name'],
                                    );

                                    if (access == 'write') {
                                      var newIndex = data.list?.indexWhere((e) => (e.formPostData['detail']["name_or_business_name"] == item.companyName) || (e.identifyFormPostData['detail']["name_or_trade_name"] == item.companyName) || (e.companyName == item.companyName));
                                      print(newIndex);
                                      openScreen(enterpriseDetails, args: LinkedHashMap.from({"enterPriseData": item, "data": widget.cadastralData, "index": newIndex, "status": status, "polygons": polygons, "selectedPolygon": selectedPolygon}));
                                    } else if (access == 'read') {
                                      openScreen(cadastralPage,
                                          args: LinkedHashMap.from({
                                            "data": data.enterPriseData?.data?.firstWhere(
                                              (e) => e.nameOrBusinessName == item.companyName,
                                              orElse: () => EnterPrise(),
                                            ),
                                            "status": detail?['status'],
                                            "cadastralData": widget.cadastralData,
                                            "polygons": polygons,
                                            "selectedPolygon": selectedPolygon
                                          }));
                                    } else {
                                      debugPrint("NO ENTERPRISE DATA FOUND");
                                    }
                                  },
                                  child: CustomContainerWidget(
                                    color: ColorHelper.white,
                                    enterpriseName: detail?['name'],
                                    status: detail?['status'] ?? 'Pending Verification',
                                    enterpriseCreateDate: formatDateTime(detail?['creation'] != null ? DateTime.parse(detail?['creation']) : DateTime.now()),
                                    enterpriseModifyDate: formatDateTime(detail?['modified'] != null ? DateTime.parse(detail?['modified']) : DateTime.now()),
                                    enterpriseID: item.companyName ?? "",
                                    unSaved: item.identifyFormPostData?['detail']?['unsaved'] ?? item.formPostData?['detail']?['unsaved'],
                                    validated: item.identifyFormPostData?['detail']?['name'] != null,
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color: getSurveyStatusColor(status ?? SurveyStatus.issue),
                                        borderRadius: BorderRadius.circular(Responsive.boxW(context, 5)),
                                        border: Border.all(
                                          color: (status == SurveyStatus.supervisorRejected || status == SurveyStatus.saidCheifRejected) ? Colors.red : Colors.transparent,
                                          width: 2,
                                        ),
                                      ),
                                      height: Responsive.boxH(context, 5),
                                      width: Responsive.boxW(context, 5),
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
            )
          ],
        );
      },
    );
  }
}
