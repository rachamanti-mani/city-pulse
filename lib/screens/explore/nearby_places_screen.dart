import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../models/place_model.dart';
import '../../services/google_places_service.dart';
import '../../widgets/place_card.dart';
import '../common/place_details_screen.dart';

class NearbyPlacesScreen extends StatefulWidget {
  final String title;
  final String placeType;
  final IconData icon;

  const NearbyPlacesScreen({
    super.key,
    required this.title,
    required this.placeType,
    required this.icon,
  });

  @override
  State<NearbyPlacesScreen> createState() => _NearbyPlacesScreenState();
}

class _NearbyPlacesScreenState extends State<NearbyPlacesScreen> {
  bool isLoading = true;
  List<PlaceModel> places = [];

  @override
  void initState() {
    super.initState();
    loadPlaces();
  }

  Future<void> loadPlaces() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      places = await GooglePlacesService.getNearbyPlaces(
        latitude: position.latitude,
        longitude: position.longitude,
        includedType: widget.placeType,
      );
    } catch (e) {
      debugPrint(e.toString());
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : places.isEmpty
          ? const Center(
        child: Text("No places found nearby."),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: places.length,
        itemBuilder: (context, index) {
          final place = places[index];

          return PlaceCard(
            name: place.name,
            distance: place.address ?? "Address unavailable",
            rating: place.rating?.toString() ?? "N/A",
            icon: widget.icon,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlaceDetailsScreen(
                    name: place.name,
                    distance: place.address ?? "",
                    rating: place.rating?.toString() ?? "N/A",
                    category: widget.title,
                    address: place.address ?? "",
                    imageUrl:
                    "https://images.unsplash.com/photo-1505751172876-fa1923c5c528",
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