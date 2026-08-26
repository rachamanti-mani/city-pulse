import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/place_model.dart';

class PlaceService {
  static const String apiKey =
      "AIzaSyC_T7yJrobRRhbIWwU86cyjrkwOhJweMrA";

  Future<List<Map<String, dynamic>>> searchPlaces(
      String query) async {

    if (query.trim().isEmpty) {
      return [];
    }

    final url = Uri.parse(
      "https://places.googleapis.com/v1/places:autocomplete",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask":
        "suggestions.placePrediction.text,suggestions.placePrediction.placeId",
      },
      body: jsonEncode({
        "input": query,
        "languageCode": "en",
      }),
    );

    debugPrint("Status: ${response.statusCode}");
    debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    final json = jsonDecode(response.body);

    final suggestions = json["suggestions"] ?? [];

    return suggestions.map<Map<String, dynamic>>((item) {
      final prediction = item["placePrediction"];

      return {
        "placeId": prediction["placeId"],
        "text": prediction["text"]["text"],
      };
    }).toList();
  }
  Future<PlaceModel> getPlaceDetails(String placeId) async {

    final url = Uri.parse(
      "https://places.googleapis.com/v1/places/$placeId",
    );

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask":
        "id,displayName,formattedAddress,location,rating,currentOpeningHours,googleMapsUri",
      },
    );

    debugPrint(response.body);

    if (response.statusCode != 200) {
      throw Exception(response.body);
    }

    return PlaceModel.fromJson(
      jsonDecode(response.body),
    );
  }
}