// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'marker_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MapMarkerModelAdapter extends TypeAdapter<MapMarkerModel> {
  @override
  final int typeId = 18;

  @override
  MapMarkerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MapMarkerModel(
      name: fields[0] as String,
      latitude: fields[1] as double,
      longitude: fields[2] as double,
      status: fields[3] as String,
      cadastralParent: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MapMarkerModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.latitude)
      ..writeByte(2)
      ..write(obj.longitude)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.cadastralParent);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MapMarkerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MarkerTileAdapter extends TypeAdapter<MarkerTile> {
  @override
  final int typeId = 19;

  @override
  MarkerTile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MarkerTile(
      fields[0] as int,
      fields[1] as int,
      fields[2] as int,
      (fields[3] as List).cast<MapMarkerModel>(),
    );
  }

  @override
  void write(BinaryWriter writer, MarkerTile obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.z)
      ..writeByte(1)
      ..write(obj.x)
      ..writeByte(2)
      ..write(obj.y)
      ..writeByte(3)
      ..write(obj.markers);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MarkerTileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
