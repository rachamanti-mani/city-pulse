import 'package:flutter/material.dart';

import '../../../models/place_model.dart';
import '../../../widgets/place_card.dart';
import '../place_details_screen.dart';

class NearbyPlacesList extends StatelessWidget {
  final List<PlaceModel> places;
  final IconData icon;
  final String category;
  final PlaceModel? selectedPlace;
  final ValueChanged<PlaceModel>? onPlaceTap;

  const NearbyPlacesList({
    super.key,
    required this.places,
    required this.icon,
    required this.category,
    required this.selectedPlace,
    this.onPlaceTap,
  });

  @override
  Widget build(BuildContext context) {
    if (places.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text("No places found nearby."),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: places.length,
      itemBuilder: (context, index) {
        final place = places[index];

        // Compare using placeId if available.
        // If your PlaceModel doesn't have placeId, replace it with:
        // final isSelected = selectedPlace?.name == place.name;
        final isSelected = selectedPlace?.placeId == place.placeId;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.withValues(alpha: 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.blue : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: PlaceCard(
            name: place.name,
            distance: place.address ?? "Address unavailable",
            rating: place.rating?.toString() ?? "N/A",
            icon: icon,
            onTap: () {
              onPlaceTap?.call(place);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlaceDetailsScreen(
                    place: place,
                    icon: icon,
                    category: category,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}