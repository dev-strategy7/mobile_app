// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cadestral_survey_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CadestralSurveyDataAdapter extends TypeAdapter<CadestralSurveyData> {
  @override
  final int typeId = 8;

  @override
  CadestralSurveyData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CadestralSurveyData(
      data: (fields[0] as List?)?.cast<CadastralData>(),
    );
  }

  @override
  void write(BinaryWriter writer, CadestralSurveyData obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.data);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CadestralSurveyDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CadastralDataAdapter extends TypeAdapter<CadastralData> {
  @override
  final int typeId = 9;

  @override
  CadastralData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CadastralData(
      name: fields[0] as String?,
      owner: fields[1] as String?,
      creation: fields[2] as String?,
      modified: fields[3] as String?,
      modifiedBy: fields[4] as String?,
      docstatus: fields[5] as int?,
      idx: fields[6] as int?,
      section: fields[7] as String?,
      ilots: fields[8] as String?,
      lots: fields[9] as String?,
      cadastralParcel: fields[10] as String?,
      cadastralParcelAddress: fields[11] as String?,
      user: fields[12] as String?,
      latitude: fields[13] as String?,
      createdDatetime: fields[14] as String?,
      longitude: fields[15] as String?,
      status: fields[16] as String?,
      survey: fields[17] as String?,
      region: fields[18] as String?,
      municipality: fields[19] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CadastralData obj) {
    writer
      ..writeByte(20)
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
      ..write(obj.section)
      ..writeByte(8)
      ..write(obj.ilots)
      ..writeByte(9)
      ..write(obj.lots)
      ..writeByte(10)
      ..write(obj.cadastralParcel)
      ..writeByte(11)
      ..write(obj.cadastralParcelAddress)
      ..writeByte(12)
      ..write(obj.user)
      ..writeByte(13)
      ..write(obj.latitude)
      ..writeByte(14)
      ..write(obj.createdDatetime)
      ..writeByte(15)
      ..write(obj.longitude)
      ..writeByte(16)
      ..write(obj.status)
      ..writeByte(17)
      ..write(obj.survey)
      ..writeByte(18)
      ..write(obj.region)
      ..writeByte(19)
      ..write(obj.municipality);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CadastralDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
