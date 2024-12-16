import 'dart:collection';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/widgets/custom_container_widget.dart';
import 'package:REPAE/widgets/shimmer.dart';

class NewScreen extends StatelessWidget {
  List<CadastralData> notCompletedData = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorHelper.limeGreen,
      body: BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, data) {
          if ((data.cadastralParcel?.data ?? []).isNotEmpty) {
            notCompletedData.clear();

            // Iterate through the list of cadastral parcels
            for (var parcel in data.cadastralParcel!.data!) {
              var status = getSurveyStatus(parcel.status ?? "");

              // Check if the status is not completed
              if (status == SurveyStatus.todo) {
                notCompletedData.add(
                    parcel); // No need to use null check as we're in a non-null context
              }
            }
          }

          return data.cadState == ProcessState.loading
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
              : (notCompletedData).isNotEmpty
                  ? Stack(alignment: Alignment.center,
                    children: [
                      Column(
                        children: [
                          Flexible(
                            child: ListView.builder(
                                padding: EdgeInsets.symmetric(
                                    horizontal: Responsive.padding(context, 5)),
                                itemCount: notCompletedData.length,
                                shrinkWrap: true,
                                itemBuilder: (BuildContext context, int index) {
                                  var status = getSurveyStatus(
                                      ((notCompletedData[index].status ?? "")
                                          .toLowerCase()));
                                  return Padding(
                                    padding: EdgeInsets.only(
                                        top: Responsive.padding(context, 4)),
                                    child: InkWell(
                                      onTap: () async {
                                       try {
                                          await getCtx()?.read<SurveyCubit>().emptyData();
                                          var res = await getCtx(context)
                                              ?.read<SurveyCubit>()
                                              .getTemplateData(getCtx(context)!,notCompletedData[index].name);
                                          if (res) {
                                            openScreen(addSurvey,
                                                args: LinkedHashMap.from(
                                                    {"data": notCompletedData[index]}));
                                          }
                                        }catch(e){
                                         debugPrint("new screen error:${e.toString()}");
                                       }

                                      },
                                      child: CustomContainerWidget(
                                          text: '${notCompletedData[index].name ?? notCompletedData[index].cadastralParcel ?? ""} ${notCompletedData[index].region!=null?'\n':''}${notCompletedData[index].region ?? ""} ${(notCompletedData[index].municipality != null && notCompletedData[index].region !=null) ?'-':''} ${notCompletedData[index].municipality ?? ""} ',
                                          child: Container(
                                            margin: const EdgeInsets.only(right: 8),
                                            decoration: BoxDecoration(
                                                color: getSurveyStatusColor(status),
                                                borderRadius: BorderRadius.circular(5)),
                                            height: 10,
                                            width: 10,
                                          )),
                                    ),
                                  );
                                },
                              ),
                          ),
                        ],
                      ),
                      Visibility(
                          visible: data.getTemplateProcessState==ProcessState.loading,
                          child: Container(
                            height: MediaQuery.sizeOf(context).height,
                              width: MediaQuery.sizeOf(context).width,
                              color: Colors.transparent,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(),
                                ],
                              )))
                    ],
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
                              tr('noCadastralParcelFound'),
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
