class EnterPriseIdentificationDetailData {
  List<IdentificationEnterPrise>? data;

  EnterPriseIdentificationDetailData({this.data});

  EnterPriseIdentificationDetailData.fromJson(json) {
    if (json['data'] != null) {
      data = <IdentificationEnterPrise>[];
      json['data'].forEach((v) {
        data!.add(IdentificationEnterPrise.fromJson(v));
      });
    }
    if (json['message'] != null) {
      data = <IdentificationEnterPrise>[];
      json['message'].forEach((v) {
        data!.add(IdentificationEnterPrise.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != String) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class IdentificationEnterPrise {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  int? docstatus;
  int? idx;
  String? workflowState;
  String? companyAddress;
  String? latitude;
  String? longitude;
  String? region;
  String? municipality;
  String? section;
  String? ilot;
  String? lot;
  String? cadastralParcelNumber;
  String? nameOrTradeName;
  String? photosAndImages;
  String? geographicalLocation;
  String? otherInformation;
  String? typeOfLand;
  String? padaNumber;
  String? doorNumber;
  String? typeOfOccupiedPremises;
  String? buildingNumber;
  String? levelGroundFloor1stFloor10thFloorEtc;
  String? nameOrTradeName1;
  String? emailAddress;
  String? dateAndTimeOfTheAppointment;
  String? respondentsPhoneNumber;
  String? managersPhoneNumber;
  String? convertedToEnterprise;
  String? doctype;
  List<dynamic>? files;

  IdentificationEnterPrise(
      {this.name,
      this.owner,
      this.creation,
      this.modified,
      this.modifiedBy,
      this.docstatus,
      this.idx,
      this.workflowState,
      this.companyAddress,
      this.latitude,
      this.longitude,
      this.region,
      this.municipality,
      this.section,
      this.ilot,
      this.lot,
      this.cadastralParcelNumber,
      this.nameOrTradeName,
      this.photosAndImages,
      this.geographicalLocation,
      this.otherInformation,
      this.typeOfLand,
      this.padaNumber,
      this.doorNumber,
      this.typeOfOccupiedPremises,
      this.buildingNumber,
      this.levelGroundFloor1stFloor10thFloorEtc,
      this.nameOrTradeName1,
      this.emailAddress,
      this.dateAndTimeOfTheAppointment,
      this.respondentsPhoneNumber,
      this.managersPhoneNumber,
      this.doctype,
        this.convertedToEnterprise,
      this.files});

  IdentificationEnterPrise.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    docstatus = json['docstatus'];
    idx = json['idx'];
    workflowState = json['workflow_state'];
    companyAddress = json['company_address'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    region = json['region'];
    municipality = json['municipality'];
    section = json['section'];
    ilot = json['ilot'];
    lot = json['lot'];
    cadastralParcelNumber = json['cadastral_parcel_number'];
    nameOrTradeName = json['name_or_trade_name'];
    photosAndImages = json['photos_and_images'];
    geographicalLocation = json['geographical_location'];
    otherInformation = json['other_information'];
    typeOfLand = json['type_of_land'];
    padaNumber = json['pada_number'];
    doorNumber = json['door_number'];
    typeOfOccupiedPremises = json['type_of_occupied_premises'];
    buildingNumber = json['building_number'];
    levelGroundFloor1stFloor10thFloorEtc =
        json['level_ground_floor_1st_floor__10th_floor_etc'];
    nameOrTradeName1 = json['name_or_trade_name_1'];
    emailAddress = json['email_address'];
    dateAndTimeOfTheAppointment = json['date_and_time_of_the_appointment'];
    respondentsPhoneNumber = json['respondents_phone_number'];
    managersPhoneNumber = json['managers_phone_number'];
    doctype = json['doctype'];
    files = json['files'];
    convertedToEnterprise=json['converted_to_enterprise'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = this.name;
    data['owner'] = this.owner;
    data['creation'] = this.creation;
    data['modified'] = this.modified;
    data['modified_by'] = this.modifiedBy;
    data['converted_to_enterprise']=this.convertedToEnterprise;
    data['docstatus'] = this.docstatus;
    data['idx'] = this.idx;
    data['workflow_state'] = this.workflowState;
    data['company_address'] = this.companyAddress;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    data['region'] = this.region;
    data['municipality'] = this.municipality;
    data['section'] = this.section;
    data['ilot'] = this.ilot;
    data['lot'] = this.lot;
    data['cadastral_parcel_number'] = this.cadastralParcelNumber;
    data['name_or_trade_name'] = this.nameOrTradeName;
    data['photos_and_images'] = this.photosAndImages;
    data['geographical_location'] = this.geographicalLocation;
    data['other_information'] = this.otherInformation;
    data['type_of_land'] = this.typeOfLand;
    data['pada_number'] = this.padaNumber;
    data['door_number'] = this.doorNumber;
    data['type_of_occupied_premises'] = this.typeOfOccupiedPremises;
    data['building_number'] = this.buildingNumber;
    data['level_ground_floor_1st_floor__10th_floor_etc'] =
        this.levelGroundFloor1stFloor10thFloorEtc;
    data['name_or_trade_name_1'] = this.nameOrTradeName1;
    data['email_address'] = this.emailAddress;
    data['date_and_time_of_the_appointment'] = this.dateAndTimeOfTheAppointment;
    data['respondents_phone_number'] = this.respondentsPhoneNumber;
    data['managers_phone_number'] = this.managersPhoneNumber;
    data['doctype'] = this.doctype;
    data['files'] = this.files;
    return data;
  }
}
