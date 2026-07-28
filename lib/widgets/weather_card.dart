import 'package:flutter/material.dart';

class WeatherCard extends StatelessWidget {
  final String city;
  final Map<String, dynamic>? weatherData;

  const WeatherCard({
    super.key,
    required this.city,
    required this.weatherData,
  });

  @override
  Widget build(BuildContext context) {
    String temperature = "--";
    String condition = "Loading...";
    String humidity = "--";
    String wind = "--";

    if (weatherData != null) {
      temperature = weatherData!["main"]["temp"].round().toString();
      condition = weatherData!["weather"][0]["main"];
      humidity = weatherData!["main"]["humidity"].toString();
      wind = weatherData!["wind"]["speed"].toString();
    }

    return Card(
      elevation: 5,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
              Icons.wb_sunny,
              color: Colors.orange,
              size: 50,
            ),

            const SizedBox(width: 20),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$temperature°C • $condition",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(city),

                  Text("Humidity : $humidity%"),

                  Text("Wind : $wind m/s"),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}