import 'package:flutter/material.dart';
import '../../models/place_model.dart';
import '../../services/google_places_service.dart';

class PhotosCard extends StatelessWidget {
  final PlaceModel place;

  const PhotosCard({
    super.key,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    final photos = place.photos;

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
                  Icons.photo_library,
                  color: Colors.blue,
                ),
                SizedBox(width: 8),
                Text(
                  "Photos",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            if (photos == null || photos.isEmpty)
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text(
                    "No Photos Available",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              )
            else
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: photos.length,
                  itemBuilder: (context, index) {
                    final photo = photos[index];

                    final photoName = photo["name"];

                    final imageUrl =
                        "https://places.googleapis.com/v1/$photoName/media"
                        "?maxHeightPx=400"
                        "&maxWidthPx=400"
                        "&key=${GooglePlacesService.apiKey}";

                    return Container(
                      width: 260,
                      margin: const EdgeInsets.only(right: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder:
                              (context, child, progress) {
                            if (progress == null) {
                              return child;
                            }

                            return const Center(
                              child:
                              CircularProgressIndicator(),
                            );
                          },
                          errorBuilder:
                              (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Icon(
                                  Icons.broken_image,
                                  size: 40,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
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