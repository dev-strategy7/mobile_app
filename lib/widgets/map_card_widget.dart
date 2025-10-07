import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/helper/font_helper.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapCardWidget extends StatelessWidget {
  final String text;
  final String? section;
  final String? lots;
  final String? ilots;
  final String? said;
  final String? cadastral;
  final String? createDate;
  final String? modifiedDate;
  final bool? isAbsentOfActivity;
  final bool isCadastral;
  final bool? isVisited;
  final int? enterprisesCount;
  LatLng? coordinates;
  final Function()? onPropertiesPressed;

  MapCardWidget({
    Key? key,
    required this.text,
    this.section,
    this.isAbsentOfActivity,
    this.lots,
    this.ilots,
    this.cadastral,
    this.createDate,
    this.isVisited,
    this.enterprisesCount,
    this.modifiedDate,
    this.coordinates,
    this.isCadastral = false,
    this.onPropertiesPressed, this.said,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Responsive.boxW(context, DeviceType.isMobile(context) ? 52 : 43),
      height: Responsive.boxH(context,45),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Responsive.boxH(context, 2)),
        border: Border.all(color: ColorHelper.containerBorder),
        color: ColorHelper.white,
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(Responsive.boxH(context, 2)),
                color: ColorHelper.biege2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(Responsive.boxH(context, 2)),
                        color: ColorHelper.white,
                      ),
                      height: Responsive.boxH(context, 12),
                      // width: Responsive.boxW(context, 20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                            topRight:
                                Radius.circular(Responsive.boxH(context, 2)),
                            topLeft:
                                Radius.circular(Responsive.boxH(context, 2)),
                            bottomRight:
                                Radius.circular(Responsive.boxH(context, 1)),
                            bottomLeft: Radius.circular(Responsive.boxH(
                                context, 1))), // Adjust radius as needed

                        child: FlutterMap(
                          // mapController: _mapController,
                          options: MapOptions(

                            initialCenter: coordinates ?? LatLng(0.0, 0.0),
                            interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.none),
                            initialZoom: 16,
                            keepAlive: true,
                            minZoom: 2,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: "com.example.REPAE",
                              additionalOptions: {
                                'User-Agent': 'com.example.REPAE/1.0 (phanindra.softsuave@gmail.com)',
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(context, 2)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal:
                                Responsive.padding(context, DeviceType.isTablet(context)? 1.5 : 2),
                                vertical:
                                Responsive.padding(context, DeviceType.isTablet(context)? 1 : 1.5)),
                            decoration: BoxDecoration(
                              color: ColorHelper
                                  .biege, // Replace with your soft pink/biege
                              borderRadius: BorderRadius.circular(
                                  Responsive.boxH(context, 1)),
                            ),
                            child: Text(
                                isVisited == true ?tr("visited"):tr("toVisit"),
                                style: FontHelper.smallStyle(
                                  isTab: !DeviceType.isMobile(context),
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(width: Responsive.boxW(context, 1)),
                          isAbsentOfActivity??false?
                          Flexible(
                            child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal:
                                    Responsive.padding(context, 2),
                                    vertical:
                                    Responsive.padding(context, 1.5)),
                                decoration: BoxDecoration(
                                  color: Colors
                                      .white, // White background for the second tag
                                  borderRadius: BorderRadius.circular(
                                      Responsive.fontSize(context, 2)),
                                ),
                                child: Text(
                                    "Absence d’activité économique",
                                    maxLines: 3,
                                    softWrap: true,
                                    overflow: TextOverflow.visible, // ✅ show all lines

                                    style: FontHelper.extraSmallStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold))),
                          ):
                          enterprisesCount != 0
                              ? Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal:
                                          Responsive.padding(context, DeviceType.isTablet(context)? 1.5 : 2),
                                      vertical:
                                          Responsive.padding(context, DeviceType.isTablet(context)? 1 : 1.5)),
                                  decoration: BoxDecoration(
                                    color: Colors
                                        .white, // White background for the second tag
                                    borderRadius: BorderRadius.circular(
                                        Responsive.fontSize(context, 2)),
                                  ),
                                  child: Text(
                                      "${enterprisesCount.toString()} Enterprise(s)",
                                      style: FontHelper.smallStyle(
                                        isTab: !DeviceType.isMobile(context),
                                          color: Colors.black,
                                          fontWeight: FontWeight.bold)))
                              : SizedBox.shrink(),
                        ],
                      ),
                    )
                  ],
                ),
                SizedBox(height: 5),
                // Main title (bold)

                Container(
                  padding: EdgeInsets.all(Responsive.padding(
                      context, DeviceType.isMobile(context) ? 3 : 2)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: FontHelper.captionStyle(
                          isTab: DeviceType.isTablet(context),
                                color: ColorHelper.textTitle)
                            .copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (section != null) ...[
                        SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              section ?? "",
                              style: FontHelper.smallStyle(
                                isTab: DeviceType.isTablet(context),
                                  color: ColorHelper.textTitle,
                                  fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (lots != null) ...[
                              SizedBox(width: 10),
                              Text(
                                lots ?? "",
                                style: FontHelper.smallStyle(
                                  isTab: DeviceType.isTablet(context),
                                    color: ColorHelper.textTitle,
                                    fontWeight: FontWeight.w500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ],
                      if (ilots != null) ...[
                        SizedBox(height: 2),
                        Text(
                          ilots ?? "",
                          style: FontHelper.smallStyle(
                            isTab: DeviceType.isTablet(context),
                              color: ColorHelper.textTitle,
                              fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (said != null) ...[
                        SizedBox(height: 2),
                        Text(
                           said ?? "",
                          style: FontHelper.smallStyle(
                              isTab: DeviceType.isTablet(context),
                              color: ColorHelper.textTitle,
                              fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      if (cadastral != null) ...[
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Parcelle cadastrale:\n',
                                style: FontHelper.smallStyle(
                                  isTab: DeviceType.isTablet(context),
                                  color: ColorHelper.textTitle,
                                  fontWeight: FontWeight
                                      .bold, // Optional: make value bold
                                ),
                              ),
                              TextSpan(
                                text: cadastral ?? "",
                                style: FontHelper.smallStyle(
                                  isTab: DeviceType.isTablet(context),
                                  fontWeight: FontWeight.w400,
                                  color: ColorHelper
                                      .editIcon, // Or another color/style for value
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      if (createDate != null) ...[
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Date de création :\n',
                                style: FontHelper.smallStyle(
                                  isTab: DeviceType.isTablet(context),
                                  fontWeight: FontWeight.bold,
                                  color: ColorHelper.textTitle,
                                ),
                              ),
                              TextSpan(
                                text: createDate,
                                style: FontHelper.smallStyle(
                                  isTab: DeviceType.isTablet(context),
                                  fontWeight: FontWeight.w400,
                                  color: ColorHelper
                                      .editIcon, // Different color for the date
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (modifiedDate != null) ...[
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Date de modification :\n',
                                style: FontHelper.smallStyle(
                                  isTab: DeviceType.isTablet(context),
                                  fontWeight: FontWeight.bold,
                                  color: ColorHelper.textTitle,
                                ),
                              ),
                              TextSpan(
                                text: modifiedDate,
                                style: FontHelper.smallStyle(
                                  isTab: DeviceType.isTablet(context),
                                  fontWeight: FontWeight.w400,
                                  color: ColorHelper
                                      .editIcon, // Different color for the date
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      // if (createDate != null) ...[
                      //   SizedBox(height: 2),
                      //   Text(
                      //     createDate??"",
                      //     style: FontHelper.captionStyle(color: ColorHelper.textTitle, fontWeight: FontWeight.w500),
                      //     maxLines: 1,
                      //     overflow: TextOverflow.ellipsis,
                      //   ),
                      // ],
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
