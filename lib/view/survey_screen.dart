import 'dart:collection';
import 'dart:core';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/widgets/custom_container_widget.dart';
import 'package:REPAE/widgets/shimmer.dart';

class SurveyScreen extends StatelessWidget {
  SurveyScreen({super.key});

  List<CadastralData> completedData = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorHelper.limeGreen,
      body: BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, data) {
          if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
            completedData.clear();

            for (int i = 0;
                i < (data.cadastralParcel?.data!.length ?? 0);
                i++) {
              var status = getSurveyStatus(
                  (data.cadastralParcel?.data![i].status ?? "").toLowerCase());
              if (status == SurveyStatus.completed) {
                completedData
                    .add(data.cadastralParcel?.data![i] ?? CadastralData());
              }
            }
          }
          return
       data.cadState==ProcessState.loading
                ? ListView.builder(
                    shrinkWrap: true,
                    itemCount: 10,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: EdgeInsets.only(
                            top: Responsive.padding(context, 4),
                            left: Responsive.padding(context, 5),
                            right: Responsive.padding(context, 5)),
                        child: CustomShimmerWidget(
                            width: Responsive.boxW(context, 95),
                            height: Responsive.boxW(context, 10)),
                      );
                    })
                :
              (completedData).isNotEmpty
                  ? ListView.builder(
                      padding: EdgeInsets.symmetric(
                          horizontal: Responsive.padding(context, 5)),
                      itemCount:
                          completedData.isNotEmpty ? completedData.length : 1,
                      shrinkWrap: true,
                      itemBuilder: (BuildContext context, int index) {
                        return Padding(
                          padding: EdgeInsets.only(
                              top: Responsive.padding(context, 4)),
                          child: InkWell(
                              onTap: () {
                                getCtx()!
                                    .read<SurveyCubit>()
                                    .getEnterPriseData(
                                        filter: completedData[index].name);
                                openScreen(cadastralPage,
                                    args: LinkedHashMap.from(
                                        {"data": completedData[index]}));
                              },
                              child: CustomContainerWidget(
                                  text: '${completedData[index].name ?? ""} ${completedData[index].region!=null?'\n':''}${completedData[index].region ?? ""} ${(completedData[index].municipality != null && completedData[index].region !=null) ?'-':''} ${completedData[index].municipality ?? ""}')),
                        );
                      },
                    )
                  : SizedBox(
                      height: MediaQuery.of(context)
                          .size
                          .height, // Take full available height
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          // Center vertically
                          crossAxisAlignment: CrossAxisAlignment.center,
                          // Center horizontally
                          children: [
                            Text(
                              tr('no_completed_data'),
                              textAlign:
                                  TextAlign.center, // Align text in the center
                              style: getTextTheme(context).bodyMedium?.copyWith(
                                  fontSize: Responsive.fontSize(context,
                                      3)), // Customize font size if needed
                            ),
                          ],
                        ),
                      ),
                    );
        },
      ),
    );
  }
}
