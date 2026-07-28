import 'package:flutter/material.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      {"icon": Icons.local_hospital, "title": "Hospital"},
      {"icon": Icons.local_police, "title": "Police"},
      {"icon": Icons.directions_bus, "title": "Bus"},
      {"icon": Icons.local_parking, "title": "Parking"},
      {"icon": Icons.delete, "title": "Waste"},
      {"icon": Icons.campaign, "title": "Complaints"},
      {"icon": Icons.bolt, "title": "Electricity"},
      {"icon": Icons.account_balance, "title": "Municipality"},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Quick Services",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 18),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, index) {
            final item = services[index];

            return Column(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.blue.shade50,
                  child: Icon(item["icon"] as IconData, color: Colors.blue),
                ),
                const SizedBox(height: 8),
                Text(
                  item["title"] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
