import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/widgets/list_row_shimmer.dart';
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
                  // textStyle: TextStyle(fontSize: DeviceType.isTablet(context) ?  22 : null),
                  foregroundColor: ColorHelper.buttonBrown,
                ),
              ),
            ),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(DeviceType.isTablet(context) ? 2 : 1),), child: child!,
            ));
      },
    );

    if (pickedRange != null) {
      setState(() {
        _selectedDateRange = pickedRange;
      });
      String formattedStartDate = DateFormat('yyyy-MM-dd').format(_selectedDateRange?.start ?? DateTime.now());
      String formattedEndDate = DateFormat('yyyy-MM-dd').format(_selectedDateRange?.end ?? DateTime.now());
      var user = getCtx()?.read<AuthCubit>().state.userData?.data?.name == 'Administrator' ? getCtx()?.read<AuthCubit>().state.userData?.data?.name : getCtx()?.read<AuthCubit>().state.userData?.data?.email;
      await getCtx()!.read<SurveyCubit>().showReportMenu(user, formattedStartDate, formattedEndDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<SurveyCubit, SurveyState>(buildWhen: (oldState, newState) {
        return (oldState.reportData != newState.reportData);
      }, builder: (context, state) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Date Picker at the top
            Padding(
              padding: EdgeInsets.all(16),
              child: GestureDetector(
                onTap: () => _pickDateRange(context),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ColorHelper.containerBorder, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDateRange == null ? tr('selectDateRange') : "${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.start)} - ${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}",
                        style: TextStyle(
                          fontSize: DeviceType.isTablet(context)? 22: FontHelper.small,
                          color: Colors.black87,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Icon(Icons.calendar_today, color: ColorHelper.borderButton),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: state.cadState == ProcessState.loading
                  ? ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.reportData?.entries.length ?? 0,
                itemBuilder: (_, index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 16),
                  child: ListRowSkeleton(),
                ),
              )
                  : (state.reportData?.entries.isNotEmpty ?? false)
                  ? ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.reportData?.entries.length ?? 0,
                separatorBuilder: (_, __) => const SizedBox(height: 20),
                itemBuilder: (context, index) {
                  final entry = state.reportData?.entries.elementAt(index);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ColorHelper.containerBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            tr(entry?.key.toString() ?? ""),
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: DeviceType.isTablet(context)? 22:FontHelper.small,
                              color: Colors.black,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.visible,
                            softWrap: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: 4,
                            horizontal: 8,
                          ),
                          decoration: BoxDecoration(
                            color: ColorHelper.biege2,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            entry?.value.toString() ?? "",
                            style: TextStyle(
                              fontSize:DeviceType.isTablet(context)? 22:  FontHelper.small,
                              color: Colors.black45,
                              fontWeight: FontWeight.w400,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
                  : Container(),
            )


          ],
        );
      }),
    );
  }
}
