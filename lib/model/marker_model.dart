import 'package:hive/hive.dart';

part 'marker_model.g.dart';

@HiveType(typeId: 18)
class MapMarkerModel extends HiveObject {
  @HiveField(0)
  final String name; // Unique identifier

  @HiveField(1)
  final double latitude;

  @HiveField(2)
  final double longitude;

  @HiveField(3)
  final String status; // survey status or metadata
  @HiveField(4)
  final String? cadastralParent; // Add this field for the tap functionality

  MapMarkerModel(
      {required this.name,
      required this.latitude,
      required this.longitude,
      required this.status,
      required this.cadastralParent});

  Map<String, dynamic> toJson() => {
        'name': name,
        'latitude': latitude,
        'longitude': longitude,
        'status': status,
        'cadastralParent': cadastralParent
      };

  factory MapMarkerModel.fromJson(Map<String, dynamic> json) => MapMarkerModel(
      name: json['name'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      status: json['status'],
      cadastralParent: json['cadastralParent']);
}

@HiveType(typeId: 19)
class MarkerTile {
  @HiveField(0)
  final int z;
  @HiveField(1)
  final int x;
  @HiveField(2)
  final int y;
  @HiveField(3)
  final List<MapMarkerModel> markers;

  MarkerTile(this.z, this.x, this.y, this.markers);
}
