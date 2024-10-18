
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/view_model/map_view_model.dart';
import 'package:survey_app/widgets/custom_container_widget.dart';


class NewScreen extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    getCtx()!.read<SurveyViewModel>().getCadastralSurveyData();
    return Scaffold(
      body: Consumer<SurveyViewModel>(
        builder: (BuildContext context, data, Widget? child) {
          return (data.cadastralParcel?.data??[]).isNotEmpty? ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context,5)),
            itemCount: data.cadastralParcel?.data?.length,
            shrinkWrap: true ,
            itemBuilder: (BuildContext context, int index) {
              return Padding(
                padding:EdgeInsets.only(top:Responsive.padding(context,4)),
                child: InkWell(
                    onTap: (){
                      openScreen(cadastralPage,args: LinkedHashMap.from({"data":data.cadastralParcel?.data![index]}));
                    },
                    child: CustomContainerWidget(text: data.cadastralParcel?.data![index].cadastralParcel??"")),
              );
            },):Text("");
        },
      ),
    );
  }
}
