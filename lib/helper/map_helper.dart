import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class MapHelper {
  Future<void> checkLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
  }

  Future<LatLng> getCurrentLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        locationSettings:
        const LocationSettings(accuracy: LocationAccuracy.high));
    return LatLng(position.latitude, position.longitude);
    // print(position);
    // return GeoPoint(latitude: position.latitude, longitude: position.longitude);
  }

  Future<Placemark?> getAddressFromLatLng(double latitude,
      double longitude) async {
    try {
      // Reverse geocoding: get list of placemarks from lat-long
      List<Placemark> placemarks = await placemarkFromCoordinates(
          latitude, longitude);

      // Select the first placemark
      Placemark place = placemarks[0];

      // Construct the full address from the Placemark object
      String fullAddress = "${place.name}, ${place.locality}, "
          "${place.administrativeArea}, ${place.country}, ${place.postalCode}";

      return place;
    } catch (e) {
      print(e);
    }
    return null;
  }
}