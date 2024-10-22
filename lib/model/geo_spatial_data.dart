class GeoSpatialData {
  Message? message;

  GeoSpatialData({this.message});

  GeoSpatialData.fromJson(Map<String, dynamic> json) {
    message =
    json['message'] != null ? Message.fromJson(json['message']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (message != null) {
      data['message'] = message!.toJson();
    }
    return data;
  }
}

class Message {
  String? cadastralParcel;
  String? lots;
  String? ilots;
  String? section;
  String? address;

  Message(
      {this.cadastralParcel,
        this.lots,
        this.ilots,
        this.section,
        this.address});

  Message.fromJson(Map<String, dynamic> json) {
    cadastralParcel = json['cadastral_parcel'];
    lots = json['lots'];
    ilots = json['ilots'];
    section = json['section'];
    address = json['address'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cadastral_parcel'] = cadastralParcel;
    data['lots'] = lots;
    data['ilots'] = ilots;
    data['section'] = section;
    data['address'] = address;
    return data;
  }
}
