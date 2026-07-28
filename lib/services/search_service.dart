import 'dart:convert';
import 'package:http/http.dart' as http;

class SearchService {
  static const String apiKey = "AIzaSyC_T7yJrobRRhbIWwU86cyjrkwOhJweMrA";

  static Future<List<Map<String, dynamic>>> searchPlaces(
      String query) async {
    if (query.isEmpty) return [];

    final url = Uri.parse(
      "https://places.googleapis.com/v1/places:autocomplete",
    );

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
      },
      body: jsonEncode({
        "input": query,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Search failed");
    }

    final data = jsonDecode(response.body);

    final suggestions = data["suggestions"] ?? [];

    return suggestions.map<Map<String, dynamic>>((item) {
      final place = item["placePrediction"];

      return {
        "placeId": place["placeId"],
        "text": place["text"]["text"],
      };
    }).toList();
  }
}