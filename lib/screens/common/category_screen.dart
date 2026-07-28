import 'package:flutter/material.dart';
import '../../widgets/place_card.dart';
import 'place_details_screen.dart';

class CategoryScreen extends StatelessWidget {
  final String title;
  final String category;
  final IconData icon;
  final List<Map<String, String>> places;

  const CategoryScreen({
    super.key,
    required this.title,
    required this.category,
    required this.icon,
    required this.places,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: places.length,
        itemBuilder: (context, index) {
          final place = places[index];

          return PlaceCard(
            name: place["name"]!,
            distance: place["distance"]!,
            rating: place["rating"]!,
            icon: icon,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlaceDetailsScreen(
                    name: place["name"]!,
                    distance: place["distance"]!,
                    rating: place["rating"]!,
                    category: category,
                    address: "Bapatla, Andhra Pradesh",
                    imageUrl:
                    "https://images.unsplash.com/photo-1506744038136-46273834b3fb",
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}