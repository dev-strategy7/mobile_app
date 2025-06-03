import 'dart:collection';

import 'package:REPAE/model/identification_template_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

import '../bloc/auth_cubit.dart';
import '../widgets/elevated_button.dart';

class EnterpriseDetailScreen extends StatefulWidget {
  EnterPriseData enterPriseData = EnterPriseData();
  int index = 0;
  CadastralData parcelCadastral = CadastralData();
  SurveyStatus status=SurveyStatus.pendingVerification;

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
      if (args.containsKey("status")) {
        status = args["status"];
      }

    }
  }

  @override
  State<EnterpriseDetailScreen> createState() => _EnterpriseDetailScreenState();
}

class _EnterpriseDetailScreenState extends State<EnterpriseDetailScreen> {
  bool areAllFieldsFilled = true;

  @override
  void initState() {
    super.initState();
    context.read<SurveyCubit>().addInEnterpriseName(widget.index, false);
  }
  //
  // void _onFocusChange() {
  //   if (FocusManager.instance.primaryFocus != null) {
  //     setState(() {
  //       _updateFieldsStatus();
  //     });
  //   }
  // }


  void _updateFieldsStatus() {
    final provider = context.read<SurveyCubit>().state;
    areAllFieldsFilled = true;

    for (var formData in provider.identificationTemplateData?.customIdentityTemplateData ?? []) {
      if (formData.fields?.any((field) =>
      field.required == 1 &&
          (provider.list![widget.index].identifyFormPostData?['detail'][field.fieldName ?? ""]?.toString().isEmpty ?? true)
      ) ?? false) {
        areAllFieldsFilled = false;
        break;
      }
    }
  }
  @override
  Widget build(BuildContext context) {


    return SafeArea(
      bottom: true,
      top:false,
      minimum: EdgeInsets.only(bottom: Responsive.padding(context, 3)),
      child: Scaffold(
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
        body: BlocBuilder<SurveyCubit, SurveyState>(
            builder: (context, data) {
              bool isDisabled =
                  data.list?[widget.index]?.formPostData?['detail']?['name'] != null &&
                      context.read<AuthCubit>().state.userData?.data?.name != "Administrator" &&
                      context.read<AuthCubit>().state.userData?.data?.roles?.any(
                              (r) => r.role == "Investigator" || r.role == "Investigator Assessment Agent"
                      ) == true &&
                      widget.status == SurveyStatus.pendingVerification;

            return Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      children: [
                        // Radio buttons to switch between forms
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Radio<int>(
                                  value: 1,
                                  groupValue:isDisabled?2: data.selectedForm,
                                  onChanged: isDisabled
                                      ? null
                                      : (value) {
                                    setState(() {
                                      data.selectedForm = value!;
                                    });
                                  },
                                ),
                                Text(
                                  tr("identityForm"),
                                  style: TextStyle(
                                    color: isDisabled ? Colors.grey : Colors.black,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Radio<int>(
                                  value: 2,
                                  groupValue: data.selectedForm,
                                  onChanged: (value) {
                                    setState(() {
                                      data.selectedForm = value!;
                                    });
                                  },
                                ),
                                Text(tr("enterpriseForm"),style: TextStyle(color: Colors.black),),
                              ],
                            ),
                          ],
                        ),


                        data.selectedForm==1 && !isDisabled?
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
                        data.selectedForm==2?


                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(Responsive.padding(context, 2)),
                              child: Center( // Ensures the entire content is centered
                                child: Row(
                                  mainAxisSize: MainAxisSize.min, // Ensures the Row takes only necessary space
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(
                                        color: getSurveyStatusColor(widget.status),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      height: 10,
                                      width: 10,
                                    ),
                                    SizedBox(width: Responsive.boxW(context, 2)),
                                    Text(
                                      widget.parcelCadastral.cadastralParcel ?? "", // Null safety check added
                                      style: getTextTheme(context).bodyMedium?.copyWith(
                                        fontSize: Responsive.fontSize(context, 3),
                                      ),
                                    ),
                                  ],
                                ),

                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(Responsive.padding(context, 1)),
                              child: Center( // Ensures the entire content is centered
                                child: Row(
                                  mainAxisSize: MainAxisSize.min, // Ensures the Row takes only necessary space
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(width: Responsive.boxW(context, 2)),
                                    Flexible(
                                      child: Text(
                                        widget.enterPriseData.companyName ?? "",// Null safety check added
                                        style: getTextTheme(context).bodyMedium?.copyWith(
                                          fontSize: Responsive.fontSize(context, 4),

                                        ), softWrap: true,
                                        overflow: TextOverflow.visible,
                                        maxLines: null,

                                      ),
                                    ),
                                  ],
                                ),

                              ),
                            ),
                            // Remove Expanded here to prevent conflicts
                            Padding(
                              padding: EdgeInsets.all(Responsive.padding(context, 6)),
                              child: Column(
                                children: List.generate(4, (indexData) {
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: indexData < 3 ? Responsive.boxH(context, 2) : 0),
                                    child: InkWell(
                                      onTap: () {
                                        context.read<SurveyCubit>().initFields(widget.index);
                                        openScreen(dataFormScreen, args: LinkedHashMap.from({
                                          "index": indexData,
                                          "enterPriseIndex": widget.index,
                                          "parcelCadastral": widget.parcelCadastral,
                                        }));
                                      },
                                      child: CustomContainerWidget(text: tr("form${indexData + 1}")),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ],
                        )
                            :Container(),
                        const Spacer(),
                        (data.getTemplateProcessState != ProcessState.loading )

                        ?   (data.list?[widget.index]?.formPostData?['detail']['name']!=null &&
                            context.read<AuthCubit>().state.userData?.data?.name !="Administrator" &&
              context.read<AuthCubit>().state.userData?.data?.roles?.any((r)=>r.role=="Investigator" || r.role == "Investigator Assessment Agent")==true &&
                            widget.status==SurveyStatus.pendingVerification )? Container():
                            BottomSheetActionWidget(
                            onCancel: () {
                              showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) {
                                  return  AlertDialog(
                                    contentPadding:EdgeInsets.all(Responsive.fontSize(context, 8)) ,
                                    backgroundColor: ColorHelper.limeGreen,
                                    content: Text(tr("cancelWarningMessage")),
                                    actions: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Ensures buttons are on opposite sides
                                        children: [
                                          Expanded(
                                            child: MyButton(
                                              borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                                              gradient: const LinearGradient(colors: [Colors.white, Colors.white]),
                                              borderColor: Colors.grey[300],
                                              onPressed: () {
                                                Navigator.pop(dialogContext);
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.all(Responsive.fontSize(context, 1)),
                                                child: Text(
                                                  tr("stayOnPage"),
                                                  style: getTextTheme(context).bodyLarge?.copyWith(
                                                      color: ColorHelper.text,
                                                      fontSize: Responsive.fontSize(context, 3)),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 10), // Add spacing between buttons
                                          Expanded(
                                            child: MyButton(
                                              borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                                              gradient: const LinearGradient(colors: [ColorHelper.orangeButton, ColorHelper.orangeButton]),
                                              borderColor: Colors.grey[300],
                                              onPressed: () {
                                                Navigator.pop(dialogContext); // Close the dialog
                                                back(); // Navigate back
                                              },
                                              child: Padding(
                                                padding: EdgeInsets.all(Responsive.fontSize(context, 1)),
                                                child: Text(
                                                  tr("discardChanges"),
                                                  style: getTextTheme(context).bodyLarge?.copyWith(
                                                      color: ColorHelper.white,
                                                      fontSize: Responsive.fontSize(context, 3)),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  );

                                },
                              );
                        }, onSave: () async{
                          bool isValid = true;
                          String errorMessage = "";
                          if(data.selectedForm==1){
                            // Iterate over all custom template data
                            for (CustomIdentityTemplateData formData
                            in data.identificationTemplateData?.customIdentityTemplateData ?? []) {
                              for (IdentityFields field in formData.fields ?? []) {
                                if (field.required == 1 &&
                                    (data.list![widget.index]
                                        .identifyFormPostData?['detail'][field.fieldName ?? ""] ==
                                        null ||
                                        data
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
                              if (data.list![widget.index].identifyFormPostData?['detail']["name_or_trade_name"] != null) {
                                context.read<SurveyCubit>().addInIdentityEnterpriseName(
                                    widget.index);
                                }
                              if ((data.list ?? []).isNotEmpty) {
                                if ((data.list?[widget.index]
                                    ?.identifyFormPostData?[
                                'detail'] ??
                                    {})
                                    .isNotEmpty) {

                                  var saveRes = await context
                                      .read<SurveyCubit>()
                                      .saveIdentitySurvey(
                                      widget.parcelCadastral,data.list?[widget.index]);

                                  if (saveRes != null && saveRes!=false) {

                                    back();
                                    toast(getCtx()!,
                                        tr("surveyIdentificationSavedSuccessfully"),
                                        isError: false);
                                  }
                                }else {
                                  toast(context, tr("pleaseAddAllRequiredField"),
                                      isError: true);
                                }
                              }
                              }
                              // If form is valid, proceed with saving


                          }
                          else{
                            // Iterate over all custom template data
                            for (CustomTemplateData formData
                            in data.templateData?.customTemplateData ?? []) {
                              for (Fields field in formData.fields ?? []) {
                                if (field.required == 1 &&
                                    (data.list![widget.index]
                                        .formPostData?['detail'][field.fieldName ?? ""] ==
                                        null ||
                                        data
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
                            }
                            else {
                              // if (data.list![widget.index].formPostData?['detail']["name"] != null) {
                              //   context.read<SurveyCubit>().addInEnterpriseName(widget.index, false);
                              // }
                              // else {
                              //   context.read<SurveyCubit>().addInEnterpriseName(widget.index, false);
                              // }
                              if ((data.list ?? []).isNotEmpty) {
                                try {
                                    if ( (data
                                        .selectedForm !=null)  && (data.list?[widget.index]
                                        ?.formPostData?[
                                    'detail'] ??
                                        {}).isNotEmpty) {
                                      var saveRes = await context
                                          .read<SurveyCubit>()
                                          .saveSurvey(widget.parcelCadastral,data.list?[widget.index]);

                                      if (saveRes != null) {
                                        back();
                                        toast(getCtx()!,
                                            tr("surveySavedSuccessfully"),
                                            isError: false);
                                      }
                                    }else {
                                      toast(context, tr("pleaseAddAllRequiredField"),
                                          isError: true);
                                    }


                                } catch (e) {
                                  debugPrint(e.toString());
                                }


                              } else {
                                toast(context,
                                    tr("pleaseAddAtleastOneEnterprise"),
                                    isError: true);
                              }
                              // If form is valid, proceed with saving
                              // back();
                            }
                          }

                        }, areAllFieldsFilled: areAllFieldsFilled,
                        ): Text(tr("dataSync")),

                      ],
                    ),
                    Visibility(
                        visible: data.createSurveyProcessState ==
                            ProcessState.loading,
                        child: buildLoader(context))
                  ],
                );
          }
        )


      ),
    );
  }
}
