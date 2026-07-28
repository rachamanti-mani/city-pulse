import 'package:flutter/material.dart';
import '../../models/place_model.dart';

class PlaceHeader extends StatelessWidget {
  final PlaceModel place;
  final IconData icon;

  const PlaceHeader({
    super.key,
    required this.place,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 42,
          backgroundColor: Colors.blue.shade50,
          child: Icon(
            icon,
            size: 42,
            color: Colors.blue,
          ),
        ),

        const SizedBox(height: 18),

        Text(
          place.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 14),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.star,
              color: Colors.amber,
              size: 20,
            ),

            const SizedBox(width: 4),

            Text(
              place.rating?.toStringAsFixed(1) ?? "N/A",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(width: 18),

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
              style: TextStyle(
                color: place.openNow == true
                    ? Colors.green
                    : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}