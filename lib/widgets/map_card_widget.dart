import 'package:REPAE/helper/theme_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapCardWidget extends StatelessWidget {
  final String text;
  final String? section;
  final String? lots;
  final String? ilots;
  final String? cadastral;
  final String? createDate;
  final String? modifiedDate;
  final bool isCadastral;
  final bool? isVisited;
  final int? enterprisesCount;
  LatLng? coordinates;
  final Function()? onPropertiesPressed;

  MapCardWidget({
    Key? key,
    required this.text,
    this.section,
    this.lots,
    this.ilots,
    this.cadastral,
    this.createDate,
    this.isVisited,
    this.enterprisesCount,
    this.modifiedDate,
    this.coordinates,
    this.isCadastral = false,
    this.onPropertiesPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      // height: 600,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ColorHelper.containerBorder),
        color: ColorHelper.white,
      ),
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
                borderRadius:
                    BorderRadius.circular(10),
                color: ColorHelper.biege2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(10),
                        color: ColorHelper.white,
                      ),
                      height: 120,
                      // width: Responsive.boxW(context, 20),
                      child: ClipRRect(
                        borderRadius: BorderRadius.only(
                            topRight:
                                Radius.circular(10),
                            topLeft:
                                Radius.circular(10),
                            bottomRight:
                                Radius.circular(5),
                            bottomLeft: Radius.circular(5)), // Adjust radius as needed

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
                              // tileProvider: CachedTileProvider(
                              //   store: HiveCacheStore(
                              //     cacheDirectory,
                              //   ), // Cache duration (optional)
                              // ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4),
                            decoration: BoxDecoration(
                              color: ColorHelper
                                  .biege, // Replace with your soft pink/biege
                              borderRadius: BorderRadius.circular(
                                  5),
                            ),
                            child: Text(
                                isVisited == true ?tr("visited"):tr("toVisit"),
                                style:TextStylesHelper.bodyMedium(context)
                                    .copyWith(fontWeight: FontWeight.bold)),
                          ),
                          SizedBox(width: 4),
                          enterprisesCount != 0
                              ? Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal:
                                          10,
                                      vertical:
                                          4),
                                  decoration: BoxDecoration(
                                    color: Colors
                                        .white, // White background for the second tag
                                    borderRadius: BorderRadius.circular(
                                        5),
                                  ),
                                  child: Text(
                                      "${enterprisesCount.toString()} Enterprises",
                                      style:TextStylesHelper.labelMedium(context)))
                              : SizedBox.shrink(),
                        ],
                      ),
                    )
                  ],
                ),
                SizedBox(height: 5),
                // Main title (bold)

                Container(
                  padding: EdgeInsets.all(3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: TextStylesHelper.titleMedium(context)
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
                              style: TextStylesHelper.labelMedium(context),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (lots != null) ...[
                              SizedBox(width: 10),
                              Text(
                                lots ?? "",
                                style:TextStylesHelper.labelMedium(context),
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
                          style: TextStylesHelper.labelMedium(context),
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
                                style:TextStylesHelper.labelMedium(context).copyWith(fontWeight: FontWeight.bold)
                              ),
                              TextSpan(
                                text: cadastral ?? "",
                                style:TextStylesHelper.labelMedium(context)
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
                                style: TextStylesHelper.labelMedium(context)
                              ),
                              TextSpan(
                                text: createDate,
                                style: TextStylesHelper.labelMedium(context)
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
                                style: TextStylesHelper.labelMedium(context)
                              ),
                              TextSpan(
                                text: modifiedDate,
                                style: TextStylesHelper.labelMedium(context)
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
