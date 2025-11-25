import 'package:hive/hive.dart';

part 'cadestral_survey_model.g.dart'; // Ensure the .g.dart file is generated

@HiveType(typeId: 8)
class CadestralSurveyData {
  @HiveField(0)
  List<CadastralData>? data;
  dynamic? totalCount;
  int? toVisitCount;
  int? visitedCount;
  int? cpTotalCount;

  CadestralSurveyData({this.data,this.totalCount, this.toVisitCount, this.visitedCount, this.cpTotalCount});

  CadestralSurveyData.fromJson(json) {
    if (json['message'] != null) {
      data = <CadastralData>[];
      json['message'].forEach((v) {
        data!.add(CadastralData.fromJson(v));
      });
    }
    if(json['total_count']!=null){
      totalCount=json['total_count'];
    }
    if(json['to_visit_count']!=null){
      toVisitCount=json['to_visit_count'];
    }
    if(json['visited_count']!=null){
      visitedCount=json['visited_count'];
    }
    if(json['cp_total']!=null){
      cpTotalCount=json['cp_total'];
    }
    if (json['data'] != null) {
      data = <CadastralData>[];
      json['data'].forEach((v) {
        data!.add(CadastralData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }

  /// Append new data to the existing list
  void appendData(CadestralSurveyData newSurveyData) {
    if (newSurveyData.data != null) {
      data ??= <CadastralData>[]; // Initialize the list if null
      data!.addAll(newSurveyData.data??[]);
    }
  }
  // void appendData(dynamic newSurveyData) {
  //   if (newSurveyData is CadestralSurveyData) {
  //     if (newSurveyData.data != null) {
  //       data ??= <CadastralData>[]; // Initialize the list if null
  //       data!.addAll(newSurveyData.data!);
  //     }
  //   } else if (newSurveyData is Map<String, dynamic>) {
  //     // If dynamic data is passed as a map, parse it into CadestralSurveyData
  //     CadestralSurveyData tempSurveyData = CadestralSurveyData.fromJson(
  //         newSurveyData);
  //     if (tempSurveyData.data != null) {
  //       data ??= <CadastralData>[]; // Initialize the list if null
  //       data!.addAll(tempSurveyData.data!);
  //       print(data?.length);
  //     }
  //   }
  // }
}

@HiveType(typeId: 9)
class CadastralData {
  @HiveField(0)
  String? name;

  @HiveField(1)
  String? owner;

  @HiveField(2)
  String? creation;

  @HiveField(3)
  String? modified;

  @HiveField(4)
  String? modifiedBy;

  @HiveField(5)
  int? docstatus;

  @HiveField(6)
  int? idx;

  @HiveField(7)
  String? section;

  @HiveField(8)
  String? ilots;

  @HiveField(9)
  String? lots;

  String? said;

  @HiveField(10)
  String? cadastralParcel;

  @HiveField(11)
  String? cadastralParcelAddress;

  @HiveField(12)
  String? user;

  @HiveField(13)
  String? latitude;

  @HiveField(14)
  String? createdDatetime;

  @HiveField(15)
  String? longitude;

  @HiveField(16)
  String? status;

  @HiveField(17)
  String? survey;

  @HiveField(18)
  String? region;

  @HiveField(19)
  String? municipality;

  String? isAbsenceOfEconomicActivity;

  String? details;

  String? cadastralParcelNumber;

  int? enterpriseIdentificationCount;

  int? enterpriseCount;

  List? attachments;
  int? toVisitCount;
  int? visitedCount;
  int? cpTotalCount;


  CadastralData(
      {this.name,
      this.owner,
      this.creation,
      this.modified,
      this.modifiedBy,
      this.docstatus,
      this.idx,
      this.section,
        this.said,
      this.ilots,
      this.lots,
      this.cadastralParcel,
      this.cadastralParcelAddress,
      this.user,
      this.latitude,
      this.createdDatetime,
      this.longitude,
      this.status,
      this.survey,
      this.region,
      this.municipality,
        this.details,
        this.isAbsenceOfEconomicActivity,
      this.cadastralParcelNumber,
      this.enterpriseCount,
      this.enterpriseIdentificationCount,
        this.attachments,
        this.toVisitCount,
        this.visitedCount,
        this.cpTotalCount,
      });

  CadastralData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    docstatus = json['docstatus'];
    idx = json['idx'];
    said=json['said'];
    section = json['section'];
    ilots = json['ilots'];
    lots = json['lots'];
    cadastralParcel = json['cadastral_parcel'];
    cadastralParcelAddress = json['cadastral_parcel_address'];
    user = json['user'];
    latitude = json['latitude'];
    createdDatetime = json['created_datetime'];
    longitude = json['longitude'];
    status = json['status'];
    survey = json['survey'];
    region = json['region'];
    municipality = json['municipality'];
    isAbsenceOfEconomicActivity=json['is_absence_of_economic_activity'];
    details=json['details'];
    cadastralParcelNumber = json['cadastral_parcel_number'];
    enterpriseCount = json['enterprise_count'];
    enterpriseIdentificationCount = json['enterprise_identification_count'];
    attachments = json['attachments'];
    toVisitCount=json['to_visit_count'];
    visitedCount=json['visited_count'];
    cpTotalCount=json['cp_total'];


  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['owner'] = owner;
    data['creation'] = creation;
    data['modified'] = modified;
    data['modified_by'] = modifiedBy;
    data['docstatus'] = docstatus;
    data['said']=said;
    data['idx'] = idx;
    data['section'] = section;
    data['ilots'] = ilots;
    data['lots'] = lots;
    data['cadastral_parcel'] = cadastralParcel;
    data['cadastral_parcel_address'] = cadastralParcelAddress;
    data['user'] = user;
    data['latitude'] = latitude;
    data['created_datetime'] = createdDatetime;
    data['longitude'] = longitude;
    data['status'] = status;
    data['survey'] = survey;
    data['region'] = region;
    data['municipality'] = municipality;
    data['is_absence_of_economic_activity']=isAbsenceOfEconomicActivity;
    data['details']=details;
    data['cadastral_parcel_number'] = cadastralParcelNumber;
    data['enterprise_count'] = enterpriseCount;
    data['enterprise_identification_count'] = enterpriseIdentificationCount;
    data['attachments']=attachments;
    return data;
  }
}
