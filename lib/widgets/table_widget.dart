// table_field_widget.dart
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter/material.dart';

// Assuming Fields and SurveyState are defined somewhere in your codebase.
import '../bloc/survey_cubit.dart';
import '../helper/dependency.dart';
import '../helper/responsive_helper.dart';
import '../model/template_model.dart';

class TableFieldWidget extends StatefulWidget {
  final Fields field;
  final SurveyState provider;
  final int enterPriseIndex;

  const TableFieldWidget(
      {required this.field,
      required this.provider,
      required this.enterPriseIndex,
      super.key});

  @override
  _TableFieldWidgetState createState() => _TableFieldWidgetState();
}

class _TableFieldWidgetState extends State<TableFieldWidget> {
  List<Map<String, TextEditingController>> _controllers = [{}];
  Future<TemplateDocs>? tableFieldData;

  Future<TemplateDocs>? getTable(Fields field, BuildContext context) async {
    // Fetch data directly without awaiting to keep `FutureBuilder` happy.
    var data = await getCtx(context)
            ?.read<SurveyCubit>()
            .enterPriseSecondaryActivities(getCtx(), field.options![0]) ??
        TemplateDocs();
    return data;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    tableFieldData = getTable(widget.field, context);
  }

  @override
  Widget build(BuildContext context) {
    var parentName = widget.field.fieldName;
    return BlocBuilder<SurveyCubit, SurveyState>(
      buildWhen: (oldState, newState) {
        // Check if the number_of_secondary_activities value has changed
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

        return oldCount != newCount; // Rebuild only if the count changes
      },
      builder: (context, state) {
        int rowCount = int.tryParse(
                state.list![widget.enterPriseIndex].formPostData![
                        parentName == "establishments"
                            ? "number_of_establishments"
                            : "number_of_secondary_activities"] ??
                    "0") ??
            0;

        // Initialize controllers

        return FutureBuilder<TemplateDocs>(
            future: tableFieldData, // Call the async function
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (snapshot.hasData) {
                List<Fields>? data = snapshot.data!.docs?[0].fields!;
                // Initialize controllers for each field if not already initialized
                if (data != null && rowCount > 0) {
                  // Initialize controllers for each field
                  for (var field in data) {
                    if (field != null) {
                      // Use the fieldName or provide a default if it's null
                      String fieldName = field.fieldName ?? "default_field";

                      // Initialize the controller if not already initialized

                      _controllers = List.generate(rowCount, (rowIndex) {
                        Map<String, TextEditingController> rowControllers = {};

                        // Iterate through each field in the row and initialize controllers
                        // data[rowIndex].forEach((fieldName, initialValue) {
                        rowControllers[fieldName] = TextEditingController();
                        // });

                        return rowControllers; // Return the map of controllers for the row
                      });
                    }
                  }
                  // Filter out elements with fieldType "Select"
                  data?.removeWhere(
                      (element) => element?.fieldType == "Select");
                  // int row = _controllers.length;

                  // Check if there are no rows
                  if (rowCount == 0) {
                    return const Center(
                        child: Text('No secondary activities available.'));
                  }
                  return Table(
                    border: TableBorder.all(),
                    columnWidths: const {
                      0: FlexColumnWidth(0.6),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(2),
                      // Add more column widths based on your needs
                    },
                    children: [
                      // Table headers
                      TableRow(
                        children: [
                          TableCell(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(tr("serialNumber"),
                                  style: getTextTheme(context)
                                      .titleMedium
                                      ?.copyWith(
                                          fontSize:
                                              Responsive.fontSize(context, 3))),
                            ),
                          ),
                          ...?data?.map(
                            (e) => TableCell(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(e?.label ?? '',
                                          style: getTextTheme(context)
                                              .titleMedium
                                              ?.copyWith(
                                                  fontSize: Responsive.fontSize(
                                                      context, 3))),
                                    ),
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
                              ),
                            ),
                          ),
                        ],
                      ),
                      // Dynamic rows
                      for (int index = 0; index < rowCount; index++)
                        TableRow(
                          children: [
                            TableCell(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text('${index + 1}',
                                    style: getTextTheme(context)
                                        .titleMedium
                                        ?.copyWith(
                                            fontSize: Responsive.fontSize(
                                                context, 3))),
                              ),
                            ),
                            ...?data?.map((e) => TableCell(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: TextField(
                                      controller: _controllers[index]
                                          [e.fieldName], // Use the controller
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
                                  ),
                                )),
                          ],
                        ),
                    ],
                  );
                }
              } else {

              }
              return  Center(child: Text(tr('noDataAvailable')));
            });
      },
    );
  }

  @override
  void dispose() {
    // Dispose all controllers to free up resources

    super.dispose();
  }
}
