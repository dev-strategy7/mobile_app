import 'package:flutter/material.dart';

class TextStylesHelper {
  static const String _fontFamily = 'Roboto';

  static TextTheme getTextTheme(BuildContext context) {
    return Theme.of(context).textTheme;
  }

  static Color getTextColor(BuildContext context) {
    return Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black;
  }

  // Display styles
  static TextStyle displayLarge(BuildContext context) {
    return (Theme.of(context).textTheme.displayLarge ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle displayMedium(BuildContext context) {
    return (Theme.of(context).textTheme.displayMedium ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle displaySmall(BuildContext context) {
    return (Theme.of(context).textTheme.displaySmall ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  // Headline styles
  static TextStyle headlineLarge(BuildContext context) {
    return (Theme.of(context).textTheme.headlineLarge ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle headlineMedium(BuildContext context) {
    return (Theme.of(context).textTheme.headlineMedium ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle headlineSmall(BuildContext context) {
    return (Theme.of(context).textTheme.headlineSmall ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  // Title styles
  static TextStyle titleLarge(BuildContext context) {
    return (Theme.of(context).textTheme.titleLarge ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle titleMedium(BuildContext context) {
    return (Theme.of(context).textTheme.titleMedium ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle titleSmall(BuildContext context) {
    return (Theme.of(context).textTheme.titleSmall ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  // Body styles
  static TextStyle bodyLarge(BuildContext context) {
    return (Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle bodyMedium(BuildContext context) {
    return (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle bodySmall(BuildContext context) {
    return (Theme.of(context).textTheme.bodySmall ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  // Label styles
  static TextStyle labelLarge(BuildContext context) {
    return (Theme.of(context).textTheme.labelLarge ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle labelMedium(BuildContext context) {
    return (Theme.of(context).textTheme.labelMedium ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  static TextStyle labelSmall(BuildContext context) {
    return (Theme.of(context).textTheme.labelSmall ?? const TextStyle())
        .copyWith(fontFamily: _fontFamily);
  }

  // Custom styled variants
  static TextStyle bold(BuildContext context, {TextStyle? baseStyle}) {
    final style = baseStyle ?? bodyMedium(context);
    return style.copyWith(fontWeight: FontWeight.bold, fontFamily: _fontFamily);
  }

  static TextStyle italic(BuildContext context, {TextStyle? baseStyle}) {
    final style = baseStyle ?? bodyMedium(context);
    return style.copyWith(fontStyle: FontStyle.italic, fontFamily: _fontFamily);
  }

  static TextStyle underline(BuildContext context, {TextStyle? baseStyle}) {
    final style = baseStyle ?? bodyMedium(context);
    return style.copyWith(decoration: TextDecoration.underline, fontFamily: _fontFamily);
  }

  static TextStyle withColor(BuildContext context, Color color, {TextStyle? baseStyle}) {
    final style = baseStyle ?? bodyMedium(context);
    return style.copyWith(color: color, fontFamily: _fontFamily);
  }

  static TextStyle withSize(BuildContext context, double size, {TextStyle? baseStyle}) {
    final style = baseStyle ?? bodyMedium(context);
    return style.copyWith(fontSize: size, fontFamily: _fontFamily);
  }
}