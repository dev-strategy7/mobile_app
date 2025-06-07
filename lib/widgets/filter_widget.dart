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
import '../helper/responsive_helper.dart';

class MultiFilterWidget extends StatefulWidget {
  // List? data = [];
  // var sections;
  MultiFilterWidget({super.key});

  @override
  _MultiFilterWidgetState createState() => _MultiFilterWidgetState();
}

class _MultiFilterWidgetState extends State<MultiFilterWidget> {
  // String? regionFilter;
  // String? municipalityFilter;
  // String? sectionFilter;
  // String? parcelNumber;
  // DateTimeRange? creationDateFilter;
  bool isLoading = false;
  var municipalitiesRegions =
      getCtx()!.read<SurveyCubit>().state.municipalitiesRegions ?? [];

  @override
  void initState() {
    super.initState();
    // final filters = getCtx()!.read<SurveyCubit>().state.currentFilter;
    // for (var filter in filters ?? []) {
    //   if (filter[0] == "region") {
    //     regionFilter = filter[2];
    //   } else if (filter[0] == "municipality") {
    //     municipalityFilter = filter[2];
    //   } else if (filter[0] == "section") {
    //     sectionFilter = filter[2];
    //   } else if (filter[0] == "cadastral_parcel_number") {
    //     parcelNumber = filter[2];
    //   }
    // }
    // if(sectionFilter==null){
    //   getCtx()!.read<SurveyCubit>().state.parcelNumbers=[];
    // }
  }

  Future<void> applyFilters() async {
    setState(() {

      // if (regionFilter != null) {
      //   filter.add(["region", "like", regionFilter]);
      // }
      //
      // if (municipalityFilter != null) {
      //   filter.add(["municipality", "=", municipalityFilter]);
      // }
      //
      // if (sectionFilter != null) {
      //   filter.add(["section", "=", sectionFilter]);
      // }
      // if (parcelNumber != null) {
      //   filter.add(["cadastral_parcel_number", "like", parcelNumber]);
      // }
      //
      // if (creationDateFilter != null) {
      //   filter.add([
      //     "created_datetime",
      //     "Between",
      //     [
      //       formatDate(creationDateFilter!.start).toString(),
      //       formatDate(creationDateFilter!.end).toString()
      //     ]
      //   ]);
      // }
      getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
      // getCtx()!.read<SurveyCubit>().getEnterpriseMapData();
      Navigator.of(context).pop();
    });
  }

  // String? determineMunicipalityFilter() {
  //   if (regionFilter != null && regionFilter!.isNotEmpty) {
  //     final isValid = municipalitiesRegions.any(
  //       (municipality) =>
  //           municipality['region'] == regionFilter &&
  //           municipality['municipality'] == municipalityFilter,
  //     );
  //
  //     if (isValid) {
  //       return municipalityFilter;
  //     }
  //
  //     final firstValidMunicipality = municipalitiesRegions.firstWhere(
  //       (municipality) => municipality['region'] == regionFilter,
  //       orElse: () => null,
  //     );
  //     return firstValidMunicipality?['municipality'];
  //   }
  //   return null;
  // }

  showParcelNumbers(section) async {
    await getCtx()!.read<SurveyCubit>().getParcelNumbers(section);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit,SurveyState>(
      builder: (data,state) {
        return SafeArea(
          bottom: true,
          top:false,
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
                        child: Text(
                          tr('Filtrer et trier'),
                          style: FontHelper.titleStyle(color: Colors.black)
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 10,
                      top: 0,
                      child: IconButton(
                        icon: Icon(Icons.close,size: 30,),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
                Divider(color:ColorHelper.containerBorder),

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
                            Text(
                              "Trier les résultats",
                              style: FontHelper.bodyStyle(color: Colors.black,fontWeight: FontWeight.bold)
                            ),
                            SizedBox(height: Responsive.padding(context, 1)),
                            GestureDetector(
                              onTap: (){
                                openScreen(commonSelectedFilter,
                                args: LinkedHashMap.from({
                                  "data": FilterType.sort,
                                }),
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Sort By",style: FontHelper.bodyStyle(color: ColorHelper.textTitle)),
                                  Icon(Icons.arrow_forward_ios_outlined)
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                              // child: Text(
                              //   // getCtx()!.read<SurveyCubit>().showSelectedRegionFilter(),
                              //   style: TextStyle(
                              //     fontSize: MediaQuery.of(context).size.width * 0.03,
                              //     color: ColorHelper.text,
                              //   ),
                              // ),
                            ),
                            Divider(color:ColorHelper.containerBorder),

                          ],
                        ),
                      ),

                      // Region Filter
                      Padding(
                        padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(
                              "Filtrer les résultats",
                              style: FontHelper.bodyStyle(color: Colors.black,fontWeight: FontWeight.bold)
                            ),
                            SizedBox(height: Responsive.padding(context, 1)),
                            GestureDetector(
                              onTap:(){
                                openScreen(commonSelectedFilter,
                                args: LinkedHashMap.from({
                                "data": FilterType.regions,
                                  "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedRegionFilter(),

                                }),
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Region",style: FontHelper.bodyStyle(color: ColorHelper.textTitle)),
                                  Icon(Icons.arrow_forward_ios_outlined)
                                ],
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
                            Divider(color:ColorHelper.containerBorder),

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
                        child: Padding(
                          padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Municipality", style: FontHelper.bodyStyle(color: ColorHelper.textTitle)),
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
                              Divider(color:ColorHelper.containerBorder),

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
                              onTap:(){
                                openScreen(commonSelectedFilter,
                                args: LinkedHashMap.from({
                                "data": FilterType.sections,
                                  "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedSectionFilter(),
                                }),
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Section",style: FontHelper.bodyStyle(color: ColorHelper.textTitle)),
                                  Icon(Icons.arrow_forward_ios_outlined)
                                ],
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

                            Divider(color:ColorHelper.containerBorder),

                          ],
                        ),
                      ),

                      // Parcel Number Filter
                      // Padding(
                      //   padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
                      //   child: BlocBuilder<SurveyCubit, SurveyState>(
                      //     builder: (context, state) {
                      //       return Column(
                      //         crossAxisAlignment: CrossAxisAlignment.start,
                      //         children: [
                      //           GestureDetector(
                      //             onTap:(){
                      //               openScreen(commonSelectedFilter,
                      //               args: LinkedHashMap.from({
                      //               "data": FilterType.parcelNumbers,
                      //               }),
                      //               );
                      //             },
                      //             child: Row(
                      //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      //               children: [
                      //                 Text("Parcel Number",style: FontHelper.titleStyle(color: ColorHelper.textTitle)),
                      //                 Icon(Icons.arrow_forward_ios_outlined)
                      //               ],
                      //             ),
                      //           ),
                      //           Padding(
                      //             padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                      //             child: Text(
                      //               parcelNumber ?? "",
                      //               style: TextStyle(
                      //                 fontSize: MediaQuery.of(context).size.width * 0.03,
                      //                 color: ColorHelper.text,
                      //               ),
                      //             ),
                      //           ),
                      //           Divider(),
                      //         ],
                      //       );
                      //     },
                      //   ),
                      // ),


                      // Date Range Filter
                      Padding(
                        padding: EdgeInsets.all(Responsive.padding(getCtx()!, 2)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            SizedBox(height: Responsive.padding(context, 1)),
                            GestureDetector(
                              onTap:(){
                                openScreen(commonSelectedFilter,
                                  args: LinkedHashMap.from({
                                    "data": FilterType.dateRange,
                                    "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedDateFilter(),
                                  }),
                                );
                              },
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("Date Range",style: FontHelper.bodyStyle(color: ColorHelper.textTitle)),
                                  Icon(Icons.arrow_forward_ios_outlined)
                                ],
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
                            Divider(color:ColorHelper.containerBorder),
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
           gradient: LinearGradient(colors: [ColorHelper.buttonBrown,ColorHelper.buttonBrown]),
                    onPressed:    applyFilters,
                    child:
                    // isLoading
                    //     ? const CircularProgressIndicator(
                    //         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    //       )
                    Text('Afficher +{xxx} résultats',
                            style: FontHelper.titleStyle(color: ColorHelper.white)),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(Responsive.padding(context, 2)),
                  child: MyButton(
                    width: Responsive.boxW(context, 90),
                    height: Responsive.boxH(context, 5),
                    gradient: LinearGradient(colors: [Colors.transparent,Colors.transparent]),
                    onPressed: (){
                      getCtx()!.read<SurveyCubit>().state.currentFilter=[];
                      getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
                      Navigator.pop(context);
                    },
                    child:
                    // isLoading
                    //     ? const CircularProgressIndicator(
                    //         valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    //       )
                    Text('Réinitialiser',
                        style: FontHelper.titleStyle(color: ColorHelper.buttonBrown))
                  ),
                ),

              ],
            ),
          ),
        );
      }
    );
  }
}
