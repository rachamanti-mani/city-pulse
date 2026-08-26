import 'package:flutter/material.dart';

class CityUpdates extends StatelessWidget {
  const CityUpdates({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Latest City Updates",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 15),

        const UpdateCard(
          icon: Icons.traffic,
          title: "Traffic Alert",
          subtitle: "Heavy traffic near NH-16 Bapatla.",
          time: "10 min ago",
          color: Colors.orange,
        ),

        const SizedBox(height: 12),

        const UpdateCard(
          icon: Icons.water_drop,
          title: "Water Supply",
          subtitle: "Water maintenance in Ward 12.",
          time: "1 hour ago",
          color: Colors.blue,
        ),

        const SizedBox(height: 12),

        const UpdateCard(
          icon: Icons.event,
          title: "City Event",
          subtitle: "Beach Festival starts this weekend.",
          time: "Today",
          color: Colors.green,
        ),
      ],
    );
  }
}

class UpdateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String time;
  final Color color;

  const UpdateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Text(time, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}
