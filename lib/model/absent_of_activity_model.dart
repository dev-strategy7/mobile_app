import 'package:hive_flutter/adapters.dart';

part "absent_of_activity_model.g.dart";

@HiveType(typeId: 20)
class AbsentOfActivity {
  @HiveField(0)
  String doctype;

  @HiveField(1)
  String name;

  @HiveField(2)
  ParcelDetail? detail;

  @HiveField(3)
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

@HiveType(typeId: 21)
class ParcelDetail {
  @HiveField(0)
  String isAbsenceOfEconomicActivity;

  @HiveField(1)
  String details;

  @HiveField(2)
  String status;

  ParcelDetail({
    required this.isAbsenceOfEconomicActivity,
    required this.details,
    required this.status
  });

  Map<String, dynamic> toJson() {
    return {
      "is_absence_of_economic_activity": isAbsenceOfEconomicActivity,
      "details": details,
      "status":status
    };
  }

  ParcelDetail copyWith({
    String? isAbsenceOfEconomicActivity,
    String? details,
    String? status
  }) {
    return ParcelDetail(
      isAbsenceOfEconomicActivity:
      isAbsenceOfEconomicActivity ?? this.isAbsenceOfEconomicActivity,
      details: details ?? this.details,
      status: status ?? this.status
    );
  }
}

@HiveType(typeId: 22)
class FileAttachment {
  @HiveField(0)
  String fileName;

  @HiveField(1)
  String fileData;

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
    String? fileData,
  }) {
    return FileAttachment(
      fileName: fileName ?? this.fileName,
      fileData: fileData ?? this.fileData,
    );
  }
}
