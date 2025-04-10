import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';

class CustomContainerWidget extends StatelessWidget {
  final String text;
  final Widget?child;
  final Color? color;
  final String? section;
  final String? lots;
  final String? ilots;
  final String? cadastral;
  final String? enterpriseName;
  final bool isEnterprise;
  final String? createDate;
  final String? enterpriseCreateDate;
  final String? enterpriseModifyDate;
  final String? status;
  final bool isCadastral;
  final bool? unSaved;
  final bool? validated;
  const CustomContainerWidget({super.key, required this.text, this.child,this.color, this.lots,this.ilots, this.cadastral, this.createDate, this.section,this.isEnterprise=false,this.isCadastral=false,this.unSaved=false, this.validated=false, this.enterpriseName, this.status, this.enterpriseCreateDate, this.enterpriseModifyDate });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Container(
        padding: EdgeInsets.all(Responsive.padding(context, 3)),
        decoration: BoxDecoration(
          // border: Border.all(color: Colors.grey,),
          borderRadius: BorderRadius.circular(Responsive.padding(context, 2)),
          border:  Border.all(color:  ColorHelper.cyan),
          color: color??ColorHelper.white

        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            child??const SizedBox(),
            Expanded(
              child: Text(
                '$text ${isCadastral?'\n${section??""}  ${lots??""}  ${ilots??""}\n${cadastral??""}\n${createDate??""}': isEnterprise?'\n${enterpriseName??""}  \n${tr('status')}:${tr(status??"")} \n${tr('creation')}:${enterpriseCreateDate??""}\n${tr('modified')}:${enterpriseModifyDate??""}':''}',
                style: isEnterprise?TextStyle(fontSize: Responsive.fontSize(context, 3)):TextStyle(fontSize: Responsive.fontSize(context, 2.7)),
              ),
            ),

            (unSaved==true)?Icon(
              Icons.dangerous,
              size: Responsive.padding(context, 5),
              color: Colors.red,
            ):Container(),
            (validated==true)?Icon(
              Icons.remove_red_eye_sharp,
              size: Responsive.boxH(context, 3),
              color: Colors.blue,
            ):Container(),
            Icon(
              Icons.arrow_forward_ios,
              size: Responsive.padding(context, 5),
              color: Colors.blueGrey,

            ),
          ],
        ),
      ),
    );
  }
}