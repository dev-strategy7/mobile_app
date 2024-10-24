import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/view_model/map_view_model.dart';
import 'package:survey_app/widgets/bottom_sheet_action_widget.dart';
import 'package:survey_app/widgets/custom_container_widget.dart';
import 'package:survey_app/widgets/custom_tab_bar.dart';
import 'package:survey_app/widgets/textfield_widget.dart';

import 'add_files.dart';

class AddSurveyScreen extends StatelessWidget {
  AddSurveyScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("data")) {
        cadastralData = args["data"];
      }
    }
  }

  CadastralData cadastralData = CadastralData();

  final _currentScreenNotifier = ValueNotifier(0);
  final _currentLocation = TextEditingController();
  ValueNotifier<String> surveyStatus = ValueNotifier("");

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Number of tabs
      child: ValueListenableBuilder(
          valueListenable: _currentScreenNotifier,
          builder: (context, int value, _) {
            var status =
                getSurveyStatus((cadastralData.status ?? "").toLowerCase());
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  tr("addSurvey"),
                  style: getTextTheme(context).bodyLarge?.copyWith(
                        fontSize: Responsive.fontSize(getCtx()!, 4),
                      ),
                ),
                centerTitle: true,
              ),
              body: Consumer<SurveyViewModel>(builder: (context, data, _) {
                LatLng userLocation = (data.currentLocation);
                // _currentLocation.text =
                //     "${place.name},${place.street},${place.country},${place.postalCode}";

                return Column(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            flex: 2,
                            child: FlutterMap(
                              options: MapOptions(
                                initialCenter: LatLng(
                                  double.parse(cadastralData.latitude ?? "0"),
                                  double.parse(cadastralData.longitude ?? "0"),
                                ),
                                interactionOptions: const InteractionOptions(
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
                                ),
                                MarkerLayer(markers: [
                                  Marker(
                                      point: LatLng(
                                        double.parse(
                                            cadastralData.latitude ?? "0"),
                                        double.parse(
                                            cadastralData.longitude ?? "0"),
                                      ),
                                      child: CircleAvatar(
                                        child: Container(
                                          decoration: BoxDecoration(
                                              color:
                                                  getSurveyStatusColor(status),
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                          height: 20,
                                          width: 20,
                                        ),
                                      )),
                                  Marker(
                                    point: LatLng(
                                      double.parse(
                                          (userLocation.latitude ?? "0")
                                              .toString()),
                                      double.parse(
                                          (userLocation.longitude ?? "0")
                                              .toString()),
                                    ),
                                    child: const Icon(Icons.location_pin,
                                        color: Colors.red),
                                  ),
                                ])
                              ],
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: CustomTabWidget(
                              onChange: (value) {
                                _currentScreenNotifier.value = value;
                              },
                            ),
                          ),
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
                                                                  "Completed"
                                                              ? SurveyStatus
                                                                  .completed
                                                              : SurveyStatus
                                                                  .pending)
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
                                              cadastralData.cadastralParcel ??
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
                                            // context
                                            //     .read<SurveyViewModel>()
                                            //     .updateSurveyData(0, "status", value);
                                            surveyStatus.value = value;
                                          },
                                          itemBuilder: (BuildContext context) =>
                                              <PopupMenuEntry<String>>[
                                            PopupMenuItem<String>(
                                              value: 'Completed',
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
                                                    'Completed',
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
                                            PopupMenuItem<String>(
                                              value: "Pending",
                                              child: Row(
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                        color:
                                                            getSurveyStatusColor(
                                                                SurveyStatus
                                                                    .pending),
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
                                                    'Pending',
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
                          value == 1
                              ? const Flexible(
                                  flex: 3, child: FilePickerWidget())
                              : Flexible(flex: 3, child: detailsWidget(context))
                        ],
                      ),
                    ),
                    BottomSheetActionWidget(onCancel: () {
                      back();
                    }, onSave: () async {
                      var vm = context.read<SurveyViewModel>();
                      if ((vm.list ?? []).isNotEmpty) {
                        if ((vm.list.firstOrNull?.formPostData ?? {})
                            .isNotEmpty) {
                          if (surveyStatus.value.isNotEmpty) {
                            await vm.createSurvey(
                                cadastralData, surveyStatus.value);
                            back();
                          } else {
                            toast(context, "Please select status",
                                isError: true);
                          }
                        } else {
                          toast(context, "Please add all required field",
                              isError: true);
                        }
                      } else {
                        toast(context, "Please add atleast 1 enterprise",
                            isError: true);
                      }
                    })
                  ],
                );
              }),
            );
          }),
    );
  }

  Consumer<SurveyViewModel> detailsWidget(BuildContext context) {
    return Consumer<SurveyViewModel>(
      builder: (context, data, _) {
        Placemark place = (data.getCurrentAddress);
        // _currentLocation.text =
        //     "${place.name},${place.street},${place.country},${place.postalCode}";
        _currentLocation.text =
            "${cadastralData.latitude ?? ""},${cadastralData.longitude ?? ""}";
        return Padding(
          padding:
              EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
          child: SingleChildScrollView(
            child: Column(
              children: [
                /// Building Name
                TextFieldWidget(
                  initialValue: cadastralData.cadastralParcel,
                  labelText: tr("cadastralParcel"),
                ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                // FutureBuilder(
                //     future: MapHelper().getAddressFromLatLng(
                //         double.parse(cadastralData.latitude ?? "0"),
                //         double.parse(cadastralData.latitude ?? "0")),
                //     builder: (context, data) {
                //       print(data.data);
                //       _currentLocation.text = [
                //         data.data?.name,
                //         data.data?.street,
                //         data.data?.isoCountryCode,
                //         data.data?.postalCode
                //       ].where((element) => element != null && element.isNotEmpty).join(", ");
                //       return TextFieldWidget(
                //         labelText: tr("addressCadastral"),
                //         textFontSize: Responsive.fontSize(context, 4),
                //         controller: _currentLocation,
                //         suffix: IconButton(
                //           onPressed: () {
                //             context
                //                 .read<SurveyViewModel>()
                //                 .getCurrentLocation();
                //           },
                //           icon: const Icon(Icons.location_searching,
                //               color: Colors.black),
                //         ),
                //       );
                //     }),
                TextFieldWidget(
                  labelText: tr("addressCadastral"),
                  textFontSize: Responsive.fontSize(context, 4),
                  controller: _currentLocation,
                  // suffix: IconButton(
                  //   onPressed: () {
                  //     context
                  //         .read<SurveyViewModel>()
                  //         .getCurrentLocation();
                  //   },
                  //   icon: const Icon(Icons.location_searching,
                  //       color: Colors.black),
                  // ),
                ),
                SizedBox(
                  height: Responsive.boxH(context, 3),
                ),
                TextButton(
                  onPressed: () {
                    context.read<SurveyViewModel>().addEnterPrise();
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.add, color: Colors.green),
                      SizedBox(width: Responsive.boxW(context, 1.5)),
                      Text(
                        tr("addCompany"),
                        style: getTextTheme(context).bodyLarge?.copyWith(
                            fontSize: Responsive.fontSize(context, 3)),
                      ),
                    ],
                  ),
                ),
                ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: data.list.length,
                  shrinkWrap: true,
                  // Ensure ListView adapts to its content size
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.padding(context, 2),
                      ),
                      child: InkWell(
                          onTap: () {
                            openScreen(enterpriseDetails,
                                args: LinkedHashMap.from({
                                  "enterPriseData": data.list[index],
                                  "index": index
                                }));
                          },
                          child: CustomContainerWidget(
                              text: data.list[index].companyName ?? "")),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
