

class EnterpriseMapData {
  List<Message>? message;

  // Constructor with updateMessageCoordinates()
  EnterpriseMapData({this.message});


  EnterpriseMapData.fromJson(Map<String, dynamic> json) {
    if (json['message'] != null) {
      message = <Message>[];
      json['message'].forEach((v) {
        message!.add( Message.fromJson(v));
      });


    }
  }


  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (message != null) {
      data['message'] = message!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}



class Message {
  String? status;
  String? name;
  String? section;
  String? latitude;
  String? longitude;
  String? cadastralParent;
  List<CadastralParentDetails>? cadastralParentDetails;

  Message(
      {this.status,
        this.name,
        this.section,
        this.latitude,
        this.longitude,
        this.cadastralParent,
        this.cadastralParentDetails});

  Message.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    name = json['name'];
    section = json['section'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    cadastralParent = json['cadastral_parent'];
    if (json['cadastral_parent_details'] != null) {
      cadastralParentDetails = <CadastralParentDetails>[];
      json['cadastral_parent_details'].forEach((v) {
        cadastralParentDetails!.add( CadastralParentDetails.fromJson(v));
      });
    }
  }



  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data =  <String, dynamic>{};
    data['status'] = status;
    data['name'] = name;
    data['section'] = section;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['cadastral_parent'] = cadastralParent;
    if (cadastralParentDetails != null) {
      data['cadastral_parent_details'] =
          cadastralParentDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CadastralParentDetails {
  String? status;
  String? name;
  String? section;
  String? latitude;
  String? longitude;

  CadastralParentDetails(
      {this.status, this.name, this.section, this.latitude, this.longitude});

  CadastralParentDetails.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    name = json['name'];
    section = json['section'];
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data =  <String, dynamic>{};
    data['status'] = status;
    data['name'] = name;
    data['section'] = section;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}
