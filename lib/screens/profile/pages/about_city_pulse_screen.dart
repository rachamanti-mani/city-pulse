import 'package:flutter/material.dart';

class AboutCityPulseScreen extends StatelessWidget {
  const AboutCityPulseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About City Pulse"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App identity
            Center(
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_city,
                      size: 50,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "City Pulse",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "One App. Every City.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Version 1.0.0",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // About
            const Text(
              "About City Pulse",
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "City Pulse is a smart city companion designed to bring "
                  "important city information and services together in one "
                  "mobile application.",
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                color: Colors.grey.shade800,
              ),
            ),

            const SizedBox(height: 25),

            // What City Pulse provides
            const Text(
              "What City Pulse Provides",
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _FeatureItem(
              icon: Icons.location_on_outlined,
              title: "Location-based Information",
              description:
              "View information relevant to your current city and location.",
            ),

            _FeatureItem(
              icon: Icons.cloud_outlined,
              title: "Weather",
              description:
              "Access weather information for the selected location.",
            ),

            _FeatureItem(
              icon: Icons.map_outlined,
              title: "Maps & Navigation",
              description:
              "Explore places and plan routes using map-based services.",
            ),

            _FeatureItem(
              icon: Icons.notifications_none,
              title: "City Alerts",
              description:
              "Stay informed about important city-related alerts and updates.",
            ),

            _FeatureItem(
              icon: Icons.explore_outlined,
              title: "Explore",
              description:
              "Discover nearby places, attractions, services and activities.",
            ),

            _FeatureItem(
              icon: Icons.report_problem_outlined,
              title: "Citizen Services",
              description:
              "Access city services and submit or track citizen-related requests.",
            ),

            const SizedBox(height: 25),

            // Mission
            const Text(
              "Our Mission",
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "To provide residents, visitors, students, professionals "
                  "and families with a simple platform for accessing useful "
                  "city information quickly and intelligently.",
              style: TextStyle(
                fontSize: 15,
                height: 1.6,
                color: Colors.grey.shade800,
              ),
            ),

            const SizedBox(height: 30),

            // Footer
            Center(
              child: Text(
                "City Pulse",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
            ),

            const SizedBox(height: 6),

            Center(
              child: Text(
                "Smart City Companion",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: Colors.blue,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}