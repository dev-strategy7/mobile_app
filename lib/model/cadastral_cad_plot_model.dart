import 'dart:ui';

class CadastralCadPlot {
  Data? data;

  CadastralCadPlot({this.data});

  CadastralCadPlot.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ContinentData {
  final String continent;
  final String name;
  final Color color;

  const ContinentData(this.continent, this.name, this.color);
}


class Data {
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
  String? cadastralParcelAddress;
  String? user;
  String? latitude;
  String? createdDatetime;
  String? longitude;
  String? status;
  String? survey;
  String? doctype;

  Data(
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
        this.survey,
        this.doctype});

  Data.fromJson(Map<String, dynamic> json) {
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
    doctype = json['doctype'];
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
    data['doctype'] = doctype;
    return data;
  }
}
