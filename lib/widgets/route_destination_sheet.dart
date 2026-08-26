import 'package:flutter/material.dart';
import '../services/place_service.dart';
import '../models/place_suggestion.dart';

class RouteDestinationSheet extends StatefulWidget {
  final Function(PlaceSuggestion) onPlaceSelected;
  const RouteDestinationSheet({
    super.key,
    required this.onPlaceSelected,
  });

  @override
  State<RouteDestinationSheet> createState() =>
      _RouteDestinationSheetState();
}

class _RouteDestinationSheetState
    extends State<RouteDestinationSheet> {

  final PlaceService _placeService = PlaceService();

  final TextEditingController _controller =
  TextEditingController();

  List<Map<String, dynamic>> suggestions = [];

  bool loading = false;

  Future<void> search(String value) async {

    if (value.trim().isEmpty) {
      setState(() {
        suggestions = [];
        loading = false;
      });
      return;
    }

    setState(() {
      loading = true;
    });

    try {

      final results =
      await _placeService.searchPlaces(value);

      if (!mounted) return;

      setState(() {
        suggestions = results;
        loading = false;
      });

    } catch (e) {

      if (!mounted) return;

      setState(() {
        suggestions = [];
        loading = false;
      });

      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {

    return DraggableScrollableSheet(

      initialChildSize: 0.60,
      minChildSize: 0.45,
      maxChildSize: 0.90,
      expand: false,

      builder: (context, controller) {

        return Container(

          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),

          child: ListView(

            controller: controller,

            padding: const EdgeInsets.all(20),

            children: [

              const Center(
                child: Text(
                  "🚗 Route Assistant",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                "Where would you like to go?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller: _controller,
                onChanged: search,
                decoration: InputDecoration(
                  hintText: "Search destination...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              if (loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  ),
                ),

              if (!loading &&
                  suggestions.isNotEmpty)
                ...suggestions.map((place) {
                  return ListTile(
                    leading: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                    ),

                    title: Text(
                      place["text"] ?? "",
                    ),


                    onTap: () {
                      widget.onPlaceSelected(
                          PlaceSuggestion(
                            placeId: place["placeId"] ?? "",
                            name: place["text"] ?? "",
                          )
                      );
                    },
                  );
                }),

              if (!loading &&
                  suggestions.isEmpty &&
                  _controller.text.isEmpty)

                const Padding(

                  padding: EdgeInsets.only(top: 30),

                  child: Center(

                    child: Column(

                      children: [

                        Icon(
                          Icons.route,
                          size: 70,
                          color: Colors.grey,
                        ),

                        SizedBox(height: 15),

                        Text(
                          "Search for a destination",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 8),

                        Text(
                          "Start typing to find places using Google Places.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),

                      ],
                    ),
                  ),
                ),

              if (!loading &&
                  suggestions.isEmpty &&
                  _controller.text.isNotEmpty)

                const Padding(

                  padding: EdgeInsets.only(top: 30),

                  child: Center(

                    child: Text(
                      "No places found",
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),

                  ),
                ),

            ],
          ),
        );
      },
    );
  }
}