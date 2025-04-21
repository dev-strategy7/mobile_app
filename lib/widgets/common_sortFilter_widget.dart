import 'dart:convert';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';
import 'filter_widget.dart';

class sortFilter extends StatefulWidget {
  List filter;

  bool showCount;
  sortFilter(
      {super.key,
        this.showCount=false,
      required this.filter,
     });
  @override
  State<sortFilter> createState() => _sortFilterState();
}

class _sortFilterState extends State<sortFilter> {

  String _sortOrder = "descending";
 var sections;
  void _sortData() {
    setState(() {
      if (_sortOrder == "ascending") {
        getCtx()!
            .read<SurveyCubit>()
            .getCadastralSurveyData(sort: "creation asc");
      } else {
        getCtx()!
            .read<SurveyCubit>()
            .getCadastralSurveyData(sort: "creation desc");
      }
    });
  }

  getMunicipalityRegionList() async {
    await getCtx()!.read<SurveyCubit>().getMunicipalitiesRegion();
     var sectionJson = await rootBundle.loadString('assets/sections/section.json');
    sections=json.decode(sectionJson);
  }



  @override
  void initState() {
    getMunicipalityRegionList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: Responsive.padding(context, 5),
              vertical: Responsive.padding(context, 2)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: Responsive.padding(context, 2)),
                  child: ElevatedButton.icon(
                    iconAlignment: IconAlignment.start,
                    style: ElevatedButton.styleFrom(
                      elevation: 2,
                      backgroundColor: Theme.of(context).primaryColor,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(
                          horizontal: Responsive.padding(context, 2)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            shadowColor: ColorHelper.cyan,
                            backgroundColor: ColorHelper.limeGreen,
                            scrollable: true,
                            content: SizedBox(
                              width: double.maxFinite,
                              child: Column(
                                children: [
                                  ListTile(
                                    title: Text(tr('descending'),
                                        style: getTextTheme(getCtx()!)
                                            .labelSmall
                                            ?.copyWith(
                                                fontSize: Responsive.fontSize(
                                                    getCtx()!, 4),
                                                fontWeight: FontWeight.normal,
                                                color: ColorHelper.text)),
                                    leading: Radio<String>(
                                      activeColor: ColorHelper.cyan,
                                      value: 'descending',
                                      groupValue: _sortOrder,
                                      onChanged: null,
                                      // (value) {
                                      //   setState(() {
                                      //     _sortOrder = value!;
                                      //   });
                                      //   _sortData(); // Apply sorting immediately
                                      //   Navigator.of(context).pop();
                                      // },
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _sortOrder = 'descending';
                                      });
                                      _sortData(); // Apply sorting immediately
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                  ListTile(
                                    title: Text(tr('ascending'),
                                        style: getTextTheme(getCtx()!)
                                            .labelSmall
                                            ?.copyWith(
                                                fontSize: Responsive.fontSize(
                                                    getCtx()!, 4),
                                                fontWeight: FontWeight.normal,
                                                color: ColorHelper.text)),
                                    leading: Radio<String>(
                                      activeColor: ColorHelper.cyan,
                                      value: 'ascending',
                                      groupValue: _sortOrder,
                                      onChanged:null,
                                      // (value) {
                                      //   setState(() {
                                      //     _sortOrder = value!;
                                      //   });
                                      //   _sortData(); // Apply sorting immediately
                                      //   Navigator.of(context).pop();
                                      // },
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _sortOrder = 'ascending';
                                      });
                                      _sortData(); // Apply sorting immediately
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                ],
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).pop(); // Close dialog
                                },
                                child: Text(
                                  tr('close'),
                                  style: getTextTheme(getCtx()!)
                                      .labelSmall
                                      ?.copyWith(
                                          fontSize:
                                              Responsive.fontSize(getCtx()!, 3),
                                          fontWeight: FontWeight.normal,
                                          color: ColorHelper.text),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    icon: Icon(
                      size: Responsive.fontSize(context, 4),
                      Icons.swap_vert_outlined,
                      color: Colors.white,
                    ),
                    label: Text(
                      tr('sort'),
                      style: getTextTheme(getCtx()!).labelSmall?.copyWith(
                          fontSize: Responsive.fontSize(getCtx()!, 3),
                          fontWeight: FontWeight.normal,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
              getCtx()!
                  .read<SurveyCubit>().state.connectionStatus==ConnectivityStatus.online
                  ? Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: Responsive.padding(context, 2)),
                        child: ElevatedButton.icon(
                          iconAlignment: IconAlignment.start,
                          style: ElevatedButton.styleFrom(
                            elevation: 2,
                            backgroundColor: Theme.of(context).primaryColor,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(
                                horizontal: Responsive.padding(context, 2)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6)),
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  shadowColor: ColorHelper.cyan,
                                  backgroundColor: ColorHelper.limeGreen,
                                  scrollable: true,
                                  content: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight: MediaQuery.of(context)
                                              .size
                                              .height *
                                          0.7, // Limit height to 60% of screen
                                    ),
                                    child: SizedBox(
                                      width: double.maxFinite,
                                      child: MultiFilterWidget(
                                        // regions: regions,
                                        sections: sections,
                                        data: widget.filter,
                                        // Pass relevant data here
                                      ),
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context)
                                            .pop(); // Close dialog
                                      },
                                      child: Text(
                                        tr('close'),
                                        style: getTextTheme(getCtx()!)
                                            .labelSmall
                                            ?.copyWith(
                                                fontSize: Responsive.fontSize(
                                                    getCtx()!, 4),
                                                fontWeight: FontWeight.normal,
                                                color: ColorHelper.text),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          icon: Icon(
                            size: Responsive.fontSize(context, 4),
                            Icons.filter_list,
                            color: Colors.white,
                          ),

                          label: Text(
                            tr('filterCadastral'),
                            style: getTextTheme(getCtx()!).labelSmall?.copyWith(
                                fontSize: Responsive.fontSize(getCtx()!, 3),
                                fontWeight: FontWeight.normal,
                                color: Colors.white),
                          ),
                          // ],
                          // ),
                        ),
                      ),
                    )
                  : Container(),
              getCtx()!.read<SurveyCubit>().state.filterOn == true
                  ? Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: Responsive.padding(context, 2)),
                        child: ElevatedButton.icon(
                          iconAlignment: IconAlignment.start,
                          style: ElevatedButton.styleFrom(
                            elevation: 2,
                            backgroundColor: Theme.of(context).primaryColor,
                            shadowColor: Colors.transparent,
                            padding: EdgeInsets.symmetric(
                                horizontal: Responsive.padding(context, 2)),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(6)),
                          ),
                          onPressed: () async{
                            getCtx()!.read<SurveyCubit>().state.currentFilter = [];
                            // await getCtx()!.read<SurveyCubit>().getCadastralSurveyData(isMap:true,pageLimit: '*', sort: 'creation desc');
                            getCtx()!
                                .read<SurveyCubit>()
                                .getCadastralSurveyData();
                            getCtx()!.read<SurveyCubit>().getEnterpriseMapData();
                          },
                          icon: Icon(
                            size: Responsive.fontSize(context, 4),
                            Icons.clear,
                            color: Colors.white,
                          ),
                          label: Text(tr('clearFilters'),
                              style: getTextTheme(getCtx()!)
                                  .labelSmall
                                  ?.copyWith(
                                      fontSize:
                                          Responsive.fontSize(getCtx()!, 2.5),
                                      fontWeight: FontWeight.normal,
                                      color: Colors.white)),
                        ),
                      ),
                    )
                  : Container(),
            ],
          ),
        ),
        getCtx()!.read<SurveyCubit>().state.filterOn==true
            ? Container(
                // color: ColorHelper.white,
                margin: EdgeInsets.symmetric(
                  horizontal: Responsive.padding(context, 5),
                  vertical: Responsive.padding(context, 2),
                ),

                child: Wrap(
                  alignment: WrapAlignment.start,
                  spacing: Responsive.padding(context, 1), // Horizontal space between items
                  runSpacing: Responsive.padding(context, 1), //
                  children: [
                    _buildFilterRow(
                        context,
                        getCtx()!
                            .read<SurveyCubit>()
                            .showSelectedRegionFilter()),
                    _buildFilterRow(
                        context,
                        getCtx()!
                            .read<SurveyCubit>()
                            .showSelectedMunicipalityFilter()),
                    _buildFilterRow(
                        context,
                        getCtx()!
                            .read<SurveyCubit>()
                            .showSelectedDateFilter()),
                    _buildFilterRow(
                        context,
                        getCtx()!
                            .read<SurveyCubit>()
                            .showSelectedSectionFilter()),
                    _buildFilterRow(
                        context,
                        getCtx()!
                            .read<SurveyCubit>()
                            .showSelectedParcelNumberFilter()),
                  ].where((row) => row != null).cast<Widget>().toList(),
                ),
              )
            : Container(),
          // Visibility(
          //   visible: widget.showCount,
          //   child: Row(
          //   mainAxisAlignment: MainAxisAlignment.start,
          //   children: [
          //     Padding(
          //       padding: EdgeInsets.symmetric(
          //           horizontal: Responsive.padding(context, 6)),
          //       child: Text(
          //         "${widget.connectivityStatus ? getCtx()!.read<SurveyCubit>().state.cadCount: getCtx()!.read<SurveyCubit>().state.cadastralParcel?.data?.length} ${tr('cadastralParcel')} ",
          //         style: getTextTheme(context).bodySmall?.copyWith(
          //               fontSize: Responsive.fontSize(context, 3),
          //             ),
          //       ),
          //     ),
          //   ],
          //           ),
          // ),
      ],
    );
  }
  Widget? _buildFilterRow(BuildContext context, String filterValue) {
    if (filterValue.isEmpty) return null;
    // Trim text on the left side of the colon
    final String value = filterValue.contains(':')
        ? filterValue.split(':').last.trim()
        : filterValue;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 1)),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: Responsive.padding(context,3),
          vertical: Responsive.padding(context, 2),
        ),
        decoration: BoxDecoration(
          color: ColorHelper.white,
          borderRadius: BorderRadius.circular(Responsive.fontSize(context, 5)),
          border: Border.all(color: ColorHelper.cyan, width: 1),
        ),
        child: Text(
          value,
          style: getTextTheme(context).bodySmall?.copyWith(
            fontSize: Responsive.fontSize(context, 3),
            color: ColorHelper.text,
          ),
        ),
      ),
    );
  }

}


