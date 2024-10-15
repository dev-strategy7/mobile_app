// import 'package:flutter/material.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
//
// class CustomTileProvider extends TileProvider {
//   CustomTileProvider({
//     // Suitably initialise your own custom properties
//     super.headers, // Accept a `Map` of custom HTTP headers
//   })
//   @override
//   bool get supportsCancelLoading => true;
//
//   @override
//   ImageProvider getImageWithCancelLoadingSupport(
//       TileCoordinates coordinates,
//       TileLayer options,
//       Future<void> cancelLoading,
//       ) =>
//       CancellableNetworkTileProvider(
//         url: getTileUrl(coordinates, options),
//         fallbackUrl: getTileFallbackUrl(coordinates, options),
//         cancelLoading: cancelLoading,
//         tileProvider: this,
//       );
// }