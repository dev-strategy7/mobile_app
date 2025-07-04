import 'dart:convert';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/helper/theme_helper.dart';
import 'package:REPAE/view/common_filter_screen.dart';
import 'package:REPAE/widgets/custom_popupMenuButton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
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
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Filter Button with Count
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ColorHelper.chipBorder),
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
                      padding: EdgeInsets.symmetric(horizontal:15),
                      child: Row(
                        children: [
                          // Icon(Icons.filter_list_rounded, color: ColorHelper.textTitle),
                          Image.asset(
                            'assets/icon/mdi_mixer-settings.png', // Update the path if different
                            width: 40,
                            height: 25,
                            // fit: BoxFit.contain,
                          ),
                          SizedBox(width: Responsive.boxW(context, 1)),
                          Text(
                            'Filtre',
                            style: TextStylesHelper.titleMedium(context).copyWith(color: ColorHelper.textTitle),
                          ),
                          if (selectedFilterCount > 0) ...[
                            SizedBox(width: Responsive.boxW(context, 1)),
                            Container(
                              padding:  EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: ColorHelper.chipBorder,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                selectedFilterCount.toString(),
                                style: TextStylesHelper.titleMedium(context).copyWith(color: Colors.white),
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

            CustomPopupMenuButton(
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
                  getCtx()!.read<SurveyCubit>().getCadastralParcels();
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

            SizedBox(width: Responsive.boxW(context, 2)),

            // Municipality Dropdown
            CustomPopupMenuButton(
              surfaceTintColor: ColorHelper.biege2,
              buttonColor: ColorHelper.biege2,
              color: ColorHelper.chipBorder,
              selectedItem: (municipalities != null && municipalities!.contains(_selectedMunicipality)) ? _selectedMunicipality : null,
              hint: 'Commune',
              padding: EdgeInsets.all(10),
              items: municipalities ?? [],
              onChanged: (value) {
                setState(() {
                  _selectedMunicipality = value ?? '';
                  getCtx()!.read<SurveyCubit>().state.currentFilter = [];
                  getCtx()!.read<SurveyCubit>().state.filterOn = false;
                  getCtx()!.read<SurveyCubit>().getCadastralParcels();
                });
                final filter = getCtx()!.read<SurveyCubit>().state.currentFilter;
                filter?.removeWhere((condition) => condition is List && condition.isNotEmpty && condition[0] == 'municipality');
                filter?.add(['municipality', 'like', _selectedMunicipality]);
                getCtx()!.read<SurveyCubit>().updateFilter();
              },
            ),

            SizedBox(width: Responsive.boxW(context, 2)),

            // Section Dropdown
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16,vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ColorHelper.chipBorder),
              ),
              child: InkWell(
                onTap: () {
                  openScreen(
                    commonSelectedFilter,
                    args: LinkedHashMap.from({
                      "data": FilterType.sections,
                      "isFilterApply": true,
                      "initialSelection": getCtx()!.read<SurveyCubit>().showSelectedSectionFilter(),
                    }),
                  );
                },
                child: Text(
                  'Section',
                  style: TextStylesHelper.titleMedium(context).copyWith(color: ColorHelper.textTitle),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
