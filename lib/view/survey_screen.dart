import 'dart:collection';
import 'dart:core';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/view_model/map_view_model.dart';
import 'package:survey_app/widgets/custom_container_widget.dart';
import 'package:survey_app/widgets/shimmer.dart';

class SurveyScreen extends StatelessWidget {
  SurveyScreen({super.key});

  List<CadastralData> completed_data = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<SurveyViewModel>(
        builder: (BuildContext context, data, Widget? child) {
          if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
            completed_data.clear();

            for (int i = 0;
                i < (data.cadastralParcel?.data!.length ?? 0);
                i++) {
              var status = getSurveyStatus(
                  (data.cadastralParcel?.data![i].status ?? "").toLowerCase());
              if (status == SurveyStatus.completed) {
                completed_data
                    .add(data.cadastralParcel?.data![i] ?? CadastralData());
              }
            }
          }

          return
            // data.isLoading
            //   ? ListView.builder(
            //       shrinkWrap: true,
            //       itemCount: 10,
            //       itemBuilder: (context, index) {
            //         return Padding(
            //           padding: EdgeInsets.only(
            //               top: Responsive.padding(context, 4),
            //               left: Responsive.padding(context, 5),
            //               right: Responsive.padding(context, 5)),
            //           child: CustomShimmerWidget(
            //               width: Responsive.boxW(context, 95),
            //               height: Responsive.boxW(context, 10)),
            //         );
            //       })
            //   :
            Stack(
              alignment:  Alignment.center,
                    children: [
                      (completed_data).isNotEmpty
                          ? ListView.builder(
                          padding: EdgeInsets.symmetric(
                              horizontal: Responsive.padding(context, 5)),
                          itemCount:
                              completed_data.isNotEmpty ? completed_data.length : 1,
                          shrinkWrap: true,
                          itemBuilder: (BuildContext context, int index) {
                            return Padding(
                              padding: EdgeInsets.only(
                                  top: Responsive.padding(context, 4)),
                              child: InkWell(
                                  onTap: () {
                                    getCtx()!
                                        .read<SurveyViewModel>()
                                        .getEnterPriseData(
                                            filter: completed_data[index].name);
                                    openScreen(cadastralPage,
                                        args: LinkedHashMap.from(
                                            {"data": completed_data[index]}));
                                  },
                                  child: CustomContainerWidget(
                                      text: completed_data[index].name ?? "")),
                            );
                          },
                        ) : SizedBox(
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
            ),
                      Visibility(
                          visible: data.isLoading,
                          child: CircularProgressIndicator())
                    ],
                  );

        },
      ),
    );
  }
}
