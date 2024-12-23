import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/survey_cubit.dart';
import '../helper/color_helper.dart';
import '../helper/dependency.dart';
import '../helper/responsive_helper.dart';

class MultiFilterWidget extends StatefulWidget {
  List? data = [];
  var municipalities;
  var regions;
  MultiFilterWidget(
      {super.key, required this.data, this.municipalities, this.regions});

  @override
  _MultiFilterWidgetState createState() => _MultiFilterWidgetState();
}

class _MultiFilterWidgetState extends State<MultiFilterWidget> {
  String? regionFilter;
  String? municipalityFilter;
  DateTimeRange? creationDateFilter;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
  }

  // Apply filters based on user inputs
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
      Navigator.of(context).pop();

    });
  }
  var filteredData = getCtx()!.read<SurveyCubit>().state.currentFilter;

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
                    floatingLabelStyle: TextStyle( fontSize: MediaQuery.of(context).size.width * 0.03,
                        fontWeight: FontWeight.normal,
                        color: ColorHelper.text),
                    focusColor: ColorHelper.white,
                    filled: true,
                    fillColor: ColorHelper.white,
                    labelText: tr('filterByRegion'),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: ColorHelper.cyan, width: 1), // Border when not focused
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: ColorHelper.cyan, width: 1), // Border when focused
                    ),
                  ),
                  items: widget.regions
                      ?.map<DropdownMenuItem<String>>(
                          (region) => DropdownMenuItem<String>(
                                value: region['name'],
                                child: Text(region['name'] ?? ""),
                              ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      regionFilter = value;
                    });

                  },
                ),

                // if (regionFilter != null)
                  Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                          () {

                          String selectedRegion = filteredData
                              ?.firstWhere((filter) => filter.contains('region'), orElse: () => null)?[2] ?? "";


                          return selectedRegion!=""?'${tr('selectedRegion')}: $selectedRegion':'';

                      }(),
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
                    floatingLabelStyle: TextStyle( fontSize: MediaQuery.of(context).size.width * 0.03,
                        fontWeight: FontWeight.normal,
                        color: ColorHelper.text),
                    focusColor: ColorHelper.white,
                    filled: true,
                    fillColor: ColorHelper.white,// Ensures the background color is applied
                    labelText: tr('selectMunicipality'),
                    border: const OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: ColorHelper.cyan, width: 1), // Border when not focused
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: ColorHelper.cyan, width: 1), // Border when focused
                    ),
                  ),
                  items: widget.municipalities
                      ?.map<DropdownMenuItem<String>>(
                          (municipality) => DropdownMenuItem<String>(
                                value: municipality['name'],
                                child: Text(municipality['name'] ?? ""),
                              ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      municipalityFilter = value;
                    });
                  },
                ),
                  Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text(
                          () {

                        String selectedMunicipality = filteredData
                            ?.firstWhere((filter) => filter.contains('municipality'), orElse: () => null)?[2] ?? "";


                        return selectedMunicipality!=""?'${tr('selectedMunicipality')}: $selectedMunicipality':'';


                      }(),
                      style: TextStyle(
                        fontSize: MediaQuery.of(context).size.width * 0.03,
                        color: ColorHelper.text,
                      ),
                    ),
                  ),
              ],
            ),

          ),

          // Creation Date Filter
          Padding(
            padding: EdgeInsets.all(Responsive.padding(getCtx()!, 1)),
            child: Column(

              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 6,
                    backgroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6)),
                        side: BorderSide(color: ColorHelper.cyan)
                  ),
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
                  child: Text(
                    tr('selectDateRange'),
                      style: TextStyle( fontSize: MediaQuery.of(context).size.width * 0.03,
                          fontWeight: FontWeight.normal,
                          color: ColorHelper.text)
                  ),
                ),
                if (creationDateFilter != null)
                  Padding(
                    padding:  EdgeInsets.all(Responsive.padding(context, 3)),
                    child: Text(
                      ' ${formatDate(creationDateFilter!.start)} to ${formatDate(creationDateFilter!.end)}',
                        style: TextStyle(
                            fontSize: MediaQuery.of(context).size.width * 0.03,
                            fontWeight: FontWeight.normal,
                            color: ColorHelper.text)
                    ),
                  ),
                // if (creationDateFilter != null)
                  Padding(
                    padding: EdgeInsets.only(top: Responsive.padding(context, 2)),
                    child: Text(
                          () {

                        String selectedDateRange = filteredData
                            ?.firstWhere((filter) => filter.contains('created_datetime'), orElse: () => null)?[2]?.join(" to ") ?? "";

                        return   selectedDateRange!=""?'${tr('selectedDate')}: $selectedDateRange':"";

                      }(),  style: TextStyle(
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
            padding: EdgeInsets.all(Responsive.padding(context, 4)),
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
                      creationDateFilter != null
                  ? () {
                      applyFilters();
                    }
                  : null,
              child: isLoading
                  ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : Text(
                      tr('applyFilters'),
                  style: TextStyle( fontSize: MediaQuery.of(context).size.width * 0.03,
                      fontWeight: FontWeight.normal,
                      color: ColorHelper.white)


                    ),
            ),
          ),

        ],
      ),
    );
  }
}
