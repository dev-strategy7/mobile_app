import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/enterprise_legal_form_model.dart';
import 'package:survey_app/model/template_model.dart';

import 'dropdown_custom.dart';

class LinkDropdown extends StatefulWidget {
  final Fields field;
  final SurveyState provider;
  final int enterPriseIndex;
  const LinkDropdown({required this.field, required this.provider,required this.enterPriseIndex,  super.key});

  @override
  State<LinkDropdown> createState() => _LinkDropdownState();
}

class _LinkDropdownState extends State<LinkDropdown> {
  Future<EnterPriseLegalForm>? surveyData;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit,SurveyState>(
      builder: (context,data) {

        var items;
        if(widget.field.fieldName=="legal_form"){
        items=  getFormItems(widget.provider.dataRes?.data);
        }else if(widget.field.fieldName=="main_activity"){
          items= getFormItems(widget.provider.mainActivityRes?.data);
        }
        else{
          items= getFormItems(widget.field.enterPriseLegalForm?.data??[]);
        }
        return MyDropdown(

              key: Key( widget.provider.list![widget.enterPriseIndex].formPostData.toString()),

            selectedItem:
            widget.provider.list![widget.enterPriseIndex].formPostData?['doc_detail'][widget.field.fieldName ?? ""],
            hint: widget.field.label,
            // items: getFormItems(widget.field.enterPriseLegalForm?.data??[]),
            items: items,
            onChanged: (value) async {
              getCtx()?.read<SurveyCubit>().updateSurveyData(
                  widget.enterPriseIndex, widget.field.fieldName ?? "", value ?? "");

              if (widget.field.fieldName == "ncc_taxpayer_account_number") {
                var tanValue = value == "NCC Forgotten"
                    ? "11111111A"
                    : value == "Non Existent NCC"
                    ? "0000000A"
                    : "";
                getCtx()?.read<SurveyCubit>().updateSurveyData(
                    widget.enterPriseIndex, "ncc_tan", tanValue,
                    isUpdateUI: true);
              }
              if(widget.field.fieldName=="activity_type"){

                getCtx()?.read<SurveyCubit>().updateFields(value!);

                await getCtx()?.read<SurveyCubit>().updateSurveyData(
                    widget.enterPriseIndex, "main_activity", null,
                    isUpdateUI: true);

              }

              if(widget.field.fieldName=="taxpayer_type"){
                var taxValue=value=="Personne physique"?"Personee physique":null;

                getCtx()?.read<SurveyCubit>().updateSurveyData(
                    widget.enterPriseIndex, "legal_form", taxValue,
                    isUpdateUI: true);
                getCtx()?.read<SurveyCubit>().updateFields(value!);

              }
              // Check if the field name is "legalperson" and the value is "Yes"
              if (widget.field.fieldName == "legal_person") {
                if (value == "Yes" || value == "Oui") {
                  await getCtx()?.read<SurveyCubit>().setMandatoryField(
                      "rccm_trade_and_personal_property_credit_register", true);
                }
                else {
                  await getCtx()?.read<SurveyCubit>().setMandatoryField(
                      "rccm_trade_and_personal_property_credit_register", false);
                }
              }
            });
      }
    );
  }
  getLegalForm(field,)async{

    if(field=="legal_form"){

      surveyData=   getCtx()?.read<SurveyCubit>().enterPriseLegalForm();
    }
    else if(field=="tax_regime"){
      surveyData=   getCtx()?.read<SurveyCubit>().enterPriseTax();
    }
    else if(field=="main_activity"){
      surveyData= getCtx()?.read<SurveyCubit>().enterPriseMainActivity();
    }
    else if(field=="activity_type"){
      surveyData= getCtx()?.read<SurveyCubit>().enterPriseActivity();
    }
    // if (surveyData != null && surveyData.data != null) {
    //   libelList = surveyData.data!.map((data) => data.libel ?? '').toList();
    //   return libelList;
    // }
    return surveyData;
  }
}
getFormItems(List<EnterPriseLegalFormData>? item) {
  if (item == null || item.isEmpty) return null;
  // Sort the items alphabetically by the `name` property
  item.sort((a, b) => a.libel?.compareTo(b.libel ?? "") ?? 0);
  return item.map((data) => DropdownMenuItem(
    value: data.name,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SizedBox(
        width: MediaQuery.sizeOf(getCtx()!).width*0.8,
        child: Text(
          overflow: TextOverflow.visible,
          data.libel ?? "",
        ),
      ),
    ),
  )).toList();
}

