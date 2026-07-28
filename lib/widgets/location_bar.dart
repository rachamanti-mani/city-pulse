import 'package:flutter/material.dart';

class LocationBar extends StatelessWidget {
  final String city;
  final VoidCallback onNotificationTap;

  const LocationBar({
    super.key,
    required this.city,
    required this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [

          const Icon(
            Icons.location_on,
            color: Colors.red,
          ),

          const SizedBox(width: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                "Current Location",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),

              Text(
                city,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const Spacer(),

          IconButton(
            onPressed: onNotificationTap,
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
    );
  }
}