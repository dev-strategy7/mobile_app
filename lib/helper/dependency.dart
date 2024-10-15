import 'package:flutter/material.dart';

import 'nav_observer.dart';

/// get current Context
BuildContext? getCtx([BuildContext? context]) =>
    NavObserver.navKey.currentContext ?? context;
TextTheme getTextTheme(context)=>Theme.of(context).textTheme;

void hideKeyboard(BuildContext buildContext) {
  FocusScopeNode currentFocus = FocusScope.of(buildContext);
  if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
    FocusManager.instance.primaryFocus?.unfocus();
  }
}
bool isEmailValid(String email) {
  String pattern =
      r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
  RegExp regex = RegExp(pattern);
  return regex.hasMatch(email);
}

enum FieldType{
  textField,
  dropdown,
  phone,
  check,
  int,
  date,
  attach,
  location
}
FieldType getFieldType(String type) {
  if(type=="data"||type=="smalltext"){
    return FieldType.textField;
  }
  else if(type=="phone"){
    return FieldType.phone;
  }
  else if(type=="select"){
    return FieldType.dropdown;
  }
  else if(type=="check"){
    return FieldType.check;
  }
  else if(type=="date"){
    return FieldType.date;
  }
  else if(type=="attach"){
    return FieldType.attach;
  }
  return FieldType.textField;
  
}

TextInputType getInputType(String type){
  if(type=="data"||type=="smalltext"){
    return TextInputType.text;
  }else if(type=="phone"){
    return TextInputType.phone;
  }
  return TextInputType.text;
}

