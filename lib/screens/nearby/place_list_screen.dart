import 'package:flutter/material.dart';
import '../../services/location_service.dart';
import '../../services/google_places_service.dart';
import 'place_details_screen.dart';

class PlaceListScreen extends StatefulWidget {
  final String title;

  const PlaceListScreen({
    super.key,
    required this.title,
  });

  @override
  State<PlaceListScreen> createState() => _PlaceListScreenState();
}

class _PlaceListScreenState extends State<PlaceListScreen> {
  final LocationService _locationService = LocationService();
  final GooglePlacesService _googlePlacesService = GooglePlacesService();

  List<dynamic> places = [];
  bool isLoading = true;
  String errorMessage = "";

  @override
  void initState() {
    super.initState();
    loadNearbyPlaces();
  }

  Future<void> loadNearbyPlaces() async {
    try {
      final position = await _locationService.getCurrentLocation();

      final results = await _GoogleplacesService.getNearbyPlaces(
        latitude: position.latitude,
        longitude: position.longitude,
        placeType: "hospital",
      );

      setState(() {
        places = results;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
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
          : errorMessage.isNotEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            errorMessage,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 16,
            ),
          ),
        ),
      )
          : ListView.builder(
        itemCount: places.length,
        itemBuilder: (context, index) {
          final place = places[index];

          final rating = place["rating"]?.toString() ?? "N/A";
          final status = place["business_status"] ?? "Unknown";

          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.local_hospital),
              ),
              title: Text(
                place["name"] ?? "Unknown",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("⭐ $rating"),
                  Text(
                    place["vicinity"] ??
                        "Address not available",
                  ),
                  Text(status),
                ],
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlaceDetailsScreen(
                      name: place["name"] ?? "Unknown",
                      rating: rating,
                      distance: place["vicinity"] ??
                          "Not available",
                      status: status,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}