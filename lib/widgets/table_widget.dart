// table_field_widget.dart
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
  late List<TextEditingController> _controllers;
  late Future<TemplateDocs> tableFieldData;

  Future<List<Fields>?> getTable(Fields field, context) async {
    tableFieldData = await getCtx(context)
        ?.read<SurveyCubit>()
        .enterPriseSecondaryActivities(getCtx(), field.options![0]);
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getTable(widget.field, context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
      buildWhen: (oldState, newState) {
        // Check if the number_of_secondary_activities value has changed
        var oldCount = oldState.list?[widget.enterPriseIndex]
                .formPostData?["number_of_secondary_activities"] ??
            "0";
        var newCount = newState.list?[widget.enterPriseIndex]
                .formPostData?["number_of_secondary_activities"] ??
            "0";

        return oldCount != newCount; // Rebuild only if the count changes
      },
      builder: (context, state) {
        int rowCount = int.tryParse(state.list![widget.enterPriseIndex]
                    .formPostData!["number_of_secondary_activities"] ??
                "0") ??
            0;

        // Initialize controllers
        _controllers =
            List.generate(rowCount, (index) => TextEditingController());

        return FutureBuilder<TemplateDocs>(
          future: tableFieldData, // Call the async function
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (snapshot.hasData) {
              List<Fields> data = snapshot.data!.docs![0].fields!;

              // Filter out elements with fieldType "Select"
              data.removeWhere((element) => element?.fieldType == "Select");
              int rowCount = _controllers.length;

              // Check if there are no rows
              if (rowCount == 0) {
                return const Center(
                    child: Text('No secondary activities available.'));
              }
              return Table(
                border: TableBorder.all(),
                columnWidths: const {
                  0: FlexColumnWidth(1),
                  1: FlexColumnWidth(2),
                  // Add more column widths based on your needs
                },
                children: [
                  // Table headers
                  TableRow(
                    children: [
                      TableCell(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text("Sl.no",
                              style: getTextTheme(context)
                                  .titleMedium
                                  ?.copyWith(
                                      fontSize:
                                          Responsive.fontSize(context, 3))),
                        ),
                      ),
                      ...data.map(
                        (e) => TableCell(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(e?.label ?? '',
                                style: getTextTheme(context)
                                    .titleMedium
                                    ?.copyWith(
                                        fontSize:
                                            Responsive.fontSize(context, 3))),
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
                                        fontSize:
                                            Responsive.fontSize(context, 3))),
                          ),
                        ),
                        ...data.map((e) => TableCell(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: TextField(
                                  controller: _controllers[index],
                                  // Use the controller
                                  onChanged: (value) {},
                                  decoration: InputDecoration(
                                    hintText: "Enter ${e.label}",
                                    disabledBorder: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                  ),
                                  style: getTextTheme(context)
                                      .titleMedium
                                      ?.copyWith(
                                          fontSize:
                                              Responsive.fontSize(context, 3)),
                                ),
                              ),
                            )),
                      ],
                    ),
                ],
              );
            } else {
              return const Center(child: Text('No data available'));
            }
          },
        );
      },
    );
  }

  @override
  void dispose() {
    // Dispose all controllers to free up resources
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
