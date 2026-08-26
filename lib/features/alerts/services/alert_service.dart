import '../../../services/weather_service.dart';import '../models/alert_model.dart';

class AlertService {
  final WeatherService _weatherService = WeatherService();

  Future<List<AlertModel>> getAlerts({
    required double latitude,
    required double longitude,
  }) async {
    final weather = await _weatherService.getWeather(
      latitude,
      longitude,
    );

    final List<AlertModel> alerts = [];

    final temp = (weather["main"]["temp"] as num).toDouble();

    final humidity = (weather["main"]["humidity"] as num).toInt();

    final wind = (weather["wind"]["speed"] as num).toDouble();

    final visibility =
    ((weather["visibility"] ?? 10000) as num).toDouble();

    final weatherMain =
    weather["weather"][0]["main"].toString();

    // -------------------------------
    // Heat Alert
    // -------------------------------
    if (temp >= 40) {
      alerts.add(
        AlertModel(
          id: "heat",
          title: "🔥 Heat Wave Alert",
          description:
          "Temperature is extremely high. Stay hydrated and avoid direct sunlight.",
          severity: "High",
          event: "Heat",
          startTime: DateTime.now(),
          endTime: null,
          source: "OpenWeather",
        ),
      );
    }

    // -------------------------------
    // Rain Alert
    // -------------------------------
    if (weatherMain == "Rain") {
      alerts.add(
        AlertModel(
          id: "rain",
          title: "🌧 Heavy Rain Alert",
          description:
          "Heavy rain detected. Roads may be slippery. Avoid unnecessary travel.",
          severity: "Medium",
          event: "Rain",
          startTime: DateTime.now(),
          endTime: null,
          source: "OpenWeather",
        ),
      );
    }

    // -------------------------------
    // Strong Wind
    // -------------------------------
    if (wind >= 12) {
      alerts.add(
        AlertModel(
          id: "wind",
          title: "💨 Strong Wind Alert",
          description:
          "Strong winds detected. Stay away from trees and loose objects.",
          severity: "Medium",
          event: "Wind",
          startTime: DateTime.now(),
          endTime: null,
          source: "OpenWeather",
        ),
      );
    }

    // -------------------------------
    // Low Visibility
    // -------------------------------
    if (visibility <= 1000) {
      alerts.add(
        AlertModel(
          id: "fog",
          title: "🌫 Low Visibility Alert",
          description:
          "Visibility is very low. Drive carefully and use headlights.",
          severity: "High",
          event: "Fog",
          startTime: DateTime.now(),
          endTime: null,
          source: "OpenWeather",
        ),
      );
    }

    // -------------------------------
    // High Humidity
    // -------------------------------
    if (humidity >= 90) {
      alerts.add(
        AlertModel(
          id: "humidity",
          title: "💧 High Humidity",
          description:
          "Humidity is very high. Stay hydrated and avoid prolonged outdoor activities.",
          severity: "Low",
          event: "Humidity",
          startTime: DateTime.now(),
          endTime: null,
          source: "OpenWeather",
        ),
      );
    }

    return alerts;
  }
}