import 'dart:convert';
import 'package:http/http.dart' as http;

class GeocodingService {
  final String apiKey = "AIzaSyB725r_5GTphT3Cp_IwF3_Vm2hVR1TbsYM";

  Future<String> getCityName(double lat, double lng) async {
    final url = Uri.parse(
      "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey",
    );

    final response = await http.get(url);

    print("Status Code: ${response.statusCode}");
    print("Response: ${response.body}");
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data["status"] == "OK") {
        List results = data["results"];

        for (var result in results) {
          List components = result["address_components"];

          for (var component in components) {
            List types = component["types"];

            if (types.contains("locality")) {
              return component["long_name"];
            }
          }
        }
      }
    }

    return "Unknown City";
  }
}
