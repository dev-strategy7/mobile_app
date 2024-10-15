import 'dart:collection';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:survey_app/helper/dependency.dart';
import 'package:survey_app/helper/dialog_helper.dart';
import 'package:survey_app/helper/nav_helper.dart';
import 'package:survey_app/helper/responsive_helper.dart';
import 'package:survey_app/model/template_model.dart';
import 'package:survey_app/view_model/map_view_model.dart';
import 'package:survey_app/widgets/dropdown_custom.dart';
import 'package:survey_app/widgets/textfield_widget.dart';

class DataFormScreen extends StatelessWidget {
  int index = 0;
  int enterPriseIndex = 0;

  DataFormScreen(LinkedHashMap<dynamic, dynamic>? args, {super.key}) {
    if (args != null) {
      if (args.containsKey("index")) {
        index = args["index"];
      }
      if (args.containsKey("enterPriseIndex")) {
        enterPriseIndex = args["enterPriseIndex"];
      }
    }
  }

  // To store the form values dynamically

  @override
  Widget build(BuildContext context) {
    return Consumer<SurveyViewModel>(builder: (context, provider, _) {
      var formData = provider.templateData?.customTemplateData![index];
      var filteredFields = (formData?.fields ?? []).where((data) {
        return !((data.fieldType ?? "").toLowerCase().contains("break")) &&
            !((data.fieldName ?? "").toLowerCase().contains("latitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("longitude")) &&
            !((data.fieldName ?? "").toLowerCase().contains("status"));
      }).toList();
      return Scaffold(
        appBar: AppBar(
          title: Text(formData?.fieldName ?? ""),
        ),
        body: Padding(
            padding: const EdgeInsets.all(8.0),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filteredFields.length,
              itemBuilder: (context, index) {
                var data = filteredFields[index];
                return buildField(data, provider);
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
                  (provider.list[enterPriseIndex]
                              .formPostData![field.fieldName ?? ""] ==
                          null ||
                      provider.list[enterPriseIndex]
                          .formPostData![field.fieldName ?? ""]
                          .toString()
                          .isEmpty)) {
                isValid = false;
                errorMessage = "${field.label} is required!";
                break;
              }
              var fieldValue = provider
                  .list[enterPriseIndex].formPostData![field.fieldName ?? ""]
                  .toString()
                  .toLowerCase();

              if ((field.fieldName ?? "").toLowerCase().contains("email")) {
                if (!isEmailValid(fieldValue)) {
                  isValid = false;
                  errorMessage = "Please enter valid mail";
                  break;
                }
              }
              if ((field.fieldType ?? "").toLowerCase().contains("phone")) {
                if (fieldValue.length<10) {
                  isValid = false;
                  errorMessage = "Please enter valid Phone number";
                  break;
                }
              }
            }

            if (!isValid) {
              // Show error message using a SnackBar or any other way
              toast(context, errorMessage, isError: true);
            } else {
              // If form is valid, proceed with saving
              back();
              print(provider.list[enterPriseIndex]);
            }
          },
          child: const Icon(Icons.save),
        ),
      );
    });
  }

  Widget buildField(Fields field, SurveyViewModel provider) {
    var fieldType = getFieldType((field.fieldType ?? "").toLowerCase().trim());
    switch (fieldType) {
      case FieldType.textField:
        return buildTextField(field, provider);
      case FieldType.int:
        return buildTextField(field, isNumber: true, provider);
      case FieldType.phone:
        return buildTextField(field, provider, isPhone: true);
      case FieldType.dropdown:
        return buildDropdown(field, provider);
      case FieldType.check:
        return buildCheckbox(field, provider);
      case FieldType.date:
        return buildDatePicker(field, provider);
      case FieldType.attach:
        return buildAttachField(field); // Placeholder for attachment logic
      case FieldType.location:
        return buildLocationField(field); // Placeholder for location logic
      default:
        return const SizedBox.shrink();
    }
  }

  Widget buildTextField(Fields field, SurveyViewModel provider,
      {bool isNumber = false, bool isPhone = false}) {
    var initialData;
    if ((field.options ?? []).isNotEmpty) {
      if (!field.label!.toLowerCase().contains("email")) {
        initialData = field.options![0];
        getCtx()?.read<SurveyViewModel>().updateSurveyData(
            enterPriseIndex, field.fieldName ?? "", initialData);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFieldWidget(
        initialValue: initialData ??
            provider.list[enterPriseIndex].formPostData![field.fieldName ?? ""],
        labelText: field.label ?? "",
        inputFormat: [],
        inputType: isNumber
            ? TextInputType.number
            : (isPhone ? TextInputType.phone : TextInputType.text),
        onChange: (value) {

          getCtx()
              ?.read<SurveyViewModel>()
              .updateSurveyData(enterPriseIndex, field.fieldName ?? "", isPhone?"+91$value":value);
        },
      ),
    );
  }

  Widget buildDropdown(Fields field, SurveyViewModel provider) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: MyDropdown(
            selectedItem: provider
                .list[enterPriseIndex].formPostData![field.fieldName ?? ""],
            hint: field.label,
            items: getItems(field.options ?? []),
            onChanged: (value) {
              getCtx()?.read<SurveyViewModel>().updateSurveyData(
                  enterPriseIndex, field.fieldName ?? "", value ?? "");
            }));
  }

  getItems(List<String> item) {
    return item
        .map((data) => DropdownMenuItem(value: data, child: Text(data)))
        .toList();
  }

  Widget buildCheckbox(Fields field, SurveyViewModel provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: CheckboxListTile(
        title: Text(field.label ?? ""),
        value: provider
                .list[enterPriseIndex].formPostData![field.fieldName ?? ""] ??
            false,
        onChanged: (bool? value) {
          getCtx()
              ?.read<SurveyViewModel>()
              .updateSurveyData(enterPriseIndex, field.fieldName ?? "", value,isUpdateUI: true);
        },
      ),
    );
  }

  Widget buildDatePicker(Fields field, SurveyViewModel provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Theme.of(getCtx()!).primaryColor),
          borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 2)),
        ),
        title: Text(field.label ?? ""),
        subtitle: Text(provider
                .list[enterPriseIndex].formPostData![field.fieldName ?? ""] ??
            "Select Date"),
        trailing: const Icon(Icons.calendar_today),
        onTap: () async {
          DateTime? pickedDate = await showDatePicker(
            context: getCtx()!,
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime.now(),
          );
          if (pickedDate != null) {
            getCtx()?.read<SurveyViewModel>().updateSurveyData(
                enterPriseIndex, field.fieldName ?? "", pickedDate.toString(),isUpdateUI: true);
          }
        },
      ),
    );
  }

  Widget buildAttachField(Fields field) {
    // Logic for attachment
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        shape: RoundedRectangleBorder(
          side: BorderSide(color: Theme.of(getCtx()!).primaryColor),
          borderRadius: BorderRadius.circular(Responsive.padding(getCtx()!, 2)),

        ),
        title: Text(field.label ?? ""),
        trailing: const Icon(Icons.attach_file),
        onTap: () async {
          FilePickerResult? result = await FilePicker.platform.pickFiles(
            allowMultiple: false,
            compressionQuality: 20,
            type: FileType.custom,
            allowedExtensions: ['jpg', 'png', 'jpeg', 'mp4', 'pdf', 'doc', 'docx'],
          );

          PlatformFile? platformFile = result?.files.first;

          // Convert PlatformFile to File
          File file = File(platformFile?.path??"");

          getCtx()?.read<SurveyViewModel>().uploadFile(getCtx(), file, index, key);
          // Handle file attachment logic here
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
