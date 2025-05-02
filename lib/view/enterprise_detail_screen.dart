import 'dart:collection';

import 'package:REPAE/helper/font_helper.dart';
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
import '../widgets/textfield_widget.dart';
import '../widgets/new_card_widget.dart';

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
      backgroundColor: ColorHelper.white,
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
                      // Use DefaultTabController for tabs
                      Expanded(
                        child: DefaultTabController(
                          length: 2,
                          initialIndex: (data.selectedForm??0 - 1).clamp(0, 1),
                          child: Column(
                            children: [
                              Container(
                                color: Colors.white,
                                child: TabBar(
                                  labelColor: ColorHelper.buttonBrown,
                                  unselectedLabelColor: Colors.grey,
                                  indicatorColor: ColorHelper.buttonBrown,
                                  indicatorWeight: 3,
                                  onTap: (index) {
                                    setState(() {
                                      data.selectedForm = index + 1;
                                    });
                                  },
                                  tabs: [
                                    Tab(text: tr("identityForm")),
                                    Tab(text: tr("enterpriseForm")),
                                  ],
                                ),
                              ),
                              Flexible(
                                child: TabBarView(

                                  physics: const NeverScrollableScrollPhysics(),
                                  children: [
                                    // Tab 1: Identifier et géolocaliser
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4), vertical: Responsive.padding(context, 4)),
                                      child: !isDisabled?Column(
                                        children: [
                                          NewCardWidget(
                                            title: "Informations générales",
                                            onTap: () {
                                              context.read<SurveyCubit>().initFields(widget.index);
                                              openScreen(identificationDataFormScreen,
                                                  args: LinkedHashMap.from({
                                                    "index": 0,
                                                    "enterPriseIndex": widget.index,
                                                    "parcelCadastral": widget.parcelCadastral,
                                                  }));
                                            },
                                          ),
                                          NewCardWidget(
                                            title: 'Identification de l’activité',
                                            onTap: () {
                                              context.read<SurveyCubit>().initFields(widget.index);
                                              openScreen(identificationDataFormScreen,
                                                  args: LinkedHashMap.from({
                                                    "index": 1,
                                                    "enterPriseIndex": widget.index,
                                                    "parcelCadastral": widget.parcelCadastral,
                                                  }));
                                            },
                                          ),
                                          NewCardWidget(
                                            title: 'Fixer un rendez-vous',
                                            onTap: () {
                                              context.read<SurveyCubit>().initFields(widget.index);
                                              openScreen(identificationDataFormScreen,
                                                  args: LinkedHashMap.from({
                                                    "index": 2,
                                                    "enterPriseIndex": widget.index,
                                                    "parcelCadastral": widget.parcelCadastral,
                                                  }));
                                            },
                                          ),
                                        ],
                                      ):Container(),
                                    ),
                                    // Tab 2: Contrôler l'activité
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: Responsive.padding(context, 4),
                                        vertical: Responsive.padding(context, 4),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          TextField(
                                            controller: TextEditingController(text: widget.enterPriseData.companyName ?? ""),
                                            readOnly: true,
                                            decoration: InputDecoration(
                                              // labelText: labelText,
                                              // hintText: hintText,
                                              // labelStyle: TextStyle(color: color),
                                              focusedBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 2),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              border: OutlineInputBorder(
                                                borderSide: BorderSide(color: ColorHelper.buttonBrown, width: 1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            ),
                                          ),

                                          SizedBox(height: Responsive.boxH(context, 2)),
                                          MyButton(onPressed: (){},
                                            borderColor: ColorHelper. buttonBrown,
                                            gradient:  LinearGradient(colors: [ColorHelper.white, ColorHelper.white]),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.attach_file,color: ColorHelper.buttonBrown,size: Responsive.boxH(context, 3),),
                                                Text('Ajouter des photos ou vidéos',style: FontHelper.titleStyle(color: ColorHelper.buttonBrown),),
                                              ],
                                            ),


                                          ),
                                          SizedBox(height: Responsive.boxH(context, 2)),
                                          NewCardWidget(
                                            title: 'Identification du contribuable',
                                            onTap: () {
                                              context.read<SurveyCubit>().initFields(widget.index);
                                              openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                "index": 0,
                                                "enterPriseIndex": widget.index,
                                                "parcelCadastral": widget.parcelCadastral,
                                              }));
                                            },
                                          ),
                                          NewCardWidget(
                                            title: 'Siège social et propriétaire des lieux',
                                            onTap: () {
                                              context.read<SurveyCubit>().initFields(widget.index);
                                              openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                "index": 1,
                                                "enterPriseIndex": widget.index,
                                                "parcelCadastral": widget.parcelCadastral,
                                              }));
                                            },
                                          ),
                                          NewCardWidget(
                                            title: 'Activités (Description et chiffre d’affaires)',
                                            onTap: () {
                                              context.read<SurveyCubit>().initFields(widget.index);
                                              openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                "index": 2,
                                                "enterPriseIndex": widget.index,
                                                "parcelCadastral": widget.parcelCadastral,
                                              }));
                                            },
                                          ),
                                          NewCardWidget(
                                            title: 'Activités (Description et chiffre d’affaires)',
                                            onTap: () {
                                              context.read<SurveyCubit>().initFields(widget.index);
                                              openScreen(dataFormScreen, args: LinkedHashMap.from({
                                                "index": 3,
                                                "enterPriseIndex": widget.index,
                                                "parcelCadastral": widget.parcelCadastral,
                                              }));
                                            },
                                          ),
                                          SizedBox(height: 80), // Add bottom space for padding above BottomSheetActionWidget
                                        ],
                                      ),
                                    ),

                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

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
                                  backgroundColor: ColorHelper.white,
                                  content: Text(tr("cancelWarningMessage")),
                                  actions: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Ensures buttons are on opposite sides
                                      children: [
                                        Expanded(
                                          child: MyButton(
                                            borderRadius: BorderRadius.circular(Responsive.boxH(context, 1)),
                                            gradient: const LinearGradient(colors: [ColorHelper.white, ColorHelper.white]),
                                            borderColor: ColorHelper.borderButton,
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
                                            gradient: const LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                                            borderColor: ColorHelper.buttonBrown,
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


    );
  }
}
