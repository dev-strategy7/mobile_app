import 'package:flutter/material.dart';

class FontHelper {
  // Font Sizes
  static const double heading1 = 32.0;
  static const double heading2 = 28.0;
  static const double heading3 = 24.0;
  static const double title = 20.0;
  static const double subtitle = 18.0;
  static const double body = 16.0;
  static const double caption = 14.0;
  static const double small = 12.0;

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
      letterSpacing: letterSpacing,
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
      letterSpacing: letterSpacing,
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
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle titleStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w500,
    double letterSpacing = 0.2,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: title,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle subtitleStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.2,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: subtitle,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle bodyStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.1,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: body,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle captionStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w300,
    double letterSpacing = 0.0,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: caption,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle smallStyle({
    required Color color,
    FontWeight fontWeight = FontWeight.w300,
    double letterSpacing = 0.0,
  }) {
    return TextStyle(
      fontFamily: 'Roboto',
      fontSize: small,
      color: color,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
    );
  }
}
