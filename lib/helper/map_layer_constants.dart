
import '../generated/assets.dart';

enum MapStyleType { defaultMap, satellite, transport, terrain, hiking }

class MapLayer{

  static const Map<MapStyleType, Map<String, dynamic>> tileLayers = {
    MapStyleType.defaultMap:{
      'name': 'Carte par défaut',
      'url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      'image': Assets.defaultImage
    },
    MapStyleType.satellite:{
      'name': 'Satellite',
      'url': 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}',
      'image': Assets.satelliteImage
    },
    MapStyleType.transport:{
      'name': 'Transport',
      'url': 'https://tile.memomaps.de/tilegen/{z}/{x}/{y}.png',
      'image': Assets.transportImage
    },
    MapStyleType.terrain:{
      'name': 'Terrain',
      'url' : 'https://mt1.google.com/vt/lyrs=p&x={x}&y={y}&z={z}',
      // 'url': 'https://tile.opentopomap.org/{z}/{x}/{y}.png',
      'image': Assets.terrainImage
    },
  MapStyleType.hiking:{
      'name': 'randonnée',
      'url': 'https://tile.osm.ch/osm-swiss-style/{z}/{x}/{y}.png',
      'image': Assets.hikingImage
    },
  };
}