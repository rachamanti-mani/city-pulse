import 'package:flutter/material.dart';

import '../../models/place_model.dart';

class TimingCard extends StatelessWidget {
  final PlaceModel place;

  const TimingCard({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.access_time,
                  color: Colors.blue,
                ),
                SizedBox(width: 8),
                Text(
                  "Opening Hours",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            Text(
              place.openNow == true
                  ? "🟢 Open Now"
                  : "🔴 Closed",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: place.openNow == true
                    ? Colors.green
                    : Colors.red,
              ),
            ),

            const SizedBox(height: 10),

            if (place.openingHours != null &&
                place.openingHours!.isNotEmpty)
              ...place.openingHours!.map(
                    (hour) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(hour),
                ),
              )
            else
              const Text(
                "Opening hours not available",
              ),
          ],
        ),
      ),
    );
  }
}