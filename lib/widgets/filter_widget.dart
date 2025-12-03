import 'dart:collection';

import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/view/common_selected_filter.dart';
import 'package:REPAE/widgets/elevated_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/survey_cubit.dart';
import '../helper/color_helper.dart';
import '../helper/dependency.dart';
import '../helper/dialog_helper.dart';
import '../helper/responsive_helper.dart';

class MultiFilterWidget extends StatefulWidget {
  const MultiFilterWidget({super.key});

  @override
  _MultiFilterWidgetState createState() => _MultiFilterWidgetState();
}

class _MultiFilterWidgetState extends State<MultiFilterWidget> {
  bool isLoading = false;
  var municipalitiesRegions = getCtx()!.read<SurveyCubit>().state.municipalitiesRegions ?? [];



  Future<void> applyFilters() async {
    setState(() {
      getCtx()!.read<SurveyCubit>().state.filterOn = true;
      getCtx()!.read<SurveyCubit>().getCadastralParcelsWithFilters();
      Navigator.of(context).pop();
    });
  }



  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (data, state) {
      return SafeArea(
        bottom: true,
        top: false,
        minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
        child: Container(
          padding: EdgeInsets.all(Responsive.padding(context, 2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(tr('Filtrer et trier'), style: FontHelper.titleStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.w400)),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 10,
                    top: 0,
                    child: IconButton(
                      icon: Icon(
                        Icons.close,
                        size: 30,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ],
              ),
              Divider(color: ColorHelper.containerBorder),

              SizedBox(height: Responsive.padding(context, 2)),

              // Filter Options
              Expanded(
                child: ListView(
                  children: [
                    // Sort Filter
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Trier les résultats", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold)),
                          SizedBox(height: Responsive.padding(context, 1)),
                          GestureDetector(
                            onTap: () {
                              openScreen(
                                commonSelectedFilter,
                                args: LinkedHashMap.from({
                                  "data": FilterType.sort,
                                  "initialSelection": state.selectedSortOption,

                                }),
                              );
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [Text("Trier par", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)), Icon(Icons.arrow_forward_ios_outlined)],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                            child: Text(
                              state.selectedSortOption??"",
                              style: TextStyle(
                                fontSize: MediaQuery.of(context).size.width * 0.03,
                                color: ColorHelper.text,
                              ),
                            ),
                          ),
                          Divider(color: ColorHelper.containerBorder),
                        ],
                      ),
                    ),

                    // Region Filter
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Filtrer les résultats", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: Colors.black, fontWeight: FontWeight.bold)),
                          SizedBox(height: Responsive.padding(context, 1)),
                          GestureDetector(
                            onTap: () {
                              openScreen(
                                commonSelectedFilter,
                                args: LinkedHashMap.from({
                                  "data": FilterType.regions,
                                  "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedRegionFilter(),
                                }),
                              );
                            },
                            behavior: HitTestBehavior.opaque,

                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [Text("Région", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)), Icon(Icons.arrow_forward_ios_outlined)],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                            child: Text(
                              getCtx()!.read<SurveyCubit>().showSelectedRegionFilter(),
                              style: TextStyle(
                                fontSize: MediaQuery.of(context).size.width * 0.03,
                                color: ColorHelper.text,
                              ),
                            ),
                          ),
                          Divider(color: ColorHelper.containerBorder),
                        ],
                      ),
                    ),

                    // Municipality Filter
                    GestureDetector(
                      onTap: () {
                        openScreen(
                          commonSelectedFilter,
                          args: LinkedHashMap.from({
                            "data": FilterType.municipalities,
                            "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedMunicipalityFilter(),
                          }),
                        );
                      },
                      behavior: HitTestBehavior.opaque,

                      child: Padding(
                        padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Commune", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)),
                                Icon(Icons.arrow_forward_ios_outlined),
                              ],
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                              child: Text(
                                getCtx()!.read<SurveyCubit>().showSelectedMunicipalityFilter(),
                                style: TextStyle(
                                  fontSize: MediaQuery.of(context).size.width * 0.03,
                                  color: ColorHelper.text,
                                ),
                              ),
                            ),
                            Divider(color: ColorHelper.containerBorder),
                          ],
                        ),
                      ),
                    ),
                    // Section Filter
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () {
                             var data= getCtx()!.read<SurveyCubit>().showSelectedMunicipalityFilter();
                              if(data.isNotEmpty){
                                openScreen(
                                  commonSelectedFilter,
                                  args: LinkedHashMap.from({
                                    "data": FilterType.sections,
                                    "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedSectionFilter(),
                                  }),
                                );
                              }
                              else{
                                showOverlayToast(context, "Veuillez sélectionner la municipalité d'abord");
                              }

                            },
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [Text("Section", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)), Icon(Icons.arrow_forward_ios_outlined)],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                            child: Text(
                              getCtx()!.read<SurveyCubit>().showSelectedSectionFilter().join(', '),
                              style: TextStyle(
                                fontSize: MediaQuery.of(context).size.width * 0.03,
                                color: ColorHelper.text,
                              ),
                            ),
                          ),
                          Divider(color: ColorHelper.containerBorder),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        String? region = getCtx()!.read<SurveyCubit>().showSelectedRegionFilter();
                        if((region?? '').isNotEmpty) {
                          openScreen(
                            commonSelectedFilter,
                            args: LinkedHashMap.from({
                              "data": FilterType.said,
                              "initialSelection": getCtx()!.read<SurveyCubit>().state.saidList
                            }),
                          );
                          getCtx()!.read<SurveyCubit>().getSaidFilterOptions(region!);
                        }
                        else{
                          showOverlayToast(context, "Veuillez sélectionner la municipalité d'abord");
                        }
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("Said", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)),
                                Icon(Icons.arrow_forward_ios_outlined),
                              ],
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                              child: Text(
                                (getCtx()!.read<SurveyCubit>().state.saidList?? []).join(', '),
                                style: TextStyle(
                                  fontSize: MediaQuery.of(context).size.width * 0.03,
                                  color: ColorHelper.text,
                                ),
                              ),
                            ),],
                        ),
                      ),
                    ),
                    Divider(color: ColorHelper.containerBorder),



                    // Parcel Number Filter
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                      child: BlocBuilder<SurveyCubit, SurveyState>(
                        builder: (context, state) {
                          var parcelNumbers = getCtx()!.read<SurveyCubit>().showSelectedParcelNumberFilter();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap:(){
                                  openScreen(commonSelectedFilter,
                                  args: LinkedHashMap.from({
                                  "data": FilterType.parcelNumbers,
                                    "initialSelection": parcelNumbers??[],
                                  }),
                                  );
                                },
                                behavior: HitTestBehavior.opaque,

                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Numéro de parcelle",style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)),
                                    Icon(Icons.arrow_forward_ios_outlined)
                                  ],
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                                child: Text(
                                  parcelNumbers.join(",")??"",
                                  style: TextStyle(
                                    fontSize: MediaQuery.of(context).size.width * 0.03,
                                    color: ColorHelper.text,
                                  ),
                                ),
                              ),
                              Divider(),
                            ],
                          );
                        },
                      ),
                    ),

                    // Date Range Filter
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 2)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: Responsive.padding(context, 1)),
                          GestureDetector(
                            onTap: () {
                              openScreen(
                                commonSelectedFilter,
                                args: LinkedHashMap.from({
                                  "data": FilterType.dateRange,
                                  "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedDateFilter(),
                                }),
                              );
                            },
                            behavior: HitTestBehavior.opaque,

                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [Text("Filtrer par date", style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)), Icon(Icons.arrow_forward_ios_outlined)],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                            child: Text(
                              getCtx()!.read<SurveyCubit>().showSelectedDateFilter(),
                              style: TextStyle(
                                fontSize: MediaQuery.of(context).size.width * 0.03,
                                color: ColorHelper.text,
                              ),
                            ),
                          ),


                          // if (creationDateFilter != null)
                          //   Padding(
                          //     padding: EdgeInsets.all(Responsive.padding(context, 3)),
                          //     child: Text(
                          //         ' ${formatDate(creationDateFilter!.start)} ${tr("to")} ${formatDate(creationDateFilter!.end)}',
                          //         style: TextStyle(
                          //             fontSize: MediaQuery.of(context).size.width * 0.03,
                          //             fontWeight: FontWeight.normal,
                          //             color: ColorHelper.text)),
                          //   ),
                          Divider(color: ColorHelper.containerBorder),
                          GestureDetector(
                            onTap: () {
                            String? region = getCtx()!.read<SurveyCubit>().showSelectedRegionFilter();
                            if((region?? '').isNotEmpty) {
                              openScreen(
                                commonSelectedFilter,
                                args: LinkedHashMap.from({
                                  "data": FilterType.surveyType,
                                  "initialSelection": getCtx()!.read<SurveyCubit>().state.selectedSurveyType,
                                }),
                              );
                            }else{
                              showOverlayToast(context, "Veuillez sélectionner la municipalité d'abord");
                            }
                            },
                            behavior: HitTestBehavior.opaque,

                            child: Padding(
                              padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(tr("surveyType"), style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)),
                                      Icon(Icons.arrow_forward_ios_outlined),
                                    ],
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                                    child: Text(
                                      getCtx()!.read<SurveyCubit>().state.selectedSurveyType?.label ?? '',
                                      style: TextStyle(
                                        fontSize: MediaQuery.of(context).size.width * 0.03,
                                        color: ColorHelper.text,
                                      ),
                                    ),
                                  ),
                                  Divider(color: ColorHelper.containerBorder),
                                ],
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: () {
                            String? region = getCtx()!.read<SurveyCubit>().showSelectedRegionFilter();
                            if((region?? '').isNotEmpty) {
                              openScreen(
                                commonSelectedFilter,
                                args: LinkedHashMap.from({
                                  "data": FilterType.surveyStatus,
                                  "initialSelection": getCtx()!.read<
                                      SurveyCubit>().state.selectedSurveyStatus,
                                }),
                              );
                            }else{
                              showOverlayToast(context, "Veuillez sélectionner la municipalité d'abord");
                            }
                            },
                            behavior: HitTestBehavior.opaque,

                            child: Padding(
                              padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(tr("surveyStatus"), style: FontHelper.bodyStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.textTitle)),
                                      Icon(Icons.arrow_forward_ios_outlined),
                                    ],
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                                    child: Text(
                                      getCtx()!.read<SurveyCubit>().state.selectedSurveyStatus ?? '',
                                      style: TextStyle(
                                        fontSize: MediaQuery.of(context).size.width * 0.03,
                                        color: ColorHelper.text,
                                      ),
                                    ),
                                  ),
                                  Divider(color: ColorHelper.containerBorder),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Apply Button
              Padding(
                padding: EdgeInsets.all(Responsive.padding(context, 2)),
                child: MyButton(
                  width: Responsive.boxW(context, 90),
                  height: Responsive.boxH(context, 5),
                  gradient: LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                  onPressed: applyFilters,
                  child:
                      // isLoading
                      //     ? const CircularProgressIndicator(
                      //         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      //       )
                      Text('Afficher les résultats', style: FontHelper.titleStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.white)),
                ),
              ),

              Padding(
                padding: EdgeInsets.all(Responsive.padding(context, DeviceType.isTablet(context)? 1 :2)),
                child: MyButton(
                    width: Responsive.boxW(context, 90),
                    height: Responsive.boxH(context, 5),
                    gradient: LinearGradient(colors: [Colors.transparent, Colors.transparent]),
                    onPressed: () {
                      getCtx()!.read<SurveyCubit>().state.currentFilter = [];
                      getCtx()!.read<SurveyCubit>().state.saidList = [];
                      getCtx()!.read<SurveyCubit>().state.filterOn=false;
                      getCtx()!.read<SurveyCubit>().state.selectedSortOption=null;
                      getCtx()!.read<SurveyCubit>().state.selectedSurveyType=null;
                      getCtx()!.read<SurveyCubit>().state.selectedSurveyStatus=null;
                      getCtx()!.read<SurveyCubit>().state.toVisitCount=null;
                      getCtx()!.read<SurveyCubit>().state.cpTotalCount=null;
                      getCtx()!.read<SurveyCubit>().state.visitedCount=null;
                      getCtx()!.read<SurveyCubit>().getCadastralParcels();
                      Navigator.pop(context);
                    },
                    child:
                        // isLoading
                        //     ? const CircularProgressIndicator(
                        //         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        //       )
                        Text('Réinitialiser', style: FontHelper.titleStyle(isTab: DeviceType.isTablet(context),color: ColorHelper.buttonBrown))),
              ),
            ],
          ),
        ),
      );
    });
  }
}
