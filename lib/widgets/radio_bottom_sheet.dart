import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/model/enterprise_legal_form_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';

import '../helper/responsive_helper.dart';

class RadioBottomSheet extends StatefulWidget {
  final Fields field;
  final SurveyState provider;
  final int enterPriseIndex;
  final int formIndex;
  final bool isTab;
  final Map<String, ValueNotifier<bool>> error;

  const RadioBottomSheet(
      {required this.field,
        this.isTab = false,
      required this.provider,
      required this.enterPriseIndex,
      super.key, required this.formIndex, required this.error});

  @override
  State<RadioBottomSheet> createState() => _RadioBottomSheetState();
}

class _RadioBottomSheetState extends State<RadioBottomSheet> {
  // Controller for the search field
  final TextEditingController _searchController = TextEditingController();
  // Flag to show/hide search results
  bool _isSearching = false;
  // Filtered items based on search
  List<RadioOption> _filteredItems = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
      builder: (context, data) {
        // Get the currently selected value
        String? selectedValue = widget.provider.list![widget.enterPriseIndex]
            .formPostData?['detail'][widget.field.fieldName ?? ""];

        // Get items based on field name
        List<RadioOption>? items;
        if (widget.field.fieldName == "legal_form") {
          items = getFormItems(widget.provider.dataRes?.data);
        } else if (widget.field.fieldName == "main_activity") {
          items = getFormItems(widget.provider.mainActivityRes?.data);
        } else {
          items = getFormItems(widget.field.enterPriseLegalForm?.data ?? []);
        }

        // If items is null or empty, return an empty container
        if (items == null || items.isEmpty) {
          return Container();
        }

        // Find selected label to display
        String displayText = selectedValue != null
            ? getDisplayTextFromValue(selectedValue, items) ?? selectedValue
            : widget.field.label ?? tr('select');

        return ValueListenableBuilder(
          valueListenable: widget.error[widget.field.fieldName]!,
          builder: (context, error, _) {
            return GestureDetector(
              onTap: () {
                _showBottomSheet(context, items ?? [], selectedValue);
                widget.error[widget.field.fieldName]!.value = false;
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.padding(context, 3),
                  vertical: Responsive.padding(context, widget.isTab ? 2 : 3),
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: error? Colors.red: Colors.black),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        displayText,
                        style: TextStyle(
                          color: selectedValue == null ? Colors.grey : Colors.black,
                          fontSize: Responsive.fontSize(context, widget.isTab ? 2.5:3),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  void _showBottomSheet(
      BuildContext context, List<RadioOption> items, String? selectedValue) {
    // Reset search state
    _searchController.clear();
    _isSearching = false;
    _filteredItems = List.from(items);

    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      isScrollControlled: true, // Makes the bottom sheet full height
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.7, // Initially takes 70% of screen height
              minChildSize: 0.5, // Minimum 50% of screen height
              maxChildSize: 0.9, // Maximum 90% of screen height
              expand: false,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    // Bottom sheet header
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.padding(context, 2),
                        horizontal: Responsive.padding(context, 3),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bottom sheet title and close button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.field.label ?? tr('select_option'),
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 4),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.close),
                                onPressed: () => Navigator.pop(context),
                              ),
                            ],
                          ),
                          SizedBox(height: Responsive.padding(context, 2)),
                          // Search field
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: tr('search'),
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    BorderSide(color: ColorHelper.buttonBrown),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                    color: ColorHelper.buttonBrown, width: 2),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                vertical: Responsive.padding(context, 1),
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                if (value.isEmpty) {
                                  _isSearching = false;
                                  _filteredItems = List.from(items);
                                } else {
                                  _isSearching = true;
                                  _filteredItems = items.where((item) {
                                    return item.label
                                        .toLowerCase()
                                        .contains(value.toLowerCase());
                                  }).toList();
                                }
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    // Divider
                    Divider(height: 1, thickness: 1),

                    // Radio button list
                    Expanded(
                      child: _filteredItems.isEmpty
                          ? Center(
                              child: Text(
                                tr('no_results_found'),
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 3),
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : ListView.builder(
                              controller: scrollController,
                              itemCount: _filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = _filteredItems[index];

                                return Column(
                                  children: [
                                    RadioListTile<String>(
                                      title: Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize:
                                              Responsive.fontSize(context, 3),
                                        ),
                                      ),
                                      value: item.value,
                                      groupValue: selectedValue,
                                      activeColor: ColorHelper.buttonBrown,
                                      onChanged: (val) async {
                                        Navigator.pop(context);
                                        if (val != null) {
                                          await _handleValueChange(val);
                                        }
                                      },
                                    ),
                                    if (index < _filteredItems.length - 1)
                                      Container(
                                        height: 1,
                                        width: double.infinity,
                                        color: ColorHelper.containerBorder,
                                        margin: const EdgeInsets.only(left: 70),
                                      ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _handleValueChange(String value) async {
    // Update the survey data with the selected value
    getCtx()?.read<SurveyCubit>().updateSurveyData(
        widget.enterPriseIndex, widget.field.fieldName ?? "", value,
        isUpdateUI: true);

    // Handle special cases based on field name
    if (widget.field.fieldName == "ncc_taxpayer_account_number") {
      var tanValue = value == "NCC Forgotten"
          ? "11111111A"
          : value == "Non Existent NCC"
              ? "0000000A"
              : "";
      getCtx()?.read<SurveyCubit>().updateSurveyData(
          widget.enterPriseIndex, "ncc_tan", tanValue,
          isUpdateUI: true);
    }

    if (widget.field.fieldName == "activity_type") {
      getCtx()?.read<SurveyCubit>().updateFields(value);

      await getCtx()?.read<SurveyCubit>().updateSurveyData(
          widget.enterPriseIndex, "main_activity", null,
          isUpdateUI: true);
    }

    if (widget.field.fieldName == "taxpayer_type") {
      var taxValue = value == "Personne physique" ? "10" : null;

      getCtx()?.read<SurveyCubit>().updateSurveyData(
          widget.enterPriseIndex, "legal_form", taxValue,
          isUpdateUI: true);
      getCtx()?.read<SurveyCubit>().updateFields(value);
    }

    // Check if the field name is "legalperson" and the value is "Yes"
    if (widget.field.fieldName == "legal_person") {
      if (value == "Yes" || value == "Oui") {
        await getCtx()?.read<SurveyCubit>().setMandatoryField(
            "rccm_trade_and_personal_property_credit_register", true,index:widget.formIndex );
      } else {
        await getCtx()?.read<SurveyCubit>().setMandatoryField(
            "rccm_trade_and_personal_property_credit_register", false,index: widget.formIndex);
      }
    }
  }
}

// Class to represent radio options
class RadioOption {
  final String value;
  final String label;

  RadioOption({required this.value, required this.label});
}

// Updated helper function to get form items as RadioOption objects
List<RadioOption> getFormItems(List<EnterPriseLegalFormData>? items) {
  if (items == null || items.isEmpty) return [];

  // Sort the items alphabetically by the `libel` property
  items.sort((a, b) => a.libel?.compareTo(b.libel ?? "") ?? 0);

  return items
      .map((data) => RadioOption(
            value: data.name ?? "",
            label: data.libel ?? "",
          ))
      .toList();
}

// Helper function to get display text from value
String? getDisplayTextFromValue(String value, List<RadioOption> items) {
  try {
    final matchedItem = items.firstWhere((item) => item.value == value);
    return matchedItem.label;
  } catch (_) {
    return null;
  }
}
