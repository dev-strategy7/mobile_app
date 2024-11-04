import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';
import '../helper/responsive_helper.dart';
import '../model/template_model.dart';

class TableFieldWidget extends StatefulWidget {
  final Fields field;
  final SurveyState provider;
  final int enterPriseIndex;

  const TableFieldWidget({
    required this.field,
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

  Future<TemplateDocs>? getTable(Fields field, BuildContext context) async {
    var data = await getCtx(context)
        ?.read<SurveyCubit>()
        .enterPriseSecondaryActivities(getCtx(), field.options![0]) ??
        TemplateDocs();
    return data;
  }

  @override
  void initState() {
    super.initState();
    tableFieldData = getTable(widget.field, context);
  }

  @override
  Widget build(BuildContext context) {
    var parentName = widget.field.fieldName;

    return BlocBuilder<SurveyCubit, SurveyState>(
      buildWhen: (oldState, newState) {
        var oldCount = oldState.list?[widget.enterPriseIndex].formPostData?[
        parentName == "establishments"
            ? "number_of_establishments"
            : "number_of_secondary_activities"] ??
            "0";
        var newCount = newState.list?[widget.enterPriseIndex].formPostData?[
        parentName == "establishments"
            ? "number_of_establishments"
            : "number_of_secondary_activities"] ??
            "0";
        return oldCount != newCount;
      },
      builder: (context, state) {

        int rowCount = int.tryParse(
            state.list![widget.enterPriseIndex].formPostData![
            parentName == "establishments"
                ? "number_of_establishments"
                : "number_of_secondary_activities"] ??
                "0") ??
            0;
        if (rowCount > 0) {
          _selectedRows = List.generate(rowCount, (index) => _selectedRows.length > index ? _selectedRows[index] : false);
        }


        return FutureBuilder<TemplateDocs>(
          future: tableFieldData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (snapshot.hasData) {
              List<Fields>? data = snapshot.data!.docs?[0].fields!;
              if (data != null && rowCount > 0) {
                data.removeWhere((element) => element.fieldType == "Select");


                // Initialize _controllers if rowCount has changed
                  _controllers = List.generate(rowCount, (rowIndex) {
                    Map<String, TextEditingController> rowControllers = {};
                    for (var field in data) {
                      rowControllers[field.fieldName.toString()] =
                          TextEditingController(
                            text: state.list![widget.enterPriseIndex]
                                .formPostData![parentName][rowIndex]
                            [field.fieldName.toString()] ?? "",
                          );
                    }
                    return rowControllers;
                  });




                  if (rowCount == 0) {
                  return const Center(
                      child: Text('No secondary activities available.'));
                }


                      print("Row Count: $rowCount, Controllers Count: ${_controllers.length}"); // Debugging

                return Column(
                  children: [
                      ElevatedButton(
                        onPressed: isAnySelected ? () => deleteSelectedRows() : null, // Set to null if not selected
                        child: Text('Delete Selected'),
                      ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => addRow(data), // Add Row button
                      child: Text('Add Row'),
                    ),
                    Container(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: [
                            DataColumn(
                              label: Text('Actions',
                                  style: getTextTheme(context)
                                      .titleMedium
                                      ?.copyWith(fontSize: Responsive.fontSize(context, 3))),
                            ),
                            DataColumn(
                              label: Text(tr("serialNumber"),
                                  style: getTextTheme(context)
                                      .titleMedium
                                      ?.copyWith(fontSize: Responsive.fontSize(context, 3))),
                            ),
                            ...data.map((e) {
                              return DataColumn(
                                label: Text(e.label ?? '',
                                    style: getTextTheme(context)
                                        .titleMedium
                                        ?.copyWith(fontSize: Responsive.fontSize(context, 3))),
                              );
                            }),

                          ],

                          rows: List.generate(rowCount, (index) {
                            if (index >= _selectedRows.length) {
                              _selectedRows.add(false); // Add new entries for new rows
                            }
                            return DataRow(
                              cells: [
                                DataCell(
                                  Checkbox(
                                    value: _selectedRows[index],
                                    onChanged: (bool? value) {
                                      setState(() {
                                        _selectedRows[index] = value ?? false;
                                        isAnySelected = _selectedRows.any((selected) => selected);
                                      });
                                    },
                                  ),
                                ),
                                DataCell(Text('${index + 1}')),

                                ...data.map((e) {
                                  return DataCell(
                                    TextField(
                                      controller: _controllers[index][e.fieldName],
                                      onChanged: (value) {
                                        context
                                            .read<SurveyCubit>()
                                            .updateEstablishments(
                                            widget.enterPriseIndex,
                                            widget.field.fieldName ?? "",
                                            index,
                                            e.fieldName ?? "",
                                            value);
                                      },
                                      decoration: InputDecoration(
                                        hintText: "Enter ${e.label}",
                                        disabledBorder: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                      ),
                                      style: getTextTheme(context)
                                          .titleMedium
                                          ?.copyWith(
                                          fontSize: Responsive.fontSize(
                                              context, 3)),

                                    ),
                                  );
                                }),

                              ],
                            );
                          }),
                        ),

                      ),
                    ),
                  ],
                );
              }
            }
            return Center(child: Text(tr('noDataAvailable')));
          },
        );
      },
    );
  }

  void addRow(List<Fields> data) {
    setState(() {
      _controllers.add(
        { for (var item in data) (item).fieldName.toString() : TextEditingController() },
      );
      _selectedRows.add(false); // Add a new checkbox for the new row
    });
  }


  void deleteSelectedRows() {
    // Get the indices of selected rows
    final selectedIndices = <int>[];
    for (var i = 0; i < _selectedRows.length; i++) {
      if (_selectedRows[i]) selectedIndices.add(i);
    }
    context.read<SurveyCubit>().deleteSelectedRows(selectedIndices,widget.enterPriseIndex,widget.field.fieldName);


    // Sort selected indices in descending order to safely remove items
    // selectedIndices.sort((a, b) => b.compareTo(a));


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
