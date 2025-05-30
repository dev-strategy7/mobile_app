import 'dart:convert';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/view/common_selected_filter.dart';
import 'dart:collection';

import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';
import 'dropdown_custom.dart';
import 'filter_widget.dart';

class CommonSortFilterWidget extends StatefulWidget {
  final List filter;
  final bool showCount;

  const CommonSortFilterWidget({
    Key? key,
    required this.filter,
    this.showCount = false,
  }) : super(key: key);

  @override
  State<CommonSortFilterWidget> createState() => _CommonSortFilterWidgetState();
}

class _CommonSortFilterWidgetState extends State<CommonSortFilterWidget> {
  int selectedFilterCount = 0;
  var sections;

  String? _selectedMunicipality;
  String? _selectedRegion;

  List<String>? regions;
  List<String>? municipalities;

  @override
  void initState() {
    super.initState();
    getSections();
  }

  getSections() async {
    var sectionJson =
        await rootBundle.loadString('assets/sections/section.json');
    sections = json.decode(sectionJson);
  }

  void updateFilterCount() {
    final filters = getCtx()!.read<SurveyCubit>().state.currentFilter ?? [];
    final visibleFilters = filters.where((f) => f is List && f.isNotEmpty && f[0] != '_seen').toList();

    setState(() {
      selectedFilterCount = visibleFilters.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    var municipalitiesRegions =
        getCtx()!.read<SurveyCubit>().state.municipalitiesRegions ?? [];
    regions = municipalitiesRegions
        .map((e) => e['region'] as String)
        .toSet()
        .toList();
    municipalities = municipalitiesRegions
        .map((e) => e['municipality'] as String)
        .toSet()
        .toList();
    final selectedMunicipalityText =
        getCtx()!.read<SurveyCubit>().showSelectedMunicipalityFilter();
    _selectedMunicipality = selectedMunicipalityText.split(':').last.trim();

    final selectedRegionText =
        getCtx()!.read<SurveyCubit>().showSelectedRegionFilter();
    _selectedRegion = selectedRegionText.split(':').last.trim();
    updateFilterCount();
    return BlocBuilder<SurveyCubit,SurveyState>(
      builder: (context,state) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            height: Responsive.boxH(context, 5),
            child: Row(

              children: [
                // Filter Button with Count
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ColorHelper.borderButton),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        backgroundColor: Colors.white,
                        context: context,
                        isScrollControlled: true,
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.8,
                        ),
                        builder: (context) => MultiFilterWidget(),
                      );
                    },
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: Responsive.padding(
                                  context, DeviceType.isMobile(context) ? 4 : 4)),
                          child: Row(
                            children: [
                              // Icon(Icons.filter_list_rounded, color: ColorHelper.textTitle),
                              Image.asset(
                                'assets/icon/mdi_mixer-settings.png', // Update the path if different
                                width: Responsive.boxW(context, 5.8),
                                height: Responsive.boxH(context, 5.8),
                                // fit: BoxFit.contain,
                              ),
                              SizedBox(width: Responsive.boxW(context, 3)),
                              Text(
                                'Filtre',
                                style: FontHelper.bodyStyle(
                                    color: ColorHelper.textTitle),
                              ),
                              if (selectedFilterCount > 0) ...[
                                SizedBox(width: Responsive.boxW(context, 2)),
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: ColorHelper.buttonBrown,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    selectedFilterCount.toString(),
                                    style: FontHelper.bodyStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: Responsive.boxW(context, 2)),

                SizedBox(
                  width: Responsive.boxW(context, DeviceType.isMobile(context)?30:25),
                      height: Responsive.boxH(context, 6),
                  child: MyDropdown(

                    items: regions!.map((region) {
                      return DropdownMenuItem<String>(
                        value: region,
                        child: Text(region),
                      );
                    }).toList(),

                    onChanged: (value) {
                      setState(() {
                        _selectedRegion = value ?? '';
                      });
                      final filter = getCtx()!.read<SurveyCubit>().state.currentFilter;
                      filter?.removeWhere((condition) => condition is List && condition.isNotEmpty && condition[0] == 'region');
                      filter?.add(['region', 'in', _selectedRegion]);
                      getCtx()!.read<SurveyCubit>().updateFilter();
                      getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
                      // getCtx()!.read<SurveyCubit>().getEnterpriseMapData();
                    },
                    hint: 'Région',
                    selectedItem: (regions != null && regions!.contains(_selectedRegion)) ? _selectedRegion : null,

                  ),
                ),

                // Region Dropdown
                // Container(
                //     width: Responsive.boxW(context, DeviceType.isMobile(context)?30:25),
                //     height: Responsive.boxH(context, 5.5),
                //     color: Colors.red,
                //   // padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, DeviceType.isMobile(context) ? 2 : 1)),
                //   // decoration: BoxDecoration(
                //   //   color: Colors.red,
                //   //   borderRadius: BorderRadius.circular(10),
                //   //   border: Border.all(color: ColorHelper.borderButton),
                //   // ),
                //
                //
                //       // Regular handling for non-tablet devices
                //       child: DropdownButtonFormField<String>(
                //         value: (regions != null && regions!.contains(_selectedRegion)) ? _selectedRegion : null,
                //         decoration: InputDecoration(
                //           filled: true,
                //           fillColor: Colors.yellow,
                //           contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: DeviceType.isMobile(context)?8:0),
                //           // isDense: true,
                //           enabledBorder: OutlineInputBorder(
                //             borderRadius: BorderRadius.circular(10),
                //             borderSide: BorderSide(color: Colors.transparent),
                //           ),
                //           focusedBorder: OutlineInputBorder(
                //             borderRadius: BorderRadius.circular(10),
                //             borderSide: BorderSide(color: Colors.transparent),
                //           ),
                //         ),
                //         hint: Text(
                //           'Région',
                //           style: FontHelper.captionStyle(color: ColorHelper.textTitle),
                //         ),
                //         icon: Icon(Icons.arrow_drop_down, color: ColorHelper.textTitle),
                //         dropdownColor: ColorHelper.biege2,
                //         isExpanded: true,
                //         items: regions?.map((region) {
                //           return DropdownMenuItem<String>(
                //             value: region,
                //             child: Text(
                //               region,
                //               style: FontHelper.captionStyle(color: ColorHelper.textTitle,fontWeight: FontWeight.w500),
                //             ),
                //           );
                //         }).toList(),
                //         onChanged: (value) {
                //           setState(() {
                //             _selectedRegion = value ?? '';
                //           });
                //           final filter = getCtx()!.read<SurveyCubit>().state.currentFilter;
                //           filter?.removeWhere((condition) => condition is List && condition.isNotEmpty && condition[0] == 'region');
                //           filter?.add(['region', 'in', _selectedRegion]);
                //           getCtx()!.read<SurveyCubit>().updateFilter();
                //           getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
                //           getCtx()!.read<SurveyCubit>().getEnterpriseMapData();
                //         },
                //       )),



                SizedBox(width: Responsive.boxW(context, 2)),

                // Municipality Dropdown
                SizedBox(
                  width: Responsive.boxW(context, DeviceType.isMobile(context)?30:25),
                  height: Responsive.boxH(context, 5.5),
                  child: MyDropdown(
                    selectedItem: (municipalities != null && municipalities!.contains(_selectedMunicipality))
                        ? _selectedMunicipality
                        : null,

                    hint:
                      'Commune',
                    items: municipalities!.map((municipality) {
                      return DropdownMenuItem<String>(
                        value: municipality,
                        child: Text(
                          municipality,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedMunicipality = value ?? '';
                      });
                      final filter = getCtx()!.read<SurveyCubit>().state.currentFilter;
                      filter?.removeWhere((condition) =>
                      condition is List &&
                          condition.isNotEmpty &&
                          condition[0] == 'municipality');
                      filter?.add(['municipality', 'in', _selectedMunicipality]);
                      getCtx()!.read<SurveyCubit>().updateFilter();
                      getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
                      // getCtx()!.read<SurveyCubit>().getEnterpriseMapData();
                    },
                  ),
                ),

                SizedBox(width: Responsive.boxW(context, 2)),

                // Section Dropdown
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ColorHelper.borderButton),
                  ),
                  child: InkWell(
                    onTap: () {
                      openScreen(
                        commonSelectedFilter,
                        args: LinkedHashMap.from({
                          "data": FilterType.sections,
                          "isFilterApply":true
                        }),
                      );
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: Responsive.padding(context, 3),
                          vertical: Responsive.padding(context,DeviceType.isMobile(context)?2.7:1.2)),
                      child: Row(
                        children: [
                          Text(
                            'Section',
                            style: FontHelper.bodyStyle(color: ColorHelper.textTitle),
                          ),
                          SizedBox(width: Responsive.boxW(context, 2)),
                          Icon(Icons.arrow_right, color: ColorHelper.textTitle),
                        ],
                      ),
                    ),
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
