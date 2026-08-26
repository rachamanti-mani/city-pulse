import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../models/traffic_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class TrafficService {
  TrafficService._();
  Future<Map<String, dynamic>> getTrafficData({
    required double originLat,
    required double originLng,
  }) async {
    // Temporary destination (~1 km north)
    final destinationLat = originLat + 0.009;
    final destinationLng = originLng;

    const apiKey = "AIzaSyC_T7yJrobRRhbIWwU86cyjrkwOhJweMrA";

    final url = Uri.parse(
      "https://routes.googleapis.com/directions/v2:computeRoutes",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask":
        "routes.duration,routes.staticDuration",
      },
      body: jsonEncode({
        "origin": {
          "location": {
            "latLng": {
              "latitude": originLat,
              "longitude": originLng,
            }
          }
        },
        "destination": {
          "location": {
            "latLng": {
              "latitude": destinationLat,
              "longitude": destinationLng,
            }
          }
        },
        "travelMode": "DRIVE",
        "routingPreference": "TRAFFIC_AWARE",
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    return jsonDecode(response.body);
  }
  static final TrafficService instance = TrafficService._();

  Future<TrafficModel> getTrafficStatus() async {
    // Current Location
    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    // Current Area Name
    List<Placemark> places = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    String area = "Unknown Area";

    if (places.isNotEmpty) {
      area = places.first.subLocality?.isNotEmpty == true
          ? places.first.subLocality!
          : places.first.locality ?? "Unknown Area";
    }

    // ----------------------------------------------------
    // Temporary values
    // (Will be replaced by Google Routes API in Step 3)
    // ----------------------------------------------------

    return TrafficModel(
      areaName: area,
      trafficStatus: "Loading...",
      delay: "--",
      hasAlternativeRoutes: false,
    );
  }
}