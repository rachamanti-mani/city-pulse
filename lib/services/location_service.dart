import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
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
  Future<String> getCurrentAddress({
    Position? position,
  }) async {
    final Position currentPosition =
        position ?? await getCurrentLocation();

    final List<Placemark> placemarks =
    await placemarkFromCoordinates(
      currentPosition.latitude,
      currentPosition.longitude,
    );

    if (placemarks.isEmpty) {
      throw Exception("No address found");
    }

    final Placemark place = placemarks.first;

    print("Latitude: ${currentPosition.latitude}");
    print("Longitude: ${currentPosition.longitude}");
    print("Locality: ${place.locality}");
    print("SubAdmin: ${place.subAdministrativeArea}");
    print("Admin: ${place.administrativeArea}");
    print("Country: ${place.country}");

    final String locality = place.locality?.trim() ?? "";
    final String administrativeArea =
        place.administrativeArea?.trim() ?? "";

    if (locality.isNotEmpty && administrativeArea.isNotEmpty) {
      return "$locality, $administrativeArea";
    }

    if (locality.isNotEmpty) {
      return locality;
    }

    if (administrativeArea.isNotEmpty) {
      return administrativeArea;
    }

    throw Exception("Address details unavailable");
  }
}