import 'package:flutter/material.dart';
import 'package:survey_app/helper/color_helper.dart';

// Light Theme
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  primaryColorDark: Colors.white,
  primaryColorLight: ColorHelper.paleOrange,
  primaryColor:  ColorHelper.orange,
  scaffoldBackgroundColor: Colors.white,
  appBarTheme: const AppBarTheme(
    backgroundColor: ColorHelper.paleOrange,
    titleTextStyle: TextStyle(
      fontFamily: "Poppins" ,
      color: Colors.white,
      fontSize: 20,
    ),
    iconTheme: IconThemeData(color: Colors.white),
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontFamily:"Poppins",fontWeight: FontWeight.bold),
    bodySmall: TextStyle(fontFamily:"Poppins",color: Colors.black),
    bodyMedium: TextStyle(fontFamily:"Poppins",color: Colors.black),
    bodyLarge: TextStyle(fontFamily:"Poppins",color: Colors.black),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor:Color.fromRGBO(130, 191, 68,1),
  ),
  buttonTheme: const ButtonThemeData(
    buttonColor: Color(0xffCBBD93),
    textTheme: ButtonTextTheme.primary,
  ),
);

// Dark Theme
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  primaryColor: Colors.teal,
  primaryColorDark: Colors.white,
  primaryColorLight: Colors.black,
  scaffoldBackgroundColor: Colors.black,
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.teal,
    titleTextStyle: TextStyle(
      fontFamily:"Poppins",
      color: Colors.white,
      fontSize: 20,
    ),
    iconTheme: IconThemeData(color: Colors.white),
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontFamily:"Poppins",fontWeight: FontWeight.bold),
    bodySmall: TextStyle(fontFamily:"Poppins",color: Colors.white),
    bodyMedium: TextStyle(fontFamily:"Poppins",color: Colors.white),
    bodyLarge: TextStyle(fontFamily:"Poppins",color: Colors.white),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: Colors.teal,
  ),
  buttonTheme: const ButtonThemeData(
    buttonColor: Colors.teal,
    textTheme: ButtonTextTheme.primary,
  ),
);
