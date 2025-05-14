import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/widgets/elevated_button.dart';
import 'dart:collection';

class MapCardWidget extends StatelessWidget {
  final String text;
  final String? section;
  final String? lots;
  final String? ilots;
  final String? cadastral;
  final String? createDate;
  final bool isCadastral;
  final Function()? onPropertiesPressed;

  const MapCardWidget({
    Key? key,
    required this.text,
    this.section,
    this.lots,
    this.ilots,
    this.cadastral,
    this.createDate,
    this.isCadastral = false,
    this.onPropertiesPressed,
  }) : super(key: key);


  @override
  Widget build(BuildContext context) {
    return Container(

      padding: EdgeInsets.all(Responsive.padding(context, DeviceType.isMobile(context)?3:1)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Responsive.padding(context, 3)),
        border: Border.all(color: ColorHelper.containerBorder),
        color: ColorHelper.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main title (bold)
          Text(
            text,
            style: FontHelper.titleStyle(color: ColorHelper.textTitle).copyWith(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (section != null) ...[
            SizedBox(height: 2),
            Text(
              section??"",
              style: FontHelper.captionStyle(color: ColorHelper.textTitle, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ], if (lots != null) ...[
            SizedBox(height: 2),
            Text(
              lots??"",
              style: FontHelper.captionStyle(color: ColorHelper.textTitle, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ], if (ilots != null) ...[
            SizedBox(height: 2),
            Text(
              ilots??"",
              style: FontHelper.captionStyle(color: ColorHelper.textTitle, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (cadastral != null) ...[
            SizedBox(height: 2),
            Text(
              cadastral??"",
              style: FontHelper.captionStyle(color: ColorHelper.textTitle, fontWeight: FontWeight.w500),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (createDate != null) ...[
            SizedBox(height: 2),
            Text(
              createDate??"",
              style: FontHelper.captionStyle(color: ColorHelper.textTitle, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],

        ],
      ),
    );
  }
}