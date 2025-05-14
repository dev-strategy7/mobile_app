import 'package:REPAE/widgets/radio_bottom_sheet.dart';
import 'package:REPAE/widgets/searchable_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/model/enterprise_legal_form_model.dart';
import 'package:REPAE/model/template_model.dart';

import 'dropdown_custom.dart';

class LinkDropdown extends StatefulWidget {
  final Fields field;
  final SurveyState provider;
  final int enterPriseIndex;
  const LinkDropdown({required this.field, required this.provider,required this.enterPriseIndex,  super.key});

  @override
  State<LinkDropdown> createState() => _LinkDropdownState();
}

// class _LinkDropdownState extends State<LinkDropdown> {
//   Future<EnterPriseLegalForm>? surveyData;
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<SurveyCubit,SurveyState>(
//       builder: (context,data) {
//
//         var items;
//         if(widget.field.fieldName=="legal_form"){
//         items=  getFormItems(widget.provider.dataRes?.data);
//         }else if(widget.field.fieldName=="main_activity"){
//           items= getFormItems(widget.provider.mainActivityRes?.data);
//           return SearchableDropdown(
//               key: Key( widget.provider.list![widget.enterPriseIndex].formPostData.toString()),
//               selectedItem:
//               widget.provider.list![widget.enterPriseIndex].formPostData?['detail'][widget.field.fieldName ?? ""],
//               hint: widget.field.label,
//               items: items??[],
//               onChanged: (value) async {
//             getCtx()?.read<SurveyCubit>().updateSurveyData(
//                 widget.enterPriseIndex, widget.field.fieldName ?? "", value ?? "");
//
//             if (widget.field.fieldName == "ncc_taxpayer_account_number") {
//               var tanValue = value == "NCC Forgotten"
//                   ? "11111111A"
//                   : value == "Non Existent NCC"
//                   ? "0000000A"
//                   : "";
//               getCtx()?.read<SurveyCubit>().updateSurveyData(
//                   widget.enterPriseIndex, "ncc_tan", tanValue,
//                   isUpdateUI: true);
//             }
//             if(widget.field.fieldName=="activity_type"){
//
//               getCtx()?.read<SurveyCubit>().updateFields(value!);
//
//               await getCtx()?.read<SurveyCubit>().updateSurveyData(
//                   widget.enterPriseIndex, "main_activity", null,
//                   isUpdateUI: true);
//
//             }
//
//             if(widget.field.fieldName=="taxpayer_type"){
//               var taxValue=value=="Personne physique"?"Personee physique":null;
//
//               getCtx()?.read<SurveyCubit>().updateSurveyData(
//                   widget.enterPriseIndex, "legal_form", taxValue,
//                   isUpdateUI: true);
//               getCtx()?.read<SurveyCubit>().updateFields(value!);
//
//             }
//             // Check if the field name is "legalperson" and the value is "Yes"
//             if (widget.field.fieldName == "legal_person") {
//               if (value == "Yes" || value == "Oui") {
//                 await getCtx()?.read<SurveyCubit>().setMandatoryField(
//                     "rccm_trade_and_personal_property_credit_register", true);
//               }
//               else {
//                 await getCtx()?.read<SurveyCubit>().setMandatoryField(
//                     "rccm_trade_and_personal_property_credit_register", false);
//               }
//             }
//           });
//         }
//         else{
//           items= getFormItems(widget.field.enterPriseLegalForm?.data??[]);
//         }
//         return MyDropdown(
//
//             key: Key( widget.provider.list![widget.enterPriseIndex].formPostData.toString()),
//
//             selectedItem:
//             widget.provider.list![widget.enterPriseIndex].formPostData?['detail'][widget.field.fieldName ?? ""],
//             hint: widget.field.label,
//             // items: getFormItems(widget.field.enterPriseLegalForm?.data??[]),
//             items: items??[],
//             onChanged: (value) async {
//               getCtx()?.read<SurveyCubit>().updateSurveyData(
//                   widget.enterPriseIndex, widget.field.fieldName ?? "", value ?? "");
//
//               if (widget.field.fieldName == "ncc_taxpayer_account_number") {
//                 var tanValue = value == "NCC Forgotten"
//                     ? "11111111A"
//                     : value == "Non Existent NCC"
//                     ? "0000000A"
//                     : "";
//                 getCtx()?.read<SurveyCubit>().updateSurveyData(
//                     widget.enterPriseIndex, "ncc_tan", tanValue,
//                     isUpdateUI: true);
//               }
//               if(widget.field.fieldName=="activity_type"){
//
//                 getCtx()?.read<SurveyCubit>().updateFields(value!);
//
//                 await getCtx()?.read<SurveyCubit>().updateSurveyData(
//                     widget.enterPriseIndex, "main_activity", null,
//                     isUpdateUI: true);
//
//               }
//
//               if(widget.field.fieldName=="taxpayer_type"){
//                 var taxValue=value=="Personne physique"?"Personee physique":null;
//
//                 getCtx()?.read<SurveyCubit>().updateSurveyData(
//                     widget.enterPriseIndex, "legal_form", taxValue,
//                     isUpdateUI: true);
//                 getCtx()?.read<SurveyCubit>().updateFields(value!);
//
//               }
//               // Check if the field name is "legalperson" and the value is "Yes"
//               if (widget.field.fieldName == "legal_person") {
//                 if (value == "Yes" || value == "Oui") {
//                   await getCtx()?.read<SurveyCubit>().setMandatoryField(
//                       "rccm_trade_and_personal_property_credit_register", true);
//                 }
//                 else {
//                   await getCtx()?.read<SurveyCubit>().setMandatoryField(
//                       "rccm_trade_and_personal_property_credit_register", false);
//                 }
//               }
//             });
//       }
//     );
//   }
//
// }
class _LinkDropdownState extends State<LinkDropdown> {
  Future<EnterPriseLegalForm>? surveyData;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(
        builder: (context, data) {
          // Simply return the RadioBottomSheet for all cases
          return RadioBottomSheet(
            field: widget.field,
            provider: widget.provider,
            enterPriseIndex: widget.enterPriseIndex,
          );
        }
    );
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
// List<String>? getSearchFormItems(List<EnterPriseLegalFormData>? item) {
//   if (item == null || item.isEmpty) return null;
//   // Sort the items alphabetically by the `libel` property
//   item.sort((a, b) => a.libel?.compareTo(b.libel ?? "") ?? 0);
//
//   // Return a list of strings (e.g., 'libel' or 'name' properties)
//   return item.map((data) => data.libel ?? "").toList();
// }
//
