
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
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
              var status=getSurveyStatus(((data.cadastralParcel?.data![index].status??"").toLowerCase()));
              return   Visibility(
                visible: status!=SurveyStatus.completed,
                child: Padding(
                  padding:EdgeInsets.only(top:Responsive.padding(context,4)),
                  child: InkWell(
                    onTap: () async {
                      showLoader(context);
                      context.read<SurveyViewModel>().getCurrentLocation();
                      context.read<SurveyViewModel>().emptyData();
                      var res = await context
                          .read<SurveyViewModel>()
                          .getTemplateData(context);
                      hideLoading(getCtx(context)!);
                      if(res) {
                        openScreen(addSurvey,args: LinkedHashMap.from({"data":data.cadastralParcel?.data![index]}));
                      }
                    },
                    child: CustomContainerWidget(
                        text: data.cadastralParcel?.data![index].cadastralParcel??data.cadastralParcel?.data![index].name??"",
                        child: Container(
                          margin: EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                              color: getSurveyStatusColor(status),
                            borderRadius: BorderRadius.circular(5)
                          ),
                          height: 10,
                          width: 10,

                        )),
                  ),
                ),
              );
            },):Text("");
        },
      ),
    );
  }
}
