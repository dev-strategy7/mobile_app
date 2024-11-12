import 'package:survey_app/model/template_model.dart';

class EnterPriseDetailData {
  List<EnterPrise>? data;

  EnterPriseDetailData({this.data});

  EnterPriseDetailData.fromJson(Map<String, dynamic> json) {
    if (json['data'] != String) {
      data = <EnterPrise>[];
      json['data'].forEach((v) {
        data!.add(EnterPrise.fromJson(v));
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



class EnterPrise {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  String? docstatus;
  String? idx;
  String? nameOrBusinessName;
  String? acronym;
  String? enterpriseCreationTime;
  String? legalPerson;
  String? legalEntity;
  String? legalForm;
  String? rccmTradeAndPersonalPropertyCreditRegister;
  String? telephone;
  String? email;
  String? postalAddress;
  String? nccTaxpayerAccountNumber;
  String? managerTelephone;
  String? nccTan;
  String? uniqueLandIdentifierOfIvoryCoast;
  String? pada;
  String? natureOfPremises;
  String? annualRentalValue;
  String? occupationType;
  String? shareholderOrPartner;
  String? ownerNameAndSurname;
  String? ncc;
  String? shareholderOwner;
  String? telephoneOfTheOwner;
  String? ownerEmail;
  String? shareCapital;
  String? startOfActivity;
  String? activityType;
  String? mainActivity;
  String? detailsOfTheMainActivity;
  String? secondaryActivities;
  String? noOfSecondaryActivities;
  String? detailsOfSecondaryActivities;
  String? numberOfEstablishments;
  String? numberOfEmployees;
  String? turnover;
  String? taxRegime;
  String? observations;
  String? photosAndDocuments;
  String? secondaryEstablishments;
  String? cadastralParent;

  EnterPrise(
      {this.name,
        this.owner,
        this.creation,
        this.modified,
        this.modifiedBy,
        this.docstatus,
        this.idx,
        this.nameOrBusinessName,
        this.acronym,
        this.enterpriseCreationTime,
        this.legalPerson,
        this.legalEntity,
        this.legalForm,
        this.rccmTradeAndPersonalPropertyCreditRegister,
        this.telephone,
        this.email,
        this.postalAddress,
        this.nccTaxpayerAccountNumber,
        this.managerTelephone,
        this.nccTan,
        this.uniqueLandIdentifierOfIvoryCoast,
        this.pada,
        this.natureOfPremises,
        this.annualRentalValue,
        this.occupationType,
        this.shareholderOrPartner,
        this.ownerNameAndSurname,
        this.ncc,
        this.shareholderOwner,
        this.telephoneOfTheOwner,
        this.ownerEmail,
        this.shareCapital,
        this.startOfActivity,
        this.activityType,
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
        this.cadastralParent,
        this.noOfSecondaryActivities
      });

  EnterPrise.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    docstatus = json['docstatus'].toString();
    idx = json['idx'].toString();
    nameOrBusinessName = json['name_or_business_name'];
    acronym = json['acronym'];
    enterpriseCreationTime = json['enterprise_creation_time'];
    legalPerson = json['legal_person'];
    legalEntity = json['legal_entity'];
    legalForm = json['legal_form'];
    rccmTradeAndPersonalPropertyCreditRegister =
    json['rccm_trade_and_personal_property_credit_register'];
    telephone = json['telephone'];
    email = json['email'];
    postalAddress = json['postal_address'];
    nccTaxpayerAccountNumber = json['ncc_taxpayer_account_number'];
    managerTelephone = json['manager_telephone'];
    nccTan = json['ncc_tan'];
    uniqueLandIdentifierOfIvoryCoast =
    json['unique_land_identifier_of_ivory_coast'];
    pada = json['pada'];
    natureOfPremises = json['nature_of_premises'];
    annualRentalValue = json['annual_rental_value'].toString();
    occupationType = json['occupation_type'];
    shareholderOrPartner = json['shareholder_or_partner'];
    ownerNameAndSurname = json['owner_name_and_surname'];
    ncc = json['ncc'];
    shareholderOwner = json['shareholder_owner'];
    telephoneOfTheOwner = json['telephone_of_the_owner'];
    ownerEmail = json['owner_email'];
    shareCapital = json['share_capital'].toString();
    startOfActivity = json['start_of_activity'];
    activityType = json['activity_type'];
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
    cadastralParent = json['cadastral_parent'];
    noOfSecondaryActivities="${json['number_of_secondary_activities']}";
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
    data['enterprise_creation_time'] = enterpriseCreationTime;
    data['legal_person'] = legalPerson;
    data['legal_entity'] = legalEntity;
    data['legal_form'] = legalForm;
    data['rccm_trade_and_personal_property_credit_register'] =
        rccmTradeAndPersonalPropertyCreditRegister;
    data['telephone'] = telephone;
    data['email'] = email;
    data['postal_address'] = postalAddress;
    data['ncc_taxpayer_account_number'] = nccTaxpayerAccountNumber;
    data['manager_telephone'] = managerTelephone;
    data['ncc_tan'] = nccTan;
    data['unique_land_identifier_of_ivory_coast'] =
        uniqueLandIdentifierOfIvoryCoast;
    data['pada'] = pada;
    data['nature_of_premises'] = natureOfPremises;
    data['annual_rental_value'] = annualRentalValue;
    data['occupation_type'] = occupationType;
    data['shareholder_or_partner'] = shareholderOrPartner;
    data['owner_name_and_surname'] = ownerNameAndSurname;
    data['ncc'] = ncc;
    data['shareholder_owner'] = shareholderOwner;
    data['telephone_of_the_owner'] = telephoneOfTheOwner;
    data['owner_email'] = ownerEmail;
    data['share_capital'] = shareCapital;
    data['start_of_activity'] = startOfActivity;
    data['activity_type'] = activityType;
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
    data['cadastral_parent'] = cadastralParent;
    data['number_of_secondary_activities']=noOfSecondaryActivities;
    return data;
  }
}
