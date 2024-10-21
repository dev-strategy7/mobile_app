import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/cadestral_survey_model.dart';

class CadastralPage extends StatelessWidget {

  CadastralData data=CadastralData();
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
                _buildKeyValueRow('Section', data.section), //
                _buildKeyValueRow('Ilots', data.ilots),//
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
  if (value == null || value.isEmpty) return SizedBox.shrink();

  return Container(
    width: double.infinity,
    // margin: EdgeInsets.symmetric(vertical: Responsive.boxH(getCtx()!, 1)),
    child: Card(
      elevation: 2,
      // color:  Theme.of(getCtx()!).cardTheme.color,
      color: Colors.white70 ,
      margin:  EdgeInsets.symmetric(vertical: Responsive.boxH(getCtx()!,1)),
      child: Padding(
        padding:  EdgeInsets.symmetric(horizontal:Responsive.padding(getCtx()!,5),vertical: Responsive.padding(getCtx()!, 2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(title),
              style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
