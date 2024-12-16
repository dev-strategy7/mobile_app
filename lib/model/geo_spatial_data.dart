class GeoSpatialData {
  int? sessionExpired;
  Message? message;

  GeoSpatialData({this.sessionExpired, this.message});

  GeoSpatialData.fromJson(Map<String, dynamic> json) {
    sessionExpired = json['session_expired'];
    message =
    json['message'] != null ? new Message.fromJson(json['message']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['session_expired'] = this.sessionExpired;
    if (this.message != null) {
      data['message'] = this.message!.toJson();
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
  Null? ilots;
  String? section;

  Message(
      {this.address,
        this.region,
        this.municipality,
        this.cadastralParcel,
        this.lots,
        this.ilots,
        this.section});

  Message.fromJson(Map<String, dynamic> json) {
    address = json['address'];
    region = json['region'];
    municipality = json['municipality'];
    cadastralParcel = json['cadastral_parcel'];
    lots = json['lots'];
    ilots = json['ilots'];
    section = json['section'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['address'] = this.address;
    data['region'] = this.region;
    data['municipality'] = this.municipality;
    data['cadastral_parcel'] = this.cadastralParcel;
    data['lots'] = this.lots;
    data['ilots'] = this.ilots;
    data['section'] = this.section;
    return data;
  }
}
