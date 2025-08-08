// import 'package:flutter/foundation.dart';
// import 'package:flutter_map/flutter_map.dart';
//
// class CustomCachedTileProvider extends TileProvider {
//   final Map<String, CachedTile> _cache = {};
//
//   @override
//   Future<Uint8List?> getTile(int x, int y, int zoom) async {
//     final cacheKey = '$zoom-$x-$y';
//     if (_cache.containsKey(cacheKey)) {
//       return _cache[cacheKey]!.image;
//     }
//     return null; // If not found, tile is not cached
//   }
//
//   @override
//   Future<void> setTile(int x, int y, int zoom, Uint8List image) async {
//     final cacheKey = '$zoom-$x-$y';
//     _cache[cacheKey] = CachedTile(image);
//   }
// }
//
// class CachedTile {
//   final Uint8List image;
//
//   CachedTile(this.image);
// }
