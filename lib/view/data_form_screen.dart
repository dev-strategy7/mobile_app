import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/widgets/address_field.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:REPAE/bloc/survey_cubit.dart';
import 'package:REPAE/helper/color_helper.dart';
import 'package:REPAE/helper/dependency.dart';
import 'package:REPAE/helper/dialog_helper.dart';
import 'package:REPAE/helper/nav_helper.dart';
import 'package:REPAE/helper/responsive_helper.dart';
import 'package:REPAE/model/cadestral_survey_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/widgets/dropdown_custom.dart';
import 'package:REPAE/widgets/dropdown_custom_widget.dart';
import 'package:REPAE/widgets/table_widget.dart';
import 'package:REPAE/widgets/textfield_widget.dart';
import 'package:http/http.dart';

class DataFormScreen extends StatelessWidget {
  int formIndex = 0;
  int enterPriseIndex = 0;
  Map<String, TextEditingController> _controllers = {};
  String? countrycode;
  int tableCount = 0;
  CadastralData? parcelCadastral;
  int fileCount = 0;
  Map<String, ValueNotifier<bool>> errorNotifiers = {};
  DataFormScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("index")) {
        formIndex = args["index"];
      }
      if (args.containsKey("enterPriseIndex")) {
        enterPriseIndex = args["enterPriseIndex"];
      }

      if (args.containsKey("parcelCadastral")) {
        parcelCadastral = args["parcelCadastral"];
      }
    }
  }

  // To store the form values dynamically

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, provider) {
      var formData = provider.templateData?.customTemplateData?[formIndex];

      var filteredFields = (formData?.fields ?? []).where((data) {
        return !((data.fieldType ?? "").toLowerCase().contains("break")) &&
            !((data.fieldName ?? "").toLowerCase().contains("latitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("longitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("status")) &&
            !((data.fieldName ?? "")
                .toLowerCase()
                .contains("name_or_business_name"));
      }).toList();
      for (var field in filteredFields) {
        errorNotifiers[field.fieldName ?? ''] = ValueNotifier(false);
      }
      return Scaffold(
        appBar: AppBar(
          backgroundColor: ColorHelper.biege,
          title: Text(
            "${(formData?.fieldName ?? "").contains("tax") ? tr("form1") : (formData?.fieldName ?? "").contains("head") ? tr("form2") : (formData?.fieldName ?? "").contains("activity") ? tr("form3") : tr("form4")} ",
            style: getTextTheme(context).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, DeviceType.isTablet(context) ? 3.5 : 4),
                color: ColorHelper.textTitle),
          ),
        ),
        body: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.padding(context, 2),
                vertical: Responsive.padding(context, 4)),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  formData?.fieldName == 'tax_payer'
                      ? buildAddressField(context,
                          address:
                              provider.list![enterPriseIndex]?.formPostData?['detail']
                                      ['company_address'] ??
                                  "",
                          latitude: provider.list![enterPriseIndex]
                                  ?.formPostData?['detail']['latitude'] ??
                              "",
                          longitude: provider.list![enterPriseIndex]
                                  ?.formPostData?['detail']['longitude'] ??
                              "", onLocationTap: () async {
                          // Fetch the current location
                          await getCtx()
                              ?.read<SurveyCubit>()
                              .getCurrentLocation();
                          SurveyState state =
                              getCtx()!.read<SurveyCubit>().state;
                          // Update all related fields
                          String? data = formatAddress(state);


                          // Notify the SurveyCubit to update form data
                          getCtx()?.read<SurveyCubit>().updateSurveyData(
                                isUpdateUI: true,
                                enterPriseIndex,
                                "company_address",
                                data.toString(),
                              );
                          getCtx()?.read<SurveyCubit>().updateSurveyData(
                                isUpdateUI: true,
                                enterPriseIndex,
                                "latitude",
                                (state.currentLocation?.latitude)?.toString() ??
                                    "",
                              );
                          getCtx()?.read<SurveyCubit>().updateSurveyData(
                                isUpdateUI: true,
                                enterPriseIndex,
                                "longitude",
                                (state.currentLocation?.longitude)
                                        ?.toString() ??
                                    "",
                              );
                        })
                      : Container(),
                  ListView.builder(
                    physics:
                        NeverScrollableScrollPhysics(), // Disable inner scrolling
                    shrinkWrap: true,
                    itemCount: filteredFields.length,
                    itemBuilder: (context, index) {
                      var data = filteredFields[index];
                      for (var field in filteredFields) {
                        _controllers.putIfAbsent(field.fieldName ?? "",
                                () => TextEditingController());

                      }
                      if ((data.dependsOn ?? "").contains("eval")) {
                        return  SizedBox.shrink();
                      }

                      return Padding(
                        padding: EdgeInsets.symmetric(
                            vertical: Responsive.padding(context,data.hidden!=1? 2:0)),
                        child: Column(
                          children: [
                            Visibility(
                              visible:
                                  data.fieldType?.toLowerCase() != "check" &&
                                      data.fieldName?.toLowerCase() !=
                                          "occupation_type" &&
                                      data.fieldName?.toLowerCase() !=
                                          "photos_and_documents" &&
                                      data.fieldName?.toLowerCase() !=
                                          "name_or_business_name" &&
                                      data.hidden!=1  ,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      data.label ?? "",
                                      style: getTextTheme(context)
                                          .titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w400,
                                              fontSize: Responsive.fontSize(
                                                  context, DeviceType.isTablet(context)? 2.5 : 3 )),
                                    ),
                                  ),
                                  Visibility(
                                    visible: data.required == 1,
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                          left: Responsive.padding(context, 1),
                                        top: 4

                                      ),
                                      child: Text(
                                        '*',
                                        style: TextStyle(
                                          color: Colors.red,
                                          fontSize:
                                              Responsive.fontSize(context, DeviceType.isTablet(context)?4 : 5),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if(data.required !=1)
                            SizedBox(
                              height: Responsive.boxH(context, 1),
                            ),
                            buildField(data, provider,isTab: DeviceType.isTablet(context) ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            )),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            bool isValid = true;
            String errorMessage = "";

            var formData = provider.templateData?.customTemplateData![formIndex];
            for (Fields field in formData?.fields ?? []) {
              if (field.fieldName == 'name_or_business_name') continue;

              if (field.required == 1 &&
                  (provider.list![enterPriseIndex].formPostData?['detail']
                              [field.fieldName ?? ""] ==
                          null ||
                      provider.list?[enterPriseIndex]
                              .formPostData?['detail']?[field.fieldName ?? ""]
                              .toString()
                              .isEmpty ==
                          true)) {
                isValid = false;
                errorMessage = "${field.label ?? ""} ${tr("isRequired")}!";
                errorNotifiers[field.fieldName]!.value = true;
                break;
              }
              if (field.required == 1 &&
                  (field.fieldName == "enterprise_secondary_activities" ||
                      field.fieldName == "establishments")) {
                var tableData = provider.list![enterPriseIndex]
                    .formPostData?['detail'][field.fieldName];
                var tableLen = tableData.length;
                var rowCount = int.parse(
                    provider.list![enterPriseIndex].formPostData?['detail'][
                        field.fieldName == "enterprise_secondary_activities"
                            ? "number_of_secondary_activities"
                            : "number_of_establishments"]);

                if (tableLen != rowCount) {
                  isValid = false;
                  errorMessage =
                      "${tr("pleaseAdd")} ${rowCount - tableLen} ${tr("moreRows")} ${field.label}.";
                  errorNotifiers[field.fieldName]!.value = true;
                  break;
                } else {
                  // Iterate over each row in the table data
                  for (var row in tableData) {
                    for (var entry in row.entries) {
                      if (entry.value == null ||
                          entry.value.toString().isEmpty) {
                        isValid = false;
                        errorMessage = "${tr("pleaseFillAll")} ${field.label}.";
                        errorNotifiers[field.fieldName]!.value = true;
                        break;
                      }
                    }
                    if (!isValid)
                      break; // Break out of the outer loop if invalid
                  }
                }
              }

              if (provider.list![enterPriseIndex].formPostData?['detail']
                  .containsKey(field.fieldName)) {
                if (field.fieldName == "acronym" || field.fieldName == "pada") {
                  var value = provider.list![enterPriseIndex]
                      .formPostData?['detail'][field.fieldName ?? ""];
                  if (value != "" && value != null) {
                    value = value.trim();
                    _controllers[field.fieldName]?.text = value.toString();
                    if (!RegExp(r'^[a-zA-Z0-9].*[a-zA-Z0-9]$')
                        .hasMatch(value)) {
                      isValid = false;
                      errorMessage = "${tr("pleaseEnterValid")} ${field.label}";
                      errorNotifiers[field.fieldName]!.value = true;
                      break;
                    }
                  }
                }
                if (field.fieldName ==
                    "rccm_trade_and_personal_property_credit_register") {
                  var value = provider.list![enterPriseIndex]
                      .formPostData?['detail'][field.fieldName ?? ""];

                  if (value != "" && value != null) {
                    value = value.trim();
                    _controllers[field.fieldName]?.text = value.toString();
                    // Check if the value only contains alphanumeric characters and hyphens
                    bool isValidFormat =
                        RegExp(r'^[a-zA-Z0-9]+(-[a-zA-Z0-9]+)*$')
                            .hasMatch(value);

                    // Check if the value has trailing hyphens, underscores, or spaces
                    bool valid =
                        RegExp(r'^[a-zA-Z0-9].*[a-zA-Z0-9]$').hasMatch(value);

                    if (!isValidFormat || !valid) {
                      isValid = false;
                      errorMessage = "${tr("pleaseEnterValid")} ${field.label}";
                      errorNotifiers[field.fieldName]!.value = true;
                      break;
                    }
                  }
                }

                var fieldValue = provider.list![enterPriseIndex]
                    .formPostData?['detail'][field.fieldName ?? ""]
                    .toString()
                    .toLowerCase();

                if ((field.fieldName ?? "").toLowerCase().contains("email") &&
                    (fieldValue != "0" && fieldValue != "null")) {
                  if (!isEmailValid(fieldValue ?? "")) {
                    isValid = false;
                    errorMessage = tr("validMail");
                    errorNotifiers[field.fieldName]!.value = true;
                    break;
                  }
                }
                var nccTaxpayerAccountNumber = provider.list![enterPriseIndex]
                    .formPostData?['detail']["ncc_taxpayer_account_number"];
                if (field.fieldName == "ncc_tan" &&
                    (nccTaxpayerAccountNumber == "Existing NCC" ||
                        nccTaxpayerAccountNumber == "NCC existant")) {
                  if (!(fieldValue?.length == 8 &&
                      (RegExp(r'^(?=(.*\d){7})(?=(.*[A-Z]))[A-Za-z0-9]+$')
                              .hasMatch((fieldValue?.toUpperCase() ?? "")) &&
                          fieldValue?.toUpperCase() ==
                              provider
                                  .list![enterPriseIndex]
                                  .formPostData?['detail']
                                      [field.fieldName ?? ""]
                                  .toString()))) {
                    isValid = false;
                    errorMessage = tr("nccValidate");
                    errorNotifiers[field.fieldName]!.value = true;
                    break;
                  }
                }
                if ((field.fieldType ?? "").toLowerCase().contains("phone")) {
                  if (fieldValue != null &&
                      fieldValue.isNotEmpty &&
                      fieldValue.length < 10) {
                    isValid = false;
                    errorMessage = tr("validPhone");
                    errorNotifiers[field.fieldName]!.value = true;
                    break;
                  }
                }
              }
            }

            if (!isValid) {
              // Show error message using a SnackBar or any other way
               toast(context, errorMessage, isError: true);
            } else {
              // If form is valid, proceed with saving
              if (provider.list![enterPriseIndex].formPostData?['detail']
                      ["name"] !=
                  null) {
                context
                    .read<SurveyCubit>()
                    .addInEnterpriseName(enterPriseIndex, true);
              } else {
                context
                    .read<SurveyCubit>()
                    .addInEnterpriseName(enterPriseIndex, false);
              }
              LinkedHashMap<String, dynamic> result = LinkedHashMap();
              result["subtext"] = "Complété";
              back(result);
            }
          },
          child: const Icon(
            Icons.save,
            color: ColorHelper.white,
          ),
        ),
      );
    });
  }

  buildField(Fields field, SurveyState provider,{bool isTab = false}) {
    var fieldType = getFieldType((field.fieldType ?? "").toLowerCase().trim());
    switch (fieldType) {
      case FieldType.textField:
        if (field.hidden == 1) {
          return SizedBox.shrink();
        } else {
          return buildTextField(field, provider, isTab);
        }
      case FieldType.int:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return buildTextField(field, isNumber: true, provider, isTab);
        }
      case FieldType.table:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return buildTableField(field, provider, isTab);
        }
      case FieldType.phone:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return buildTextField(field, provider, isTab, isPhone: true);
        }
      case FieldType.currency:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return buildTextField(field, provider, isTab,
              isCurrency: true, isNumber: true);
        }

      case FieldType.dropdown:
        if ((field.fieldName == "occupation_type" && field.hidden == 1) || field.hidden==1) {
          return  SizedBox.shrink();
        } else {
          return buildRadioBottomSheet(field, provider, isTab);
        }
      case FieldType.link:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return LinkDropdown(
            field: field,
            isTab: isTab,
            provider: provider,
            enterPriseIndex: enterPriseIndex,
            formIndex:formIndex,
            error: errorNotifiers
          );
        }

      case FieldType.check:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return buildCheckbox(field, provider);
        }
      case FieldType.date:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return buildDatePicker(field, provider, isTab);
        }

      case FieldType.location:
        if (field.hidden == 1) {
          return  SizedBox.shrink();
        } else {
          return buildLocationField(field); // Placeholder for location logic
        }
      default:
        return SizedBox.shrink();
    }
  }

  Widget buildTableField(Fields field, SurveyState provider, bool isTab) {
    // Here, you can now build your DataTable or other UI elements
    return Container(
      padding: EdgeInsets.all(Responsive.padding(
          getCtx()!, 2)), // Optional: adds space inside the border
      decoration: BoxDecoration(
        color: ColorHelper.tableColor,
        borderRadius: BorderRadius.circular(
            Responsive.boxH(getCtx()!, 2)), // Optional: rounded corners
      ),
      child: TableFieldWidget(
        isTab: isTab,
        field: field,
        provider: provider,
        enterPriseIndex: enterPriseIndex,
      ),
    );
  }

  Widget buildTextField(Fields field, SurveyState provider, bool isTab,
      {bool isNumber = false, bool isPhone = false, bool isCurrency = false}) {

    if (isPhone) {
      String phoneNumberData = provider.list![enterPriseIndex]
              .formPostData?['detail'][field.fieldName ?? ""] ??
          "";

// Check if the string contains ' - '
      if (phoneNumberData.contains('-')) {
        // Split the country code and phone number
        List<String> parts = phoneNumberData.split('-');
        countrycode = parts[0].trim(); // "+91"
        _controllers[field.fieldName]?.text = parts[1].trim(); // "37262873"
      } else {
        // If no hyphen, treat the entire string as phone number (or handle differently)
        countrycode = "+225"; // Or assign a default value like "+91"
        _controllers[field.fieldName]?.text =
            phoneNumberData.trim(); // Set the whole string as the phone number
      } //
    } else {
      final value = provider.list![enterPriseIndex].formPostData?['detail']
          [field.fieldName ?? ""];

      _controllers[field.fieldName]?.text =
          (value is int && value == 0) || (value is double && value == 0.0)
              ? ""
              : value?.toString() ?? "";
    }

    if (field.fieldName == "cadastral_parcel") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.cadastralParcel ?? "").toString();
    }
    if (field.fieldName == "cadastral_parent") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.name ?? "").toString();
    }

    List<TextInputFormatter> inputFormatters = [];
    if ((field.options ?? []).isNotEmpty) {
      if (!field.fieldName!.toLowerCase().contains("email")) {
        inputFormatters.add(
          FilteringTextInputFormatter.allow(RegExp(
              r'^[a-zA-Z0-9 _-]*')), // Allow alphanumeric, space, dash, and underscore
        );
      }
    }
    if (field.fieldName == "unique_land_identifier_of_ivory_coast") {
      inputFormatters.add(LengthLimitingTextInputFormatter(20));
    }

    // Define input formatters based on the field type or other conditions

    if (isNumber) {
      // For number input, allow only digits
      inputFormatters.add(FilteringTextInputFormatter.digitsOnly);
    }
    if (isCurrency) {
      // For currency input, format the text with commas and a currency symbol
      final currencyFormatter =
          NumberFormat.currency(locale: 'en_US', symbol: '', decimalDigits: 0);
      inputFormatters.add(CurrencyInputFormatter(currencyFormatter));
    }

    if (isPhone) {
      // For phone number input, allow only digits and a "+" for country code
      inputFormatters.add(FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')));
      inputFormatters.add(LengthLimitingTextInputFormatter(10));
      // Optionally, limit the length of the phone number

    }


    if (field.fieldType?.toLowerCase() == "int") {
      inputFormatters.add(FilteringTextInputFormatter.digitsOnly);
    }

    return Row(
      children: [
        Visibility(
          visible: isPhone,
          child: CountryCodePicker(
            initialSelection: "+225",
            boxDecoration: BoxDecoration(
                border: Border.all(color: Theme.of(getCtx()!).primaryColor),
                borderRadius:
                    BorderRadius.circular(Responsive.padding(getCtx()!, 3))),
            textStyle: getTextTheme(getCtx()!)
                .bodyLarge
                ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, isTab ? 2.5 :  3)),
            onChanged: (country) {
              countrycode = country.dialCode;
            },
            onInit: (country) {
              countrycode = country?.dialCode;
            },
            // Initial selection and favorite can be one of code ('IT') OR dial_code('+39')
            // optional. Shows only country name and flag
            showCountryOnly: false,
            // optional. Shows only country name and flag when popup is closed.
            showOnlyCountryWhenClosed: false,
            // optional. aligns the flag and the Text left
            alignLeft: false,
          ),
        ),
        Expanded(
          child: ValueListenableBuilder(
            builder: (context, error, _) {
              return TextFieldWidget(
                isTab: isTab,
                fillColor: ColorHelper.white,
                isValid: !error,
                fill: true,
                readOnly: field.readOnly == 1,
                controller: _controllers[field.fieldName],
                labelText: field.label ?? "",
                inputFormat: inputFormatters,
                inputType: isNumber
                    ? TextInputType.number
                    : (isPhone ? TextInputType.phone : TextInputType.text),
              
                onFieldSubmitted: (value){
                  if(field.fieldName=='turnover'){
              
                    final turnover = int.tryParse(value.replaceAll(',', ''));
              
                    if (turnover != null) {
                      String? regime;
              
                      if (turnover <= 5000000) {
                        regime = "10";
                      } else if (turnover <= 50000000) {
                        regime = "7";
                      } else if (turnover <= 200000000) {
                        regime = "12";
                      } else if (turnover <= 500000000) {
                        regime = "13";
                      } else {
                        regime = "14";
                      }
                      getCtx()?.read<SurveyCubit>().updateSurveyData(
                          enterPriseIndex,
                          "tax_regime",
                          regime,
                          isUpdateUI: true
                      );
                    }
              
                  }
                },
                onChange: (value) {
              
                  if (field.fieldName == "turnover") {
                    final turnover = int.tryParse(value.replaceAll(',', ''));
              
                    if (turnover != null) {
                      String? regime;
              
                      if (turnover <= 5000000) {
                        regime = "10";
                      } else if (turnover <= 50000000) {
                        regime = "7";
                      } else if (turnover <= 200000000) {
                        regime = "12";
                      } else if (turnover <= 500000000) {
                        regime = "13";
                      } else {
                        regime = "14";
                      }
                      // _controllers[field.fieldName]?.text=regime;
              
                    }
                  }
              
              
                  if (isPhone) {
                    if (value.isEmpty) {
                      getCtx()?.read<SurveyCubit>().updateSurveyData(
                          enterPriseIndex, field.fieldName ?? "", "");
                    }
                    if (countrycode != null) {
                      getCtx()?.read<SurveyCubit>().updateSurveyData(
                          enterPriseIndex,
                          field.fieldName ?? "",
                          "$countrycode-$value");
                    } else {
                      toast(getCtx()!, tr("pleaseSelectCountryCode"),
                          isError: true);
                    }
                  } else {
                    getCtx()?.read<SurveyCubit>().updateSurveyData(
                          enterPriseIndex,
                          field.fieldName ?? "",
                          value.trim(),
                        );
                    errorNotifiers[field.fieldName]!.value = false;
                  }
                },
              );
            }, valueListenable: errorNotifiers[field.fieldName]!,
          ),
        ),
      ],
    );
  }

  Widget buildRadioBottomSheet(Fields field, SurveyState provider, isTab) {
    final selectedValue = provider.list![enterPriseIndex].formPostData?['detail'][field.fieldName ?? ""];

    return ValueListenableBuilder(
      valueListenable: errorNotifiers[field.fieldName]!,
      builder: (context, error, _) {
        return InkWell(
          onTap: () {
            showModalBottomSheet(
              backgroundColor: Colors.white,
              isScrollControlled: true,
              context: getCtx()!,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              builder: (context) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Top handle indicator
                      Container(
                        height: 5,
                        width: 50,
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),

                      // Title with close button
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                field.label ?? '',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: isTab ?22 :16,
                                    ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Icon(
                                Icons.close,
                                color: Colors.black,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Bottom divider before options
                      Container(
                        height: 1,
                        width: double.infinity,
                        color: ColorHelper.containerBorder,
                      ),

                      // Radio options
                      ...List.generate(field.options?.length ?? 0, (index) {
                        final option = field.options![index];
                        return Column(
                          children: [
                            RadioListTile<String>(
                              value: option,
                              groupValue: selectedValue,
                              title: Text(option,
                                  style: isTab ?FontHelper.captionStyle(isTab: isTab,color: Colors.black)
                              : FontHelper.captionStyle(isTab: isTab,color: Colors.black)),
                              activeColor: ColorHelper.buttonBrown,
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              onChanged: (value) async {
                                Navigator.pop(context);
                                errorNotifiers[field.fieldName]!.value = false;
                                getCtx()?.read<SurveyCubit>().updateSurveyData(
                                    enterPriseIndex,
                                    field.fieldName ?? "",
                                    value ?? "",
                                    isUpdateUI: true);

                                // Custom logic preserved
                                if (field.fieldName ==
                                    "ncc_taxpayer_account_number") {
                                  var tanValue =
                                      value?.toLowerCase() == "ncc oublié"
                                          ? "11111111A"
                                          : value?.toLowerCase() == "ncc inexistant"
                                              ? "0000000A"
                                              : "";

                                  getCtx()?.read<SurveyCubit>().updateSurveyData(
                                      enterPriseIndex, "ncc_tan", tanValue,
                                      isUpdateUI: true);
                                }

                                // if (field.fieldName == "turnover") {
                                //
                                //  if(value=="De 0 à 5 000 000 (TC)"){
                                //    getCtx()?.read<SurveyCubit>().updateSurveyData(
                                //        enterPriseIndex, "tax_regime","10",
                                //        isUpdateUI: true);
                                //  }
                                //  if(value=="De 5 000 001 à 50 000 000 (TEE)"){
                                //    getCtx()?.read<SurveyCubit>().updateSurveyData(
                                //        enterPriseIndex, "tax_regime","7",
                                //        isUpdateUI: true);
                                //  }
                                //  if(value=="De 50 000 001 à 200 000 000 (RME)"){
                                //    getCtx()?.read<SurveyCubit>().updateSurveyData(
                                //        enterPriseIndex, "tax_regime","12",
                                //        isUpdateUI: true);
                                //  }
                                //  if(value=="De 200 000 001 à 500 000 000 (RSI)"){
                                //    getCtx()?.read<SurveyCubit>().updateSurveyData(
                                //        enterPriseIndex, "tax_regime","13",
                                //        isUpdateUI: true);
                                //  }
                                //  if(value=="À partir de 500 000 001 (RNI)"){
                                //    getCtx()?.read<SurveyCubit>().updateSurveyData(
                                //        enterPriseIndex, "tax_regime","14",
                                //        isUpdateUI: true);
                                //  }
                                //
                                // }

                                if (field.fieldName == "taxpayer_type") {
                                  var taxValue =
                                      value == "Personne physique" ? "10" : null;
                                  getCtx()
                                      ?.read<SurveyCubit>()
                                      .updateFields(value ?? "");

                                  await getCtx()
                                      ?.read<SurveyCubit>()
                                      .updateSurveyData(
                                          enterPriseIndex, "legal_form", taxValue,
                                          isUpdateUI: true);
                                }

                                if (field.fieldName == "legal_person") {
                                  if (value == "Yes" || value == "Oui") {
                                    await getCtx()
                                        ?.read<SurveyCubit>()
                                        .setMandatoryField(
                                            "rccm_trade_and_personal_property_credit_register",
                                            true,index: formIndex);
                                  } else {
                                    await getCtx()
                                        ?.read<SurveyCubit>()
                                        .setMandatoryField(
                                            "rccm_trade_and_personal_property_credit_register",
                                            false,index: formIndex);
                                  }
                                }

                                if (field.fieldName == "are_you_the_owner") {
                                  if (value == 'Yes' || value == 'Oui') {
                                    await getCtx()
                                        ?.read<SurveyCubit>()
                                        .setMandatoryField(
                                            "annual_rental_value", false,index:formIndex);
                                  } else {
                                    await getCtx()
                                        ?.read<SurveyCubit>()
                                        .setMandatoryField(
                                            "annual_rental_value", true,index: formIndex);
                                  }
                                  if(value=="Yes" || value=="Oui"){
                                    getCtx()!.read<SurveyCubit>().disableEnterpriseFields("title_deed",false,formIndex,isUpdateUi: true,isRemoveMandatory: true);
                                    if( provider.list![enterPriseIndex].formPostData?['detail']["title_deed"]=="Autre"){
                                      getCtx()!.read<SurveyCubit>().disableEnterpriseFields("to_specify",false,formIndex,isRemoveMandatory:true,isUpdateUi: true);
                                    }

                                  }
                                  else{
                                    getCtx()!.read<SurveyCubit>().disableEnterpriseFields("title_deed",true,formIndex,isUpdateUi: true);
                                    getCtx()!.read<SurveyCubit>().disableEnterpriseFields("to_specify",true,formIndex,isUpdateUi: true);

                                  }
                                }

                                if(field.fieldName=="title_deed" ){
                                  if( value=="Autre"){
                                    getCtx()!.read<SurveyCubit>().disableEnterpriseFields("to_specify",false,formIndex,isUpdateUi: true,isRemoveMandatory: true);
                                  }
                                  else{
                                    provider.list![enterPriseIndex].formPostData?['detail']['to_specify']="";
                                    getCtx()!.read<SurveyCubit>().disableEnterpriseFields("to_specify",true,formIndex,isUpdateUi: true);

                                  }
                                }


                              },
                            ),
                            // Add divider after each item except the last one
                            if (index < (field.options?.length ?? 0) - 1)
                              Container(
                                height: 1,
                                width: double.infinity,
                                color: ColorHelper.containerBorder,
                                margin: const EdgeInsets.only(left: 70),
                              ),
                          ],
                        );
                      }),

                      // Bottom bar indicator
                      const SizedBox(height: 20),
                      Container(
                        height: 5,
                        width: 120,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          child: Container(
            padding: EdgeInsets.symmetric(
                vertical: Responsive.padding(getCtx()!, isTab ? 2 :3),
                horizontal: Responsive.padding(getCtx()!, 2)),
            decoration: BoxDecoration(
              border: Border.all(color: error ? Colors.red :Colors.black),
              borderRadius: BorderRadius.circular(Responsive.boxH(getCtx()!, 0.5)),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    selectedValue?.toString() ?? field.label ?? '',
                    style: FontHelper.smallStyle(
                      isTab: isTab,
                      color: selectedValue != null ? Colors.black : Colors.grey,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.black),
              ],
            ),
          ),
        );
      }
    );
  }

  getItems(List<String> item) {
    return item
        .map((data) => DropdownMenuItem(value: data, child: Text(data)))
        .toSet()
        .toList();
  }

  Widget buildCheckbox(Fields field, SurveyState provider) {
    return CheckboxListTile(
      title: Text(
        field.label ?? "",
        style: getTextTheme(getCtx()!)
            .bodyLarge
            ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 3)),
      ),
      value: provider.list![enterPriseIndex].formPostData?['detail']
              [field.fieldName ?? ""] ??
          false,
      onChanged: (bool? value) {
        getCtx()?.read<SurveyCubit>().updateSurveyData(
            enterPriseIndex, field.fieldName ?? "", value,
            isUpdateUI: true);
      },
    );
  }

  Widget buildDatePicker(Fields field, SurveyState provider, bool isTab) {
    String? dateString = provider.list![enterPriseIndex].formPostData?['detail']
        [field.fieldName ?? ""];
    // Initialize the date to the current date and time if it's not set
    if (field.fieldName == "date_and_time_of_the_inspection") {
      if (dateString == null || dateString.isEmpty) {
        dateString = DateTime.now().toString();
        getCtx()?.read<SurveyCubit>().updateSurveyData(
            enterPriseIndex, field.fieldName ?? "", dateString,
            isUpdateUI: true);
      }
    }

    return ValueListenableBuilder(
      valueListenable: errorNotifiers[field.fieldName]!,
      builder: (context, error, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: ListTile(
            selected: true,
            selectedTileColor: ColorHelper.white,
            shape: RoundedRectangleBorder(
              side: BorderSide(color: error ? Colors.red : Colors.black),
              borderRadius:
                  BorderRadius.circular(Responsive.padding(getCtx()!, 1.5)),
            ),
            title: Text(
              field.label ?? "",
              style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
                  fontSize: Responsive.fontSize(getCtx()!, isTab? 2.5: 3), color: Colors.grey),
            ),
            subtitle: Text(
              dateString != null && dateString.isNotEmpty
                  ? (field.fieldName == "start_of_activity"
                      ? formatDate(
                          DateTime.parse(dateString)) // Format full date-time
                      : formatDateTime(DateTime.parse(
                          dateString))) // Use DateFormat to parse the date string
                  : tr("selectDate"),
              style: getTextTheme(getCtx()!)
                  .bodyLarge
                  ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, isTab ? 2.7: 3)),
            ),
            trailing: const Icon(
              Icons.calendar_today,
              color: ColorHelper.buttonBrown,
            ),
            onTap: () async {
              if (field.fieldName != "date_and_time_of_the_inspection") {
                DateTime? pickedDate = await showDatePicker(
                  context: getCtx()!,
                  locale: Locale(getCtx()!.locale.languageCode),
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                  builder: (context, child) {
                    return Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: ColorHelper.buttonBrown, // Header background
                          onPrimary: Colors.white, // Header text
                          onSurface: Colors.black, // Body text
                        ),
                        textButtonTheme: TextButtonThemeData(
                          style: TextButton.styleFrom(
                            foregroundColor:
                                ColorHelper.buttonBrown, // Button text color
                          ),
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (pickedDate != null) {
                  errorNotifiers[field.fieldName]!.value = false;
                  if (field.fieldName != "start_of_activity") {
                    TimeOfDay? pickedTime = await showTimePicker(
                      context: getCtx()!,
                      initialTime: TimeOfDay.now(),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: ColorHelper.buttonBrown,
                              onPrimary: Colors.white,
                              onSurface: Colors.black,
                            ),
                            timePickerTheme: TimePickerThemeData(
                              dialBackgroundColor: Colors.white,
                              hourMinuteColor: WidgetStateColor.resolveWith(
                                  (states) => states.contains(WidgetState.selected)
                                      ? ColorHelper.buttonBrown
                                      : Colors.grey.shade200),
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );

                    if (pickedTime != null) {
                      // Combine date and time
                      DateTime finalDateTime = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                      // Format the combined date and time as needed
                      // String formattedDateTime

                      getCtx()?.read<SurveyCubit>().updateSurveyData(
                          enterPriseIndex,
                          field.fieldName ?? "",
                          finalDateTime.toString(),
                          isUpdateUI: true);
                    }
                  } else {
                    getCtx()?.read<SurveyCubit>().updateSurveyData(enterPriseIndex,
                        field.fieldName ?? "", pickedDate.toString(),
                        isUpdateUI: true);
                  }
                }
              }
            },
          ),
        );
      }
    );
  }

  Widget buildLocationField(Fields field) {
    // Logic for location
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        title: Text(field.label ?? ""),
        trailing: const Icon(Icons.location_on),
        onTap: () {
          // Handle location picker logic here
        },
      ),
    );
  }
}
