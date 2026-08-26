import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/alert_model.dart';

class AlertDetailsScreen extends StatelessWidget {
  final AlertModel alert;

  const AlertDetailsScreen({
    super.key,
    required this.alert,
  });

  Color getSeverityColor() {
    switch (alert.severity.toLowerCase()) {
      case "high":
        return Colors.red;

      case "medium":
        return Colors.orange;

      case "low":
        return Colors.green;

      default:
        return Colors.blue;
    }
  }

  List<String> getRecommendations() {
    switch (alert.event) {
      case "Heat":
        return [
          "Stay hydrated",
          "Avoid direct sunlight",
          "Wear light clothing",
        ];

      case "Rain":
        return [
          "Carry an umbrella",
          "Avoid flooded roads",
          "Drive carefully",
        ];

      case "Wind":
        return [
          "Avoid standing under trees",
          "Secure loose objects",
          "Drive carefully",
        ];

      case "Fog":
        return [
          "Use headlights",
          "Drive slowly",
          "Maintain safe distance",
        ];

      case "Humidity":
        return [
          "Stay hydrated",
          "Wear comfortable clothes",
        ];

      default:
        return [
          "Stay alert",
          "Follow local authority instructions",
        ];
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Alert Details"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              alert.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Chip(
              backgroundColor: getSeverityColor(),
              label: Text(
                alert.severity,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Description",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              alert.description,
              style: const TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Source",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 8),

            Text(alert.source),

            if (alert.startTime != null) ...[

              const SizedBox(height: 25),

              const Text(
                "Generated",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                DateFormat(
                  "dd MMM yyyy • hh:mm a",
                ).format(alert.startTime!),
              ),
            ],

            const SizedBox(height: 30),

            const Text(
              "Recommended Actions",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            ...getRecommendations().map(
                  (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [

                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}