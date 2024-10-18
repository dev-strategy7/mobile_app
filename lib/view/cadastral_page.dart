import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';

class CadastralPage extends StatelessWidget {
  CadastralSurveyData data=CadastralSurveyData();
   CadastralPage(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
     if (args != null) {
       if (args.containsKey("data")) {
         data = args["data"];
       }
     }
   }
  @override
  Widget build(BuildContext context) {

      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: EdgeInsets.all( Responsive.padding(context,7)),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _buildKeyValueRow('name', data.name),
                _buildKeyValueRow('owner', data.owner),
                _buildKeyValueRow('creation', data.creation),
                _buildKeyValueRow('modified',data. modified),
                _buildKeyValueRow('modifiedBy', data.modifiedBy),
                _buildKeyValueRow('docstatus', data.docstatus?.toString()),
                _buildKeyValueRow('idx', data.idx?.toString()),
                _buildKeyValueRow('Section', data.section), //not there
                _buildKeyValueRow('Ilots', data.ilots),// not
                _buildKeyValueRow('Lots', data.lots), //
                _buildKeyValueRow('Cadastral Parcel', data.cadastralParcel), //
                _buildKeyValueRow('addressCadastral', data.cadastralParcelAddress),
                _buildKeyValueRow('User', data.user),//
                _buildKeyValueRow('latitude',data.latitude),
                _buildKeyValueRow('Created DateTime', data.createdDatetime),//
                _buildKeyValueRow('Longitude', data.longitude),//
                _buildKeyValueRow('status', data.status),
                _buildKeyValueRow('surveys', data.survey),
              ],
            ),
          ),
        ),
      );
    }
  }

   Widget _buildKeyValueRow(String title, String? value) {
     if (value == null || value.isEmpty)
       return const SizedBox.shrink(); // Return empty space if no value
     return Padding(
       padding: const EdgeInsets.symmetric(vertical: 4.0),
       child: Row(crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           Expanded(
             child: Text(tr(title),
                 style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                     fontSize: Responsive.fontSize(getCtx()!, 4),
                     fontWeight: FontWeight.bold)),
           ),
           Text(": ",
               style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                   fontSize: Responsive.fontSize(getCtx()!, 4),
                   fontWeight: FontWeight.bold)),
           Expanded(
             child: Text(value,
                 style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                   fontSize: Responsive.fontSize(getCtx()!, 4),
                 )),
           ),
         ],
       ),
     );
   }
