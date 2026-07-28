import 'package:flutter/material.dart';

import '../../../models/place_model.dart';
import '../../../services/navigation_service.dart';

class PlaceInfoCard extends StatelessWidget {
  final PlaceModel place;

  const PlaceInfoCard({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Text(
              place.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(place.address ?? ""),

            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(
                  Icons.star,
                  color: Colors.orange,
                ),
                const SizedBox(width: 4),
                Text("${place.rating ?? "N/A"}"),

                const SizedBox(width: 20),

                Icon(
                  Icons.circle,
                  size: 12,
                  color: place.openNow == true
                      ? Colors.green
                      : Colors.red,
                ),

                const SizedBox(width: 6),

                Text(
                  place.openNow == true
                      ? "Open Now"
                      : "Closed",
                ),
              ],
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.navigation),
                label: const Text("Navigate"),
                onPressed: () {
                  NavigationService.openNavigation(
                    latitude: place.latitude,
                    longitude: place.longitude,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}