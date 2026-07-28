import 'package:flutter/material.dart';
import '../../services/location_service.dart';
import '../../services/weather_service.dart';

class WeatherHeroCard extends StatefulWidget {
  const WeatherHeroCard({super.key});

  @override
  State<WeatherHeroCard> createState() => _WeatherHeroCardState();
}

class _WeatherHeroCardState extends State<WeatherHeroCard> {
  final WeatherService _weatherService = WeatherService();
  final LocationService _locationService = LocationService();

  Map<String, dynamic>? weatherData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  Future<void> loadWeather() async {
    try {
      final position = await _locationService.getCurrentLocation();

      final data = await _weatherService.getWeather(
        position.latitude,
        position.longitude,
      );

      if (!mounted) return;

      setState(() {
        weatherData = data;
        isLoading = false;
      });
    } catch (e) {
      debugPrint("Weather Error: $e");

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  IconData getWeatherIcon(String weather) {
    switch (weather.toLowerCase()) {
      case "clear":
        return Icons.wb_sunny;

      case "clouds":
        return Icons.cloud;

      case "rain":
        return Icons.grain;

      case "thunderstorm":
        return Icons.flash_on;

      case "snow":
        return Icons.ac_unit;

      case "mist":
      case "fog":
      case "haze":
        return Icons.foggy;

      default:
        return Icons.cloud;
    }
  }

  String getHealthStatus() {
    final humidity = weatherData!["main"]["humidity"];
    final wind = weatherData!["wind"]["speed"];
    final weather =
    weatherData!["weather"][0]["main"]
        .toString()
        .toLowerCase();

    int score = 100;

    if (humidity > 80 || humidity < 20) score -= 10;

    if (wind > 10) score -= 10;

    if (weather.contains("rain")) score -= 15;

    if (weather.contains("thunder")) score -= 25;

    if (weather.contains("mist") ||
        weather.contains("fog") ||
        weather.contains("haze")) {
      score -= 10;
    }

    if (score >= 90) return "Excellent";
    if (score >= 75) return "Good";
    if (score >= 60) return "Moderate";

    return "Poor";
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        height: 230,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1976D2),
              Color(0xFF42A5F5),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    if (weatherData == null) {
      return Container(
        height: 230,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1976D2),
              Color(0xFF42A5F5),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Center(
          child: Text(
            "Unable to load weather",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
            ),
          ),
        ),
      );
    }

    final temp = weatherData!["main"]["temp"].round();
    final humidity = weatherData!["main"]["humidity"];
    final wind = weatherData!["wind"]["speed"];
    final feelsLike = weatherData!["main"]["feels_like"].round();
    final weather = weatherData!["weather"][0]["main"];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1976D2),
            Color(0xFF42A5F5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$temp°C",
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Icon(
                getWeatherIcon(weather),
                color: Colors.amber,
                size: 50,
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            weather,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _WeatherItem(
                icon: Icons.water_drop,
                value: "$humidity%",
                label: "Humidity",
              ),
              _WeatherItem(
                icon: Icons.air,
                value: "${wind.toStringAsFixed(1)} m/s",
                label: "Wind",
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _WeatherItem(
                icon: Icons.thermostat,
                value: "$feelsLike°C",
                label: "Feels",
              ),
              _WeatherItem(
                icon: Icons.favorite,
                value: getHealthStatus(),
                color: Colors.redAccent,
                label: "Health",
              ),
            ],
          ),
        ],
      ),
    );
  }
}
class _WeatherItem extends StatelessWidget {
final IconData icon;
final String value;
final String label;
final Color? color;

const _WeatherItem({
required this.icon,
required this.value,
required this.label,
  this.color,

});

@override
Widget build(BuildContext context) {
return SizedBox(
width: 120,
child: Column(
children: [
  Icon(
    icon,
    color: color ?? Colors.white,
    size: 26,
  ),
const SizedBox(height: 8),
Text(
value,
textAlign: TextAlign.center,
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
fontSize: 16,
),
),
const SizedBox(height: 4),
Text(
label,
textAlign: TextAlign.center,
style: const TextStyle(
color: Colors.white70,
fontSize: 13,
),
),
],
),
);
}
}