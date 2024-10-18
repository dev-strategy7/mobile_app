class CadestralSurveyData {
  List<CadastralSurveyData>? data;

  CadestralSurveyData({this.data});

  CadestralSurveyData.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <CadastralSurveyData>[];
      json['data'].forEach((v) {
        data!.add(CadastralSurveyData.fromJson(v));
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
}

class CadastralSurveyData {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  int? docstatus;
  int? idx;
  String? section;
  String? ilots;
  String? lots;
  String? cadastralParcel;
  String?  cadastralParcelAddress;
  String?  user;
  String? latitude;
  String?  createdDatetime;
  String? longitude;
  String? status;
  String? survey;

  CadastralSurveyData(
      {this.name,
        this.owner,
        this.creation,
        this.modified,
        this.modifiedBy,
        this.docstatus,
        this.idx,
        this.section,
        this.ilots,
        this.lots,
        this.cadastralParcel,
        this.cadastralParcelAddress,
        this.user,
        this.latitude,
        this.createdDatetime,
        this.longitude,
        this.status,
        this.survey});

  CadastralSurveyData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    docstatus = json['docstatus'];
    idx = json['idx'];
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
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['owner'] = owner;
    data['creation'] = creation;
    data['modified'] = modified;
    data['modified_by'] = modifiedBy;
    data['docstatus'] = docstatus;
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
    return data;
  }
}
