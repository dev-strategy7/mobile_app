import 'package:hive_flutter/hive_flutter.dart';

part "enterprise_data_model.g.dart";

class EnterPriseDetailData {
  List<EnterPrise>? data;

  EnterPriseDetailData({this.data});

  EnterPriseDetailData.fromJson(json) {
    if (json['data'] != null) {
      data = <EnterPrise>[];
      json['data'].forEach((v) {
        data!.add(EnterPrise.fromJson(v));
      });
    }
    if (json['message'] != null) {
      data = <EnterPrise>[];
      json['message'].forEach((v) {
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

@HiveType(typeId: 14)
class EnterPrise {
  @HiveField(0)
  String? name;

  @HiveField(1)
  String? owner;

  @HiveField(2)
  String? creation;

  @HiveField(3)
  String? modified;

  @HiveField(4)
  String? modifiedBy;

  @HiveField(5)
  String? docstatus;

  @HiveField(6)
  String? idx;

  @HiveField(7)
  String? nameOrBusinessName;

  @HiveField(8)
  String? acronym;

  @HiveField(9)
  String? enterpriseCreationTime;

  @HiveField(10)
  String? legalPerson;

  @HiveField(11)
  String? legalEntity;

  @HiveField(12)
  String? legalForm;

  @HiveField(13)
  String? rccmTradeAndPersonalPropertyCreditRegister;

  @HiveField(14)
  String? telephone;

  @HiveField(15)
  String? email;

  @HiveField(16)
  String? postalAddress;

  @HiveField(17)
  String? nccTaxpayerAccountNumber;

  @HiveField(18)
  String? managerTelephone;

  @HiveField(19)
  String? nccTan;

  @HiveField(20)
  String? uniqueLandIdentifierOfIvoryCoast;

  @HiveField(21)
  String? pada;

  @HiveField(22)
  String? natureOfPremises;

  @HiveField(23)
  String? annualRentalValue;

  @HiveField(24)
  String? occupationType;

  @HiveField(25)
  String? shareholderOrPartner;

  @HiveField(26)
  String? ownerNameAndSurname;

  @HiveField(27)
  String? ncc;

  @HiveField(28)
  String? shareholderOwner;

  @HiveField(29)
  String? telephoneOfTheOwner;

  @HiveField(30)
  String? ownerEmail;

  @HiveField(31)
  String? shareCapital;

  @HiveField(32)
  String? startOfActivity;

  @HiveField(33)
  String? activityType;

  @HiveField(34)
  String? mainActivity;

  @HiveField(35)
  String? detailsOfTheMainActivity;

  @HiveField(36)
  String? secondaryActivities;

  @HiveField(37)
  String? detailsOfSecondaryActivities;

  @HiveField(38)
  String? numberOfEstablishments;

  @HiveField(39)
  String? numberOfEmployees;

  @HiveField(40)
  String? turnover;

  @HiveField(41)
  String? taxRegime;

  @HiveField(42)
  String? observations;

  @HiveField(43)
  String? photosAndDocuments;

  @HiveField(44)
  String? secondaryEstablishments;

  @HiveField(45)
  String? cadastralParent;

  @HiveField(46)
  String? noOfSecondaryActivities;

  @HiveField(47)
  bool? isModified;

  @HiveField(48)
  String? taxpayerType;

  @HiveField(49)
  List<EnterpriseSecondaryActivities>? enterpriseSecondaryActivities;

  @HiveField(50)
  List<Establishments>? establishments;

  @HiveField(51)
  List<dynamic>? files;

  @HiveField(52)
  String? areYouTheOwner;

  @HiveField(53)
  String? titleDeed;
  @HiveField(54)
  String? toSpecify;


  String? status;

  EnterPrise(
      {this.name,
      this.owner,
      this.creation,
        this.titleDeed,
      this.modified,
      this.modifiedBy,
        this.toSpecify,
      this.docstatus,
        this.areYouTheOwner,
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
      this.noOfSecondaryActivities,
      this.isModified,
      this.taxpayerType,
      this.files,
      this.status});

  EnterPrise.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    status = json['status'];
    owner = json['owner'];
    creation = json['creation'];
    toSpecify=json['to_specify'];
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
    titleDeed=json['title_deed'];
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
    isModified = json['isModified'];
    noOfSecondaryActivities = "${json['number_of_secondary_activities']}";
    taxpayerType = json['taxpayer_type'];
    files = json['files'];
    areYouTheOwner=json['are_you_the_owner'];
    if (json['enterprise_secondary_activities'] != null) {
      enterpriseSecondaryActivities = <EnterpriseSecondaryActivities>[];
      json['enterprise_secondary_activities'].forEach((v) {
        enterpriseSecondaryActivities!
            .add(EnterpriseSecondaryActivities.fromJson(v));
      });
    }
    if (json['establishments'] != null) {
      establishments = <Establishments>[];
      json['establishments'].forEach((v) {
        establishments!.add(Establishments.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['owner'] = owner;
    data['status'] = status;
    data['creation'] = creation;
    data['modified'] = modified;
    data['modified_by'] = modifiedBy;
    data['docstatus'] = docstatus;
    data['to_specify']=toSpecify;
    data['idx'] = idx;
    data['title_deed']=titleDeed;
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
    data['number_of_secondary_activities'] = noOfSecondaryActivities;
    data['isModified'] = isModified;
    data['taxpayer_type'] = taxpayerType;
    data['files'] = files;
    data['are_you_the_owner']=areYouTheOwner;
    if (enterpriseSecondaryActivities != null) {
      data['enterprise_secondary_activities'] =
          enterpriseSecondaryActivities!.map((v) => v.toJson()).toList();
    }
    if (establishments != null) {
      data['establishments'] = establishments!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}

class EnterpriseSecondaryActivities {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  int? docstatus;
  int? idx;
  String? nameOfSecondaryActivities;
  String? detailsOfSecondaryActivities;
  String? isDataAdded;
  String? parent;
  String? parentfield;
  String? parenttype;
  String? doctype;

  EnterpriseSecondaryActivities(
      {this.name,
      this.owner,
      this.creation,
      this.modified,
      this.modifiedBy,
      this.docstatus,
      this.idx,
      this.nameOfSecondaryActivities,
      this.detailsOfSecondaryActivities,
      this.isDataAdded,
      this.parent,
      this.parentfield,
      this.parenttype,
      this.doctype});

  EnterpriseSecondaryActivities.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    docstatus = json['docstatus'];
    idx = json['idx'];
    nameOfSecondaryActivities = json['name_of_secondary_activities'];
    detailsOfSecondaryActivities = json['details_of_secondary_activities'];
    isDataAdded = json['is_data_added'];
    parent = json['parent'];
    parentfield = json['parentfield'];
    parenttype = json['parenttype'];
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
    data['name_of_secondary_activities'] = nameOfSecondaryActivities;
    data['details_of_secondary_activities'] = detailsOfSecondaryActivities;
    data['is_data_added'] = isDataAdded;
    data['parent'] = parent;
    data['parentfield'] = parentfield;
    data['parenttype'] = parenttype;
    data['doctype'] = doctype;
    return data;
  }
}

class Establishments {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  int? docstatus;
  int? idx;
  String? nameOfEstablishment;
  String? locationOfEstablishment;
  String? isDataAdded;
  String? parent;
  String? parentfield;
  String? parenttype;
  String? doctype;

  Establishments(
      {this.name,
      this.owner,
      this.creation,
      this.modified,
      this.modifiedBy,
      this.docstatus,
      this.idx,
      this.nameOfEstablishment,
      this.locationOfEstablishment,
      this.isDataAdded,
      this.parent,
      this.parentfield,
      this.parenttype,
      this.doctype});

  Establishments.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    owner = json['owner'];
    creation = json['creation'];
    modified = json['modified'];
    modifiedBy = json['modified_by'];
    docstatus = json['docstatus'];
    idx = json['idx'];
    nameOfEstablishment = json['name_of_establishment'];
    locationOfEstablishment = json['location_of_establishment'];
    isDataAdded = json['is_data_added'];
    parent = json['parent'];
    parentfield = json['parentfield'];
    parenttype = json['parenttype'];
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
    data['name_of_establishment'] = nameOfEstablishment;
    data['location_of_establishment'] = locationOfEstablishment;
    data['is_data_added'] = isDataAdded;
    data['parent'] = parent;
    data['parentfield'] = parentfield;
    data['parenttype'] = parenttype;
    data['doctype'] = doctype;
    return data;
  }
}
