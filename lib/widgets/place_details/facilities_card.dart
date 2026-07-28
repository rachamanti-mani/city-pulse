import 'package:flutter/material.dart';
import '../../models/place_model.dart';

class FacilitiesCard extends StatelessWidget {
  final PlaceModel place;

  const FacilitiesCard({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    final facilities = <Map<String, dynamic>>[
      {
        "title": "Dine-in",
        "icon": Icons.restaurant,
        "available": place.dineIn,
      },
      {
        "title": "Takeaway",
        "icon": Icons.shopping_bag,
        "available": place.takeaway,
      },
      {
        "title": "Delivery",
        "icon": Icons.delivery_dining,
        "available": place.delivery,
      },
      {
        "title": "Wheelchair Accessible",
        "icon": Icons.accessible,
        "available": place.wheelchairAccessible,
      },
      {
        "title": "Parking",
        "icon": Icons.local_parking,
        "available": place.parking,
      },
    ];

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
                Icon(Icons.local_hospital, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  "Facilities",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: facilities.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3.2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final item = facilities[index];

                final available =
                    item["available"] == true;

                return Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: available
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item["icon"],
                        color: available
                            ? Colors.green
                            : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item["title"],
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}