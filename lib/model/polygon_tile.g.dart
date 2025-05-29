// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'polygon_tile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PolygonTileAdapter extends TypeAdapter<PolygonTile> {
  @override
  final int typeId = 15;

  @override
  PolygonTile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PolygonTile(
      fields[0] as int,
      fields[1] as int,
      fields[2] as int,
      (fields[3] as List).cast<LabeledPolygon>(),
      (fields[4] as List).cast<double>(),
    );
  }

  @override
  void write(BinaryWriter writer, PolygonTile obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.zoom)
      ..writeByte(1)
      ..write(obj.x)
      ..writeByte(2)
      ..write(obj.y)
      ..writeByte(3)
      ..write(obj.polygons)
      ..writeByte(4)
      ..write(obj.bounds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PolygonTileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LatLngPointAdapter extends TypeAdapter<LatLngPoint> {
  @override
  final int typeId = 16;

  @override
  LatLngPoint read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LatLngPoint(
      fields[0] as double,
      fields[1] as double,
    );
  }

  @override
  void write(BinaryWriter writer, LatLngPoint obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.lat)
      ..writeByte(1)
      ..write(obj.lng);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatLngPointAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class LabeledPolygonAdapter extends TypeAdapter<LabeledPolygon> {
  @override
  final int typeId = 17;

  @override
  LabeledPolygon read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LabeledPolygon(
      points: (fields[0] as List).cast<LatLngPoint>(),
      label: fields[1] as String,
      color: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, LabeledPolygon obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.points)
      ..writeByte(1)
      ..write(obj.label)
      ..writeByte(2)
      ..write(obj.color);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LabeledPolygonAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
