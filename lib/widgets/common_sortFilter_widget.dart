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

  @override
  void initState() {
    super.initState();

    getMunicipalityRegionList();
  }

  getMunicipalityRegionList() async {
    await getCtx()!.read<SurveyCubit>().getMunicipalitiesRegion();
    var sectionJson = await rootBundle.loadString('assets/sections/section.json');
    sections = json.decode(sectionJson);
  }

  void updateFilterCount() {
    final filters = getCtx()!.read<SurveyCubit>().state.currentFilter ?? [];
    setState(() {
      selectedFilterCount = filters.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    updateFilterCount();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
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
              onTap: (){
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.filter_list_rounded, color: ColorHelper.textTitle),
                        const SizedBox(width: 8),
                        Text(
                          'Filtre',
                          style: FontHelper.bodyStyle(color: ColorHelper.textTitle),
                        ),
                        if (selectedFilterCount > 0) ...[
                          const SizedBox(width: 8),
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
          const SizedBox(width: 8),

          // Region Dropdown
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ColorHelper.borderButton),
            ),
            child: InkWell(
              onTap: () {
                openScreen(commonSelectedFilter,
                  args: LinkedHashMap.from({
                    "data": FilterType.regions,
                  }),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      'Région',
                      style: FontHelper.bodyStyle(color: ColorHelper.textTitle),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, color: ColorHelper.textTitle),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Municipality Dropdown
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ColorHelper.borderButton),
            ),
            child: InkWell(
              onTap: () {
                openScreen(commonSelectedFilter,
                  args: LinkedHashMap.from({
                    "data": FilterType.municipalities,
                  }),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      'Commune',
                      style: FontHelper.bodyStyle(color: ColorHelper.textTitle),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, color: ColorHelper.textTitle),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Section Dropdown
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ColorHelper.borderButton),
            ),
            child: InkWell(
              onTap: () {
                openScreen(commonSelectedFilter,
                  args: LinkedHashMap.from({
                    "data": FilterType.sections,
                  }),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Text(
                      'Section',
                      style: FontHelper.bodyStyle(color: ColorHelper.textTitle),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.arrow_drop_down, color: ColorHelper.textTitle),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


