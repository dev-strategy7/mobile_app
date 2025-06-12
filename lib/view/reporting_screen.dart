import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/widgets/shimmer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_cubit.dart';
import '../helper/responsive_helper.dart';

class ReportingScreen extends StatefulWidget {
  const ReportingScreen({super.key});

  @override
  State<ReportingScreen> createState() => _ReportingScreenState();
}

class _ReportingScreenState extends State<ReportingScreen> {
  DateTimeRange? _selectedDateRange;

  /// Function to pick a date range
  Future<void> _pickDateRange(BuildContext context) async {
    final DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange ??
          DateTimeRange(
            start: DateTime.now(),
            end: DateTime.now(),
          ),
      firstDate: DateTime(DateTime.now().year - 10),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: ColorHelper.buttonBrown,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: ColorHelper.buttonBrown,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedRange != null) {
      setState(() {
        _selectedDateRange = pickedRange;
      });
      String formattedStartDate = DateFormat('yyyy-MM-dd').format(_selectedDateRange?.start??DateTime.now());
      String formattedEndDate = DateFormat('yyyy-MM-dd').format(_selectedDateRange?.end??DateTime.now());
      await getCtx()!.read<SurveyCubit>().showReportMenu(getCtx()?.read<AuthCubit>().state.userData?.data?.email,formattedStartDate,formattedEndDate);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: BlocBuilder<SurveyCubit,SurveyState>(
          buildWhen: (oldState, newState) {

            return(oldState.reportData!=newState.reportData);

          },
        builder: (context,state) {

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Date Picker at the top
              Padding(
                padding: EdgeInsets.all(Responsive.padding(context, 3)),
                child: GestureDetector(
                  onTap: () => _pickDateRange(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        vertical: 12, horizontal: Responsive.padding(context, 5)),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: ColorHelper.containerBorder, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDateRange == null
                              ? tr('selectDateRange')
                              : "${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}",
                          style: TextStyle(
                            fontSize: Responsive.fontSize(context, 3),
                            color: Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Icon(Icons.calendar_today, color: ColorHelper.borderButton),
                      ],
                    ),
                  ),
                ),
              ),

              Expanded(
                child: state.cadState == ProcessState.loading?
                GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // Number of columns
                    crossAxisSpacing: 10, // Spacing between columns
                    mainAxisSpacing: 10, // Spacing between rows
                    childAspectRatio: 1, // Aspect ratio of each item
                  ),
                                shrinkWrap: true,
                                itemCount: state.reportData?.entries.toList().length,
                                itemBuilder: (_, index) => Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: Responsive.padding(context, 1),
                                    horizontal: Responsive.padding(context, 5),
                                  ),
                                  child: MapCardShimmerWidget(
                                    width: Responsive.boxW(context, 95),
                                    height: Responsive.boxW(context, 20),
                                  ),
                                ),
                ):
                                state.reportData?.entries.toList()!=null ?
                               Padding(
                                padding:  EdgeInsets.all(Responsive.padding(context, 3)),
                                child: GridView.builder(
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2, // Number of columns
                                    crossAxisSpacing: 10, // Spacing between columns
                                    mainAxisSpacing: 10, // Spacing between rows
                                    childAspectRatio: 1, // Aspect ratio of each item
                                  ),
                                  itemCount: state.reportData?.entries.toList().length, // Total number of items
                                  itemBuilder: (context, index) {
                                    var entry = state.reportData?.entries.elementAt(index); // Get the key-value pair

                                    return Container(

                                      decoration: BoxDecoration(
                                        shape: BoxShape.rectangle,
                                        border: Border.all(color: ColorHelper.containerBorder),
                                        borderRadius: BorderRadius.circular(Responsive.boxW(context, 3)),
                                        color: Colors.white, // Background color
                                      ),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Padding(
                                            padding:  EdgeInsets.all(Responsive.padding(context, 1)),
                                            child: Text(
                                              tr(entry?.key.toString()??""), // Key as heading
                                              style: TextStyle(

                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: Responsive.fontSize(context, 3.5),
                                              ),
                                              textAlign: TextAlign.start,
                                            ),
                                          ),
                                          // Even Spacing
                                          Spacer(),

                                          // Divider (Always centered)
                                          SizedBox(
                                            width: double.infinity,
                                            child: Divider(
                                              color: ColorHelper.containerBorder,
                                              thickness: 1,
                                            ),
                                          ),

                                          // Even Spacing
                                          Spacer(),


                                          Padding(
                                            padding:  EdgeInsets.all(Responsive.padding(context, 2)),
                                            child: Text(
                                              entry?.value.toString()??"", // Value as body
                                              style: TextStyle(
                color: Colors.grey[700],
                fontSize: Responsive.fontSize(context, 4),
                                              ),
                                              textAlign: TextAlign.start,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },

                                ),
                ):Container(),
              ),
            ],
          );
        }
      ),
    );
  }
}
