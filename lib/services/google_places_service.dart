import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:city_pulse/models/place_model.dart';
class GooglePlacesService {
  // Replace this with your Google API Key
  static const String apiKey = "AIzaSyC_T7yJrobRRhbIWwU86cyjrkwOhJweMrA";

  static Future<List<PlaceModel>> getNearbyPlaces({
    required double latitude,
    required double longitude,
    required String includedType,
    double radius = 3000,
  }) async {
    final url = Uri.parse(
      "https://places.googleapis.com/v1/places:searchNearby",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask":
        "places.displayName,places.location,places.formattedAddress,places.rating,places.currentOpeningHours.openNow,places.id",
      },
      body: jsonEncode({
        "includedTypes": [includedType],
        "maxResultCount": 20,
        "locationRestriction": {
          "circle": {
            "center": {
              "latitude": latitude,
              "longitude": longitude,
            },
            "radius": radius,
          }
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["places"] == null) {
        return [];
      }

      return (data["places"] as List)
          .map((e) => PlaceModel.fromJson(e))
          .toList();
    } else {
      throw Exception(
        "Failed to load places: ${response.statusCode}\n${response.body}",
      );
    }
  }

  // ---------------- AUTOCOMPLETE ----------------

  static Future<List<Map<String, dynamic>>> autocomplete(
      String query) async {
    if (query.trim().isEmpty) return [];

    final url = Uri.parse(
      "https://places.googleapis.com/v1/places:autocomplete",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask":
        "suggestions.placePrediction.placeId,suggestions.placePrediction.text",
      },
      body: jsonEncode({
        "input": query,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Autocomplete failed: ${response.body}",
      );
    }

    final data = jsonDecode(response.body);

    final suggestions = data["suggestions"] ?? [];

    return suggestions.map<Map<String, dynamic>>((item) {
      final prediction = item["placePrediction"];

      return {
        "placeId": prediction["placeId"],
        "text": prediction["text"]["text"],
      };
    }).toList();
  }
static Future<PlaceModel> getPlaceDetails(
String placeId) async {
  print("Loading Place Details for: $placeId");

  final url = Uri.parse(
      "https://places.googleapis.com/v1/places/$placeId",
    );

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask":
        "displayName,"
            "location,"
            "formattedAddress,"
            "rating,"
            "currentOpeningHours.openNow,"
            "regularOpeningHours.weekdayDescriptions,"
            "nationalPhoneNumber,"
            "websiteUri,"
            "googleMapsUri,"
            "photos.name,"
            "photos.widthPx,"
            "photos.heightPx,"
            "dineIn,"
            "takeout,"
            "delivery,"
            "accessibilityOptions.wheelchairAccessibleEntrance,"
            "parkingOptions.freeParkingLot,"
            "parkingOptions.paidParkingLot,"
            "id",
      },
    );
  print("Status Code: ${response.statusCode}");

    if (response.statusCode != 200) {
      throw Exception(
        "Failed to get place details: ${response.body}",
      );
    }

    final data = jsonDecode(response.body);
    print(response.body);
    print("========== PLACE DETAILS ==========");
    print(const JsonEncoder.withIndent('  ').convert(data));
    print("===================================");

    return PlaceModel.fromJson(data);

  }
}
