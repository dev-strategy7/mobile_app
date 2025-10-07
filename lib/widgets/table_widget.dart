import 'package:REPAE/helper/font_helper.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dialog_helper.dart';

import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';
import '../helper/responsive_helper.dart';
import '../model/template_model.dart';

class TableFieldWidget extends StatefulWidget {
  final Fields field;
  final SurveyState provider;
  final bool isTab;
  final int enterPriseIndex;

  const TableFieldWidget({
    required this.field,
    this.isTab = false,
    required this.provider,
    required this.enterPriseIndex,
    super.key,
  });

  @override
  _TableFieldWidgetState createState() => _TableFieldWidgetState();
}

class _TableFieldWidgetState extends State<TableFieldWidget> {
  List<Map<String, TextEditingController>> _controllers = [];

  late Future<TemplateDocs>? tableFieldData;
  List<bool> _selectedRows = []; // To track selected rows
  bool isAnySelected = false; // To check if any row is selected
  late int selectedRowIndex;
  int rowCount = 0;
  List<bool> _expanded = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    var parentName = widget.field.fieldName;

    if (parentName != "establishments" ||
        parentName != "enterprise_secondary_activities") {
      List<Fields>? data = widget.field.templateTableData?.docs?[0].fields!;
      context.read<SurveyCubit>().initializeTableData(
          widget.enterPriseIndex, parentName ?? "", data ?? []);
    }
  }

  @override
  Widget build(BuildContext context) {
    var parentName = widget.field.fieldName;
    if (parentName == "establishments" ||
        parentName == "enterprise_secondary_activities") {
      return BlocBuilder<SurveyCubit, SurveyState>(
        buildWhen: (oldState, newState) {
          var oldCount =
              oldState.list?[widget.enterPriseIndex].formPostData?['detail'][
                      parentName == "establishments"
                          ? "number_of_establishments"
                          : "number_of_secondary_activities"] ??
                  "0";
          var newCount =
              newState.list?[widget.enterPriseIndex].formPostData?['detail'][
                      parentName == "establishments"
                          ? "number_of_establishments"
                          : "number_of_secondary_activities"] ??
                  "0";
          var newData = newState.list?[widget.enterPriseIndex]
              .formPostData?['detail'][parentName];
          var oldData = oldState.list?[widget.enterPriseIndex]
              .formPostData?['detail'][parentName];
          return (oldCount != newCount) || (oldData != newData);
        },
        builder: (context, state) {
          var newCount =
              state.list?[widget.enterPriseIndex].formPostData?['detail']
                      [parentName == "establishments"
                          ? "number_of_establishments"
                          : "number_of_secondary_activities"] ??
                  "0";
          rowCount = state.list![widget.enterPriseIndex]
                  .formPostData?['detail'][parentName]?.length ??
              0;

          // Create a list to track expanded state for each row
          if (_expanded.length != rowCount) {
            _expanded = List.generate(rowCount, (index) => false);
          }

          List<Fields>? data = widget.field.templateTableData?.docs?[0].fields!;

          if (data != null && rowCount > 0) {
            data.removeWhere((element) => element.fieldType == "Select");

            // Initialize controllers for text fields
            _controllers = List.generate(rowCount, (rowIndex) {
              Map<String, TextEditingController> rowControllers = {};
              for (var field in data) {
                rowControllers[field.fieldName.toString()] =
                    TextEditingController(
                  text: state.list![widget.enterPriseIndex]
                              .formPostData?['detail'][parentName][rowIndex]
                          [field.fieldName.toString()] ??
                      "",
                );
              }
              return rowControllers;
            });

            if (rowCount == 0) {
              return const Center(
                  child: Text('No secondary activities available.'));
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Title for the section
                Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Responsive.padding(context, 2)),
                  // child: Text(
                  //   parentName == "establishments" ? tr('establishments') : tr('activités_secondaires'),
                  //   style: getTextTheme(context).titleLarge?.copyWith(
                  //     fontWeight: FontWeight.bold,
                  //     fontSize: Responsive.fontSize(context, 4),
                  //   ),
                  // ),
                ),

                // List of activities
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: rowCount,
                  itemBuilder: (context, index) {
                    return Card(
                      elevation: 0,
                      color: Colors.transparent,
                      margin: EdgeInsets.only(
                          bottom: Responsive.padding(context, 2)),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(Responsive.boxH(context, 1)),
                        side: BorderSide(color: Colors.black, width: 1),
                      ),
                      child: Column(
                        children: [
                          // Row header with activity title and edit icon
                          ListTile(
                            title: Text(
                              parentName == "establishments"
                                  ? "${tr('establishment')} ${index + 1}"
                                  : "${tr('activité secondaire')} ${index + 1}",
                              style: getTextTheme(context).titleMedium,
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Edit icon
                                IconButton(
                                  icon: Icon(Icons.edit,
                                      color: ColorHelper.editIcon),
                                  onPressed: () {
                                    setState(() {
                                      _expanded[index] = !_expanded[index];
                                    });
                                  },
                                ),
                                // Delete icon
                                IconButton(
                                  icon: Icon(Icons.delete,
                                      color: ColorHelper.buttonBrown),
                                  onPressed: () {
                                    // Delete single row
                                    context
                                        .read<SurveyCubit>()
                                        .deleteSingleSelectedRows(index,
                                            widget.enterPriseIndex, parentName);
                                  },
                                ),
                              ],
                            ),
                          ),

                          // Expandable content
                          if (_expanded[index])
                            Padding(
                              padding: EdgeInsets.all(
                                  Responsive.padding(context, 2)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: data.map((field) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Field label
                                      Row(
                                        children: [
                                          Text(
                                            field.label ?? '',
                                            style: getTextTheme(context)
                                                .titleMedium,
                                          ),
                                          if (field.required == 1)
                                            Text(
                                              ' *',
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontSize: Responsive.fontSize(
                                                    context, 3),
                                              ),
                                            ),
                                        ],
                                      ),
                                      SizedBox(
                                          height:
                                              Responsive.padding(context, 1)),
                                      // Text field
                                      TextFormField(
                                        controller: _controllers[index]
                                            [field.fieldName],
                                        onChanged: (value) {
                                          context
                                              .read<SurveyCubit>()
                                              .updateEstablishments(
                                                  widget.enterPriseIndex,
                                                  widget.field.fieldName ?? "",
                                                  index,
                                                  field.fieldName ?? "",
                                                  value);
                                        },
                                        decoration: InputDecoration(
                                          hintText: "Entrer ${field.label}",
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Responsive.boxH(context, 0.3)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Responsive.boxH(context, 0.3)),
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                                Responsive.boxH(context, 0.3)),
                                            borderSide:
                                                BorderSide(color: Colors.black),
                                          ),
                                          contentPadding: EdgeInsets.all(
                                              Responsive.padding(context, 2)),
                                        ),
                                        maxLines: 3,
                                        style: getTextTheme(context).bodyMedium,
                                      ),
                                      SizedBox(
                                          height:
                                              Responsive.padding(context, 2)),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),

                // Add row button
                Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Responsive.padding(context, 4)),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: ColorHelper.buttonBrown),
                      padding: EdgeInsets.symmetric(
                        vertical: Responsive.padding(context, widget.isTab ? 3: 4),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    onPressed: () => addRow(data, newCount, parentName),
                    icon: Icon(Icons.add, color: ColorHelper.buttonBrown, size: widget.isTab? 20 : null,),
                    label: Text(
                      tr('ajouter_une_ligne'),
                      style: FontHelper.captionStyle(
                        isTab: widget.isTab,
                          color: ColorHelper.buttonBrown),
                    ),
                  ),
                ),
              ],
            );
          }
          return Container();
        },
      );
    } else {
      return BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, state) {
          List<Fields>? data = widget.field.templateTableData?.docs?[0].fields!;
          if (data != null) {
            data.removeWhere((element) => element.fieldType == "Select");

            final formPostData = state.list![widget.enterPriseIndex]
                    .formPostData?['detail'][parentName] ??
                [];
            rowCount = formPostData.length;

            // Keep _controllers synced with rowCount
            _controllers = List.generate(rowCount, (rowIndex) {
              Map<String, TextEditingController> rowControllers = {};
              for (var field in data) {
                rowControllers[field.fieldName.toString()] =
                    TextEditingController(
                  text:
                      formPostData[rowIndex][field.fieldName.toString()] ?? "",
                );
              }
              return rowControllers;
            });

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ...List.generate(rowCount, (rowIndex) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Container(
                      padding: EdgeInsets.all(Responsive.padding(context, 1)),
                      // decoration: BoxDecoration(
                      //   color: Colors.transparent,
                      //   border: Border.all(color: Colors.brown.shade300),
                      //   borderRadius: BorderRadius.circular(10),
                      // ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              children:
                                  List.generate(data.length, (fieldIndex) {
                                final field = data[fieldIndex];
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 0.2),
                                  child: TextField(
                                    controller: _controllers[rowIndex]
                                        [field.fieldName.toString()],
                                    onChanged: (value) {
                                      context
                                          .read<SurveyCubit>()
                                          .updateEstablishments(
                                            widget.enterPriseIndex,
                                            widget.field.fieldName ?? "",
                                            rowIndex,
                                            field.fieldName ?? "",
                                            value.trim(),
                                          );
                                    },
                                    decoration: InputDecoration(
                                      hintText:
                                          "${field.label}${field.required == 1 ? '*' : ''}",
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                            Responsive.boxH(context, 0.3)),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                            Responsive.boxH(context, 0.3)),
                                        borderSide:
                                            BorderSide(color: Colors.black),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                            Responsive.boxH(context, 0.3)),
                                        borderSide:
                                            BorderSide(color: Colors.black),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.brown),
                            onPressed: () {
                              context
                                  .read<SurveyCubit>()
                                  .deleteSingleSelectedRows(
                                    rowIndex,
                                    widget.enterPriseIndex,
                                    widget.field.fieldName,
                                  );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 12),

                // Add Row Button
                Center(
                  child: SizedBox(
                    width: double.infinity, // Makes the button take full width
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: ColorHelper.buttonBrown),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              Responsive.boxH(context, 10)),
                        ),
                        padding: EdgeInsets.symmetric(
                            vertical: Responsive.padding(
                                context, widget.isTab ? 3 :5)), // Optional: adds height
                      ),
                      onPressed: () {
                        context.read<SurveyCubit>().addTableData(
                              widget.enterPriseIndex,
                              parentName ?? "",
                              data,
                            );
                      },
                      icon:
                           Icon(Icons.add, color: ColorHelper.buttonBrown, size:  widget.isTab ? 20 : null,),
                      label:  Text(
                        "Ajouter une ligne",
                        style: TextStyle(color: ColorHelper.buttonBrown,
                            fontSize: widget.isTab ? 18 : null, fontWeight: FontWeight.w400 ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return Container();
        },
      );
    }
  }

  void addRow(List<Fields> data, rowCount, parentName) {
    if (_selectedRows.length < int.parse(rowCount)) {
      context.read<SurveyCubit>().addRow(parentName, widget.enterPriseIndex);
    } else {
      toast(context, "${tr("cannotAddMoreRow")} $rowCount");
    }
    // Add new expanded state entry
    setState(() {
      _expanded.add(false);
    });
  }

  void deleteSelectedRows() {
    // Get the indices of selected rows
    final selectedIndices = <int>[];
    for (var i = 0; i < _selectedRows.length; i++) {
      if (_selectedRows[i]) selectedIndices.add(i);
      _selectedRows[i] = false;
    }
    context.read<SurveyCubit>().deleteSelectedRows(
        selectedIndices, widget.enterPriseIndex, widget.field.fieldName);
  }

  @override
  void dispose() {
    for (var rowControllers in _controllers) {
      for (var controller in rowControllers.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }
}
