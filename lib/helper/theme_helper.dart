import 'package:flutter/material.dart';
import 'package:REPAE/helper/color_helper.dart';

// Light Theme
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  primaryColorDark: Colors.white,
  primaryColorLight: ColorHelper.buttonBrown,
  primaryColor: ColorHelper.editIcon,
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: ColorHelper.white,
    titleTextStyle: TextStyle(
      fontFamily: "Poppins",
      color: Colors.white,
      fontSize: 20,
    ),
    iconTheme: IconThemeData(color: Colors.black),
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.bold),
    bodySmall: TextStyle(fontFamily: "Poppins", color: ColorHelper.text),
    bodyMedium: TextStyle(fontFamily: "Poppins", color: ColorHelper.text),
    bodyLarge: TextStyle(fontFamily: "Poppins"),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: ColorHelper.orangeButton,
  ),
  buttonTheme: const ButtonThemeData(
    buttonColor: Color(0xffCBBD93),
    textTheme: ButtonTextTheme.primary,
  ),
);

// Dark Theme
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  // primaryColor: Colors.teal,
  primaryColorDark: Colors.white,
  primaryColorLight: Colors.black,
  scaffoldBackgroundColor: Colors.black,
  appBarTheme: const AppBarTheme(
    // backgroundColor: Colors.teal,
    titleTextStyle: TextStyle(
      fontFamily: "Poppins",
      color: Colors.white,
      fontSize: 20,
    ),
    iconTheme: IconThemeData(color: Colors.white),
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontFamily: "Poppins", fontWeight: FontWeight.bold),
    bodySmall: TextStyle(fontFamily: "Poppins", color: Colors.white),
    bodyMedium: TextStyle(fontFamily: "Poppins", color: Colors.white),
    bodyLarge: TextStyle(fontFamily: "Poppins", color: Colors.white),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: ColorHelper.orangeButton,
  ),
  buttonTheme: const ButtonThemeData(
    buttonColor: Colors.teal,
    textTheme: ButtonTextTheme.primary,
  ),
);
