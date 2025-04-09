import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/survey_cubit.dart';
import '../helper/color_helper.dart';
import '../helper/dependency.dart';
import '../helper/responsive_helper.dart';

class MultiFilterWidget extends StatefulWidget {
  List? data = [];
  var sections;
  MultiFilterWidget({super.key, required this.data, this.sections});

  @override
  _MultiFilterWidgetState createState() => _MultiFilterWidgetState();
}

class _MultiFilterWidgetState extends State<MultiFilterWidget> {
  String? regionFilter;
  String? municipalityFilter;
  String? sectionFilter;
  String? parcelNumber;
  DateTimeRange? creationDateFilter;
  bool isLoading = false;
  var municipalitiesRegions =
      getCtx()!.read<SurveyCubit>().state.municipalitiesRegions ?? [];
  @override
  void initState() {
    print("initstate");
    super.initState();
    // getCtx()!.read<SurveyCubit>().state.parcelNumbers=[];
    // Load initial filters from the state
    final filters = getCtx()!.read<SurveyCubit>().state.currentFilter;
    for (var filter in filters ?? []) {
      if (filter[0] == "region") {
        regionFilter = filter[2];
      } else if (filter[0] == "municipality") {
        municipalityFilter = filter[2];
      } else if (filter[0] == "section") {
        sectionFilter = filter[2];
      } else if (filter[0] == "cadastral_parcel_number") {
        parcelNumber = filter[2];
      }
    }
    if(sectionFilter==null){
      getCtx()!.read<SurveyCubit>().state.parcelNumbers=[];

    }
  }

  //filters based on user inputs
  Future<void> applyFilters() async {
    // Simulate API call delay.

    setState(() {
      List filter = widget.data ?? [];

// Add the region filter if it's not empty
      if (regionFilter != null) {
        filter.add(["region", "like", regionFilter]);
      }

// Add the municipality filter if it's not null
      if (municipalityFilter != null) {
        filter.add(["municipality", "=", municipalityFilter]);
      }

      if (sectionFilter != null) {
        filter.add(["section", "=", sectionFilter]);
      }
      if (parcelNumber != null) {
        filter.add(["cadastral_parcel_number", "like", parcelNumber]);
      }

// Add the creation date filter if it's not null
      if (creationDateFilter != null) {
        filter.add([
          "created_datetime",
          "Between",
          [
            formatDate(creationDateFilter!.start).toString(),
            formatDate(creationDateFilter!.end).toString()
          ]
        ]);
      }
      getCtx()!.read<SurveyCubit>().state.currentFilter = filter;
      getCtx()!.read<SurveyCubit>().getCadastralSurveyData();
      getCtx()!.read<SurveyCubit>().getEnterpriseMapData();
      Navigator.of(context).pop();
    });
  }

  String? determineMunicipalityFilter() {
    if (regionFilter != null && regionFilter!.isNotEmpty) {
      // Check if municipalityFilter is valid for the selected region
      final isValid = municipalitiesRegions.any(
        (municipality) =>
            municipality['region'] == regionFilter &&
            municipality['municipality'] == municipalityFilter,
      );

      if (isValid) {
        return municipalityFilter; // Keep current value if valid
      }

      // Automatically select the first municipality in the region
      final firstValidMunicipality = municipalitiesRegions.firstWhere(
        (municipality) => municipality['region'] == regionFilter,
        orElse: () => null,
      );
      return firstValidMunicipality?['municipality'];
    }
    return null; // Reset if no valid region is selected
  }

  showParcelNumbers(section) async {
    await getCtx()!.read<SurveyCubit>().getParcelNumbers(section);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorHelper.limeGreen,
      body: Column(
        children: [
          // Region Filter
          Padding(
            padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  dropdownColor: ColorHelper.limeGreen,
                  value: regionFilter,
                  decoration: InputDecoration(
                    floatingLabelStyle: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.03,
                        fontWeight: FontWeight.normal,
                        color: ColorHelper.text),
                    focusColor: ColorHelper.white,
                    filled: true,
                    fillColor: ColorHelper.white,
                    labelText: tr('filterByRegion'),
                    labelStyle:TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.03,
                      fontWeight: FontWeight.normal,
                      color: ColorHelper.text,
                    ) ,
                    border: const OutlineInputBorder(),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(
                          color: ColorHelper.cyan,
                          width: 1), // Border when not focused
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(
                          color: ColorHelper.cyan,
                          width: 1), // Border when focused
                    ),
                  ),
                  items: municipalitiesRegions
                      .map<DropdownMenuItem<String>>(
                          (region) => DropdownMenuItem<String>(
                                value: region['region'],
                                child: Text(region['region'] ?? ""),
                              ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      regionFilter = value;
                      municipalityFilter = determineMunicipalityFilter();
                      sectionFilter = null;
                      parcelNumber = null;
                    });
                  },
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
              ],
            ),
          ),

          // Municipality Filter
          Padding(
            padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  dropdownColor: ColorHelper.limeGreen,
                  value: municipalityFilter,
                  decoration: InputDecoration(
                    floatingLabelStyle: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.03,
                        fontWeight: FontWeight.normal,
                        color: ColorHelper.text),
                    focusColor: ColorHelper.white,
                    filled: true,
                    fillColor: ColorHelper
                        .white, // Ensures the background color is applied
                    labelText: tr('selectMunicipality'),
                    labelStyle:TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.03,
                      fontWeight: FontWeight.normal,
                      color: ColorHelper.text,
                    ) ,
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: ColorHelper.cyan,
                          width: 1), // Border when not focused
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: ColorHelper.cyan,
                          width: 1), // Border when focused
                    ),
                  ),
                  items: (regionFilter != null &&
                          regionFilter.toString().isNotEmpty)
                      ? municipalitiesRegions
                          .where((municipality) =>
                              regionFilter ==
                              municipality[
                                  'region']) // Filter when condition is met
                          .map<DropdownMenuItem<String>>(
                            (municipality) => DropdownMenuItem<String>(
                              value: municipality['municipality'],
                              child: Text(municipality['municipality'] ?? ""),
                            ),
                          )
                          .toList()
                      : municipalitiesRegions
                          .map<DropdownMenuItem<String>>(
                            (municipality) => DropdownMenuItem<String>(
                              value: municipality['municipality'],
                              child: Text(municipality['municipality'] ?? ""),
                            ),
                          )
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      municipalityFilter = value;
                      sectionFilter = null;
                      parcelNumber = null;
                    });
                  },
                ),
                Padding(
                  padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                  child: Text(
                    getCtx()!
                        .read<SurveyCubit>()
                        .showSelectedMunicipalityFilter(),
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.03,
                      color: ColorHelper.text,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  dropdownColor: ColorHelper.limeGreen,
                  value: sectionFilter,
                  decoration: InputDecoration(
                    floatingLabelStyle: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.03,
                        fontWeight: FontWeight.normal,
                        color: ColorHelper.text),
                    focusColor: ColorHelper.white,
                    filled: true,
                    fillColor: ColorHelper
                        .white, // Ensures the background color is applied
                    labelText: tr('selectSection'),
                    labelStyle:TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.03,
                      fontWeight: FontWeight.normal,
                      color: ColorHelper.text,
                    ) ,
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: ColorHelper.cyan,
                          width: 1), // Border when not focused
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: ColorHelper.cyan,
                          width: 1), // Border when focused
                    ),
                  ),
                  items: (widget.sections[municipalityFilter ?? ""])
                          ?.map<DropdownMenuItem<String>>((item) {
                        return DropdownMenuItem<String>(
                          value: item ?? '',
                          child: Text(item ?? ''),
                        );
                      }).toList() ??
                      [],
                  onChanged: (value) {
                    setState(() {
                      sectionFilter = value;
                      parcelNumber = null;
                    });
                    showParcelNumbers(sectionFilter);
                  },
                ),
              ],
            ),
          ),

          SizedBox(height: Responsive.padding(context, 4),),
          Padding(
            padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
            child: BlocBuilder<SurveyCubit, SurveyState>(
              // buildWhen: (previous, current) =>
              //     previous.parcelNumbers != current.parcelNumbers,
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      dropdownColor: ColorHelper.limeGreen,
                      value: parcelNumber,
                      decoration: InputDecoration(
                        floatingLabelStyle: TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.03,
                          fontWeight: FontWeight.normal,
                          color: ColorHelper.text,
                        ),
                        focusColor: ColorHelper.white,
                        filled: true,
                        fillColor: ColorHelper.white, // Background color
                        labelText: tr('parcelNumber'),
                        labelStyle:TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.03,
                          fontWeight: FontWeight.normal,
                          color: ColorHelper.text,
                        ) ,
                        border: const OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: ColorHelper.cyan, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: ColorHelper.cyan, width: 1),
                        ),
                      ),
                      items:
                      ( getCtx()!.read<SurveyCubit>().state.parcelNumbers)
                          ?.map<DropdownMenuItem<String>>((item) {
                        return DropdownMenuItem<String>(
                          value: item??"",
                          child: Text(item??""),
                        );
                      }).toList() ?? [],
                      onChanged: (value) {
                        setState(() {
                          parcelNumber = value;
                        });
                      },
                    ),
                  ],
                );
              },
            ),
          ),

          // Creation Date Filter
          Padding(
            padding: EdgeInsets.all(Responsive.padding(getCtx()!, 2)),
            child: Column(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      elevation: 6,
                      backgroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6)),
                      side: BorderSide(color: ColorHelper.cyan)),
                  onPressed: () async {
                    final DateTimeRange? pickedRange =
                        await showDateRangePicker(
                      context: context,
                      initialDateRange: DateTimeRange(
                        start: DateTime.now(),
                        end: DateTime.now(),
                      ),
                      firstDate: DateTime(DateTime.now().year - 5),
                      lastDate: DateTime.now(),
                    );

                    if (pickedRange != null) {
                      setState(() {
                        creationDateFilter = pickedRange;
                      });
                    }
                  },
                  child: Text(tr('selectDateRange'),
                      style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.03,
                          fontWeight: FontWeight.normal,
                          color: ColorHelper.text)),
                ),
                if (creationDateFilter != null)
                  Padding(
                    padding: EdgeInsets.all(Responsive.padding(context, 3)),
                    child: Text(
                        ' ${formatDate(creationDateFilter!.start)} ${tr("to")} ${formatDate(creationDateFilter!.end)}',
                        style: TextStyle(
                            fontSize: MediaQuery.of(context).size.width * 0.03,
                            fontWeight: FontWeight.normal,
                            color: ColorHelper.text)),
                  ),
                // if (creationDateFilter != null)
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
              ],
            ),
          ),

          // Apply Filters Button
          Padding(
            padding: EdgeInsets.all(Responsive.padding(context, 2)),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 6,
                backgroundColor: Theme.of(context).primaryColor,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: regionFilter != null ||
                      municipalityFilter != null ||
                      creationDateFilter != null ||
                      parcelNumber != null
                  ? () {
                      applyFilters();
                    }
                  : null,
              child: isLoading
                  ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : Text(tr('applyFilters'),
                      style: TextStyle(
                          fontSize: MediaQuery.of(context).size.width * 0.03,
                          fontWeight: FontWeight.normal,
                          color: ColorHelper.white)),
            ),
          ),
        ],
      ),
    );
  }
}
