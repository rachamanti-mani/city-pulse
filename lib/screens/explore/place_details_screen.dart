import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/place_model.dart';
import '../../services/google_places_service.dart';

import '../../widgets/place_details/about_card.dart';
import '../../widgets/place_details/address_card.dart';
import '../../widgets/place_details/facilities_card.dart';
import '../../widgets/place_details/photos_card.dart';
import '../../widgets/place_details/place_header.dart';
import '../../widgets/place_details/quick_actions.dart';
import '../../widgets/place_details/timing_card.dart';
import 'package:share_plus/share_plus.dart';
import '../../services/favorite_service.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final PlaceModel place;
  final IconData icon;
  final String category;

  const PlaceDetailsScreen({
    super.key,
    required this.place,
    required this.icon,
    required this.category,
  });

  @override
  State<PlaceDetailsScreen> createState() =>
      _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState
    extends State<PlaceDetailsScreen> {
  late PlaceModel place;
  bool isLoading = true;
  final FavoriteService _favoriteService = FavoriteService();

  bool isFavorite = false;
  Future<void> _checkFavorite() async {
    if (place.placeId == null) return;

    isFavorite = await _favoriteService.isFavorite(
      place.placeId!,
    );

    if (mounted) {
      setState(() {});
    }
  }
  @override
  void initState() {
    super.initState();

    place = widget.place;

    _loadPlaceDetails();
  }

  Future<void> _loadPlaceDetails() async {
    if (place.placeId == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      final details =
      await GooglePlacesService.getPlaceDetails(
        place.placeId!,
      );

      if (!mounted) return;

      setState(() {
        place = details;
        isLoading = false;
      });

      await _checkFavorite();
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _navigate() async {
    final uri = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}",
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
              ),

              const SizedBox(height: 10),

              PlaceHeader(
                place: place,
                icon: widget.icon,
              ),

              const SizedBox(height: 24),

              QuickActions(
                phoneNumber: place.phoneNumber,
                website: place.website,

                onNavigate: _navigate,

                onCall: () async {
                  if (place.phoneNumber == null || place.phoneNumber!.isEmpty) {
                    return;
                  }

                  final phone = place.phoneNumber!.replaceAll(' ', '');

                  final uri = Uri(
                    scheme: 'tel',
                    path: phone,
                  );

                  if (await canLaunchUrl(uri)) {
                    await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    );
                  } else {
                    debugPrint("Cannot launch dialer");
                  }
                },
                onWebsite: () async {
                  if (place.website == null || place.website!.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Website not available"),
                      ),
                    );
                    return;
                  }

                  String url = place.website!.trim();

                  if (!url.startsWith("http://") &&
                      !url.startsWith("https://")) {
                    url = "https://$url";
                  }

                  final uri = Uri.parse(url);

                  try {
                    final launched = await launchUrl(
                      uri,
                      mode: LaunchMode.externalApplication,
                    );

                    if (!launched && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Unable to open: $url"),
                        ),
                      );
                    }
                  } catch (e) {
                    debugPrint("Website launch error: $e");

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Error: $e"),
                        ),
                      );
                    }
                  }
                },

                onShare: () async {
                  final text = '''
📍 ${place.name}

⭐ Rating: ${place.rating ?? "N/A"}

📍 Address:
${place.address ?? "Not Available"}

${place.phoneNumber != null ? "📞 ${place.phoneNumber}\n" : ""}

${place.googleMapsUri ?? ""}
''';

                  await Share.share(
                    text,
                    subject: place.name,
                  );
                },
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                  label: Text(
                    isFavorite
                        ? "Remove from Favorites"
                        : "Save Place",
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFavorite
                        ? Colors.red
                        : Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {

                    if (place.placeId == null) return;

                    if (isFavorite) {

                      await _favoriteService.removeFavorite(
                        place.placeId!,
                      );

                    } else {

                      await _favoriteService.saveFavorite(
                        type: "place",
                        referenceId: place.placeId!,
                        title: place.name,
                        subtitle: place.address ?? "",
                        imageUrl: "",
                      );

                    }

                    await _checkFavorite();

                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isFavorite
                              ? "Added to Favorites"
                              : "Removed from Favorites",
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              AddressCard(
                place: place,
              ),

              const SizedBox(height: 20),

              TimingCard(
                place: place,
              ),

              const SizedBox(height: 20),

              FacilitiesCard(
                place: place,
              ),

              const SizedBox(height: 20),

              PhotosCard(
                place: place,
              ),

              const SizedBox(height: 20),

              AboutCard(
                place: place,
                category: widget.category,
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}