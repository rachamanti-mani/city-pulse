import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../../services/location_service.dart';
import '../../services/google_places_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? mapController;

  final LocationService locationService = LocationService();
  final GooglePlacesService googlePlacesService = GooglePlacesService();

  Position? currentPosition;

  LatLng initialPosition = const LatLng(
    15.9042,
    80.4675,
  );

  Set<Marker> markers = {};

  @override
  void initState() {
    super.initState();
    getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    try {
      currentPosition = await locationService.getCurrentLocation();

      initialPosition = LatLng(
        currentPosition!.latitude,
        currentPosition!.longitude,
      );

      markers = {
        Marker(
          markerId: const MarkerId("current_location"),
          position: initialPosition,
          infoWindow: const InfoWindow(
            title: "You are here",
          ),
        ),
      };

      setState(() {});

      await loadNearbyHospitals();

      if (mapController != null) {
        mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(initialPosition, 16),
        );
      }
    } catch (e) {
      debugPrint("Location Error: $e");
    }
  }

  Future<void> loadNearbyHospitals() async {
    if (currentPosition == null) return;

    try {
      final hospitals = await googleplacesService.getNearbyPlaces(
        latitude: currentPosition!.latitude,
        longitude: currentPosition!.longitude,
        placeType: "hospital",
      );

      for (var hospital in hospitals) {
        final location = hospital["geometry"]["location"];

        markers.add(
          Marker(
            markerId: MarkerId(hospital["place_id"]),
            position: LatLng(
              location["lat"],
              location["lng"],
            ),
            infoWindow: InfoWindow(
              title: hospital["name"],
              snippet: hospital["vicinity"] ?? "",
            ),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
          ),
        );
      }

      setState(() {});
    } catch (e) {
      debugPrint("Places Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("City Map"),
        centerTitle: true,
      ),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: initialPosition,
          zoom: 15,
        ),
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        markers: markers,
        mapType: MapType.normal,
        onMapCreated: (GoogleMapController controller) {
          mapController = controller;

          if (currentPosition != null) {
            controller.animateCamera(
              CameraUpdate.newLatLngZoom(
                initialPosition,
                16,
              ),
            );
          }
        },
      ),
    );
  }
}