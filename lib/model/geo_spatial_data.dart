class GeoSpatialData {
  int? sessionExpired;
  Message? message;

  GeoSpatialData({this.sessionExpired, this.message});

  GeoSpatialData.fromJson(Map<String, dynamic> json) {
    sessionExpired = json['session_expired'];
    message =
        json['message'] != null ? Message.fromJson(json['message']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['session_expired'] = sessionExpired;
    if (message != null) {
      data['message'] = message!.toJson();
    }
    return data;
  }
}

class Message {
  String? address;
  String? region;
  String? municipality;
  String? cadastralParcel;
  String? lots;
  String? ilots;
  String? section;
  String? number;
  String? said;

  Message(
      {this.address,
      this.region,
      this.municipality,
      this.cadastralParcel,
      this.lots,
      this.number,
      this.ilots,
        this.said,
      this.section});

  Message.fromJson(Map<String, dynamic> json) {
    address = json['address'];
    region = json['region'];
    municipality = json['municipality'];
    cadastralParcel = json['cadastral_parcel'];
    lots = json['lots'];
    ilots = json['ilots'];
    section = json['section'];
    number = json['cadastral_parcel_number'];
    said=json['said'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['address'] = address;
    data['region'] = region;
    data['municipality'] = municipality;
    data['cadastral_parcel'] = cadastralParcel;
    data['lots'] = lots;
    data['ilots'] = ilots;
    data['section'] = section;
    data['cadastral_parcel_number'] = number;
    data['said']=said;
    return data;
  }
}
