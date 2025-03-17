import 'package:REPAE/model/template_model.dart';
import 'package:hive_flutter/adapters.dart';
//
// class EnterPriseIdentificationData {
//   // @HiveField(0)
//   String? identificationCompanyName;
//
//   // @HiveField(1)
//   Map<dynamic, dynamic>? identifyFormPostData;
//
//   EnterPriseIdentificationData({
//     this.identifyFormPostData = const {},
//     this.identificationCompanyName,
//   });
//
//   // Factory constructor to create an EnterPriseData instance from JSON
//   factory EnterPriseIdentificationData.fromJson(Map<dynamic, dynamic> json) {
//     return EnterPriseIdentificationData(
//       identificationCompanyName: json['identificationCompanyName'], // Map from JSON to class fields
//       identifyFormPostData: json['identifyFormPostData'] ?? {}, // If formPostData is null, use an empty map
//     );
//   }
//
//   // Method to convert EnterPriseData instance to JSON (optional, if you need it)
//   Map<String, dynamic> toJson() {
//     return {
//       'identificationCompanyName': identificationCompanyName,
//       'identifyFormPostData': identifyFormPostData,
//     };
//   }
// }

@HiveType(typeId: 1) // Unique typeId for Template
class IdentityTemplate {
  @HiveField(0)
  int? id;

  @HiveField(1)
  IdentityTemplateDocs? data;

  @HiveField(2)
  List<CustomIdentityTemplateData>? customIdentityTemplateData;

  IdentityTemplate({this.data, this.customIdentityTemplateData, this.id = 0});

  IdentityTemplate.fromJson(json) {
    if (json['docs'] != null) {
      data = IdentityTemplateDocs.fromJson(json['docs']);
      customIdentityTemplateData = [];

      final List<String> fieldNames = [
        'general_information',
        'activity_identification',
        'schedule_an_appointment',
      ];

      final Map<String, Map<String, int?>> dataRangeDict = {
        'general_information': {'start': null, 'end': null},
        'activity_identification': {'start': null, 'end': null},
        'schedule_an_appointment': {'start': null, 'end': null},
      };

      for (int i = 0; i < (data?.docs![0].fields!.length ?? 0); i++) {
        final field = data?.docs![0].fields![i];
        switch (field?.fieldName) {
          case 'general_information_tab':
            dataRangeDict['general_information']!['start'] = i + 1;
            break;
          case 'activity_identification_tab':
            dataRangeDict['general_information']!['end'] = i;
            dataRangeDict['activity_identification']!['start'] = i + 1;
            break;
          case 'schedule_an_appointment_tab':
            dataRangeDict['activity_identification']!['end'] = i;
            dataRangeDict['schedule_an_appointment']!['start'] = i + 1;
            break;
          // case 'workflow_details_tab':
          //   dataRangeDict['observation']!['end'] = i;
          //   break;
        }
      }

      for (int i = 0; i < fieldNames.length; i++) {
        final key = fieldNames[i];
        customIdentityTemplateData?.add(CustomIdentityTemplateData(
          fieldName: key,
          fields: data?.docs![0].fields?.sublist(
              dataRangeDict[key]!['start'] ?? 0,
              dataRangeDict[key]!['end'] ?? data?.docs![0].fields!.length),
        ));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    if (data != null) {
      json['docs'] = data?.toJson();
    }

    if (customIdentityTemplateData != null) {
      json['customIdentityTemplateData'] = customIdentityTemplateData?.map((e) => e.toJson()).toList();
    }
    return json;
  }
}

@HiveType(typeId: 2) // Unique typeId for TemplateDocs
class IdentityTemplateDocs {
  @HiveField(0)
  List<IdentityTemplateData>? docs;

  IdentityTemplateDocs({this.docs});

  IdentityTemplateDocs.fromJson(json) {
    if (json != null) {
      if (json is Map) {
        docs = <IdentityTemplateData>[];
        docs?.add(IdentityTemplateData.fromJson(json["data"]));
      } else {
        docs = <IdentityTemplateData>[];
        json.forEach((v) {
          docs!.add(IdentityTemplateData.fromJson(v));
        });
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (docs != null) {
      data['docs'] = docs!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

@HiveType(typeId: 3) // Unique typeId for CustomTemplateData
class CustomIdentityTemplateData {
  @HiveField(0)
  String? fieldName;

  @HiveField(1)
  List<IdentityFields>? fields;

  CustomIdentityTemplateData({this.fieldName, this.fields});

  Map<String, dynamic> toJson() {
    return {
      'fieldName': fieldName,
      'fields': fields?.map((e) => e.toJson()).toList(),
    };
  }
}

@HiveType(typeId: 4) // Unique typeId for TemplateData
class IdentityTemplateData {
  @HiveField(0)
  List<IdentityFields>? fields;

  @HiveField(1)
  Map<String, dynamic>? mMessages;

  IdentityTemplateData({this.fields, this.mMessages});

  IdentityTemplateData.fromJson(Map<String, dynamic> json) {
    mMessages = json['__messages'] != null ? (json['__messages']) : null;
    if (json['fields'] != null) {
      fields = (json['fields'] as List)
          .map((field) => IdentityFields.fromJson(field, json))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'fields': fields?.map((field) => field.toJson()).toList(),
      '__messages': mMessages
    };
  }
}

@HiveType(typeId: 5) // Unique typeId for Fields
class IdentityFields {
  @HiveField(0)
  String? fieldName;

  @HiveField(1)
  String? label;

  @HiveField(2)
  String? fieldType;

  @HiveField(3)
  int? hidden;

  @HiveField(4)
  int? required;

  @HiveField(5)
  int? readOnly;

  @HiveField(6)
  String? docType;

  @HiveField(7)
  List<String>? options;

  @HiveField(8)
  String? dependsOn;

  int? disable;

  IdentityFields({
    this.fieldName,
    this.label,
    this.fieldType,
    this.hidden,
    this.required,
    this.readOnly,
    this.docType,
    this.options,
    this.dependsOn,
    this.disable
  });

  IdentityFields.fromJson(Map<String, dynamic> json, data) {
    String labelKey = json['label'] ?? "";
    label = (data['__messages'] != null && data['__messages'][labelKey] != null)
        ? data['__messages'][labelKey]
        : labelKey;

    fieldName = json['fieldname'] ?? 'defaultFieldName';
    fieldType = json['fieldname'] == "cadastral_parent" ? "data" : json['fieldtype'];
    hidden = json['hidden'];
    dependsOn = json['depends_on'];
    required = json['reqd'];
    readOnly = json['read_only'];
    docType = json['doctype'];
    if (json['options'] != null) {
      var optionData = splitStringByNewline(json['options'], data);
      options = optionData;
    }
    // if (json["data"] != null) {
    //   enterPriseLegalForm = EnterPriseLegalForm.fromJson(json["data"]);
    // }  if (json["docs"] != null) {
    //   templateTableData = TemplateDocs.fromJson(json["docs"]);
    // }
  }

  Map<String, dynamic> toJson() {
    return {
      'fieldname': fieldName,
      'label': label,
      'fieldtype': fieldType,
      'reqd': required,
      'read_only': readOnly,
      'doctype': docType,
      'options': options,
      // 'description': description,
      // "data": enterPriseLegalForm,
      // "docs":templateTableData
    };
  }
}
