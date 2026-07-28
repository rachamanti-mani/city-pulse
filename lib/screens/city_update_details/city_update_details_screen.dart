import 'package:flutter/material.dart';

class CityUpdateDetailsScreen extends StatelessWidget {
  final String title;
  final String description;
  final String date;
  final String time;
  final String location;

  const CityUpdateDetailsScreen({
    super.key,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Details"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Description",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(description),

                const SizedBox(height: 24),

                const Divider(),

                ListTile(
                  leading: const Icon(Icons.location_on),
                  title: const Text("Location"),
                  subtitle: Text(location),
                ),

                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text("Date"),
                  subtitle: Text(date),
                ),

                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text("Time"),
                  subtitle: Text(time),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}