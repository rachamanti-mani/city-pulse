import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/foundation.dart';
class LocationService {

  Future<Position> getCurrentLocation() async {

    bool serviceEnabled =
    await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception("Location disabled");
    }

    LocationPermission permission =
    await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission =
      await Geolocator.requestPermission();
    }

    if (permission ==
        LocationPermission.deniedForever ||
        permission ==
            LocationPermission.denied) {
      throw Exception("Permission denied");
    }

    return await Geolocator.getCurrentPosition();
  }
  Future<String> getCurrentAddress() async {
    Position position = await getCurrentLocation();

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    Placemark place = placemarks.first;

    print("Latitude : ${position.latitude}");
    print("Longitude: ${position.longitude}");

    print("Street: ${place.street}");
    print("SubLocality: ${place.subLocality}");
    print("Locality: ${place.locality}");
    print("SubAdmin: ${place.subAdministrativeArea}");
    print("Admin: ${place.administrativeArea}");
    print("Country: ${place.country}");

    return "${place.locality}, ${place.administrativeArea}";
  }
}