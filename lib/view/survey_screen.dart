import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/view_model/map_view_model.dart';
import 'package:survey_app/widgets/shimmer.dart';

class SurveyScreen extends StatelessWidget {
  const SurveyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<SurveyViewModel>().getSurveyData(context);
    return Scaffold(
      body: Consumer<SurveyViewModel>(builder: (context, surveyData, _) {
        var data = surveyData.getAllSurveyModel?.data ?? [];
        return surveyData.isLoading
            ? ListView.builder(
            shrinkWrap: true,
            itemCount: 10,
            itemBuilder: (context, index) {
                return Padding(
                  padding:
                  EdgeInsets.all(Responsive.fontSize(context, 2)),
                  child: CustomShimmerWidget(
                      width: Responsive.screenW(context, 95),
                      height: Responsive.screenH(context, 4)),
                );
              }
            )
            : (surveyData.getAllSurveyModel?.data ?? []).isNotEmpty
                ? ListView.builder(
                    shrinkWrap: true,
                    itemCount: data.length,
                    itemBuilder: (context, index) {
                      var surveyData = data[index];
                      return Padding(
                        padding:
                            EdgeInsets.all(Responsive.fontSize(context, 2)),
                        child: ListTile(
                          onTap: () {
                            openScreen(surveyDetailScreen,
                                args: LinkedHashMap.from({"data": surveyData}));
                          },
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side:  BorderSide(color: Theme.of(context).primaryColorLight)),
                          title: Text(
                            surveyData.nameOrBusinessName ?? "",
                            style: getTextTheme(context).bodyLarge?.copyWith(
                                  fontSize: Responsive.fontSize(getCtx()!, 3),
                                ),
                          ),
                        ),
                      );
                    })
                : const Text("No Survey Available");
      }),
    );
  }
}
