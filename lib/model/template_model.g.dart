// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'template_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EnterPriseDataAdapter extends TypeAdapter<EnterPriseData> {
  @override
  final int typeId = 0;

  @override
  EnterPriseData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EnterPriseData(
      formPostData: (fields[1] as Map?)?.cast<String, dynamic>(),
      companyName: fields[0] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, EnterPriseData obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.companyName)
      ..writeByte(1)
      ..write(obj.formPostData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnterPriseDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TemplateAdapter extends TypeAdapter<Template> {
  @override
  final int typeId = 1;

  @override
  Template read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Template(
      data: fields[1] as TemplateDocs?,
      customTemplateData: (fields[2] as List?)?.cast<CustomTemplateData>(),
      id: fields[0] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, Template obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.data)
      ..writeByte(2)
      ..write(obj.customTemplateData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TemplateDocsAdapter extends TypeAdapter<TemplateDocs> {
  @override
  final int typeId = 2;

  @override
  TemplateDocs read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TemplateDocs(
      docs: (fields[0] as List?)?.cast<TemplateData>(),
    );
  }

  @override
  void write(BinaryWriter writer, TemplateDocs obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.docs);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateDocsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CustomTemplateDataAdapter extends TypeAdapter<CustomTemplateData> {
  @override
  final int typeId = 3;

  @override
  CustomTemplateData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomTemplateData(
      fieldName: fields[0] as String?,
      fields: (fields[1] as List?)?.cast<Fields>(),
    );
  }

  @override
  void write(BinaryWriter writer, CustomTemplateData obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.fieldName)
      ..writeByte(1)
      ..write(obj.fields);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomTemplateDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TemplateDataAdapter extends TypeAdapter<TemplateData> {
  @override
  final int typeId = 4;

  @override
  TemplateData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TemplateData(
      fields: (fields[0] as List?)?.cast<Fields>(),
      mMessages: (fields[1] as Map?)?.cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, TemplateData obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.fields)
      ..writeByte(1)
      ..write(obj.mMessages);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TemplateDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FieldsAdapter extends TypeAdapter<Fields> {
  @override
  final int typeId = 5;

  @override
  Fields read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Fields(
      fieldName: fields[0] as String?,
      label: fields[1] as String?,
      fieldType: fields[2] as String?,
      hidden: fields[3] as int?,
      required: fields[4] as int?,
      readOnly: fields[5] as int?,
      docType: fields[6] as String?,
      options: (fields[7] as List?)?.cast<String>(),
      description: fields[8] as String?,
      enterPriseLegalForm: fields[9] as EnterPriseLegalForm?,
      templateTableData: fields[10] as TemplateDocs?,
    );
  }

  @override
  void write(BinaryWriter writer, Fields obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.fieldName)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.fieldType)
      ..writeByte(3)
      ..write(obj.hidden)
      ..writeByte(4)
      ..write(obj.required)
      ..writeByte(5)
      ..write(obj.readOnly)
      ..writeByte(6)
      ..write(obj.docType)
      ..writeByte(7)
      ..write(obj.options)
      ..writeByte(8)
      ..write(obj.description)
      ..writeByte(9)
      ..write(obj.enterPriseLegalForm)
      ..writeByte(10)
      ..write(obj.templateTableData);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FieldsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
