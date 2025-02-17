import 'dart:collection';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../helper/color_helper.dart';
import '../helper/dependency.dart';
import '../helper/responsive_helper.dart';
import '../model/cadestral_survey_model.dart';
import '../widgets/textfield_widget.dart';

class CadastralProperties extends StatefulWidget {
   CadastralProperties(LinkedHashMap<dynamic, dynamic>? args,{super.key}){
     if(args != null) {
       if (args.containsKey("data")) {
         cadastralData = args["data"];
         locationParts=args['location'];
       }
     }
   }
   List<String> locationParts=[];
  CadastralData cadastralData = CadastralData();


  @override
  State<CadastralProperties> createState() => _CadastralPropertiesState();
}

class _CadastralPropertiesState extends State<CadastralProperties> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: ColorHelper.limeGreen,
        appBar:  AppBar(
          title: Text(
            tr("cadastralProperties"),
            style: getTextTheme(context).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
                color: ColorHelper.textTitle
            ),
          ),
          centerTitle: true,
        ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: Responsive.padding(context, 4)),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Responsive.padding(context, 3))),
              Text(
                tr("addressCadastral"),
                style: getTextTheme(context).bodySmall?.copyWith(
                  fontSize: Responsive.fontSize(context, 3),
                ),
                textAlign: TextAlign.start,
              ),
              SizedBox(height: Responsive.boxH(context, 1)),
              TextFieldWidget(
                enable: false,
                fillColor: ColorHelper.white,
                fill: true,
                labelText: tr("addressCadastral"),
                textFontSize: Responsive.fontSize(context, 4),
                suffix: Padding(
                  padding: EdgeInsets.only(
                      top: Responsive.padding(context, 2),
                      bottom: Responsive.padding(context, 2)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Box for longitude

                      Column(
                        children: [
                          Text(
                            tr("latitude"),
                            style: getTextTheme(context).bodySmall?.copyWith(
                              fontSize: Responsive.fontSize(context, 3),
                            ),
                            textAlign: TextAlign.start,
                          ),
                          Container(
                            width: Responsive.padding(context, 20),
                            margin: EdgeInsets.all(
                                Responsive.padding(context, 1)),
                            padding: EdgeInsets.all(
                                Responsive.padding(context, 2)),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.0),
                              color: ColorHelper.latBg,
                            ),
                            child: Text(
                                textAlign: TextAlign.center,
                                (widget.locationParts[0].trim().isNotEmpty == true
                                    ? double.parse(widget.locationParts[0].trim())
                                    : 0.0)
                                    .toStringAsFixed(4), // Latitude
                                style: TextStyle(color: ColorHelper.lat, fontSize:
                                Responsive.fontSize(context, 3))
                            ),

                          ),
                        ],
                      ),
                      SizedBox(width: Responsive.boxW(context, 5)), // Space between the two boxes
                      // Box for latitude
                      Column(
                        children: [
                          Text(
                            tr("longitude"),
                            style: getTextTheme(context).bodySmall?.copyWith(
                              fontSize: Responsive.fontSize(context, 3),
                            ),
                            textAlign: TextAlign.start,
                          ),
                          Container(
                            width: Responsive.padding(context, 20),
                            margin: EdgeInsets.all(
                                Responsive.padding(context, 1)),
                            padding: EdgeInsets.all(
                                Responsive.padding(context, 2)),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8.0),
                              color: ColorHelper.longBg,
                            ),
                            child: Text(
                              textAlign: TextAlign.center,
                              (widget.locationParts[1].trim().isNotEmpty == true
                                  ? double.parse(widget.locationParts[1].trim())
                                  : 0.0)
                                  .toStringAsFixed(4), // Latitude
                              style: TextStyle(color:ColorHelper.long , fontSize:
                              Responsive.fontSize(context, 3)),

                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: Responsive.boxH(context, 3)),


            Text(tr("regionAndMunicipality"),style: getTextTheme(context).bodySmall?.copyWith(
              fontSize: Responsive.fontSize(context, 3),
            ),
              textAlign: TextAlign.start,),
            SizedBox(height: Responsive.boxH(context, 1)),

            TextFieldWidget(
              readOnly: true,
              fill: true,
              fillColor: ColorHelper.white,
              initialValue: "${widget.cadastralData.region??''} ${(widget.cadastralData.region!=null && widget.cadastralData.municipality !=null)?'-':''} ${widget.cadastralData.municipality??''}",
            ),

            SizedBox(
              height: Responsive.boxH(context, 3),
            ),
            Text("Section",style: getTextTheme(context).bodySmall?.copyWith(
              fontSize: Responsive.fontSize(context, 3),
            ),
              textAlign: TextAlign.start,),
            SizedBox(height: Responsive.boxH(context, 1)),

            TextFieldWidget(
              readOnly: true,
              fill: true,
              fillColor: ColorHelper.white,
              initialValue: widget.cadastralData.section??'',
            ),
            SizedBox(
              height: Responsive.boxH(context, 3),
            ),
            Text("Lots",style: getTextTheme(context).bodySmall?.copyWith(
              fontSize: Responsive.fontSize(context, 3),
            ),
              textAlign: TextAlign.start,),
            SizedBox(height: Responsive.boxH(context, 1)),

            TextFieldWidget(
              readOnly: true,
              fill: true,
              fillColor: ColorHelper.white,
              initialValue: widget.cadastralData.lots??'',
            ),
            SizedBox(
              height: Responsive.boxH(context, 3),
            ),
            Text(tr("Ilots"),style: getTextTheme(context).bodySmall?.copyWith(
              fontSize: Responsive.fontSize(context, 3),
            ),
              textAlign: TextAlign.start,),
            SizedBox(height: Responsive.boxH(context, 1)),

            TextFieldWidget(
              readOnly: true,
              fill: true,
              fillColor: ColorHelper.white,
              initialValue: widget.cadastralData.ilots??'',
            ),
            SizedBox(
              height: Responsive.boxH(context, 3),
            ),
            Text(tr("cadastralParcel"),style: getTextTheme(context).bodySmall?.copyWith(
              fontSize: Responsive.fontSize(context, 3),
            ),
              textAlign: TextAlign.start,),
            SizedBox(height: Responsive.boxH(context, 1)),

            TextFieldWidget(
              readOnly: true,
              fill: true,
              fillColor: ColorHelper.white,
              initialValue: widget.cadastralData.cadastralParcel,
            ),
            SizedBox(
              height: Responsive.boxH(context, 3),
            ),

          ],
              ),
        ),
      )
    );
  }
}

