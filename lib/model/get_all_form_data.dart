class GetAllSurveyModel {
  List<GetAllSurveyData>? data;

  GetAllSurveyModel({this.data});

  GetAllSurveyModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <GetAllSurveyData>[];
      json['data'].forEach((v) {
        data!.add(new GetAllSurveyData.fromJson(v));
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

class GetAllSurveyData {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  String? docstatus;
  String? idx;
  String? nameOrBusinessName;
  String? acronym;
  String? status;
  String? naturalPerson;
  String? legalEntity;
  String? legalForm;
  String? latitude;
  String? longitude;
  String? rccmTradeAndPersonalPropertyCreditRegister;
  String? telephone;
  String? email;
  String? postalAddress;
  String? nccTaxpayerAccountNumber;
  String? nonExistentNcc;
  String? managerTelephone;
  String? existingNcc;
  String? nccForgotten;
  String? uniqueLandIdentifierOfIvoryCoast;
  String? pada;
  String? natureOfPremises;
  String? annualRentalValue;
  String? occupationType;
  String? lastNameAndFirstName;
  String? ncc;
  String? shareholderTelephone;
  String? shareholderEmail;
  String? shareCapital;
  String? startOfActivity;
  String? mainActivity;
  String? detailsOfTheMainActivity;
  String? secondaryActivities;
  String? detailsOfSecondaryActivities;
  String? numberOfEstablishments;
  String? numberOfEmployees;
  String? turnover;
  String? taxRegime;
  String? observations;
  String? photosAndDocuments;
  String? secondaryEstablishments;
  String? serviceMap;

  GetAllSurveyData(
      {this.name,
        this.owner,
        this.creation,
        this.modified,
        this.modifiedBy,
        this.docstatus,
        this.idx,
        this.nameOrBusinessName,
        this.acronym,
        this.status,
        this.naturalPerson,
        this.legalEntity,
        this.legalForm,
        this.latitude,
        this.longitude,
        this.rccmTradeAndPersonalPropertyCreditRegister,
        this.telephone,
        this.email,
        this.postalAddress,
        this.nccTaxpayerAccountNumber,
        this.nonExistentNcc,
        this.managerTelephone,
        this.existingNcc,
        this.nccForgotten,
        this.uniqueLandIdentifierOfIvoryCoast,
        this.pada,
        this.natureOfPremises,
        this.annualRentalValue,
        this.occupationType,
        this.lastNameAndFirstName,
        this.ncc,
        this.shareholderTelephone,
        this.shareholderEmail,
        this.shareCapital,
        this.startOfActivity,
        this.mainActivity,
        this.detailsOfTheMainActivity,
        this.secondaryActivities,
        this.detailsOfSecondaryActivities,
        this.numberOfEstablishments,
        this.numberOfEmployees,
        this.turnover,
        this.taxRegime,
        this.observations,
        this.photosAndDocuments,
        this.secondaryEstablishments,
        this.serviceMap});

  GetAllSurveyData.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    docstatus = json['docstatus'].toString();
    idx = json['idx'].toString();
    nameOrBusinessName = json['name_or_business_name'];
    acronym = json['acronym'];
    status = json['status'];
    naturalPerson = json['natural_person'];
    legalEntity = json['legal_entity'];
    legalForm = json['legal_form'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    rccmTradeAndPersonalPropertyCreditRegister =
    json['rccm_trade_and_personal_property_credit_register'];
    telephone = json['telephone'];
    email = json['email'];
    postalAddress = json['postal_address'];
    nccTaxpayerAccountNumber = json['ncc_taxpayer_account_number'].toString();
    nonExistentNcc = json['non_existent_ncc'];
    managerTelephone = json['manager_telephone'];
    existingNcc = json['existing_ncc'];
    nccForgotten = json['ncc_forgotten'];
    uniqueLandIdentifierOfIvoryCoast =
    json['unique_land_identifier_of_ivory_coast'];
    pada = json['pada'];
    natureOfPremises = json['nature_of_premises'];
    annualRentalValue = json['annual_rental_value'].toString();
    occupationType = json['occupation_type'];
    lastNameAndFirstName = json['last_name_and_first_name'];
    ncc = json['ncc'];
    shareholderTelephone = json['shareholder_telephone'];
    shareholderEmail = json['shareholder_email'];
    shareCapital = json['share_capital'].toString();
    startOfActivity = json['start_of_activity'];
    mainActivity = json['main_activity'];
    detailsOfTheMainActivity = json['details_of_the_main_activity'];
    secondaryActivities = json['secondary_activities'].toString();
    detailsOfSecondaryActivities = json['details_of_secondary_activities'];
    numberOfEstablishments = json['number_of_establishments'].toString();
    numberOfEmployees = json['number_of_employees'].toString();
    turnover = json['turnover'].toString();
    taxRegime = json['tax_regime'];
    observations = json['observations'];
    photosAndDocuments = json['photos_and_documents'];
    secondaryEstablishments = json['secondary_establishments'];
    serviceMap = json['service_map'];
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
    data['name_or_business_name'] = nameOrBusinessName;
    data['acronym'] = acronym;
    data['status'] = status;
    data['natural_person'] = naturalPerson;
    data['legal_entity'] = legalEntity;
    data['legal_form'] = legalForm;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['rccm_trade_and_personal_property_credit_register'] =
        rccmTradeAndPersonalPropertyCreditRegister;
    data['telephone'] = telephone;
    data['email'] = email;
    data['postal_address'] = postalAddress;
    data['ncc_taxpayer_account_number'] = nccTaxpayerAccountNumber;
    data['non_existent_ncc'] = nonExistentNcc;
    data['manager_telephone'] = managerTelephone;
    data['existing_ncc'] = existingNcc;
    data['ncc_forgotten'] = nccForgotten;
    data['unique_land_identifier_of_ivory_coast'] =
        uniqueLandIdentifierOfIvoryCoast;
    data['pada'] = pada;
    data['nature_of_premises'] = natureOfPremises;
    data['annual_rental_value'] = annualRentalValue;
    data['occupation_type'] = occupationType;
    data['last_name_and_first_name'] = lastNameAndFirstName;
    data['ncc'] = ncc;
    data['shareholder_telephone'] = shareholderTelephone;
    data['shareholder_email'] = shareholderEmail;
    data['share_capital'] = shareCapital;
    data['start_of_activity'] = startOfActivity;
    data['main_activity'] = mainActivity;
    data['details_of_the_main_activity'] = detailsOfTheMainActivity;
    data['secondary_activities'] = secondaryActivities;
    data['details_of_secondary_activities'] = detailsOfSecondaryActivities;
    data['number_of_establishments'] = numberOfEstablishments;
    data['number_of_employees'] = numberOfEmployees;
    data['turnover'] = turnover;
    data['tax_regime'] = taxRegime;
    data['observations'] = observations;
    data['photos_and_documents'] = photosAndDocuments;
    data['secondary_establishments'] = secondaryEstablishments;
    data['service_map'] = serviceMap;
    return data;
  }
}
