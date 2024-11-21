// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'enterprise_legal_form_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EnterPriseLegalFormAdapter extends TypeAdapter<EnterPriseLegalForm> {
  @override
  final int typeId = 6;

  @override
  EnterPriseLegalForm read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EnterPriseLegalForm(
      data: (fields[0] as List?)?.cast<EnterPriseLegalFormData>(),
    );
  }

  @override
  void write(BinaryWriter writer, EnterPriseLegalForm obj) {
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
      other is EnterPriseLegalFormAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EnterPriseLegalFormDataAdapter
    extends TypeAdapter<EnterPriseLegalFormData> {
  @override
  final int typeId = 7;

  @override
  EnterPriseLegalFormData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EnterPriseLegalFormData(
      name: fields[0] as String?,
      libel: fields[1] as String?,
      code: fields[2] as String?,
      typeId: fields[3] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, EnterPriseLegalFormData obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.libel)
      ..writeByte(2)
      ..write(obj.code)
      ..writeByte(3)
      ..write(obj.typeId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnterPriseLegalFormDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
