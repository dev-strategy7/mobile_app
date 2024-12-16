import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:translator/translator.dart';

import 'nav_observer.dart';

/// get current Context
BuildContext? getCtx([BuildContext? context]) =>
    NavObserver.navKey.currentContext ?? context;

TextTheme getTextTheme(context) => Theme.of(context).textTheme;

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

enum FieldType {
  textField,
  dropdown,
  phone,
  check,
  int,
  date,
  attach,
  location,
  currency,
  link,
  table
}

FieldType getFieldType(String type) {
  if (type == "data" || type == "smalltext") {
    return FieldType.textField;
  } else if (type == "phone") {
    return FieldType.phone;
  } else if (type == "select" || type == "autocomplete") {
    return FieldType.dropdown;
  } else if (type == "check") {
    return FieldType.check;
  } else if (type == "date") {
    return FieldType.date;
  } else if (type == "datetime") {
    return FieldType.date;
  } else if (type == "attach") {
    return FieldType.attach;
  } else if (type == "currency") {
    return FieldType.currency;
  } else if (type == "int") {
    return FieldType.int;
  }
  else if(type=="link"){
    return FieldType.link;
  }
  else if(type=="table"){
    return FieldType.table;
  }
  return FieldType.textField;
}

TextInputType getInputType(String type) {
  if (type == "data" || type == "smalltext") {
    return TextInputType.text;
  } else if (type == "phone") {
    return TextInputType.phone;
  } else if (type == "currency") {
    TextInputType.number;
  }
  return TextInputType.text;
}

// Custom TextInputFormatter to handle currency formatting
class CurrencyInputFormatter extends TextInputFormatter {
  final NumberFormat currencyFormatter;
  final double maxValue; // Maximum allowed value

  CurrencyInputFormatter(this.currencyFormatter, {this.maxValue = 1000000000000});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String newText = newValue.text.replaceAll(',', '').replaceAll('\$', '');
    if (newText.isNotEmpty) {
      double value = double.tryParse(newText) ?? 0.0;
      // Enforce the maximum limit
      if (value > maxValue) {
        return oldValue; // Reject the new value if it exceeds the limit
      }
      String formatted = currencyFormatter.format(value);

      return TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    return newValue;
  }
}

getTranslatedString(String input) async {
  var locale = getCtx()?.locale.toString() ?? "";
  final translator = GoogleTranslator();

  return await translator
      .translate(input, from: 'en', to: locale.contains("fr") ? "fr" : "en")
      .then((value) {
  });

}

enum SurveyStatus { todo, inProgress, completed, issue }

SurveyStatus getSurveyStatus(String status) {
  switch (status.toLowerCase()) {
    case "todo":
    case "à faire":
      return SurveyStatus.todo;
    case "in progress":
    case "en cours":
      return SurveyStatus.inProgress;
    case "completed":
    case "complété":
      return SurveyStatus.completed;
    case "issue":
    case "problème":
      return SurveyStatus.issue;
    default:
   return SurveyStatus.issue;// Optional: handle unknown statuses
  }
}


getSurveyStatusColor(SurveyStatus status) {
  switch (status) {
    case SurveyStatus.todo:
      return Colors.grey;
    case SurveyStatus.inProgress:
      return Colors.orange;
    case SurveyStatus.completed:
      return Colors.green;
    case SurveyStatus.issue:
      return Colors.red;
  }

}


/// Function to format a DateTime object into a string representing just the date.
String formatDate(DateTime dateTime) {
  return DateFormat('dd-MM-yyyy').format(dateTime); // Adjust format as needed
}

/// Function to format a DateTime object into a string representing just the time with AM/PM.
String formatTime(DateTime dateTime) {
  return DateFormat('hh:mm a').format(dateTime); // 12-hour format with AM/PM
}

/// Function to format a DateTime object into a string representing both date and time with AM/PM.
String formatDateTime(DateTime dateTime) {
  return '${formatDate(dateTime)} ${formatTime(dateTime)}'; // Combine date and time formats
}
String cleanErrorMessage(String errorMessage, {isPhone=false}) {
  // Remove the "rappe.exceptions.InvalidPhoneNumberError:" part
  String cleanedMessage='';
  if(isPhone){
     cleanedMessage = errorMessage.replaceAll(RegExp(r"rappe\.exceptions\.InvalidPhoneNumberError:\s*"), "");
  }
  else{
    cleanedMessage = errorMessage.replaceAll(RegExp(r"^.*?:\s*"), "");
  }

  // Remove any HTML tags (anything inside <>)
  cleanedMessage = cleanedMessage.replaceAll(RegExp(r"<.*?>"), "");

  return cleanedMessage;
}
Map<dynamic, dynamic> removeSpecificKeys(Map<dynamic, dynamic> inputMap, List<String> keysToRemove) {
  for (var key in keysToRemove) {
    inputMap.remove(key);
  }
  return inputMap;
}
