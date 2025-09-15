// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'absent_of_activity_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AbsentOfActivityAdapter extends TypeAdapter<AbsentOfActivity> {
  @override
  final int typeId = 20;

  @override
  AbsentOfActivity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AbsentOfActivity(
      doctype: fields[0] as String,
      name: fields[1] as String,
      detail: fields[2] as ParcelDetail?,
      files: (fields[3] as List).cast<FileAttachment>(),
    );
  }

  @override
  void write(BinaryWriter writer, AbsentOfActivity obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.doctype)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.detail)
      ..writeByte(3)
      ..write(obj.files);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AbsentOfActivityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ParcelDetailAdapter extends TypeAdapter<ParcelDetail> {
  @override
  final int typeId = 21;

  @override
  ParcelDetail read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ParcelDetail(
      isAbsenceOfEconomicActivity: fields[0] as String,
      details: fields[1] as String,
      status: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ParcelDetail obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.isAbsenceOfEconomicActivity)
      ..writeByte(1)
      ..write(obj.details);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ParcelDetailAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FileAttachmentAdapter extends TypeAdapter<FileAttachment> {
  @override
  final int typeId = 22;

  @override
  FileAttachment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FileAttachment(
      fileName: fields[0] as String,
      fileData: fields[1] as String,
    );
  }

  @override
  void write(BinaryWriter writer, FileAttachment obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.fileName)
      ..writeByte(1)
      ..write(obj.fileData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FileAttachmentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
