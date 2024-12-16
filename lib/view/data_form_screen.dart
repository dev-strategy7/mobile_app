import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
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
import 'package:REPAE/model/enterprise_legal_form_model.dart';
import 'package:REPAE/model/template_model.dart';
import 'package:REPAE/service/connectivity_service.dart';
import 'package:REPAE/widgets/dropdown_custom.dart';
import 'package:REPAE/widgets/dropdown_custom_widget.dart';
import 'package:REPAE/widgets/table_widget.dart';
import 'package:REPAE/widgets/textfield_widget.dart';

class DataFormScreen extends StatelessWidget {
  int index = 0;
  int enterPriseIndex = 0;
  Map<String, TextEditingController> _controllers = {};
  String? countrycode;
  int tableCount = 0;
  CadastralData? parcelCadastral;
  int fileCount = 0;

  DataFormScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("index")) {
        index = args["index"];
      }
      if (args.containsKey("enterPriseIndex")) {
        enterPriseIndex = args["enterPriseIndex"];
      }

      if (args.containsKey("parcelCadastral")) {
        parcelCadastral = args["parcelCadastral"];
      }
    }
  }

  // Future<List<Fields>?> getTable(Fields field) async {
  //   TemplateDocs? tableData;
  //   tableData = await getCtx()
  //       ?.read<SurveyCubit>()
  //       .enterPriseSecondaryActivities(getCtx(), field.options![0]);
  //   return tableData?.docs![0].fields;
  // }

  getLegalForm(field) async {
    EnterPriseLegalForm? surveyData;

    if (field == "legal_form") {
      surveyData = await getCtx()?.read<SurveyCubit>().enterPriseLegalForm();
    } else if (field == "tax_regime") {
      surveyData = await getCtx()?.read<SurveyCubit>().enterPriseTax();
    } else if (field == "main_activity") {
      surveyData = await getCtx()?.read<SurveyCubit>().enterPriseMainActivity();
    } else if (field == "activity_type") {
      surveyData = await getCtx()?.read<SurveyCubit>().enterPriseActivity();
    }

    return surveyData;
  }

  // To store the form values dynamically

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, provider) {
      var formData = provider.templateData?.customTemplateData?[index];

      var filteredFields = (formData?.fields ?? []).where((data) {
        return !((data.fieldType ?? "").toLowerCase().contains("break")) &&
            !((data.fieldName ?? "").toLowerCase().contains("latitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("longitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("status"));
      }).toList();
      return Scaffold(
        appBar: AppBar(
          title: Text(
            "${(formData?.fieldName ?? "").contains("tax") ? tr("form1") : (formData?.fieldName ?? "").contains("head") ? tr("form2") : (formData?.fieldName ?? "").contains("activity") ? tr("form3") : tr("form4")} ",
            style: getTextTheme(context).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
                color: ColorHelper.textTitle),
          ),
        ),
        backgroundColor: ColorHelper.limeGreen,
        body: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.padding(context, 2),
                vertical: Responsive.padding(context, 4)),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filteredFields.length,
              itemBuilder: (context, index) {
                var data = filteredFields[index];
                for (var field in filteredFields) {
                  _controllers[field.fieldName ?? ""] = TextEditingController();
                }
                if ((data.dependsOn ?? "").contains("eval")) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: EdgeInsets.symmetric(
                      vertical: Responsive.padding(context, 2)),
                  child: Column(
                    children: [
                      Visibility(
                        visible: data.fieldType?.toLowerCase() != "check" &&
                            data.fieldName?.toLowerCase() != "occupation_type",
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Text(
                                data.label ?? "",
                                style: getTextTheme(context)
                                    .titleMedium
                                    ?.copyWith(
                                        fontSize:
                                            Responsive.fontSize(context, 3)),
                              ),
                            ),
                            Visibility(
                              visible: data.required == 1,
                              child: Padding(
                                padding: EdgeInsets.only(
                                    left: Responsive.padding(context, 1)),
                                child: Text(
                                  '*',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: Responsive.fontSize(context, 3),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: Responsive.boxH(context, 1),
                      ),
                      buildField(data, provider),
                    ],
                  ),
                );
              },
            )),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // Validate required fields
            bool isValid = true;
            String errorMessage = "";

            var formData = provider.templateData?.customTemplateData![index];
            for (Fields field in formData?.fields ?? []) {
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
                  break;
                } else {
                  // Iterate over each row in the table data
                  for (var row in tableData) {
                    for (var entry in row.entries) {
                      if (entry.value == null ||
                          entry.value.toString().isEmpty) {
                        isValid = false;
                        errorMessage = "${tr("pleaseFillAll")} ${field.label}.";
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

                if(field.fieldName=="acronym" || field.fieldName=="pada"){
                  var value=provider.list![enterPriseIndex]
                      .formPostData?['detail'][field.fieldName ?? ""];
                  if(value!="" && value !=null){
                    value = value.trim();
                    _controllers[field.fieldName]?.text = value.toString();
                    if (!RegExp(r'^[a-zA-Z0-9].*[a-zA-Z0-9]$').hasMatch(value)) {
                      isValid = false;
                      errorMessage = "${tr("pleaseEnterValid")} ${field.label}";
                      break;
                    }
                  }

                }
                if (field.fieldName == "rccm_trade_and_personal_property_credit_register") {
                  var value = provider.list![enterPriseIndex]
                      .formPostData?['detail'][field.fieldName ?? ""];

                  if (value!="" && value!=null) {
                    value = value.trim();
                    _controllers[field.fieldName]?.text = value.toString();
                    // Check if the value only contains alphanumeric characters and hyphens
                    bool isValidFormat = RegExp(r'^[a-zA-Z0-9]+(-[a-zA-Z0-9]+)*$').hasMatch(value);

                    // Check if the value has trailing hyphens, underscores, or spaces
                    bool valid = RegExp(r'^[a-zA-Z0-9].*[a-zA-Z0-9]$').hasMatch(value);

                    if (!isValidFormat || !valid) {
                      isValid = false;
                      errorMessage="${tr("pleaseEnterValid")} ${field.label}";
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
                    break;
                  }
                }
                if ((field.fieldType ?? "").toLowerCase().contains("phone")) {
                  if (fieldValue != null &&
                      fieldValue.isNotEmpty &&
                      fieldValue.length < 10) {
                    isValid = false;
                    errorMessage = tr("validPhone");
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
              back();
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

  buildField(Fields field, SurveyState provider) {
    var fieldType = getFieldType((field.fieldType ?? "").toLowerCase().trim());
    switch (fieldType) {
      case FieldType.textField:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildTextField(field, provider);
        }
      case FieldType.int:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildTextField(field, isNumber: true, provider);
        }
      case FieldType.table:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildTableField(field, provider);
        }
      case FieldType.phone:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildTextField(field, provider, isPhone: true);
        }
      case FieldType.currency:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildTextField(field, provider,
              isCurrency: true, isNumber: true);
        }

      case FieldType.dropdown:
        if (field.fieldName == "occupation_type" && field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildDropdown(field, provider);
        }
      case FieldType.link:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return LinkDropdown(
            field: field,
            provider: provider,
            enterPriseIndex: enterPriseIndex,
          );
        }

      case FieldType.check:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildCheckbox(field, provider);
        }
      case FieldType.date:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildDatePicker(field, provider);
        }
      case FieldType.attach:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildAttachField(field, provider);
        }
      // Placeholder for attachment logic
      case FieldType.location:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          return buildLocationField(field); // Placeholder for location logic
        }
      default:
        return const SizedBox.shrink();
    }
  }

  Widget buildTableField(Fields field, SurveyState provider) {
    // Here, you can now build your DataTable or other UI elements
    return TableFieldWidget(
      field: field,
      provider: provider,
      enterPriseIndex: enterPriseIndex,
    );
  }

  Widget buildTextField(Fields field, SurveyState provider,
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
    // if(field.fieldName=="acronym" || field.fieldName=="pada" || field.fieldName=="rccm_trade_and_personal_property_credit_register") {
    //   var value=provider.list![enterPriseIndex].formPostData?['detail']
    //   [field.fieldName ?? ""];
    //   if (value != null && value is String) {
    //     // Remove starting and ending spaces and special characters
    //     var trimmedValue = value.trim();
    //     _controllers[field.fieldName]?.text = trimmedValue.toString();
    //   }
    // }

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
      // inputFormatters.add(LengthLimitingTextInputFormatter(10));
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
                ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 3)),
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
          child: TextFieldWidget(
            fillColor: ColorHelper.white,
            fill: true,
            readOnly: field.readOnly == 1,
            controller: _controllers[field.fieldName],
            labelText: field.label ?? "",
            inputFormat: inputFormatters,
            inputType: isNumber
                ? TextInputType.number
                : (isPhone ? TextInputType.phone : TextInputType.text),
            onChange: (value) {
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
              }
            },
          ),
        ),
      ],
    );
  }

  Widget buildDropdown(Fields field, SurveyState provider) {
    return MyDropdown(
        selectedItem: provider.list![enterPriseIndex].formPostData?['detail']
            [field.fieldName ?? ""],
        hint: field.label,
        items: getItems(field.options ?? []),
        onChanged: (value) async {
          getCtx()?.read<SurveyCubit>().updateSurveyData(
              enterPriseIndex, field.fieldName ?? "", value ?? "");

          if (field.fieldName == "ncc_taxpayer_account_number") {
            var tanValue = value?.toLowerCase() == "ncc oublié"
                ? "11111111A"
                : value?.toLowerCase() == "ncc inexistant"
                    ? "0000000A"
                    : "";

            getCtx()?.read<SurveyCubit>().updateSurveyData(
                enterPriseIndex, "ncc_tan", tanValue,
                isUpdateUI: true);
          }

          if (field.fieldName == "taxpayer_type") {
            var taxValue = value == "Personne physique" ? "10" : null;
            getCtx()?.read<SurveyCubit>().updateFields(value!);

            await getCtx()?.read<SurveyCubit>().updateSurveyData(
                enterPriseIndex, "legal_form", taxValue,
                isUpdateUI: true);
          }

          // Check if the field name is "legalperson" and the value is "Yes"
          if (field.fieldName == "legal_person") {
            if (value == "Yes" || value == "Oui") {
              await getCtx()?.read<SurveyCubit>().setMandatoryField(
                  "rccm_trade_and_personal_property_credit_register", true);
            } else {
              await getCtx()?.read<SurveyCubit>().setMandatoryField(
                  "rccm_trade_and_personal_property_credit_register", false);
            }
          }
          if (field.fieldName == "are_you_the_owner") {
            if (value == 'Yes' || value == 'Oui') {
              await getCtx()
                  ?.read<SurveyCubit>()
                  .setMandatoryField("annual_rental_value", false);
            } else {
              await getCtx()
                  ?.read<SurveyCubit>()
                  .setMandatoryField("annual_rental_value", true);
            }
          }
        });
  }

  Widget buildLinkDropdown(Fields field, SurveyState provider) {
    // Fetch the SurveyCubit provider and the enterprise legal form data
    return FutureBuilder(
        future: getLegalForm(field.fieldName),
        builder: (BuildContext context, AsyncSnapshot snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show loading indicator while waiting for data
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            // Handle error case
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.data!.isEmpty) {
            // Handle case where no data is returned
            return Center(child: Text(tr("noLegalFormsAvailable")));
          } else {
            // Successfully fetched data

            return MyDropdown(
                selectedItem: provider.list![enterPriseIndex]
                    .formPostData?['detail'][field.fieldName ?? ""],
                hint: field.label,
                items: getFormItems(snapshot.data?.data ?? []),
                onChanged: (value) async {
                  getCtx()?.read<SurveyCubit>().updateSurveyData(
                      enterPriseIndex, field.fieldName ?? "", value ?? "");

                  if (field.fieldName == "ncc_taxpayer_account_number") {
                    var tanValue = value == "NCC Forgotten"
                        ? "11111111A"
                        : value == "Non Existent NCC"
                            ? "0000000A"
                            : "";
                    getCtx()?.read<SurveyCubit>().updateSurveyData(
                        enterPriseIndex, "ncc_tan", tanValue,
                        isUpdateUI: true);
                  }
                  // Check if the field name is "legalperson" and the value is "Yes"
                  if (field.fieldName == "legal_person") {
                    if (value == "Yes" || value == "Oui") {
                      await getCtx()?.read<SurveyCubit>().setMandatoryField(
                          "rccm_trade_and_personal_property_credit_register",
                          true);
                    } else {
                      await getCtx()?.read<SurveyCubit>().setMandatoryField(
                          "rccm_trade_and_personal_property_credit_register",
                          false);
                    }
                  }
                });
          }
        });
  }

  getItems(List<String> item) {
    return item
        .map((data) => DropdownMenuItem(value: data, child: Text(data)))
        .toSet()
        .toList();
  }

  getFormItems(List<EnterPriseLegalFormData> item) {
    return item
        .map((data) =>
            DropdownMenuItem(value: data.name, child: Text(data.libel ?? "")))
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

  Widget buildDatePicker(Fields field, SurveyState provider) {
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        selected: true,
        selectedTileColor: ColorHelper.white,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: ColorHelper.cyan),
          borderRadius:
              BorderRadius.circular(Responsive.padding(getCtx()!, 1.5)),
        ),
        title: Text(
          field.label ?? "",
          style: getTextTheme(getCtx()!).bodyLarge?.copyWith(
              fontSize: Responsive.fontSize(getCtx()!, 3), color: Colors.grey),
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
              ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 3)),
        ),
        trailing: const Icon(Icons.calendar_today),
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
            context: getCtx()!,
            locale: Locale(getCtx()!.locale.languageCode),
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime(2100),
          );
          if (pickedDate != null) {
            if (field.fieldName != "start_of_activity") {
              TimeOfDay? pickedTime = await showTimePicker(
                context: getCtx()!,
                initialTime: TimeOfDay.now(),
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

                getCtx()?.read<SurveyCubit>().updateSurveyData(enterPriseIndex,
                    field.fieldName ?? "", finalDateTime.toString(),
                    isUpdateUI: true);
              }
            } else {
              getCtx()?.read<SurveyCubit>().updateSurveyData(
                  enterPriseIndex, field.fieldName ?? "", pickedDate.toString(),
                  isUpdateUI: true);
            }
          }
        },
      ),
    );
  }

  getFileSizeInMb(String filePath) async {
    try {
      final file = File(filePath);
      final fileSizeInBytes = await file.length();
      final fileSizeInMb = fileSizeInBytes / (1024 * 1024);
      debugPrint("File size: ${fileSizeInMb.toStringAsFixed(2)} MB");
      if (fileSizeInMb <= 10) {
        return true;
      } else {
        toast(getCtx()!, tr("isValidSize"));

        return false;
      }
    } catch (e) {
      debugPrint("Error: $e");
      return false;
    }
  }

  Widget buildAttachField(Fields field, SurveyState provider) {
    // Logic for attachment
    return Padding(
        padding:
            EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 1)),
        child: Column(
          children: [
            ListTile(
              selected: true,
              selectedTileColor: ColorHelper.white,
              contentPadding: EdgeInsets.symmetric(
                  horizontal: Responsive.padding(getCtx()!, 2),
                  vertical: Responsive.padding(
                      getCtx()!, DeviceType.isMobile(getCtx()!) ? 0 : 2)),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: ColorHelper.cyan),
                borderRadius:
                    BorderRadius.circular(Responsive.padding(getCtx()!, 2)),
              ),
              title: Text(

                field.label ?? "",
                style: getTextTheme(getCtx()!)
                    .bodyLarge
                    ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 3)),
              ),
              trailing: GestureDetector(

                  child:
                      const Icon(Icons.attach_file)
                  ),
              onTap: () async {

                FilePickerResult? result = await FilePicker.platform.pickFiles(
                  allowMultiple: true,
                  compressionQuality: 20,
                  type: FileType.custom,
                  allowedExtensions: [
                    'jpg',
                    'png',
                    'jpeg',
                    'mp4',
                    'pdf',
                    'doc',
                    'docx'
                  ],
                );

                if (result != null) {
                  List<PlatformFile>? platformFiles = result.files;
                  bool isNew = true;

                  // Retrieve existing files from the provider
                  List existingFiles = provider.list![enterPriseIndex].formPostData?['files'] ?? [];

                  for (var platformFile in platformFiles) {
                    // Check if the file already exists in the list
                    isNew = !existingFiles.any((e) =>
                    e['file_name'] ==
                        getCtx()!
                            .read<SurveyCubit>()
                            .getFileName(platformFile.path!));
                      var isValid=await getFileSizeInMb(platformFile.path!);

                    // Validate conditions for new files
                    if (fileCount >= 5) {
                      toast(getCtx()!, tr("max5"), isError: true);
                      break; // Stop adding files once the limit is reached
                    }

                    if (platformFile.path != null && isNew && isValid) {
                      // Increment file count
                      fileCount++;

                      // Convert the file to Base64
                      File fileTo64 = File(platformFile.path!);
                      String base64FileData = base64Encode(fileTo64.readAsBytesSync());
                      var fileName = getCtx()!
                          .read<SurveyCubit>()
                          .getFileName(platformFile.path ?? "");

                      // Create a file entry
                      var file = {
                        "file_name": fileName,
                        "file_data": base64FileData,
                      };

                      // Update the file list
                      getCtx()!.read<SurveyCubit>().updateFiles(
                          enterPriseIndex, file,
                          isUpdateUI: true, isFileModified: true, isFile: true);
                    }
                  }
                }
              },
              subtitle: Text(
                tr("isValidSize"),
                style: TextStyle(
                  fontSize: Responsive.fontSize(
                      getCtx()!, 3), // Customize the font size
                  color: Colors.green, // Customize the color
                ),
              ),
            ),
            if (provider.list![enterPriseIndex].formPostData?['files'] != null &&
                provider.list![enterPriseIndex].formPostData?['files'].isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: Responsive.padding(getCtx()!, 5),
                ), // Add space between sections
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, // Center the column contents vertically
                  crossAxisAlignment: CrossAxisAlignment.center, // Align content to the start of the column
                  children: [
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 5)),
                      child: Text(
                        "Unsaved Files",
                        style: TextStyle(
                          fontSize: Responsive.fontSize(getCtx()!, 5),
                          color: ColorHelper.orangeButton,
                        ),
                      ),
                    ),
                    Column(
                      children: provider.list![enterPriseIndex].formPostData?['files']?.map<Widget>((file) {
                        String? base64String = file['file_data']; // Get the base64 string
                        Uint8List? bytes = base64String != null
                            ? base64Decode(base64String) // Decode base64 to bytes
                            : null;

                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 3)),
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              // Image with file name
                              Column(
                                children: [
                                  bytes != null
                                      ? Card(
                                    elevation: 5.0, // Add shadow
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.padding(getCtx()!, 1),
                                      ), // Rounded corners
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        Responsive.padding(getCtx()!, 1),
                                      ), // Apply rounded corners to the image
                                      child: Image.memory(
                                        bytes,
                                        width: Responsive.screenW(getCtx()!, 20),
                                        // height: Responsive.screenH(getCtx()!, 30),
                                        // fit: BoxFit.cover, // Ensures the image fits within the box
                                        errorBuilder: (context, error, stackTrace) {
                                          // Fallback to icon if decoding fails
                                          return const Icon(
                                            Icons.file_present_sharp,
                                            size: 50,
                                          );
                                        },
                                      ),
                                    ),
                                  )
                                      : const Icon(
                                    Icons.file_present_sharp,
                                    size: 50,
                                  ),
                                  const SizedBox(height: 5), // Space between image and file name
                                  Padding(
                                    padding: EdgeInsets.symmetric(horizontal: Responsive.padding(getCtx()!, 10)),
                                    child: Text(
                                      file['file_name'] ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: Responsive.fontSize(getCtx()!, 4),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Delete button overlay
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    // Remove item from the list using its index
                                    getCtx()!
                                        .read<SurveyCubit>()
                                        .removeFiles(enterPriseIndex, file);
                                    fileCount>0?fileCount--:fileCount;
                                  },
                                  child: const Icon(
                                    Icons.delete,
                                    size: 24,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList() ??
                          [],
                    ),
                  ],
                ),
              ),
            const SizedBox.shrink(),


            // Wrap for network images (second section)
            if (provider.list![enterPriseIndex].formPostData?['detail']['files'] != null)
              Padding(
                padding: EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 5)), // Add space between sections
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, // Center the column contents vertically
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 5)),
                      child: Text(
                        "Your Files",
                        style: TextStyle(
                          fontSize: Responsive.fontSize(getCtx()!, 5),
                          color: Colors.green,
                        ),
                      ),
                    ),
                    Column(
                      children: provider.list![enterPriseIndex].formPostData?['detail']['files']
                          ?.map<Widget>((file) {
                        return Padding(
                          padding: EdgeInsets.only(bottom: Responsive.padding(getCtx()!, 3)), // Space between images
                          child: Column(
                            children: [
                              file['netImg'] != null
                                  ? Card(
                                elevation: 5.0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                  child: Image.memory(
                                    file['netImg'], // Display the image from memory if available
                                    width: Responsive.screenW(getCtx()!, 20),
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.file_present_sharp,
                                        size: 50,
                                      );
                                    },
                                  ),
                                ),
                              )
                                  : Card(
                                elevation: 5.0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 1)),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    Responsive.padding(getCtx()!, 1),
                                  ), //
                                  child: Image.network(
                                    'https://portail.groupstrategy7.com${file['file_url']}', // Use correct file URL
                                    width: Responsive.screenW(getCtx()!, 20),

                                    errorBuilder: (context, error, stackTrace) {
                                      // Fallback to icon if decoding fails
                                      return const Icon(
                                        Icons.file_present_sharp,
                                        size: 50,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 5), // Small space between image and text
                              Padding(
                                padding:  EdgeInsets.symmetric(horizontal: Responsive.padding(getCtx()!, 10)),
                                child: Text(
                                  file['file_name'] ?? 'Unnamed File',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList() ??
                          [],
                    ),
                  ],
                ),
              ),
            const SizedBox.shrink(),

          ],
        ));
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
