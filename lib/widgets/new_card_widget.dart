import 'package:REPAE/helper/font_helper.dart';
import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';

class NewCardWidget extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool showEditIcon;

  const NewCardWidget({
    Key? key,
    required this.title,
    this.subtitle,
    this.onTap,
    this.showEditIcon = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Responsive.padding(context, 1)),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: Responsive.padding(context, DeviceType.isTablet(context)? 2.5 : 3),
              horizontal: Responsive.padding(context, 4),
            ),
            decoration: BoxDecoration(
              border: Border.all(color: ColorHelper.borderButton, width: 1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: FontHelper.captionStyle(
                              isTab: DeviceType.isTablet(context),
                              color: ColorHelper.textTitle,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text(subtitle ?? 'À compléter',
                          style: FontHelper.smallStyle(
                              isTab: DeviceType.isTablet(context),
                              color: ColorHelper.text,
                              fontWeight: FontWeight.w400)),
                    ],
                  ),
                ),
                if (showEditIcon) ...[
                  Container(
                    margin: EdgeInsets.symmetric(horizontal: 12),
                    height: 40,
                    width: 1.5,
                    color: ColorHelper.borderButton,
                  ),
                  Icon(
                    Icons.edit,
                    color: ColorHelper.editIcon,
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}
