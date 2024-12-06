import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/color_helper.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';
import 'package:survey_app/model/template_model.dart';
import 'package:survey_app/widgets/bottom_sheet_action_widget.dart';
import 'package:survey_app/widgets/custom_container_widget.dart';

class EnterpriseDetailScreen extends StatelessWidget {
  EnterPriseData enterPriseData = EnterPriseData();
  int index = 0;
  CadastralData parcelCadastral = CadastralData();

  EnterpriseDetailScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("index")) {
        index = args["index"];
      }
      if (args.containsKey("enterPriseData")) {
        enterPriseData = args["enterPriseData"];
      }
      if (args.containsKey("data")) {
        parcelCadastral = args["data"];
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          enterPriseData.companyName ?? "",
          style: getTextTheme(context).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
            color: ColorHelper.textTitle
              ),
        ),
        centerTitle: true,
      ),
      backgroundColor: ColorHelper.limeGreen,
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Responsive.padding(context, 6)),
              child: Column(
                children: List.generate(4, (indexData) {
                  return Column(
                    children: [
                      InkWell(
                          onTap: () {
                            context.read<SurveyCubit>().initFields(index);
                            openScreen(dataFormScreen,
                                args: LinkedHashMap.from({
                                  "index": indexData,
                                  "enterPriseIndex": index,
                                  "parcelCadastral": parcelCadastral,
                                }));
                          },
                          child: CustomContainerWidget(
                              text: tr("form${indexData + 1}"))),
                      if (indexData < 3)
                        SizedBox(height: Responsive.boxH(context, 2)),
                      // Avoid extra SizedBox after the last item
                    ],
                  );
                }),
              ),
            ),
          ),
          BottomSheetActionWidget(onCancel: () {
            // context.read<SurveyCubit>().emptySurveyData(index);
            back();
          }, onSave: () {
            var provider = context.read<SurveyCubit>().state;
            bool isValid = true;
            String errorMessage = "";

              // Iterate over all custom template data
            for (CustomTemplateData formData
                in provider.templateData?.customTemplateData ?? []) {
              for (Fields field in formData.fields ?? []) {
                if (field.required == 1 &&
                    (provider.list![index]
                                .formPostData?['doc_detail'][field.fieldName ?? ""] ==
                            null ||
                        provider
                            .list![index].formPostData?['doc_detail'][field.fieldName ?? ""]
                            .toString()
                            .isEmpty==true)) {
                  isValid = false;
                  errorMessage =
                      "Some fields are missed in ${formData.fieldName!.contains("tax") ? "TaxPayer" : formData.fieldName!.contains("head") ? "Head office Details" : formData.fieldName!.contains("activity") ? "Activities" : "Observation"} Tab";
                  break;
                }
              }
              if (!isValid) {
                break; // Exit the outer loop if any validation fails
              }
            }

            if (!isValid) {
              // Show error message using a SnackBar or any other way
              toast(context, errorMessage, isError: true);
            } else {
              if (provider.list![index].formPostData?['doc_detail']["name"] != null) {
                context.read<SurveyCubit>().addInEnterpriseName(index, true);
              } else {
                context.read<SurveyCubit>().addInEnterpriseName(index, false);
              }
              // If form is valid, proceed with saving

              back();
            }
          })
        ],
      ),
    );
  }
}
