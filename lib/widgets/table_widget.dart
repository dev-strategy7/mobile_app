import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:survey_app/helper/color_helper.dart';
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

@override
  void initState() {
    // TODO: implement initState
    super.initState();
    var parentName = widget.field.fieldName;

    if(parentName!="establishments" || parentName!="enterprise_secondary_activities") {
      List<Fields>? data =widget.field.templateTableData?.docs?[0].fields!;
      context.read<SurveyCubit>().initializeTableData(widget.enterPriseIndex, parentName??"", data??[]);
    }



  }

  @override
  Widget build(BuildContext context) {
    var parentName = widget.field.fieldName;
  if(parentName=="establishments" || parentName=="enterprise_secondary_activities"){
    return BlocBuilder<SurveyCubit, SurveyState>(
      buildWhen: (oldState, newState) {
        var oldCount = oldState.list?[widget.enterPriseIndex].formPostData?['doc_detail'][
        parentName == "establishments"
            ? "number_of_establishments"
            : "number_of_secondary_activities"] ??
            "0";
        var newCount = newState.list?[widget.enterPriseIndex].formPostData?['doc_detail'][
        parentName == "establishments"
            ? "number_of_establishments"
            : "number_of_secondary_activities"] ??
            "0";
        var newData=newState.list?[widget.enterPriseIndex].formPostData?['doc_detail'][parentName];
        var oldData=oldState.list?[widget.enterPriseIndex].formPostData?['doc_detail'][parentName];
        return (oldCount != newCount)|| (oldData!=newData);

      },
      builder: (context, state) {
        var newCount = state.list?[widget.enterPriseIndex].formPostData?['doc_detail'][
        parentName == "establishments"
            ? "number_of_establishments"
            : "number_of_secondary_activities"] ??
            "0";
        rowCount = state.list![widget.enterPriseIndex].formPostData?['doc_detail'][parentName]?.length ?? 0;

        if (rowCount > 0) {
          _selectedRows = List.generate(rowCount, (index) => _selectedRows.length > index ? _selectedRows[index] : false);
        }

        List<Fields>? data =widget.field.templateTableData?.docs?[0].fields!;

        if (data != null && rowCount > 0) {
          data.removeWhere((element) => element.fieldType == "Select");
          // Initialize _controllers if rowCount has changed
          _controllers = List.generate(rowCount, (rowIndex) {
            Map<String, TextEditingController> rowControllers = {};
            for (var field in data) {
              rowControllers[field.fieldName.toString()] =
                  TextEditingController(
                    text: state.list![widget.enterPriseIndex]
                        .formPostData?['doc_detail'][parentName][rowIndex]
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
                    decoration: const BoxDecoration(color: ColorHelper.white) ,
                    border: const TableBorder(verticalInside: BorderSide(color:ColorHelper.cyan,width: 1),top: BorderSide(color:ColorHelper.cyan,width: 1),bottom: BorderSide(color:ColorHelper.cyan,width: 1),left: BorderSide(color:ColorHelper.cyan,width: 1),right: BorderSide(color:ColorHelper.cyan,width: 1)),
                    columnSpacing: Responsive.boxW(context, 7),
                    columns: [
                      DataColumn(
                        label: Text(tr('select'),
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
                    style: ElevatedButton.styleFrom(backgroundColor: ColorHelper.orangeButton),
                    onPressed: () => addRow(data,newCount,parentName,), // Add Row button
                    child:  Text(tr('addRow'),style:TextStyle(color: ColorHelper.white)),
                  ),
                  Visibility(

                    visible: _selectedRows.any((selected) => selected),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: ColorHelper.orangeButton),

                      onPressed: deleteSelectedRows, // Set to null if not selected
                      child:  Text(tr('deleteSelected'),style:TextStyle(color: ColorHelper.white),),
                    ),
                  ),
                ],
              ),
            ],
          );
        }
        return Container();
      },
    );

  }
  else{
    return BlocBuilder<SurveyCubit,SurveyState>(
      builder:(context,state){
        List<Fields>? data =widget.field.templateTableData?.docs?[0].fields!;
        if(data!=null){
          data.removeWhere((element) => element.fieldType == "Select");
           rowCount = state.list![widget.enterPriseIndex].formPostData?['doc_detail'][parentName]?.length ?? 0;
          if (rowCount > 0) {
            _selectedRows = List.generate(rowCount, (index) => _selectedRows.length > index ? _selectedRows[index] : false);
          }

          _controllers = List.generate(rowCount, (rowIndex) {
            Map<String, TextEditingController> rowControllers = {};
            for (var field in data) {
              rowControllers[field.fieldName.toString()] =
                  TextEditingController(
                    text: state.list![widget.enterPriseIndex]
                        .formPostData?['doc_detail'][parentName][rowIndex]
                    [field.fieldName.toString()] ?? "",
                  );
            }
            return rowControllers;
          });

          return Column(crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  decoration: BoxDecoration(color: ColorHelper.white),
                  border: const TableBorder(verticalInside: BorderSide(color:ColorHelper.cyan,width: 1),top: BorderSide(color:ColorHelper.cyan,width: 1),bottom: BorderSide(color:ColorHelper.cyan,width: 1),left: BorderSide(color:ColorHelper.cyan,width: 1),right: BorderSide(color:ColorHelper.cyan,width: 1)),
                  columnSpacing: Responsive.boxW(context, 40),
                  columns: [
                    DataColumn(
                      label: Text(tr('select'),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: ColorHelper.orangeButton),

                    onPressed: () => context.read<SurveyCubit>().addTableData(widget.enterPriseIndex,parentName??"",data), // Add Row button
                    child:  Text(tr('addRow'),style:TextStyle(color: ColorHelper.white)),
                  ),
                  Visibility(
                    visible: _selectedRows.any((selected) => selected),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: ColorHelper.orangeButton),

                      onPressed: deleteSelectedRows, // Set to null if not selected
                      child:  Text(tr('deleteSelected'),style:TextStyle(color: ColorHelper.white)),
                    ),
                  ),
                ],
              ),
            ],
          );
        }
      return Container();
      } ,
    );
  }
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
