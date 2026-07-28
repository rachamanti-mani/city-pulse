import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {

  // Replace this with your API key
  static const String apiKey = "f8eee003a8c0f4b126226d905101b5cd";

  Future<Map<String, dynamic>> getWeather(
      double latitude,
      double longitude,
      ) async {

    final url = Uri.parse(
      "https://api.openweathermap.org/data/2.5/weather?lat=$latitude&lon=$longitude&appid=$apiKey&units=metric",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception("Failed to load weather");
    }
  }
}