import 'package:flutter/material.dart';

import '../models/alert_model.dart';

class AlertCard extends StatelessWidget {
  final AlertModel alert;
  final VoidCallback onTap;

  const AlertCard({
    super.key,
    required this.alert,
    required this.onTap,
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

  IconData getIcon() {
    if (alert.event == "Heat") {
      return Icons.wb_sunny;
    }

    if (alert.event == "Rain") {
      return Icons.water_drop;
    }

    if (alert.event == "Wind") {
      return Icons.air;
    }

    if (alert.event == "Fog") {
      return Icons.foggy;
    }

    if (alert.event == "Humidity") {
      return Icons.opacity;
    }

    return Icons.warning;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: getSeverityColor(),
                width: 6,
              ),
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [

              CircleAvatar(
                radius: 24,
                backgroundColor:
                getSeverityColor().withValues(alpha: .15),
                child: Icon(
                  getIcon(),
                  color: getSeverityColor(),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [

                    Text(
                      alert.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      alert.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: getSeverityColor(),
                        borderRadius:
                        BorderRadius.circular(20),
                      ),
                      child: Text(
                        alert.severity,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.arrow_forward_ios),
            ],
          ),
        ),
      ),
    );
  }
}