class LocData {
  final List<LocationData> data;

  LocData({required this.data});

  factory LocData.fromJson(Map<String, dynamic> json) {
    return LocData(
      data: List<LocationData>.from(
          json['data'].map((item) => LocationData.fromJson(item))
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((location) => location.toJson()).toList(),
    };
  }
}



class LocationData {
  final double latitude;
  final double longitude;
  final String status;
  final Data data;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.data,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      latitude: json['location'][0],
      longitude: json['location'][1],
      status: json['status'],
      data: Data.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': [latitude, longitude],
      'status': status,
      'data': data.toJson(),
    };
  }
}

class Data {
  final String buildingName;
  final String street;
  final String surveyDetails;

  Data({
    required this.buildingName,
    required this.street,
    required this.surveyDetails,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      buildingName: json['buildingName'],
      street: json['street'],
      surveyDetails: json['survey details'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'buildingName': buildingName,
      'street': street,
      'survey details': surveyDetails,
    };
  }
}
