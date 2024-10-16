class EnterPriseData {
  String? companyName;
  Map<String, dynamic>? formPostData ;

  EnterPriseData({
    this.formPostData=const{},
    this.companyName,
  });
}

class Template {
  TemplateData? data;
  List<CustomTemplateData>? customTemplateData;

  Template({this.data, this.customTemplateData});

  Template.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = TemplateData.fromJson(json['data']);
      customTemplateData = [];

      // Define the field names and their corresponding keys
      final List<String> fieldNames = [
        'tax_payer',
        'head_office',
        'activity',
        'observation'
      ];

      // Initialize the data range dictionary
      final Map<String, Map<String, int?>> dataRangeDict = {
        'tax_payer': {'start': null, 'end': null},
        'head_office': {'start': null, 'end': null},
        'activity': {'start': null, 'end': null},
        'observation': {'start': null, 'end': data?.fields?.length},
      };

      // Populate the data range dictionary and field names
      for (int i = 0; i < data!.fields!.length; i++) {
        final field = data!.fields![i];
        switch (field.fieldName) {
          case 'taxpayer_identification_tab':
            dataRangeDict['tax_payer']!['start'] = i + 1;

            break;
          case 'head_office__owner_tab':
            dataRangeDict['tax_payer']!['end'] = i;
            dataRangeDict['head_office']!['start'] = i + 1; {}
            break;
          case 'activities_tab':
            dataRangeDict['head_office']!['end'] = i;
            dataRangeDict['activity']!['start'] = i + 1;
            break;
          case 'observations':
            dataRangeDict['activity']!['end'] = i;
            dataRangeDict['observation']!['start'] = i + 1;
            break;
        }
      }

      // Create CustomTemplateData using a loop
      for (int i = 0; i < fieldNames.length; i++) {
        final key = fieldNames[i];
        customTemplateData?.add(CustomTemplateData(
          fieldName: key,
          fields: data?.fields?.sublist(dataRangeDict[key]!['start'] ?? 0,
              dataRangeDict[key]!['end'] ?? data!.fields!.length),
        ));
      }
    }
  }
}

class CustomTemplateData {
  String? fieldName;
  List<Fields>? fields;

  CustomTemplateData({this.fieldName, this.fields});
}

class TemplateData {
  List<Fields>? fields;

  TemplateData({this.fields});

  TemplateData.fromJson(Map<String, dynamic> json) {
    if (json['fields'] != null) {
      fields = (json['fields'] as List)
          .map((field) => Fields.fromJson(field))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'fields': fields?.map((field) => field.toJson()).toList(),
    };
  }
}

class Fields {
  String? fieldName;
  String? label;
  String? fieldType;
  int? hidden;
  int? required;
  int? readOnly;
  String? docType;
  List<String>? options;
  String? description;

  Fields({
    this.fieldName,
    this.label,
    this.fieldType,
    this.hidden,
    this.required,
    this.readOnly,
    this.docType,
    this.options,
    this.description,
  });

  Fields.fromJson(Map<String, dynamic> json) {
    fieldName = json['fieldname'];
    label = json['label'];
    fieldType = json['fieldtype'];
    hidden = json['hidden'];
    required = json['reqd'];
    readOnly = json['read_only'];
    docType = json['doctype'];
    if (json['options'] != null) {
      var optionData = splitStringByNewline(json['options']);
      options = optionData;
    }
    description = json['description'];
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
      'description': description,
    };
  }
}

class Permissions {
  String? name;
  String? creation;
  String? modified;
  String? modifiedBy;
  String? owner;
  int? docstatus;
  String? parent;
  String? parentfield;
  String? parenttype;
  int? idx;
  int? permlevel;
  String? role;
  int? read;
  int? write;
  int? create;
  int? submit;
  int? cancel;
  int? delete;
  int? amend;
  int? report;
  int? export;
  int? import;
  int? share;
  int? print;
  int? email;
  int? ifOwner;
  int? select;
  String? doctype;

  Permissions({
    this.name,
    this.creation,
    this.modified,
    this.modifiedBy,
    this.owner,
    this.docstatus,
    this.parent,
    this.parentfield,
    this.parenttype,
    this.idx,
    this.permlevel,
    this.role,
    this.read,
    this.write,
    this.create,
    this.submit,
    this.cancel,
    this.delete,
    this.amend,
    this.report,
    this.export,
    this.import,
    this.share,
    this.print,
    this.email,
    this.ifOwner,
    this.select,
    this.doctype,
  });

  Permissions.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    owner = json['owner'];
    docstatus = json['docstatus'];
    parent = json['parent'];
    parentfield = json['parentfield'];
    parenttype = json['parenttype'];
    idx = json['idx'];
    permlevel = json['permlevel'];
    role = json['role'];
    read = json['read'];
    write = json['write'];
    create = json['create'];
    submit = json['submit'];
    cancel = json['cancel'];
    delete = json['delete'];
    amend = json['amend'];
    report = json['report'];
    export = json['export'];
    import = json['import'];
    share = json['share'];
    print = json['print'];
    email = json['email'];
    ifOwner = json['if_owner'];
    select = json['select'];
    doctype = json['doctype'];
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'creation': creation,
      'modified': modified,
      'modified_by': modifiedBy,
      'owner': owner,
      'docstatus': docstatus,
      'parent': parent,
      'parentfield': parentfield,
      'parenttype': parenttype,
      'idx': idx,
      'permlevel': permlevel,
      'role': role,
      'read': read,
      'write': write,
      'create': create,
      'submit': submit,
      'cancel': cancel,
      'delete': delete,
      'amend': amend,
      'report': report,
      'export': export,
      'import': import,
      'share': share,
      'print': print,
      'email': email,
      'if_owner': ifOwner,
      'select': select,
      'doctype': doctype,
    };
  }
}

List<String> splitStringByNewline(String input) {
  // Split the input string by '\n' and return as a list of strings
  return input.split('\n').map((s) => s.trim()).toList();
}

class FormFieldModel {
  String? key;
  String? value;

  FormFieldModel({this.value, this.key});
}
