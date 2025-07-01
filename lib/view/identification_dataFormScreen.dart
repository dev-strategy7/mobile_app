import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'package:REPAE/helper/font_helper.dart';
import 'package:REPAE/model/identification_template_model.dart';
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
import 'package:REPAE/widgets/textfield_widget.dart';

class IdentificationDataformscreen extends StatelessWidget {
  int index = 0;
  int enterPriseIndex = 0;
  Map<String, TextEditingController> _controllers = {};
  String? countrycode;
  int tableCount = 0;
  CadastralData? parcelCadastral;
  int fileCount = 0;

  IdentificationDataformscreen(LinkedHashMap<dynamic, dynamic>? args,
      {super.key}) {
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
      var formData = provider
          .identificationTemplateData?.customIdentityTemplateData?[index];

      var filteredFields = (formData?.fields ?? []).where((data) {
        return !((data.fieldType ?? "").toLowerCase().contains("break")) &&
            !((data.fieldName ?? "").toLowerCase().contains("status")) &&
            !((data.fieldName ?? "")
                .toLowerCase()
                .contains("cadastral_parent")) &&
            !((data.fieldName ?? "")
                .toLowerCase()
                .contains("name_or_trade_name")) &&
            !((data.fieldName ?? "")
                .toLowerCase()
                .contains("name_or_trade_name1"));
      }).toList();
      return Scaffold(
        appBar: AppBar(
          backgroundColor: ColorHelper.biege,
          title: Text(
            "${(formData?.fieldName ?? "").contains("general_information") ? tr("idForm1") : (formData?.fieldName ?? "").contains("activity_identification") ? tr("idForm2") : (formData?.fieldName ?? "").contains("schedule_an_appointment") ? tr("idForm3") : ""} ",
            style: getTextTheme(context).bodyLarge?.copyWith(
                fontSize: Responsive.fontSize(getCtx()!, 4),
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
                  formData?.fieldName == 'general_information'
                      ? buildAddressField(context,
                          address: provider.list![index]
                                      ?.identifyFormPostData?['detail']
                                  ['company_address'] ??
                              "",
                          latitude: provider.list![index]
                                      ?.identifyFormPostData?['detail']
                                  ['latitude'] ??
                              "",
                          longitude: provider.list![index]
                                      ?.identifyFormPostData?['detail']
                                  ['longitude'] ??
                              "", onLocationTap: () async {
                          if (["company_address"]
                              .contains(formData?.fields?[0].fieldName)) {
                            // Fetch the current location
                            await getCtx()
                                ?.read<SurveyCubit>()
                                .getCurrentLocation();
                            SurveyState state =
                                getCtx()!.read<SurveyCubit>().state;
                            // Update all related fields
                            String? data = formatAddress(state);

                            _controllers["company_address"]?.text = data ?? "";
                            _controllers["latitude"]?.text =
                                (state.currentLocation?.latitude)?.toString() ??
                                    "";
                            _controllers["longitude"]?.text =
                                (state.currentLocation?.longitude)
                                        ?.toString() ??
                                    "";

                            // Notify the SurveyCubit to update form data
                            getCtx()
                                ?.read<SurveyCubit>()
                                .updateIdentitySurveyData(
                                  isUpdateUI: true,
                                  enterPriseIndex,
                                  "company_address",
                                  _controllers["company_address"]?.text ?? "",
                                );
                            getCtx()
                                ?.read<SurveyCubit>()
                                .updateIdentitySurveyData(
                                  isUpdateUI: true,
                                  enterPriseIndex,
                                  "latitude",
                                  _controllers["latitude"]?.text ?? "",
                                );
                            getCtx()
                                ?.read<SurveyCubit>()
                                .updateIdentitySurveyData(
                                  isUpdateUI: true,
                                  enterPriseIndex,
                                  "longitude",
                                  _controllers["longitude"]?.text ?? "",
                                );
                          }
                        })
                      : Container(),
                  ListView.builder(
                    shrinkWrap: true, // Important for nesting
                    physics:
                        NeverScrollableScrollPhysics(), // Disable inner scrolling
                    itemCount: filteredFields.length,
                    itemBuilder: (context, index) {
                      var data = filteredFields[index];
                      for (var field in filteredFields) {
                        _controllers[field.fieldName ?? ""] =
                            TextEditingController();
                      }
                      if ((data.dependsOn ?? "").contains("eval")) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: EdgeInsets.only(
                            top: Responsive.padding(context, 1),
                            bottom: Responsive.padding(context, 0)),
                        child: Column(
                          children: [
                            Visibility(
                              visible: data.fieldType?.toLowerCase() !=
                                      "check" &&
                                  data.fieldName?.toLowerCase() !=
                                      "occupation_type" &&
                                  data.fieldName?.toLowerCase() !=
                                      "company_address" &&
                                  data.fieldName?.toLowerCase() != "latitude" &&
                                  data.fieldName?.toLowerCase() !=
                                      "longitude" &&
                                  data.fieldName?.toLowerCase() !=
                                      "photos_and_images" &&
                                  data.fieldName?.toLowerCase() !=
                                      "name_or_trade_name" &&
                                  data.fieldName?.toLowerCase() !=
                                      "name_or_trade_name1",
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Text(
                                      data.label ?? "",
                                      style: getTextTheme(context)
                                          .titleMedium
                                          ?.copyWith(
                                              fontSize: Responsive.fontSize(
                                                  context, 3.5)),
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
                                          fontSize:
                                              Responsive.fontSize(context, 5),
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
                  ),
                ],
              ),
            )),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // Validate required fields
            bool isValid = true;
            String errorMessage = "";

            var formData = provider
                .identificationTemplateData?.customIdentityTemplateData![index];
            for (IdentityFields field in formData?.fields ?? []) {
              if (field.fieldName == 'name_or_trade_name' ||
                  field.fieldName == 'name_or_trade_name1') {
                continue;
              }
              if (field.required == 1 &&
                  (provider.list![enterPriseIndex]
                                  .identifyFormPostData?['detail']
                              [field.fieldName ?? ""] ==
                          null ||
                      provider
                              .list?[enterPriseIndex]
                              .identifyFormPostData?['detail']
                                  ?[field.fieldName ?? ""]
                              .toString()
                              .isEmpty ==
                          true)) {
                isValid = false;
                errorMessage = "${field.label ?? ""} ${tr("isRequired")}!";
                break;
              }

              if (provider
                  .list![enterPriseIndex].identifyFormPostData?['detail']
                  .containsKey(field.fieldName)) {
                if (field.fieldName == "acronym" || field.fieldName == "pada") {
                  var value = provider.list![enterPriseIndex]
                      .identifyFormPostData?['detail'][field.fieldName ?? ""];
                  if (value != "" && value != null) {
                    value = value.trim();
                    _controllers[field.fieldName]?.text = value.toString();
                    if (!RegExp(r'^[a-zA-Z0-9].*[a-zA-Z0-9]$')
                        .hasMatch(value)) {
                      isValid = false;
                      errorMessage = "${tr("pleaseEnterValid")} ${field.label}";
                      break;
                    }
                  }
                }

                var fieldValue = provider.list![enterPriseIndex]
                    .identifyFormPostData?['detail'][field.fieldName ?? ""]
                    .toString()
                    .toLowerCase();

                if ((field.fieldName ?? "").toLowerCase().contains("email") &&
                    (fieldValue != "0" &&
                        fieldValue != "null" &&
                        fieldValue != "")) {
                  if (!isEmailValid(fieldValue ?? "")) {
                    isValid = false;
                    errorMessage = tr("validMail");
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

  //   buildAddressField(BuildContext context, {
  //     required String address,
  //     required String latitude,
  //     required String longitude,
  //     required VoidCallback onLocationTap,
  //   }) {
  //     return Container(
  //       padding: EdgeInsets.all(16),
  //       decoration: BoxDecoration(
  //         color: const Color(0xFFFFF3EE), // light pinkish background
  //         borderRadius: BorderRadius.circular(16),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //
  //           /// 📍 Title Row
  //           Row(
  //             children: [
  //               Icon(Icons.store, color: Colors.black87),
  //               SizedBox(width: 8),
  //               Text(
  //                 "Localisation de l’entreprise",
  //                 style: Theme.of(context).textTheme.bodyMedium?.copyWith(
  //                   fontWeight: FontWeight.bold,
  //                   fontSize: 16,
  //                 ),
  //
  //               ),
  //             ],
  //           ),
  //
  //           SizedBox(height: 16),
  //
  //           /// 🏢 Address Label
  //           Text.rich(
  //             TextSpan(
  //               text: "Adresse de l’entreprise ",
  //               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
  //                 fontWeight: FontWeight.bold,
  //               ),
  //               children: [
  //                 TextSpan(
  //                   text: "*",
  //                   style: TextStyle(color: Colors.red),
  //                 ),
  //               ],
  //             ),
  //           ),
  //
  //           SizedBox(height: 8),
  //
  //           /// 📬 Address Field (Box)
  //           Container(
  //             padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
  //             decoration: BoxDecoration(
  //               border: Border.all(color: Colors.black54),
  //               borderRadius: BorderRadius.circular(8),
  //             ),
  //             child: Row(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Expanded(
  //                   child: Text(
  //                     address,
  //                     style: Theme.of(context).textTheme.bodyLarge?.copyWith(
  //                       fontSize: 15,
  //                       color: Colors.black87,
  //                     ),
  //                   ),
  //                 ),
  //                 GestureDetector(
  //                   onTap: onLocationTap,
  //                   child: Icon(Icons.my_location, color: Colors.black54),
  //                 ),
  //               ],
  //             ),
  //           ),
  //
  //           SizedBox(height: 16),
  //
  //           /// 🌐 Lat/Lng Fields
  //           Row(
  //             children: [
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text("Latitude", style: Theme.of(context).textTheme.bodySmall),
  //                   SizedBox(height: 6),
  //                   Container(
  //                     width: Responsive.boxW(context, 25),
  //                     padding: EdgeInsets.symmetric(
  //                       horizontal: Responsive.padding(context, 2),
  //                       vertical: Responsive.padding(context, 2),
  //                     ),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(color: Colors.black12),
  //                       borderRadius: BorderRadius.circular(8),
  //                       color: Colors.white.withValues(alpha: 0.4),
  //                     ),
  //                     child: Text(
  //                       latitude,
  //                       style: FontHelper.smallStyle(color: ColorHelper.textTitle),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //               SizedBox(width: 16),
  //               Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text("Longitude", style: Theme.of(context).textTheme.bodySmall),
  //                   SizedBox(height: 6),
  //                   Container(
  //                     width: Responsive.boxW(context, 25),
  //
  //                     padding: EdgeInsets.symmetric(
  //                       horizontal: Responsive.padding(context, 2),
  //                       vertical: Responsive.padding(context, 2),
  //                     ),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(color: Colors.black12),
  //                       borderRadius: BorderRadius.circular(8),
  //                       color: Colors.white.withValues(alpha: 0.4),
  //                     ),
  //                     child: Text(
  //                       longitude,
  //                       style: FontHelper.smallStyle(color: ColorHelper.textTitle),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //
  //         ],
  //       ),
  //     );
  //
  // }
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
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          if (field.disable == 1 && field.disable != null) {
            return const SizedBox.shrink();
          } else {
            return buildDropdown(field, provider);
          }
        }

      case FieldType.radio:
        if (field.hidden == 1) {
          return const SizedBox.shrink();
        } else {
          if (field.disable == 1 && field.disable != null) {
            return const SizedBox.shrink();
          } else {
            return buildRadio(field, provider);
          }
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
      // case FieldType.attach:
      //   if (field.hidden == 1) {
      //     return const SizedBox.shrink();
      //   } else {
      //     return buildAttachField(field, provider);
      //   }

      default:
        return const SizedBox.shrink();
    }
  }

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
      final value = provider.list![enterPriseIndex]
          .identifyFormPostData?['detail'][field.fieldName ?? ""];

      _controllers[field.fieldName]?.text =
          (value is int && value == 0) || (value is double && value == 0.0)
              ? ""
              : value?.toString() ?? "";
    }

    if (field.fieldName == "cadastral_parcel") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.cadastralParcel ?? "").toString();
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
    }
    if (field.fieldName == "cadastral_parent") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.name ?? "").toString();
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
    }

    if (field.fieldName == "region") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.region ?? "").toString();
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
    }
    if (field.fieldName == "municipality") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.municipality ?? "").toString();
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
    }
    if (field.fieldName == "section") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.section ?? "").toString();
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
    }
    if (field.fieldName == "ilot") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.ilots ?? "").toString();
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
    }
    if (field.fieldName == "lot") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.lots ?? "").toString();
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
    }
    if (field.fieldName == "cadastral_parcel_number") {
      _controllers[field.fieldName]?.text =
          (parcelCadastral?.cadastralParcelNumber ?? "");
      getCtx()!.read<SurveyCubit>().updateIdentitySurveyData(enterPriseIndex,
          field.fieldName ?? "", _controllers[field.fieldName]?.text);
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

    if (field.fieldName == 'company_address' ||
        field.fieldName == 'latitude' ||
        field.fieldName == 'longitude') {
      return SizedBox.shrink();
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
      addIfNotEmpty(
          provider.getCurrentAddress?.subAdministrativeArea?.toString());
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
            fill: field.disable == 1 ? false : true,
            enable: (field.disable == 1 || field.readOnly == 1) ? false : true,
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
            icon: Icon(Icons.location_searching_sharp, color: Colors.blue),
            onPressed: () async {
              // Fetch the current location
              await getCtx()?.read<SurveyCubit>().getCurrentLocation();
              SurveyState state = getCtx()!.read<SurveyCubit>().state;
              // Update all related fields
              String? data = formatAddress(state);

              _controllers["company_address"]?.text = data;
              _controllers["latitude"]?.text =
                  (state.currentLocation?.latitude)?.toString() ?? "";
              _controllers["longitude"]?.text =
                  (state.currentLocation?.longitude)?.toString() ?? "";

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
    String? selectedItem = provider.list![enterPriseIndex]
        .identifyFormPostData?['detail'][field.fieldName ?? ""];
    var dropdownItems = getItems(field.options ?? []);

    return MyDropdown(
        selectedItem:
            (dropdownItems.contains(selectedItem) ? selectedItem : null),
        hint: field.label,
        items: getItems(field.options ?? []),
        onChanged: (value) async {
          getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
              enterPriseIndex, field.fieldName ?? "", value ?? "");

          if (field.fieldName == "type_of_land") {
            if (value == 'Nu') {
              getCtx()!.read<SurveyCubit>().disableFields("pada_number", true);
              getCtx()!.read<SurveyCubit>().disableFields("door_number", true);
              getCtx()!
                  .read<SurveyCubit>()
                  .disableFields("type_of_occupied_premises", true);
              getCtx()!
                  .read<SurveyCubit>()
                  .disableFields("building_number", true);
              getCtx()!.read<SurveyCubit>().disableFields(
                  "level_ground_floor_1st_floor__10th_floor_etc", true);
            } else if (value == 'Bâti') {
              getCtx()!.read<SurveyCubit>().disableFields("pada_number", false);
              getCtx()!.read<SurveyCubit>().disableFields("door_number", false);
              getCtx()!
                  .read<SurveyCubit>()
                  .disableFields("type_of_occupied_premises", false);
              getCtx()!
                  .read<SurveyCubit>()
                  .disableFields("building_number", false);
              getCtx()!.read<SurveyCubit>().disableFields(
                  "level_ground_floor_1st_floor__10th_floor_etc", false);
            }
          }
          if (field.fieldName == "type_of_occupied_premises") {
            if (value == 'Immeuble') {
              getCtx()!
                  .read<SurveyCubit>()
                  .disableFields("building_number", false);
              getCtx()!.read<SurveyCubit>().disableFields(
                  "level_ground_floor_1st_floor__10th_floor_etc", false);
            } else {
              getCtx()!
                  .read<SurveyCubit>()
                  .disableFields("building_number", true);
              getCtx()!.read<SurveyCubit>().disableFields(
                  "level_ground_floor_1st_floor__10th_floor_etc", true);
            }
          }
        });
  }

  Widget buildRadio(IdentityFields field, SurveyState provider) {
    String? selectedItem = provider.list![enterPriseIndex]
        .identifyFormPostData?['detail'][field.fieldName ?? ""];

    // Normalize selectedItem for safe comparison

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...?field.options?.map((option) {
          return RadioListTile<String>(
            value: option,
            groupValue: selectedItem,
            activeColor: ColorHelper.borderButton,
            onChanged: (value) {
              getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                  enterPriseIndex, field.fieldName ?? "", value ?? "",
                  isUpdateUI: true);

              if (field.fieldName == "type_of_land") {
                if (value == 'Nu') {
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("pada_number", true);
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("door_number", true);
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("type_of_occupied_premises", true);
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("building_number", true);
                  getCtx()!.read<SurveyCubit>().disableFields(
                      "level_ground_floor_1st_floor__10th_floor_etc", true);
                } else if (value == 'Bâti') {
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("pada_number", false);
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("door_number", false);
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("type_of_occupied_premises", false);
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("building_number", false);
                  getCtx()!.read<SurveyCubit>().disableFields(
                      "level_ground_floor_1st_floor__10th_floor_etc", false);
                }
              }
              if (field.fieldName == "type_of_occupied_premises") {
                if (value == 'Immeuble') {
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("building_number", false);
                  getCtx()!.read<SurveyCubit>().disableFields(
                      "level_ground_floor_1st_floor__10th_floor_etc", false);
                } else {
                  getCtx()!
                      .read<SurveyCubit>()
                      .disableFields("building_number", true);
                  getCtx()!.read<SurveyCubit>().disableFields(
                      "level_ground_floor_1st_floor__10th_floor_etc", true);
                }
              }
            },
            title: Text(option),
            contentPadding: EdgeInsets.zero,
          );
        }),
      ],
    );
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
    String? dateString = provider.list![enterPriseIndex]
        .identifyFormPostData?['detail'][field.fieldName ?? ""];
    // Initialize the date to the current date and time if it's not set

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        selected: true,
        selectedTileColor: ColorHelper.white,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Colors.black),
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
              ? formatDateTime(DateTime.parse(
                  dateString)) // Use DateFormat to parse the date string
              : tr("selectDate"),
          style: getTextTheme(getCtx()!)
              .bodyLarge
              ?.copyWith(fontSize: Responsive.fontSize(getCtx()!, 3)),
        ),
        trailing: const Icon(
          Icons.calendar_today,
          color: ColorHelper.buttonBrown,
        ),
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
            context: getCtx()!,
            locale: Locale(getCtx()!.locale.languageCode),
            initialDate: DateTime.now(),
            firstDate: DateTime.now(),
            lastDate: DateTime(2100),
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
            if (field.fieldName == "date_and_time_of_the_appointment") {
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
                DateTime now = DateTime.now();
                DateTime selectedDateTime = DateTime(
                  pickedDate.year,
                  pickedDate.month,
                  pickedDate.day,
                  pickedTime.hour,
                  pickedTime.minute,
                );

                if (selectedDateTime.isAfter(now)) {
                  DateTime finalDateTime = selectedDateTime;

                  print("Selected DateTime: $finalDateTime");

                  getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                      enterPriseIndex,
                      field.fieldName ?? "",
                      finalDateTime.toString(),
                      isUpdateUI: true);
                } else {
                  toast(getCtx()!, tr("pickFutureTime"), isError: false);
                  getCtx()?.read<SurveyCubit>().updateIdentitySurveyData(
                      enterPriseIndex, field.fieldName ?? "", '',
                      isUpdateUI: true);
                }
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
