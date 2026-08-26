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
        height: 155,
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
        child: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
          ),
        ),
      );
    }

    if (weatherData == null) {
      return Container(
        height: 155,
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
              fontSize: 16,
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
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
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
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.16),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Temperature + condition
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Text(
                  "$temp°C",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      getWeatherIcon(weather),
                      color: Colors.amber,
                      size: 27,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      weather,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          _CompactWeatherItem(
            icon: Icons.water_drop,
            value: "$humidity%",
            label: "Humidity",
          ),

          _CompactWeatherItem(
            icon: Icons.air,
            value: "${wind.toStringAsFixed(1)}",
            label: "Wind",
            suffix: "m/s",
          ),

          _CompactWeatherItem(
            icon: Icons.thermostat,
            value: "$feelsLike°C",
            label: "Feels",
          ),

          _CompactWeatherItem(
            icon: Icons.favorite,
            value: getHealthStatus(),
            label: "Health",
            color: Colors.redAccent,
          ),
        ],
      ),
    );
  }

}
class _CompactWeatherItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String? suffix;
  final Color? color;

  const _CompactWeatherItem({
    required this.icon,
    required this.value,
    required this.label,
    this.suffix,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 82),
        margin: const EdgeInsets.only(left: 4),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: Colors.white.withValues(alpha: 0.22),
            ),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color ?? Colors.white,
              size: 21,
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            if (suffix != null)
              Text(
                suffix!,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                ),
              ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

