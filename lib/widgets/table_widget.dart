import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:survey_app/helper/dialog_helper.dart';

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
  int rowCount = 0;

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
        var newData=newState.list?[widget.enterPriseIndex].formPostData?[parentName];
        var oldData=oldState.list?[widget.enterPriseIndex].formPostData?[parentName];
        return (oldCount != newCount)|| (oldData!=newData);
      },
      builder: (context, state) {
        var newCount = state.list?[widget.enterPriseIndex].formPostData?[
        parentName == "establishments"
            ? "number_of_establishments"
            : "number_of_secondary_activities"] ??
            "0";
        print(state.list![widget.enterPriseIndex].formPostData?[parentName]?.length);

        // int rowCount = int.tryParse(
        //     state.list![widget.enterPriseIndex].formPostData![
        //     parentName == "establishments"
        //         ? "number_of_establishments"
        //         : "number_of_secondary_activities"] ??
        //         "0") ??
        //     0;
        //
        rowCount = state.list![widget.enterPriseIndex].formPostData?[parentName]?.length ?? 0;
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
                    SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: FittedBox(
                        fit: BoxFit.fitWidth,
                        child: DataTable(
                          border: TableBorder(verticalInside: BorderSide(color:Colors.grey,width: 1),top: BorderSide(color:Colors.grey,width: 1),bottom: BorderSide(color:Colors.grey,width: 1),left: BorderSide(color:Colors.grey,width: 1),right: BorderSide(color:Colors.grey,width: 1)),
                          columnSpacing: Responsive.boxW(context, 7),
                          columns: [
                            DataColumn(
                              label: Text('select',
                                  style: getTextTheme(context)
                                      .titleMedium
                                      ?.copyWith(fontSize: Responsive.fontSize(context, 3))),
                            ),

                            ...data.map((e) {
                              return DataColumn(
                                label: Row(
                                  children: [
                                    Text(e.label ?? '',
                                        style: getTextTheme(context)
                                            .titleMedium
                                            ?.copyWith(fontSize: Responsive.fontSize(context, 3))),
                                    Visibility(
                                      visible: e.required == 1,
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                            left:
                                            Responsive.padding(context, 1)),
                                        child: Text(
                                          '*',
                                          style: TextStyle(
                                            color: Colors.red,
                                            fontSize:
                                            Responsive.fontSize(context, 3),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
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
                                        // isAnySelected = _selectedRows.any((selected) => selected);
                                      });
                                    },
                                  ),

                                ),
                                // DataCell(Text('${index + 1}')),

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
                          }


                          ),


                        ),
                      ),

                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        ElevatedButton(
                          onPressed: () => addRow(data,newCount,parentName,), // Add Row button
                          child: const Text('Add Row'),
                        ),
                        Visibility(
                          visible: _selectedRows.any((selected) => selected),
                          child: ElevatedButton(
                            onPressed: deleteSelectedRows, // Set to null if not selected
                            child: const Text('Delete Selected'),
                          ),
                        ),
                      ],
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

  void addRow(List<Fields> data,rowCount,parentName) {
    if(_selectedRows.length<int.parse(rowCount)){
      context.read<SurveyCubit>().addRow(parentName,widget.enterPriseIndex);
    }
    else{
      toast(context, "${tr("cannotAddMoreRow")} $rowCount");

    }

  }


  void deleteSelectedRows() {
    // Get the indices of selected rows
    final selectedIndices = <int>[];
    for (var i = 0; i < _selectedRows.length; i++) {
      if (_selectedRows[i]) selectedIndices.add(i);
      _selectedRows[i]=false;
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
