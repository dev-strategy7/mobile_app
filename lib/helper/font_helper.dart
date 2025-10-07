import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FontHelper {
  // Responsive Font Sizes using .sp
  static double get heading1 => 32.sp;
  static double get heading2 => 28.sp;
  static double get heading3 => 24.sp;
  static double get title => 20.sp;
  static double get tabTitle => 16.sp;
  static double get subtitle => 18.sp;
  static double get tabSubtitle => 14.sp;
  static double get body => 16.sp;
  static double get tabBody => 14.sp;
  static double get caption => 14.sp;
  static double get tabCaption => 12.sp;
  static double get small => 12.sp;
  static double get extraSmall=>10.sp;

  // TextStyle Getters
  static TextStyle heading1Style({
    required Color color,
    FontWeight fontWeight = FontWeight.bold,
    double letterSpacing = 0.5,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: heading1,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }

  static TextStyle heading2Style({
    required Color color,
    FontWeight fontWeight = FontWeight.w600,
    double letterSpacing = 0.4,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: heading2,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }

  static TextStyle heading3Style({
    required Color color,
    FontWeight fontWeight = FontWeight.w600,
    double letterSpacing = 0.3,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: heading3,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }

  static TextStyle titleStyle({
    bool isTab = false,
    required Color color,
    FontWeight fontWeight = FontWeight.w500,
    double letterSpacing = 0.2,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: isTab ? tabTitle : title,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }

  static TextStyle subtitleStyle({
    required Color color,
    bool isTab = false,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.2,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: isTab ? tabSubtitle : subtitle,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }

  static TextStyle bodyStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.1,
    bool isTab = false
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: isTab ? tabBody : body,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }

  static TextStyle captionStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w300,
    double letterSpacing = 0.0,
    bool isTab = false
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: isTab ? tabCaption : caption,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }

  static TextStyle smallStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w400,
    bool isTab = false,
    double letterSpacing = 0.0,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: isTab ? extraSmall : small,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }
  static TextStyle extraSmallStyle({
     Color? color,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.0,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: extraSmall,
      color: color??Colors.black,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing.sp,
    );
  }
}
