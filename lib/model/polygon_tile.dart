import 'package:hive/hive.dart';
import 'package:latlong2/latlong.dart';

part 'polygon_tile.g.dart';

@HiveType(typeId: 15)
class PolygonTile extends HiveObject {
  @HiveField(0)
  int zoom;

  @HiveField(1)
  int x;

  @HiveField(2)
  int y;

  @HiveField(3)
  List<LabeledPolygon> polygons;

  @HiveField(4)
  List<double> bounds; // [minLat, minLng, maxLat, maxLng]

  PolygonTile(this.zoom, this.x, this.y, this.polygons, this.bounds);
}



@HiveType(typeId: 16)
class LatLngPoint {
  @HiveField(0)
  double lat;

  @HiveField(1)
  double lng;

  LatLngPoint(this.lat, this.lng);

  LatLng toLatLng() => LatLng(lat, lng);
}

@HiveType(typeId: 17)
class LabeledPolygon {
  @HiveField(0)
  final List<LatLngPoint> points;
  @HiveField(1)
  final String label;
  @HiveField(2)
  final String color;

  LabeledPolygon({
    required this.points,
    required this.label,
    required this.color,
  });
}
