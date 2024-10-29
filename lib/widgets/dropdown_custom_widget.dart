import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/bloc/survey_cubit.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/model/enterprise_legal_form_model.dart';
import 'package:survey_app/model/template_model.dart';
import 'package:survey_app/view_model/map_view_model.dart';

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
  void initState() {
    getLegalForm(widget.field.fieldName);
  }
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: surveyData,
      builder: (BuildContext context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show loading indicator while waiting for data
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          // Handle error case
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.data!.isEmpty) {
          // Handle case where no data is returned
          return Center(child: Text(tr("noLegalFormsAvailable")));
        } else {
          // Successfully fetched data, build the dropdown
          return MyDropdown(
              selectedItem:
              widget.provider.list![widget.enterPriseIndex].formPostData![widget.field.fieldName ?? ""],
              hint: widget.field.label,
              items: getFormItems(snapshot.data?.data??[]),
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
      },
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
getFormItems(List<EnterPriseLegalFormData> item) {
  return item
      .map((data) => DropdownMenuItem(value: data.name, child: Text(data.libel??""))).toSet()
      .toList();
}
