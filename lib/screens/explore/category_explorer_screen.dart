import 'package:flutter/material.dart';

import '../../models/place_model.dart';
import '../../services/google_places_service.dart';
import 'widgets/explore_map.dart';
import 'widgets/nearby_places_list.dart';
import 'widgets/place_info_card.dart';
import 'widgets/place_search_bar.dart';

class CategoryExplorerScreen extends StatefulWidget {
  final String title;
  final String placeType;
  final IconData icon;

  const CategoryExplorerScreen({
    super.key,
    required this.title,
    required this.placeType,
    required this.icon,
  });

  @override
  State<CategoryExplorerScreen> createState() =>
      _CategoryExplorerScreenState();
}

class _CategoryExplorerScreenState
    extends State<CategoryExplorerScreen> {
final TextEditingController searchController =
TextEditingController();

List<Map<String, dynamic>> suggestions = [];

PlaceModel? selectedPlace;
List<PlaceModel> nearbyPlaces = [];

@override
void dispose() {
searchController.dispose();
super.dispose();
}

Future<void> _searchPlaces(String value) async {
if (value.trim().isEmpty) {
setState(() {
suggestions = [];
});
return;
}

try {
final results =
await GooglePlacesService.autocomplete(value);

if (!mounted) return;

setState(() {
suggestions = results;
});
} catch (e) {
debugPrint(e.toString());
}
}

Future<void> _selectSuggestion(
Map<String, dynamic> item) async {
try {
final place =
await GooglePlacesService.getPlaceDetails(
item["placeId"],
);

if (!mounted) return;

setState(() {
selectedPlace = place;
suggestions.clear();
searchController.text = place.name;
});
FocusScope.of(context).unfocus();

} catch (e) {
debugPrint(e.toString());
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: Text(widget.title),
centerTitle: true,
),
body: SingleChildScrollView(
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

PlaceSearchBar(
controller: searchController,
onChanged: _searchPlaces,
),

if (suggestions.isNotEmpty)
Container(
margin: const EdgeInsets.symmetric(
horizontal: 16,
),
constraints: const BoxConstraints(
maxHeight: 220,
),
decoration: BoxDecoration(
color: Colors.white,
borderRadius:
BorderRadius.circular(12),
boxShadow: const [
BoxShadow(
color: Colors.black12,
blurRadius: 6,
),
],
),
child: ListView.builder(
shrinkWrap: true,
itemCount: suggestions.length,
itemBuilder: (context, index) {
final item =
suggestions[index];

return ListTile(
leading: const Icon(
Icons.location_on,
),
title: Text(item["text"]),
onTap: () =>
_selectSuggestion(item),
);
},
),
),

Padding(
padding: const EdgeInsets.all(16),
child: ExploreMap(
selectedPlace: selectedPlace,
placeType: widget.placeType,
onPlacesLoaded: (places) {
if (!mounted) return;

setState(() {
nearbyPlaces = places;
});
},
),
),
Padding(
padding: const EdgeInsets.symmetric(horizontal: 16),
child: Text(
  "Nearby ${widget.title}",
  style: Theme.of(context).textTheme.titleLarge?.copyWith(
    fontWeight: FontWeight.bold,
  ),
),
),

const SizedBox(height: 10),

  if (nearbyPlaces.isEmpty)
    const Padding(
      padding: EdgeInsets.all(20),
      child: Center(
        child: CircularProgressIndicator(),
      ),
    )
  else
    NearbyPlacesList(
      places: nearbyPlaces,
      category: widget.placeType,
      icon: widget.icon,
      selectedPlace: selectedPlace,
      onPlaceTap: (place) {
        setState(() {
          selectedPlace = place;
        });
      },
    ),

const SizedBox(height: 16),

if (selectedPlace != null)
Padding(
padding: const EdgeInsets.symmetric(horizontal: 16),
child: PlaceInfoCard(
place: selectedPlace!,
),
),

const SizedBox(height: 20),
],
),
),
);
}
}