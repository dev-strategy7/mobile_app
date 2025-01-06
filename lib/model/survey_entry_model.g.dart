// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'survey_entry_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SurveyEntryModelAdapter extends TypeAdapter<SurveyEntryModel> {
  @override
  final int typeId = 13;

  @override
  SurveyEntryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SurveyEntryModel(
      data: (fields[0] as List)
          .map((dynamic e) => (e as Map).cast<dynamic, dynamic>())
          .toList(),
      status: fields[1] as String?,
      cadName: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SurveyEntryModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.data)
      ..writeByte(1)
      ..write(obj.status)
      ..writeByte(2)
      ..write(obj.cadName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurveyEntryModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
