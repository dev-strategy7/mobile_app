import 'package:REPAE/helper/color_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../bloc/survey_cubit.dart';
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
  table,
  radio
}

FieldType getFieldType(String type) {
  if (type == "data" || type == "smalltext") {
    return FieldType.textField;
  } else if (type == "phone") {
    return FieldType.phone;
  } else if (type == "select" || type == "autocomplete") {
    return FieldType.dropdown;
  }
  else if(type =='radio'){
    return FieldType.radio;
  }
  else if (type == "check" || type=="Select") {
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
formatAddress(SurveyState provider) {
  List<String> addressParts = [];

  void addIfNotEmpty(String? value) {
    if (value != null && value.trim().isNotEmpty) {
      addressParts.add(value.trim());
    }
  }

  // Add address components in a structured manner
  addIfNotEmpty(provider.getCurrentAddress?.name?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.street?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.subLocality?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.locality?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.subAdministrativeArea?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.administrativeArea?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.postalCode?.toString());
  addIfNotEmpty(provider.getCurrentAddress?.country?.toString());

  return addressParts.join(", ");
}


enum SurveyStatus { pendingVerification, pendingSupervisorValidation, supervisorRejected, saidCheifRejected ,pendingSaidChiefApproval, submitted,issue}

SurveyStatus getSurveyStatus(String status) {
  switch (status) {
    case "Pending Verification":
      return SurveyStatus.pendingVerification;

    case "Pending Supervisor Validation":
      return SurveyStatus.pendingSupervisorValidation;

    case "Supervisor Rejected":
      return SurveyStatus.supervisorRejected;

    case "SAID Cheif Rejected":
      return SurveyStatus.saidCheifRejected;

    case "Pending SAID Chief Approval":
      return SurveyStatus.pendingSaidChiefApproval;

    case "Submitted":
      return SurveyStatus.submitted;

    default:
      return SurveyStatus.pendingVerification;// Optional: handle unknown statuses
  }
}


getStatusTextColor(SurveyStatus status){
  switch (status) {
    case SurveyStatus.pendingSaidChiefApproval:
      return Colors.redAccent[100];
    case SurveyStatus.saidCheifRejected:
      return Color(0xffBA1A1A);
    case SurveyStatus.supervisorRejected:
      return Color(0xffBA1A1A);
    case SurveyStatus.pendingSupervisorValidation:
      return Color(0xffE17200);
    case SurveyStatus.pendingVerification:
      return Colors.black45;
    case SurveyStatus.submitted:
      return Color(0xff13512D);
    case SurveyStatus.issue:
      return ColorHelper.white;
  }
}

getSurveyStatusColor(SurveyStatus status) {
  switch (status) {
    case SurveyStatus.pendingSaidChiefApproval:
      return ColorHelper.pendingSaidChiefApproval;
    case SurveyStatus.saidCheifRejected:
      return ColorHelper.rejectedStatus;
    case SurveyStatus.supervisorRejected:
      return ColorHelper.rejectedStatus;
      case SurveyStatus.pendingSupervisorValidation:
      return ColorHelper.pendingSupervisorValidation;
      case SurveyStatus.pendingVerification:
      return ColorHelper.pendingVerification;
      case SurveyStatus.submitted:
      return ColorHelper.successStatus;

    case SurveyStatus.issue:
      return ColorHelper.white;
  }

}
String? getPermission(String name,List role, SurveyStatus status, String? enterpriseName) {
  if (name == "Administrator") {
    return "write"; // Admin has full write access
  }
  // if(role.any((r)=>r.role=='Observer')){
  //   return 'read';
  // }



  if(status!=SurveyStatus.pendingVerification && status!=SurveyStatus.submitted && role.any((r)=>r.role=="Investigator"|| r.role=="Investigator Assessment Agent")){
    return null;
  }
  switch (status) {
    case SurveyStatus.pendingSaidChiefApproval:
      return role.any((r) => r.role == "Saidchief" || r.role ==  "SurveyAdmin") ? "write" : "read";

    case SurveyStatus.saidCheifRejected:
      return role.any((r) => r.role == "Supervisor") ? "write" : "read";

    case SurveyStatus.supervisorRejected:
      return role.any((r) => r.role == "Investigator Assessment Agent") ? "write" : "read";

    case SurveyStatus.pendingSupervisorValidation:
      return role.any((r) => r.role == "Supervisor" ) ? "write" : "read";

    case SurveyStatus.pendingVerification:
      return( role.any((r) => r.role == "Investigator" || r.role == "Investigator Assessment Agent") && enterpriseName==null )? "write" : "read";

    case SurveyStatus.submitted:
      return role.any((r) => r.role == "SurveyAdmin" ) ? "write" : "read";

    case SurveyStatus.issue:
      return null;

    default:
      return "read"; // Default to read if no condition matches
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
