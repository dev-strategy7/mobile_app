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

  // To store the form values dynamically

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurveyCubit, SurveyState>(builder: (context, provider) {
      var formData = provider.templateData?.customTemplateData?[index];

      var filteredFields = (formData?.fields ?? []).where((data) {
        return !((data.fieldType ?? "").toLowerCase().contains("break")) &&
            !((data.fieldName ?? "").toLowerCase().contains("latitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("longitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("status")) &&
            !((data.fieldName ?? "").toLowerCase().contains("name_or_business_name"))
        ;
      }).toList();
      return Scaffold(
        appBar: AppBar(
          backgroundColor: ColorHelper.biege,
          title: Text(
            "${(formData?.fieldName ?? "").contains("tax") ? tr("form1") : (formData?.fieldName ?? "").contains("head") ? tr("form2") : (formData?.fieldName ?? "").contains("activity") ? tr("form3") : tr("form4")} ",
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
                  formData?.fieldName=='tax_payer'?
                  buildAddressField(
                      context,address:  provider.list![index]?.formPostData?['detail']['company_address']??"",
                      latitude:  provider.list![index]?.formPostData?['detail']['latitude']??"",
                      longitude:  provider.list![index]?.formPostData?['detail']['longitude']??"",
                      onLocationTap: ()async {
                          // Fetch the current location
                          await getCtx()?.read<SurveyCubit>().getCurrentLocation();
                          SurveyState state=getCtx()!.read<SurveyCubit>().state;
                          // Update all related fields
                          String? data=formatAddress(state);

                          // state.list![index].formPostData?['detail']?['company_address'] = ;
                          // state.list![index].formPostData?['detail']?["latitude"] = (state.currentLocation?.latitude)?.toString() ?? "";
                          // state.list![index].formPostData?['detail']?['longitude'] = (state.currentLocation?.longitude)?.toString() ?? "";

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
                            (state.currentLocation?.latitude)?.toString() ?? "",
                          );
                          getCtx()?.read<SurveyCubit>().updateSurveyData(
                            isUpdateUI: true,
                            enterPriseIndex,
                            "longitude",
                            (state.currentLocation?.longitude)?.toString() ?? "",
                          );

                        }
                       ) :Container() ,
                  ListView.builder(
                    physics: NeverScrollableScrollPhysics(), // Disable inner scrolling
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
                                  data.fieldName?.toLowerCase() != "occupation_type" && data.fieldName?.toLowerCase() != "photos_and_documents" && data.fieldName?.toLowerCase() != "name_or_business_name",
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
                                          color: Colors.brown,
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
                  ),
                ],
              ),
            )),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            bool isValid = true;
            String errorMessage = "";

            var formData = provider.templateData?.customTemplateData![index];
            for (Fields field in formData?.fields ?? []) {
              if(field.fieldName=='name_or_business_name')break;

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
              if (provider.list![enterPriseIndex].formPostData?['detail']["name"] != null) {
                context.read<SurveyCubit>().addInEnterpriseName(enterPriseIndex, true);
              }
              else{
                context.read<SurveyCubit>().addInEnterpriseName(enterPriseIndex, false);

              }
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
          return buildRadioBottomSheet(field, provider);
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
      // case FieldType.attach:
      //   if (field.hidden == 1) {
      //     return const SizedBox.shrink();
      //   } else {
      //     return buildAttachField(field, provider);
      //   }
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
    return Container(
      padding: EdgeInsets.all(Responsive.padding(getCtx()!, 2)), // Optional: adds space inside the border
      decoration: BoxDecoration(
        color: ColorHelper.tableColor,
        borderRadius: BorderRadius.circular(Responsive.boxH(getCtx()!, 2)), // Optional: rounded corners
      ),
      child: TableFieldWidget(
        field: field,
        provider: provider,
        enterPriseIndex: enterPriseIndex,
      ),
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

  // buildAddressField(BuildContext context, {
  //   required String address,
  //   required String latitude,
  //   required String longitude,
  //   required VoidCallback onLocationTap,
  // }) {
  //   return Container(
  //     padding: EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: const Color(0xFFFFF3EE), // light pinkish background
  //       borderRadius: BorderRadius.circular(16),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //
  //         /// 📍 Title Row
  //         Row(
  //           children: [
  //             Icon(Icons.store, color: Colors.black87),
  //             SizedBox(width: 8),
  //             Text(
  //               "Localisation de l’entreprise",
  //               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
  //                 fontWeight: FontWeight.bold,
  //                 fontSize: 16,
  //               ),
  //             ),
  //           ],
  //         ),
  //
  //         SizedBox(height: 16),
  //
  //         /// 🏢 Address Label
  //         Text.rich(
  //           TextSpan(
  //             text: "Adresse de l’entreprise ",
  //             style: Theme.of(context).textTheme.bodyMedium?.copyWith(
  //               fontWeight: FontWeight.bold,
  //             ),
  //             children: [
  //               TextSpan(
  //                 text: "*",
  //                 style: TextStyle(color: Colors.red),
  //               ),
  //             ],
  //           ),
  //         ),
  //
  //         SizedBox(height: 8),
  //
  //         /// 📬 Address Field (Box)
  //         Container(
  //           padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
  //           decoration: BoxDecoration(
  //             border: Border.all(color: Colors.black54),
  //             borderRadius: BorderRadius.circular(8),
  //           ),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Expanded(
  //                 child: Text(
  //                   address,
  //                   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
  //                     fontSize: 15,
  //                     color: Colors.black87,
  //                   ),
  //                 ),
  //               ),
  //               GestureDetector(
  //                 onTap: onLocationTap,
  //                 child: Icon(Icons.my_location, color: Colors.black54),
  //               ),
  //             ],
  //           ),
  //         ),
  //
  //         SizedBox(height: 16),
  //
  //         /// 🌐 Lat/Lng Fields
  //         Row(
  //           children: [
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text("Latitude", style: Theme.of(context).textTheme.bodySmall),
  //                   SizedBox(height: 6),
  //                   Container(
  //                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(color: Colors.black12),
  //                       borderRadius: BorderRadius.circular(8),
  //                       color: Colors.white.withOpacity(0.4),
  //                     ),
  //                     child: Text(
  //                       latitude,
  //                       style: Theme.of(context).textTheme.bodyMedium,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //             SizedBox(width: 16),
  //             Expanded(
  //               child: Column(
  //                 crossAxisAlignment: CrossAxisAlignment.start,
  //                 children: [
  //                   Text("Longitude", style: Theme.of(context).textTheme.bodySmall),
  //                   SizedBox(height: 6),
  //                   Container(
  //                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(color: Colors.black12),
  //                       borderRadius: BorderRadius.circular(8),
  //                       color: Colors.white.withOpacity(0.4),
  //                     ),
  //                     child: Text(
  //                       longitude,
  //                       style: Theme.of(context).textTheme.bodyMedium,
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),
  //       ],
  //     ),
  //   );
  //
  // }

  // Widget buildDropdown(Fields field, SurveyState provider) {
  //   return MyDropdown(
  //       selectedItem: provider.list![enterPriseIndex].formPostData?['detail']
  //           [field.fieldName ?? ""],
  //       hint: field.label,
  //       items: getItems(field.options ?? []),
  //       onChanged: (value) async {
  //         getCtx()?.read<SurveyCubit>().updateSurveyData(
  //             enterPriseIndex, field.fieldName ?? "", value ?? "");
  //
  //         if (field.fieldName == "ncc_taxpayer_account_number") {
  //           var tanValue = value?.toLowerCase() == "ncc oublié"
  //               ? "11111111A"
  //               : value?.toLowerCase() == "ncc inexistant"
  //                   ? "0000000A"
  //                   : "";
  //
  //           getCtx()?.read<SurveyCubit>().updateSurveyData(
  //               enterPriseIndex, "ncc_tan", tanValue,
  //               isUpdateUI: true);
  //         }
  //
  //         if (field.fieldName == "taxpayer_type") {
  //           var taxValue = value == "Personne physique" ? "10" : null;
  //           getCtx()?.read<SurveyCubit>().updateFields(value!);
  //
  //           await getCtx()?.read<SurveyCubit>().updateSurveyData(
  //               enterPriseIndex, "legal_form", taxValue,
  //               isUpdateUI: true);
  //         }
  //
  //         // Check if the field name is "legalperson" and the value is "Yes"
  //         if (field.fieldName == "legal_person") {
  //           if (value == "Yes" || value == "Oui") {
  //             await getCtx()?.read<SurveyCubit>().setMandatoryField(
  //                 "rccm_trade_and_personal_property_credit_register", true);
  //           } else {
  //             await getCtx()?.read<SurveyCubit>().setMandatoryField(
  //                 "rccm_trade_and_personal_property_credit_register", false);
  //           }
  //         }
  //         if (field.fieldName == "are_you_the_owner") {
  //           if (value == 'Yes' || value == 'Oui') {
  //             await getCtx()
  //                 ?.read<SurveyCubit>()
  //                 .setMandatoryField("annual_rental_value", false);
  //           } else {
  //             await getCtx()
  //                 ?.read<SurveyCubit>()
  //                 .setMandatoryField("annual_rental_value", true);
  //           }
  //         }
  //       });
  // }
  // Widget buildRadioBottomSheet(Fields field, SurveyState provider) {
  //   final selectedValue = provider.list![enterPriseIndex].formPostData?['detail']
  //   [field.fieldName ?? ""];
  //
  //   return InkWell(
  //     onTap: () {
  //       showModalBottomSheet(
  //         backgroundColor: Colors.white,
  //         isScrollControlled: true, // Makes the bottom sheet full height
  //         context: getCtx()!,
  //         shape: const RoundedRectangleBorder(
  //           borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //         ),
  //         builder: (context) {
  //           return Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               Container(
  //                 padding:  EdgeInsets.all(Responsive.padding(context, 4)),
  //                 width: double.infinity,
  //                 child: Text(
  //                   field.label ?? '',
  //                   style: Theme.of(context).textTheme.titleMedium,
  //                   overflow: TextOverflow.ellipsis,
  //                   maxLines: 1,
  //                   textAlign: TextAlign.center, // Center align the text
  //                 ),
  //               ),
  //               Flexible(
  //                 child: SingleChildScrollView(
  //                   child: Column(
  //                     children: List.generate(field.options?.length ?? 0, (index) {
  //                       final option = field.options![index];
  //                       return RadioListTile<String>(
  //                         value: option,
  //                         groupValue: selectedValue,
  //                         activeColor:ColorHelper.buttonBrown,
  //                         controlAffinity: ListTileControlAffinity.leading,
  //                         title: Text(
  //                           option,
  //                         ),
  //                         onChanged: (value) async {
  //                           Navigator.pop(context); // Close bottom sheet
  //
  //                           getCtx()?.read<SurveyCubit>().updateSurveyData(
  //                               enterPriseIndex, field.fieldName ?? "", value ?? "",isUpdateUI: true);
  //
  //                           // Custom logic preserved
  //                           if (field.fieldName == "ncc_taxpayer_account_number") {
  //                             var tanValue = value?.toLowerCase() == "ncc oublié"
  //                                 ? "11111111A"
  //                                 : value?.toLowerCase() == "ncc inexistant"
  //                                 ? "0000000A"
  //                                 : "";
  //
  //                             getCtx()?.read<SurveyCubit>().updateSurveyData(
  //                                 enterPriseIndex, "ncc_tan", tanValue,
  //                                 isUpdateUI: true);
  //                           }
  //
  //                           if (field.fieldName == "taxpayer_type") {
  //                             var taxValue = value == "Personne physique" ? "10" : null;
  //                             getCtx()?.read<SurveyCubit>().updateFields(value!);
  //
  //                             await getCtx()?.read<SurveyCubit>().updateSurveyData(
  //                                 enterPriseIndex, "legal_form", taxValue,
  //                                 isUpdateUI: true);
  //                           }
  //
  //                           if (field.fieldName == "legal_person") {
  //                             if (value == "Yes" || value == "Oui") {
  //                               await getCtx()?.read<SurveyCubit>().setMandatoryField(
  //                                   "rccm_trade_and_personal_property_credit_register", true);
  //                             } else {
  //                               await getCtx()?.read<SurveyCubit>().setMandatoryField(
  //                                   "rccm_trade_and_personal_property_credit_register", false);
  //                             }
  //                           }
  //
  //                           if (field.fieldName == "are_you_the_owner") {
  //                             if (value == 'Yes' || value == 'Oui') {
  //                               await getCtx()?.read<SurveyCubit>().setMandatoryField(
  //                                   "annual_rental_value", false);
  //                             } else {
  //                               await getCtx()?.read<SurveyCubit>().setMandatoryField(
  //                                   "annual_rental_value", true);
  //                             }
  //                           }
  //                         },
  //                       );
  //                     }),
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(height: 16),
  //               // Add divider after each item except the last one
  //               if (index < (field.options?.length ?? 0) - 1)
  //                 Container(
  //                   height: 1,
  //                   width: double.infinity,
  //                   color: ColorHelper.containerBorder,
  //                   margin: const EdgeInsets.only(left: 70),
  //                 ),
  //             ],
  //           );
  //         },
  //       );
  //     },
  //     child: Container(
  //       padding:  EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 5), horizontal: Responsive.padding(getCtx()!, 2)),
  //       decoration: BoxDecoration(
  //         border: Border.all(color: Colors.black),
  //         borderRadius: BorderRadius.circular(Responsive.boxH(getCtx()!, 0.5)),
  //         color: Colors.white,
  //       ),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Expanded(  // Add Expanded here to handle overflow in the button
  //             child: Text(
  //               selectedValue?.toString() ?? field.label ?? '',
  //               style: TextStyle(
  //                 color: selectedValue != null ? Colors.black : Colors.grey,
  //                 fontSize: 16,
  //               ),
  //               overflow: TextOverflow.ellipsis,  // Add overflow here
  //               maxLines: 1,
  //             ),
  //           ),
  //           const Icon(Icons.arrow_drop_down, color: Colors.black),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  Widget buildRadioBottomSheet(Fields field, SurveyState provider) {
    final selectedValue = provider.list![enterPriseIndex].formPostData?['detail']
    [field.fieldName ?? ""];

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
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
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
                          title: Text(
                            option,
                            style: FontHelper.bodyStyle(color: Colors.black)
                          ),
                          activeColor: ColorHelper.buttonBrown,
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                          onChanged: (value) async {
                            Navigator.pop(context);

                            getCtx()?.read<SurveyCubit>().updateSurveyData(
                                enterPriseIndex, field.fieldName ?? "", value ?? "", isUpdateUI: true);

                            // Custom logic preserved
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
                              getCtx()?.read<SurveyCubit>().updateFields(value??"");

                              await getCtx()?.read<SurveyCubit>().updateSurveyData(
                                  enterPriseIndex, "legal_form", taxValue,
                                  isUpdateUI: true);
                            }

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
                                await getCtx()?.read<SurveyCubit>().setMandatoryField(
                                    "annual_rental_value", false);
                              } else {
                                await getCtx()?.read<SurveyCubit>().setMandatoryField(
                                    "annual_rental_value", true);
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
              padding:  EdgeInsets.symmetric(vertical: Responsive.padding(getCtx()!, 5), horizontal: Responsive.padding(getCtx()!, 2)),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black),
                borderRadius: BorderRadius.circular(Responsive.boxH(getCtx()!, 0.5)),
          color: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                selectedValue?.toString() ?? field.label ?? '',
                style:  FontHelper.bodyStyle(color: selectedValue != null ? Colors.black : Colors.grey,),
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
        trailing: const Icon(Icons.calendar_today,color: ColorHelper.buttonBrown,),
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
            context: getCtx()!,
            locale: Locale(getCtx()!.locale.languageCode),
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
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
                      foregroundColor: ColorHelper.buttonBrown, // Button text color
                    ),
                  ),
                ),
                child: child!,
              );
            },
          );
          if (pickedDate != null) {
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
                        hourMinuteColor: WidgetStateColor.resolveWith((states) =>
                        states.contains(WidgetState.selected)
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
