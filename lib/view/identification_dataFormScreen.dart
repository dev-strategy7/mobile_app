import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:REPAE/model/identification_template_model.dart';
import 'package:REPAE/widgets/camera.dart';
import 'package:camera/camera.dart';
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
import 'package:geocoding/geocoding.dart';

class IdentificationDataformscreen extends StatelessWidget {
  int index = 0;
  int enterPriseIndex = 0;
  Map<String, TextEditingController> _controllers = {};
  String? countrycode;
  int tableCount = 0;
  CadastralData? parcelCadastral;
  int fileCount = 0;

  IdentificationDataformscreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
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

  // To store the form values dynamically

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, provider) {
      var formData = provider.identificationTemplateData?.customIdentityTemplateData?[index];

      var filteredFields = (formData?.fields ?? []).where((data) {
        return !((data.fieldType ?? "").toLowerCase().contains("break"))&&
            !((data.fieldName ?? "").toLowerCase().contains("status"));
      }).toList();
      return Scaffold(
        appBar: AppBar(
          title: Text(
            "${(formData?.fieldName ?? "").contains("general_information") ? tr("idForm1") : (formData?.fieldName ?? "").contains("activity_identification") ? tr("idForm2") : (formData?.fieldName ?? "").contains("schedule_an_appointment") ? tr("idForm3") : ""} ",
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

            var formData = provider.identificationTemplateData?.customIdentityTemplateData![index];
            for (IdentityFields field in formData?.fields ?? []) {
              if (field.required == 1 &&
                  (provider.list![enterPriseIndex].identifyFormPostData?['detail']
                  [field.fieldName ?? ""] ==
                      null ||
                      provider.list?[enterPriseIndex]
                          .identifyFormPostData?['detail']?[field.fieldName ?? ""]
                          .toString()
                          .isEmpty ==
                          true)) {
                isValid = false;
                errorMessage = "${field.label ?? ""} ${tr("isRequired")}!";
                break;
              }
              // if (field.required == 1 &&
              //     (field.fieldName == "enterprise_secondary_activities" ||
              //         field.fieldName == "establishments")) {
              //   var tableData = provider.list![enterPriseIndex]
              //       .identifyFormPostData?['detail'][field.fieldName];
              //   var tableLen = tableData.length;
              //   var rowCount = int.parse(
              //       provider.list![enterPriseIndex].identifyFormPostData?['detail'][
              //       field.fieldName == "enterprise_secondary_activities"
              //           ? "number_of_secondary_activities"
              //           : "number_of_establishments"]);
              //
              //   if (tableLen != rowCount) {
              //     isValid = false;
              //     errorMessage =
              //     "${tr("pleaseAdd")} ${rowCount - tableLen} ${tr("moreRows")} ${field.label}.";
              //     break;
              //   } else {
              //     // Iterate over each row in the table data
              //     for (var row in tableData) {
              //       for (var entry in row.entries) {
              //         if (entry.value == null ||
              //             entry.value.toString().isEmpty) {
              //           isValid = false;
              //           errorMessage = "${tr("pleaseFillAll")} ${field.label}.";
              //           break;
              //         }
              //       }
              //       if (!isValid)
              //         break; // Break out of the outer loop if invalid
              //     }
              //   }
              // }

              if (provider.list![enterPriseIndex].identifyFormPostData?['detail']
                  .containsKey(field.fieldName)) {

                if(field.fieldName=="acronym" || field.fieldName=="pada"){
                  var value=provider.list![enterPriseIndex]
                      .identifyFormPostData?['detail'][field.fieldName ?? ""];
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
                      .identifyFormPostData?['detail'][field.fieldName ?? ""];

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
                    .identifyFormPostData?['detail'][field.fieldName ?? ""]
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
                    .identifyFormPostData?['detail']["ncc_taxpayer_account_number"];
                if (field.fieldName == "ncc_tan" &&
                    (nccTaxpayerAccountNumber == "Existing NCC" ||
                        nccTaxpayerAccountNumber == "NCC existant")) {
                  if (!(fieldValue?.length == 8 &&
                      (RegExp(r'^(?=(.*\d){7})(?=(.*[A-Z]))[A-Za-z0-9]+$')
                          .hasMatch((fieldValue?.toUpperCase() ?? "")) &&
                          fieldValue?.toUpperCase() ==
                              provider
                                  .list![enterPriseIndex]
                                  .identifyFormPostData?['detail']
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

  buildField(IdentityFields field, SurveyState provider) {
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
      // case FieldType.table:
      //   if (field.hidden == 1) {
      //     return const SizedBox.shrink();
      //   } else {
      //     return buildTableField(field, provider);
      //   }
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
          if(field.disable==1 && field.disable !=null){
            return const SizedBox.shrink();
          }
          else{
            return buildDropdown(field, provider);
          }

        }
      // case FieldType.link:
      //   if (field.hidden == 1) {
      //     return const SizedBox.shrink();
      //   } else {
      //     // return LinkDropdown(
      //     //   field: field,
      //     //   provider: provider,
      //     //   enterPriseIndex: enterPriseIndex,
      //     // );
      //   }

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
    //   case FieldType.location:
    //     if (field.hidden == 1) {
    //       return const SizedBox.shrink();
    //     } else {
    //       return buildLocationField(field); // Placeholder for location logic
    //     }
      default:
        return const SizedBox.shrink();
    }
  }

  // Widget buildTableField(Fields field, SurveyState provider) {
  //   // Here, you can now build your DataTable or other UI elements
  //   return TableFieldWidget(
  //     field: field,
  //     provider: provider,
  //     enterPriseIndex: enterPriseIndex,
  //   );
  // }

  Widget buildTextField(IdentityFields field, SurveyState provider,
      {bool isNumber = false, bool isPhone = false, bool isCurrency = false}) {
    if (isPhone) {
      String phoneNumberData = provider.list![enterPriseIndex]
          .identifyFormPostData?['detail'][field.fieldName ?? ""] ??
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
      final value = provider.list![enterPriseIndex].identifyFormPostData?['detail']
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

    if(field.fieldName=="region"){
      _controllers[field.fieldName]?.text=(parcelCadastral?.region??"").toString();

    } if(field.fieldName=="municipality"){
      _controllers[field.fieldName]?.text=(parcelCadastral?.municipality??"").toString();

    } if(field.fieldName=="section"){
      _controllers[field.fieldName]?.text=(parcelCadastral?.section??"").toString();

    } if(field.fieldName=="ilot"){
      _controllers[field.fieldName]?.text=(parcelCadastral?.ilots??"").toString();

    } if(field.fieldName=="lot"){
      _controllers[field.fieldName]?.text=(parcelCadastral?.lots??"").toString();

    }if(field.fieldName=="cadastral_parcel_number"){
      _controllers[field.fieldName]?.text=(parcelCadastral?.cadastralParcelNumber??"");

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
      // inputFormatters.add(LengthLimitingTextInputFormatter(10));
    }
    if (field.fieldType?.toLowerCase() == "int") {
      inputFormatters.add(FilteringTextInputFormatter.digitsOnly);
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
            fill: field.disable==1?false:true,
            enable: field.disable==1?false:true,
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
                  getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                      enterPriseIndex, field.fieldName ?? "", "");
                }
                if (countrycode != null) {
                  getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                      enterPriseIndex,
                      field.fieldName ?? "",
                      "$countrycode-$value");
                } else {
                  toast(getCtx()!, tr("pleaseSelectCountryCode"),
                      isError: true);
                }
              } else {
                getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                  enterPriseIndex,
                  field.fieldName ?? "",
                  value.trim(),
                );
              }
            },
          ),
        ),
        // Add a location button only for specific fields
        if (["company_address"].contains(field.fieldName))
          IconButton(
            icon:Icon(Icons.location_searching_sharp, color: Colors.blue),
            onPressed: () async {

              // Fetch the current location
               await getCtx()?.read<SurveyCubit>().getCurrentLocation();
               SurveyState state=getCtx()!.read<SurveyCubit>().state;
              // Update all related fields
               String? data=formatAddress(state);

              _controllers["company_address"]?.text = data;
              _controllers["latitude"]?.text = (state.currentLocation?.latitude)?.toString() ?? "";
              _controllers["longitude"]?.text = (state.currentLocation?.longitude)?.toString() ?? "";

              // Notify the SurveyCubit to update form data
              getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                isUpdateUI: true,
                enterPriseIndex,
                "company_address",
                _controllers["company_address"]?.text ?? "",
              );
              getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                isUpdateUI: true,
                enterPriseIndex,
                "latitude",
                _controllers["latitude"]?.text ?? "",
              );
              getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                isUpdateUI: true,
                enterPriseIndex,
                "longitude",
                _controllers["longitude"]?.text ?? "",
              );

            },
          ),

      ],
    );
  }

  Widget buildDropdown(IdentityFields field, SurveyState provider) {

    return MyDropdown(

        selectedItem: provider.list![enterPriseIndex].identifyFormPostData?['detail']
        [field.fieldName ?? ""],
        hint: field.label,
        items: getItems(field.options ?? []),
        onChanged: (value) async {
          getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
              enterPriseIndex, field.fieldName ?? "", value ?? "");

          if (field.fieldName == "type_of_land") {
            if(value=='Nu') {
              getCtx()!.read<SurveyCubit>().disableFields("pada_number",true);
              getCtx()!.read<SurveyCubit>().disableFields("door_number",true);
              getCtx()!.read<SurveyCubit>().disableFields("type_of_occupied_premises",true);
              getCtx()!.read<SurveyCubit>().disableFields("building_number",true);
              getCtx()!.read<SurveyCubit>().disableFields("level_ground_floor_1st_floor__10th_floor_etc",true);
            }
            else if(value=='Bâti'){
              getCtx()!.read<SurveyCubit>().disableFields("pada_number",false);
              getCtx()!.read<SurveyCubit>().disableFields("door_number",false);
              getCtx()!.read<SurveyCubit>().disableFields("type_of_occupied_premises",false);
              getCtx()!.read<SurveyCubit>().disableFields("building_number",false);
              getCtx()!.read<SurveyCubit>().disableFields("level_ground_floor_1st_floor__10th_floor_etc",false);
            }
          }
          if (field.fieldName == "type_of_occupied_premises") {
            if(value=='Immeuble') {
              getCtx()!.read<SurveyCubit>().disableFields("building_number",false);
              getCtx()!.read<SurveyCubit>().disableFields("level_ground_floor_1st_floor__10th_floor_etc",false);
            }
            else {
              getCtx()!.read<SurveyCubit>().disableFields("building_number",true);
              getCtx()!.read<SurveyCubit>().disableFields("level_ground_floor_1st_floor__10th_floor_etc",true);
            }
          }

          // if (field.fieldName == "taxpayer_type") {
          //   var taxValue = value == "Personne physique" ? "10" : null;
          //   getCtx()?.read<SurveyCubit>().updateFields(value!);
          //
          //   await getCtx()?.read<SurveyCubit>().updateSurveyData(
          //       enterPriseIndex, "legal_form", taxValue,
          //       isUpdateUI: true);
          // }

          // Check if the field name is "legalperson" and the value is "Yes"
          // if (field.fieldName == "legal_person") {
          //   if (value == "Yes" || value == "Oui") {
          //     await getCtx()?.read<SurveyCubit>().setMandatoryField(
          //         "rccm_trade_and_personal_property_credit_register", true);
          //   } else {
          //     await getCtx()?.read<SurveyCubit>().setMandatoryField(
          //         "rccm_trade_and_personal_property_credit_register", false);
          //   }
          // }
          // if (field.fieldName == "are_you_the_owner") {
          //   if (value == 'Yes' || value == 'Oui') {
          //     await getCtx()
          //         ?.read<SurveyCubit>()
          //         .setMandatoryField("annual_rental_value", false);
          //   } else {
          //     await getCtx()
          //         ?.read<SurveyCubit>()
          //         .setMandatoryField("annual_rental_value", true);
          //   }
          // }
        });
  }


  getItems(List<String> item) {
    return item
        .map((data) => DropdownMenuItem(value: data, child: Text(data)))
        .toSet()
        .toList();
  }


  Widget buildCheckbox(IdentityFields field, SurveyState provider) {
    return CheckboxListTile(
      title: Text(
        field.label ?? "",
        style: getTextTheme(getCtx()!)
            .bodyLarge
            ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 3)),
      ),
      value: provider.list![enterPriseIndex].identifyFormPostData?['detail']
      [field.fieldName ?? ""] ??
          false,
      onChanged: (bool? value) {
        getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
            enterPriseIndex, field.fieldName ?? "", value,
            isUpdateUI: true);
      },
    );
  }

  Widget buildDatePicker(IdentityFields field, SurveyState provider) {
    String? dateString = provider.list![enterPriseIndex].identifyFormPostData?['detail']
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

                getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
                    field.fieldName ?? "", finalDateTime.toString(),
                    isUpdateUI: true);
              }
            } else {
              getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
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
      if (fileSizeInMb <= 20) {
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
  processFiles(result,isCam,provider)async {
    if (result != null) {
      List<PlatformFile>?platformFiles = result;

      bool isNew = true;

      // Retrieve existing files from the provider
      List existingFiles = provider.list![enterPriseIndex].identifyFormPostData?['files'] ?? [];

      for (var platformFile in platformFiles??[]) {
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
              isUpdateUI: true, isFileModified: true, isFile: true,isIdFormFile:true);
        }
      }
    }
  }
  void _useCamera(provider,field) {
    showModalBottomSheet(
      context: getCtx()!,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Responsive.boxW(getCtx()!, 5))),
      ),
      builder: (BuildContext context) {

        return Wrap(
          children: [
            // ListTile(
            //   leading: Icon(Icons.camera),
            //   title: Text(tr("captureMedia")),
            //   onTap: () async {
            //     Navigator.pop(context);
            //     await openScreen(camera);
            //     await processFiles([...?getCtx()!.read<SurveyCubit>().state.userCameraData], true,provider);
            //   },
            //
            // ),
            ListTile(
              leading: Icon(Icons.attach_file),

              onTap: () async {
                Navigator.pop(context);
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
                await processFiles(result?.files, false,provider);

              },
              title: Text(
                tr("isValidSize"),
                style: TextStyle(
                  fontSize: Responsive.fontSize(
                      getCtx()!, 4), // Customize the font size
                  color: Colors.green, // Customize the color
                ),
              ),
            ),


          ],
        );
      },
    );
  }

  Widget buildAttachField(IdentityFields field, SurveyState provider) {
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
              onTap: (){
                _useCamera(provider,field);
              },
            ),



            if (provider.list![enterPriseIndex].identifyFormPostData?['files'] != null &&
                provider.list![enterPriseIndex].identifyFormPostData?['files'].isNotEmpty)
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
                        tr("unsaved"),
                        style: TextStyle(
                          fontSize: Responsive.fontSize(getCtx()!, 5),
                          color: ColorHelper.orangeButton,
                        ),
                      ),
                    ),
                    Column(
                      children: provider.list![enterPriseIndex].identifyFormPostData?['files']?.map<Widget>((file) {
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
                                        .removeIdFiles(enterPriseIndex, file);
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
            if (provider.list![enterPriseIndex].identifyFormPostData?['detail']['files'] != null)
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
                      children: provider.list![enterPriseIndex].identifyFormPostData?['detail']['files']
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
