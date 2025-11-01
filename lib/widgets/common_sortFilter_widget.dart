import 'dart:convert';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/widgets/custom_popupMenuButton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/view/common_selected_filter.dart';
import 'dart:collection';

import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';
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
    var sectionJson = await rootBundle.loadString('assets/sections/section.json');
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
    var municipalitiesRegions = getCtx()!.read<SurveyCubit>().state.municipalitiesRegions ?? [];
    regions = municipalitiesRegions.map((e) => e['region'] as String).toSet().toList();
    municipalities = municipalitiesRegions.map((e) => e['municipality'] as String).toSet().toList();
    final selectedMunicipalityText = getCtx()!.read<SurveyCubit>().showSelectedMunicipalityFilter();
    _selectedMunicipality = selectedMunicipalityText.split(':').last.trim();

    final selectedRegionText = getCtx()!.read<SurveyCubit>().showSelectedRegionFilter();
    _selectedRegion = selectedRegionText.split(':').last.trim();
    updateFilterCount();
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, state) {
      final municipalities = municipalitiesRegions
          .where((e) => e['region'] == _selectedRegion)
          .map((e) => e['municipality'] as String)
          .toSet()
          .toList();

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
                  border: Border.all(color: ColorHelper.chipBorder),
                ),
                child: GestureDetector(
                  onTap: () {
                    showModalBottomSheet(
                      backgroundColor: Colors.white,
                      context:context,
                      isScrollControlled: true,
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.8,
                      ),
                      builder: (sheetContext) => MultiFilterWidget(),
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, DeviceType.isMobile(context) ? 4 : 4)),
                        child: Row(
                          children: [
                            // Icon(Icons.filter_list_rounded, color: ColorHelper.textTitle),
                            Image.asset(
                              'assets/icon/mdi_mixer-settings.png', // Update the path if different
                              width: Responsive.boxW(context, DeviceType.isTablet(context) ? 4.5 : 5.8),
                              height: Responsive.boxH(context, DeviceType.isTablet(context) ? 4.5 : 5.8),
                              // fit: BoxFit.contain,
                            ),
                            SizedBox(width: Responsive.boxW(context, DeviceType.isTablet(context) ? 2.5 :3)),
                            Text(
                              'Filtre',
                              style: FontHelper.captionStyle(isTab:DeviceType.isTablet(context),color: ColorHelper.textTitle, fontWeight: FontWeight.w400),
                            ),
                            if (selectedFilterCount > 0) ...[
                              SizedBox(width: Responsive.boxW(context, 2)),
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: ColorHelper.chipBorder,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  selectedFilterCount.toString(),
                                  style: FontHelper.bodyStyle(isTab:DeviceType.isTablet(context),color: Colors.white),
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
                width: Responsive.boxW(context, DeviceType.isMobile(context) ? 30 : 20),
                height: Responsive.boxH(context, DeviceType.isTablet(context) ? 4.8 : 6),
                child: CustomPopupMenuButton(
                  color: ColorHelper.chipBorder,
                  surfaceTintColor: ColorHelper.biege2,
                  buttonColor: _selectedRegion != null ? ColorHelper.biege2 : Colors.white,
                  items: regions ?? [],
                  padding: EdgeInsets.all(10),
                  onSelected: (value) {
                    setState(() {
                      _selectedRegion = value;
                      getCtx()!.read<SurveyCubit>().state.currentFilter = [];
                      getCtx()!.read<SurveyCubit>().state.filterOn = false;
                      // getCtx()!.read<SurveyCubit>().getCadastralParcels();
                    });
                    final filter = getCtx()!.read<SurveyCubit>().state.currentFilter;
                    filter?.removeWhere((condition) => condition is List && condition.isNotEmpty && condition[0] == 'region');
                    filter?.add(['region', 'like', _selectedRegion]);
                    getCtx()!.read<SurveyCubit>().updateFilter();
                    // getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
                  },
                  hint: 'Région',
                  selectedItem: (regions != null && regions!.contains(_selectedRegion)) ? _selectedRegion : null,
                ),
              ),

              SizedBox(width: Responsive.boxW(context, 2)),

              // Municipality Dropdown
              SizedBox(
                width: Responsive.boxW(context, DeviceType.isMobile(context) ? 35 : 20),
                height: Responsive.boxH(context,DeviceType.isTablet(context) ? 4.8 : 5.5),
                child: CustomPopupMenuButton(
                  surfaceTintColor: ColorHelper.biege2,
                  buttonColor: ColorHelper.biege2,
                  color: ColorHelper.chipBorder,
                  selectedItem: ((_selectedMunicipality??"").isNotEmpty) ? _selectedMunicipality : null,
                  hint: 'Commune',
                  items: municipalities ,
                  onChanged: (value) {
                    setState(() {
                      _selectedMunicipality = value ?? '';
                      // getCtx()!.read<SurveyCubit>().state.currentFilter = [];
                      getCtx()!.read<SurveyCubit>().state.filterOn = false;
                      // getCtx()!.read<SurveyCubit>().getCadastralParcels();
                    });
                    final filter = getCtx()!.read<SurveyCubit>().state.currentFilter;
                    filter?.removeWhere((condition) => condition is List && condition.isNotEmpty && condition[0] == 'municipality');
                    filter?.add(['municipality', 'like', _selectedMunicipality]);
                    getCtx()!.read<SurveyCubit>().updateFilter();
                  },
                ),
              ),

              SizedBox(width: Responsive.boxW(context, 2)),

              // Section Dropdown
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(Responsive.boxW(context, DeviceType.isMobile(context) ? 2 : 1.5)),
                  border: Border.all(color: ColorHelper.chipBorder),
                ),
                child: InkWell(
                  onTap: () {
                    var data= getCtx()!.read<SurveyCubit>().showSelectedMunicipalityFilter();
                    if(data.isNotEmpty){
                      openScreen(
                        commonSelectedFilter,
                        args: LinkedHashMap.from({
                          "data": FilterType.sections,
                          "isFilterApply": true,
                          "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedSectionFilter(),
                        }),
                      );
                    }
                    else{
                      toast(context, "Veuillez sélectionner la municipalité d'abord");
                    }


                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 3), vertical: Responsive.padding(context, DeviceType.isMobile(context) ? 2.5 : 1.5)),
                    child: Row(
                      children: [
                        Text(
                          'Section',
                          style: FontHelper.captionStyle(isTab:DeviceType.isTablet(context),color: ColorHelper.textTitle, fontWeight: FontWeight.w400),
                        ),
                        SizedBox(width: Responsive.boxW(context, 2)),
                        // Icon(Icons.arrow_right, color: ColorHelper.textTitle),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
