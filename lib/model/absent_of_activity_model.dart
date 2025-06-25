class AbsentOfEconomicActivityModel {
  Message? message;

  AbsentOfEconomicActivityModel({this.message});

  AbsentOfEconomicActivityModel.fromJson(Map<String, dynamic> json) {
    message =
    json['message'] != null ? new Message.fromJson(json['message']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.message != null) {
      data['message'] = this.message!.toJson();
    }
    return data;
  }
}

class Message {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  String? status;
  String? assigned;
  String? isAbsenceOfEconomicActivity;
  String? details;
  String? doctype;
  List<Files>? files;

  Message(
      {this.name,
        this.owner,
        this.creation,
        this.modified,
        this.modifiedBy,
        this.status,
        this.assigned,
        this.isAbsenceOfEconomicActivity,
        this.details,
        this.doctype,
        this.files});

  Message.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    status = json['status'];
    assigned = json['assigned'];
    isAbsenceOfEconomicActivity = json['is_absence_of_economic_activity'];
    details = json['details'];
    doctype = json['doctype'];
    if (json['files'] != null) {
      files = <Files>[];
      json['files'].forEach((v) {
        files!.add(new Files.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['owner'] = this.owner;
    data['creation'] = this.creation;
    data['modified'] = this.modified;
    data['modified_by'] = this.modifiedBy;
    data['status'] = this.status;
    data['assigned'] = this.assigned;
    data['is_absence_of_economic_activity'] = this.isAbsenceOfEconomicActivity;
    data['details'] = this.details;
    data['doctype'] = this.doctype;
    if (this.files != null) {
      data['files'] = this.files!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Files {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  String? fileName;
  String? fileType;
  int? fileSize;
  String? fileUrl;
  String? attachedToDoctype;
  String? attachedToName;

  Files(
      {this.name,
        this.owner,
        this.creation,
        this.modified,
        this.modifiedBy,
        this.fileName,
        this.fileType,
        this.fileSize,
        this.fileUrl,
        this.attachedToDoctype,
        this.attachedToName});

  Files.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    fileName = json['file_name'];
    fileType = json['file_type'];
    fileSize = json['file_size'];
    fileUrl = json['file_url'];
    attachedToDoctype = json['attached_to_doctype'];
    attachedToName = json['attached_to_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['name'] = this.name;
    data['owner'] = this.owner;
    data['creation'] = this.creation;
    data['modified'] = this.modified;
    data['modified_by'] = this.modifiedBy;
    data['file_name'] = this.fileName;
    data['file_type'] = this.fileType;
    data['file_size'] = this.fileSize;
    data['file_url'] = this.fileUrl;
    data['attached_to_doctype'] = this.attachedToDoctype;
    data['attached_to_name'] = this.attachedToName;
    return data;
  }
}
class AbsentOfActivity {
   String doctype;
   String name;
   ParcelDetail? detail;
   List<FileAttachment> files;

  AbsentOfActivity({
    required this.doctype,
    required this.name,
     this.detail,
    required this.files,
  });
   Map<String, dynamic> toJson() {
     return {
       "doctype": doctype,
       "name": name,
       "detail": detail?.toJson(),
       "files": files.map((file) => file.toJson()).toList(),
     };
   }
   AbsentOfActivity copyWith({
     String? doctype,
     String? name,
     ParcelDetail? detail,
     List<FileAttachment>? files,
   }) {
     return AbsentOfActivity(
       doctype: doctype ?? this.doctype,
       name: name ?? this.name,
       detail: detail ?? this.detail,
       files: files ?? this.files,
     );
   }
}

class ParcelDetail {
   String isAbsenceOfEconomicActivity;
   String details;

  ParcelDetail({
    required this.isAbsenceOfEconomicActivity,
    required this.details,
  });
   Map<String, dynamic> toJson() {
     return {
       "is_absence_of_economic_activity": isAbsenceOfEconomicActivity,
       "details": details,
     };
   }
   ParcelDetail copyWith({
     String? isAbsenceOfEconomicActivity,
     String? details,
   }) {
     return ParcelDetail(
       isAbsenceOfEconomicActivity:
       isAbsenceOfEconomicActivity ?? this.isAbsenceOfEconomicActivity,
       details: details ?? this.details,
     );
   }
}

class FileAttachment {
  final String fileName;
  final String fileData;

  FileAttachment({
    required this.fileName,
    required this.fileData,
  });
  Map<String, dynamic> toJson() {
    return {
      "file_name": fileName,
      "file_data": fileData,
    };
  }
  FileAttachment copyWith({
    String? fileName,
    String? fileData
}){
    return FileAttachment(fileName: fileName ?? this.fileName, fileData: fileData ??this.fileData);
  }
}
