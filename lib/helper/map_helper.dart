import 'package:flutter/cupertino.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class MapHelper {
  Future<bool> checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();

    // Request permission if not already granted
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    // Check if permission is permanently denied
    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permissions are permanently denied.');
      return false;
    }

    // Return true if permission is granted
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<LatLng>getCurrentLocation() async {
    Position position = await Geolocator.getCurrentPosition(

        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high));
    print(position);
    return LatLng(position.latitude, position.longitude);
    // print(position);
    // return GeoPoint(latitude: position.latitude, longitude: position.longitude);
  }

  Future<Placemark?> getAddressFromLatLng(
      double latitude, double longitude) async {
    try {
      // Reverse geocoding: get list of placemarks from lat-long
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);

      // Select the first placemark
      Placemark place = placemarks[0];

      return place;
    } catch (e) {
      rethrow;
    }
  }
}
