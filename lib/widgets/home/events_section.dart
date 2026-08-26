import 'package:flutter/material.dart';

class EventsSection extends StatelessWidget {
  const EventsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Upcoming Events",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 15),

        const EventCard(
          title: "Beach Festival",
          location: "Bapatla Beach",
          date: "20 Jul",
          icon: Icons.beach_access,
          color: Colors.orange,
        ),

        const SizedBox(height: 12),

        const EventCard(
          title: "City Marathon",
          location: "Municipal Stadium",
          date: "24 Jul",
          icon: Icons.directions_run,
          color: Colors.green,
        ),

        const SizedBox(height: 12),

        const EventCard(
          title: "Cultural Fest",
          location: "Town Hall",
          date: "28 Jul",
          icon: Icons.celebration,
          color: Colors.purple,
        ),
      ],
    );
  }
}

class EventCard extends StatelessWidget {
  final String title;
  final String location;
  final String date;
  final IconData icon;
  final Color color;

  const EventCard({
    super.key,
    required this.title,
    required this.location,
    required this.date,
    required this.icon,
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
        subtitle: Text(location),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            date,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
