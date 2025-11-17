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
  final int formIndex;
  final bool isTab;
  final Map<String, ValueNotifier<bool>> error;
  const LinkDropdown(
      {required this.field,
      required this.provider,
        this.isTab = false,
      required this.enterPriseIndex,
      super.key, required this.formIndex, required this.error});

  @override
  State<LinkDropdown> createState() => _LinkDropdownState();
}

class _LinkDropdownState extends State<LinkDropdown> {
  Future<EnterPriseLegalForm>? surveyData;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, data) {
      // Simply return the RadioBottomSheet for all cases
      return RadioBottomSheet(
        isTab: widget.isTab,
        field: widget.field,
        provider: widget.provider,
        enterPriseIndex: widget.enterPriseIndex,
        formIndex:widget.formIndex,
        error:widget.error
      );
    });
  }
}

getFormItems(List<EnterPriseLegalFormData>? item) {
  if (item == null || item.isEmpty) return null;
  // Sort the items alphabetically by the `name` property
  item.sort((a, b) => a.libel?.compareTo(b.libel ?? "") ?? 0);
  return item
      .map((data) => DropdownMenuItem(
            value: data.name,
            child: Padding(
              padding:  EdgeInsets.symmetric(vertical: 8.0),
              child: SizedBox(
                width: MediaQuery.sizeOf(getCtx()!).width * 0.8,
                child: Text(
                  overflow: TextOverflow.visible,
                  data.libel ?? "",
                ),
              ),
            ),
          ))
      .toList();
}
// List<String>? getSearchFormItems(List<EnterPriseLegalFormData>? item) {
//   if (item == null || item.isEmpty) return null;
//   // Sort the items alphabetically by the `libel` property
//   item.sort((a, b) => a.libel?.compareTo(b.libel ?? "") ?? 0);
//
//   // Return a list of strings (e.g., 'libel' or 'name' properties)
//   return item.map((data) => data.libel ?? "").toList();
// }

