import 'package:flutter/material.dart';
import '../../services/favorite_service.dart';

class HospitalDetailsScreen extends StatefulWidget {
  final String name;
  final String distance;
  final String rating;

  const HospitalDetailsScreen({
    super.key,
    required this.name,
    required this.distance,
    required this.rating,
  });

  @override
  State<HospitalDetailsScreen> createState() =>
      _HospitalDetailsScreenState();
}

class _HospitalDetailsScreenState extends State<HospitalDetailsScreen> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    debugPrint("Favorites: ${FavoritesService.favorites}");

    isFavorite = FavoritesService.favorites.any(
          (place) => place["name"] == widget.name,
    );
    debugPrint("Hospital: ${widget.name}");
    debugPrint("Is Favorite: $isFavorite");

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hospital Details"),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () {
              setState(() {
                if (isFavorite) {
                  FavoritesService.remove(widget.name);
                  isFavorite = false;
                } else {
                  FavoritesService.add({
                    "name": widget.name,
                    "distance": widget.distance,
                    "rating": widget.rating,
                    "category": "Hospital",
                  });
                  isFavorite = true;
                }
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFavorite
                        ? "Added to Favorites ❤️"
                        : "Removed from Favorites",
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: NetworkImage(
                    "https://images.unsplash.com/photo-1586773860418-d37222d8fce3",
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange),
                      const SizedBox(width: 5),
                      Text(
                        widget.rating,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.red),
                      const SizedBox(width: 5),
                      Text(widget.distance),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Address",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Near City Center, Bapatla, Andhra Pradesh",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Emergency Services",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "24/7 Emergency • ICU • Ambulance • Pharmacy",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.call),
                          label: const Text("Call"),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.navigation),
                          label: const Text("Directions"),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}