import 'dart:collection';

import 'package:REPAE/model/identification_template_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/widgets/bottom_sheet_action_widget.dart';
import 'package:REPAE/widgets/custom_container_widget.dart';

class EnterpriseDetailScreen extends StatefulWidget {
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
  State<EnterpriseDetailScreen> createState() => _EnterpriseDetailScreenState();
}

class _EnterpriseDetailScreenState extends State<EnterpriseDetailScreen> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.enterPriseData.companyName ?? "",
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
          // Radio buttons to switch between forms
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Radio<int>(
                    value: 1,
                    groupValue: context.read<SurveyCubit>().state.selectedForm,
                    onChanged: (value) {
                      setState(() {
                        context.read<SurveyCubit>().state.selectedForm = value!;
                      });
                    },
                  ),
                  Text(tr("identityForm")),
                ],
              ),
              Row(
                children: [
                  Radio<int>(
                    value: 2,
                    groupValue: context.read<SurveyCubit>().state.selectedForm,
                    onChanged: (value) {
                      setState(() {
                        context.read<SurveyCubit>().state.selectedForm = value!;
                      });
                    },
                  ),
                  Text(tr("enterpriseForm")),
                ],
              ),
            ],
          ),


          context.read<SurveyCubit>().state.selectedForm==1?
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(Responsive.padding(context, 4)),
              child: Column(
                children: List.generate(3, (indexData) {
                  return Column(
                    children: [
                      InkWell(
                          onTap: () {
                            context.read<SurveyCubit>().initFields(widget.index);
                            openScreen(identificationDataFormScreen,
                                args: LinkedHashMap.from({
                                  "index": indexData,
                                  "enterPriseIndex": widget.index,
                                  "parcelCadastral": widget.parcelCadastral,
                                }));
                          },
                          child: CustomContainerWidget(
                              text: tr("idForm${indexData + 1}"))),
                      if (indexData < 3)
                        SizedBox(height: Responsive.boxH(context, 2)),
                      // Avoid extra SizedBox after the last item
                    ],
                  );
                }),
              ),
            ),
          ):Container(),
          context.read<SurveyCubit>().state.selectedForm==2?Expanded(
            child: Padding(
              padding: EdgeInsets.all(Responsive.padding(context, 6)),
              child: Column(
                children: List.generate(4, (indexData) {
                  return Column(
                    children: [
                      InkWell(
                          onTap: () {
                            context.read<SurveyCubit>().initFields(widget.index);
                            openScreen(dataFormScreen,
                                args: LinkedHashMap.from({
                                  "index": indexData,
                                  "enterPriseIndex": widget.index,
                                  "parcelCadastral": widget.parcelCadastral,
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
          ):Container(),
          BottomSheetActionWidget(
              onCancel: () {

            back();
          }, onSave: () {
            var provider = context.read<SurveyCubit>().state;
            bool isValid = true;
            String errorMessage = "";
            if(context.read<SurveyCubit>().state.selectedForm==1){
              // Iterate over all custom template data
              for (CustomIdentityTemplateData formData
              in provider.identificationTemplateData?.customIdentityTemplateData ?? []) {
                for (IdentityFields field in formData.fields ?? []) {
                  if (field.required == 1 &&
                      (provider.list![widget.index]
                          .identifyFormPostData?['detail'][field.fieldName ?? ""] ==
                          null ||
                          provider
                              .list![widget.index].identifyFormPostData?['detail'][field.fieldName ?? ""]
                              .toString()
                              .isEmpty==true)) {
                    isValid = false;
                    errorMessage =
                    "${tr("someFieldsMissing")} ${formData.fieldName!.contains("general_information") ? tr('idForm1') : formData.fieldName!.contains("activity_identification") ? tr('idForm2') : formData.fieldName!.contains("schedule_an_appointment") ? tr('idForm3'): ""} Tab";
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
                if (provider.list![widget.index].identifyFormPostData?['detail']["name"] != null) {
                  context.read<SurveyCubit>().addInIdentityEnterpriseName(
                      widget.index);
                }
                // If form is valid, proceed with saving
                back();
              }
            }
            else{
              // Iterate over all custom template data
              for (CustomTemplateData formData
              in provider.templateData?.customTemplateData ?? []) {
                for (Fields field in formData.fields ?? []) {
                  if (field.required == 1 &&
                      (provider.list![widget.index]
                          .formPostData?['detail'][field.fieldName ?? ""] ==
                          null ||
                          provider
                              .list![widget.index].formPostData?['detail'][field.fieldName ?? ""]
                              .toString()
                              .isEmpty==true)) {
                    isValid = false;
                    errorMessage =
                    "${tr("someFieldsMissing")} ${formData.fieldName!.contains("tax") ? tr('form1') : formData.fieldName!.contains("head") ? tr('form2') : formData.fieldName!.contains("activity") ? tr('form3'): tr('form4')} Tab";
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
                if (provider.list![widget.index].formPostData?['detail']["name"] != null) {
                  context.read<SurveyCubit>().addInEnterpriseName(widget.index, true);
                } else {
                  context.read<SurveyCubit>().addInEnterpriseName(widget.index, false);
                }
                // If form is valid, proceed with saving
                back();
              }
            }

          })
        ],
      ),
    );
  }
}
