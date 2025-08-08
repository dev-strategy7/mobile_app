// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enterprise_data_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EnterPriseAdapter extends TypeAdapter<EnterPrise> {
  @override
  final int typeId = 14;

  @override
  EnterPrise read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EnterPrise(
      name: fields[0] as String?,
      owner: fields[1] as String?,
      creation: fields[2] as String?,
      titleDeed: fields[53] as String?,
      modified: fields[3] as String?,
      modifiedBy: fields[4] as String?,
      toSpecify: fields[54] as String?,
      docstatus: fields[5] as String?,
      areYouTheOwner: fields[52] as String?,
      idx: fields[6] as String?,
      nameOrBusinessName: fields[7] as String?,
      acronym: fields[8] as String?,
      enterpriseCreationTime: fields[9] as String?,
      legalPerson: fields[10] as String?,
      legalEntity: fields[11] as String?,
      legalForm: fields[12] as String?,
      rccmTradeAndPersonalPropertyCreditRegister: fields[13] as String?,
      telephone: fields[14] as String?,
      email: fields[15] as String?,
      postalAddress: fields[16] as String?,
      nccTaxpayerAccountNumber: fields[17] as String?,
      managerTelephone: fields[18] as String?,
      nccTan: fields[19] as String?,
      uniqueLandIdentifierOfIvoryCoast: fields[20] as String?,
      pada: fields[21] as String?,
      natureOfPremises: fields[22] as String?,
      annualRentalValue: fields[23] as String?,
      occupationType: fields[24] as String?,
      shareholderOrPartner: fields[25] as String?,
      ownerNameAndSurname: fields[26] as String?,
      ncc: fields[27] as String?,
      shareholderOwner: fields[28] as String?,
      telephoneOfTheOwner: fields[29] as String?,
      ownerEmail: fields[30] as String?,
      shareCapital: fields[31] as String?,
      startOfActivity: fields[32] as String?,
      activityType: fields[33] as String?,
      mainActivity: fields[34] as String?,
      detailsOfTheMainActivity: fields[35] as String?,
      secondaryActivities: fields[36] as String?,
      detailsOfSecondaryActivities: fields[37] as String?,
      numberOfEstablishments: fields[38] as String?,
      numberOfEmployees: fields[39] as String?,
      turnover: fields[40] as String?,
      taxRegime: fields[41] as String?,
      observations: fields[42] as String?,
      photosAndDocuments: fields[43] as String?,
      secondaryEstablishments: fields[44] as String?,
      cadastralParent: fields[45] as String?,
      noOfSecondaryActivities: fields[46] as String?,
      isModified: fields[47] as bool?,
      taxpayerType: fields[48] as String?,
      files: (fields[51] as List?)?.cast<dynamic>(),
    )
      ..enterpriseSecondaryActivities =
          (fields[49] as List?)?.cast<EnterpriseSecondaryActivities>()
      ..establishments = (fields[50] as List?)?.cast<Establishments>();
  }

  @override
  void write(BinaryWriter writer, EnterPrise obj) {
    writer
      ..writeByte(55)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.owner)
      ..writeByte(2)
      ..write(obj.creation)
      ..writeByte(3)
      ..write(obj.modified)
      ..writeByte(4)
      ..write(obj.modifiedBy)
      ..writeByte(5)
      ..write(obj.docstatus)
      ..writeByte(6)
      ..write(obj.idx)
      ..writeByte(7)
      ..write(obj.nameOrBusinessName)
      ..writeByte(8)
      ..write(obj.acronym)
      ..writeByte(9)
      ..write(obj.enterpriseCreationTime)
      ..writeByte(10)
      ..write(obj.legalPerson)
      ..writeByte(11)
      ..write(obj.legalEntity)
      ..writeByte(12)
      ..write(obj.legalForm)
      ..writeByte(13)
      ..write(obj.rccmTradeAndPersonalPropertyCreditRegister)
      ..writeByte(14)
      ..write(obj.telephone)
      ..writeByte(15)
      ..write(obj.email)
      ..writeByte(16)
      ..write(obj.postalAddress)
      ..writeByte(17)
      ..write(obj.nccTaxpayerAccountNumber)
      ..writeByte(18)
      ..write(obj.managerTelephone)
      ..writeByte(19)
      ..write(obj.nccTan)
      ..writeByte(20)
      ..write(obj.uniqueLandIdentifierOfIvoryCoast)
      ..writeByte(21)
      ..write(obj.pada)
      ..writeByte(22)
      ..write(obj.natureOfPremises)
      ..writeByte(23)
      ..write(obj.annualRentalValue)
      ..writeByte(24)
      ..write(obj.occupationType)
      ..writeByte(25)
      ..write(obj.shareholderOrPartner)
      ..writeByte(26)
      ..write(obj.ownerNameAndSurname)
      ..writeByte(27)
      ..write(obj.ncc)
      ..writeByte(28)
      ..write(obj.shareholderOwner)
      ..writeByte(29)
      ..write(obj.telephoneOfTheOwner)
      ..writeByte(30)
      ..write(obj.ownerEmail)
      ..writeByte(31)
      ..write(obj.shareCapital)
      ..writeByte(32)
      ..write(obj.startOfActivity)
      ..writeByte(33)
      ..write(obj.activityType)
      ..writeByte(34)
      ..write(obj.mainActivity)
      ..writeByte(35)
      ..write(obj.detailsOfTheMainActivity)
      ..writeByte(36)
      ..write(obj.secondaryActivities)
      ..writeByte(37)
      ..write(obj.detailsOfSecondaryActivities)
      ..writeByte(38)
      ..write(obj.numberOfEstablishments)
      ..writeByte(39)
      ..write(obj.numberOfEmployees)
      ..writeByte(40)
      ..write(obj.turnover)
      ..writeByte(41)
      ..write(obj.taxRegime)
      ..writeByte(42)
      ..write(obj.observations)
      ..writeByte(43)
      ..write(obj.photosAndDocuments)
      ..writeByte(44)
      ..write(obj.secondaryEstablishments)
      ..writeByte(45)
      ..write(obj.cadastralParent)
      ..writeByte(46)
      ..write(obj.noOfSecondaryActivities)
      ..writeByte(47)
      ..write(obj.isModified)
      ..writeByte(48)
      ..write(obj.taxpayerType)
      ..writeByte(49)
      ..write(obj.enterpriseSecondaryActivities)
      ..writeByte(50)
      ..write(obj.establishments)
      ..writeByte(51)
      ..write(obj.files)
      ..writeByte(52)
      ..write(obj.areYouTheOwner)
      ..writeByte(53)
      ..write(obj.titleDeed)
      ..writeByte(54)
      ..write(obj.toSpecify);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnterPriseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
