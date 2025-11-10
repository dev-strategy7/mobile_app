import 'package:REPAE/helper/dependency.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import '../helper/font_helper.dart';
import 'elevated_button.dart';

class CustomContainerWidget extends StatelessWidget {
  final String? enterpriseID;
  final Widget? child;
  final Color? color;
  final String? section;
  final String? lots;
  final String? ilots;
  final String? cadastral;
  final String? enterpriseName;
  final bool isEnterprise;
  final Function()? onPressed;
  final String? enterpriseCreateDate;
  final String? enterpriseModifyDate;
  final String? status;
  final bool isCadastral;
  final bool?  unSaved;
  final bool? validated;
  final bool? isMap;
  final bool? isConvertToEnterprise;
  // final lat;
  // final lon;
  final String? convertedToEnterprise;
  // final geoPolygons;
  const CustomContainerWidget(
      {super.key,
      this.enterpriseID,
      this.child,
      this.color,
      this.lots,
      this.ilots,
      this.cadastral,
      this.section,
      this.isEnterprise = false,
      this.isCadastral = false,
      this.unSaved = false,
      this.validated = false,
      this.enterpriseName,
      this.status,
      this.enterpriseCreateDate,
      this.enterpriseModifyDate,
      this.isMap,
      // this.geoPolygons,
      // this.lat,
        this.convertedToEnterprise,
      // this.lon,
        this.onPressed,  this.isConvertToEnterprise});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
            padding: EdgeInsets.all(Responsive.padding(context, 3)),
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(Responsive.padding(context, 3)),
              border: Border.all(color: ColorHelper.containerBorder),
              color: color ?? ColorHelper.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                (status ?? "").isNotEmpty
                    ? IntrinsicWidth(
                      child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: Responsive.padding(context, 1)),
                          height: Responsive.boxH(context, 4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                Responsive.padding(context, 1.5)),
                            color: getSurveyStatusColor(
                                getSurveyStatus(status ?? "")),
                            border: Border.all(
                              color: getSurveyStatusColor(
                                          getSurveyStatus(status ?? "")) ==
                                      ColorHelper.rejectedStatus
                                  ? Color(0xffBA1A1A)
                                  : Colors
                                      .transparent, // 🔹 Set your desired border color here
                              width: 1.0, // Optional: border width
                            ),
                          ),
                          child: Center(
                              child: Text(tr(status ?? ""),
                                  style: FontHelper.smallStyle(
                                    isTab: DeviceType.isTablet(context),
                                      color: getStatusTextColor(
                                          getSurveyStatus(status ?? "")),
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center)),
                        ),
                    )
                    : SizedBox.shrink(),
                (unSaved == true)
                    ? Icon(
                        Icons.dangerous,
                        size: Responsive.padding(context, 5),
                        color: Colors.red,
                      )
                    : Container(),
                Text(
                  enterpriseName ?? "[Nom de l'entreprise]",
                  style: FontHelper.subtitleStyle(
                    isTab: DeviceType.isTablet(context),
                      color: ColorHelper.textTitle,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(enterpriseID ?? "",
                    style: FontHelper.captionStyle(
                      isTab: DeviceType.isTablet(context),
                        color: ColorHelper.textTitle,
                        fontWeight: FontWeight.w500)),
                SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Date de création :",
                            style: FontHelper.smallStyle(
                              isTab: DeviceType.isTablet(context),
                                color: ColorHelper.textTitle,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            enterpriseCreateDate ?? "",
                            style: FontHelper.smallStyle(
                              isTab: DeviceType.isTablet(context),
                                color: Color(0xFF4A3C32),
                                fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Date de modification :",
                            style: FontHelper.smallStyle(
                              isTab: DeviceType.isTablet(context),
                                color: ColorHelper.textTitle,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            enterpriseModifyDate ?? "",
                            style: FontHelper.smallStyle(
                              isTab: DeviceType.isTablet(context),
                                color: Color(0xFF4A3C32),
                                fontWeight: FontWeight.w400),
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
            isConvertToEnterprise==true?
               ( convertedToEnterprise=="Oui")?
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300, // Optional: background color
                        borderRadius: BorderRadius.circular(20), // Rounded corners
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text("Contrôlé",style: FontHelper.captionStyle(isTab: DeviceType.isTablet(context),color: Colors.white, fontWeight: FontWeight.bold)),
                    )
                :MyButton(
                  gradient: LinearGradient(colors: [ColorHelper.buttonBrown, ColorHelper.buttonBrown]),
                  height: Responsive.boxH(context, 4),
                  width: Responsive.boxW(context, 45),
                  borderColor: ColorHelper.borderButton,
                  onPressed: onPressed,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(
                        Icons.add,
                        color: ColorHelper.white,
                        size: Responsive.boxH(context, DeviceType.isMobile(context) ? 2 : 3),
                      ),
                      Flexible(
                        child: Text(tr("Contrôler l'activité"),
                            softWrap: true,
                            textScaler: TextScaler.linear(0.8),
                            maxLines: 2, // Allow wrapping into two lines
                            style: FontHelper.captionStyle(isTab: DeviceType.isTablet(context),color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ):Container(),
              ],
            )),
      ],
    );
  }
}
