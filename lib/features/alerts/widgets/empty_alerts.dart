import 'package:flutter/material.dart';

class EmptyAlerts extends StatelessWidget {
  const EmptyAlerts({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          Icon(
            Icons.verified,
            size: 80,
            color: Colors.green,
          ),

          SizedBox(height: 20),

          Text(
            "No Active Alerts",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 8),

          Text(
            "Your area is currently safe.",
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}