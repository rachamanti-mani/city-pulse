import 'package:flutter/material.dart';

class PlaceDetailsScreen extends StatelessWidget {
  final String name;
  final String rating;
  final String distance;
  final String status;

  const PlaceDetailsScreen({
    super.key,
    required this.name,
    required this.rating,
    required this.distance,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.local_hospital,
                size: 100,
                color: Colors.blue,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 6),
                Text(
                  rating,
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 6),
                Text(
                  distance,
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.green),
                const SizedBox(width: 6),
                Text(
                  status,
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),

            const SizedBox(height: 25),

            const Text(
              "Facilities",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: const [

                Chip(
                  avatar: Icon(Icons.local_hospital),
                  label: Text("Emergency"),
                ),

                Chip(
                  avatar: Icon(Icons.local_pharmacy),
                  label: Text("Pharmacy"),
                ),

                Chip(
                  avatar: Icon(Icons.local_parking),
                  label: Text("Parking"),
                ),

                Chip(
                  avatar: Icon(Icons.accessible),
                  label: Text("Wheelchair"),
                ),

                Chip(
                  avatar: Icon(Icons.bed),
                  label: Text("ICU"),
                ),
              ],
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.directions),
                label: const Text("Directions"),
                onPressed: () {},
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.call),
                label: const Text("Call"),
                onPressed: () {},
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.favorite_border),
                label: const Text("Save"),
                onPressed: () {},
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.share),
                label: const Text("Share"),
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}