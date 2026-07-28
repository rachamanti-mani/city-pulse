import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

import '../../../models/place_model.dart';
import '../../../services/google_places_service.dart';

class ExploreMap extends StatefulWidget {
  final PlaceModel? selectedPlace;
  final String placeType;
  final ValueChanged<List<PlaceModel>>? onPlacesLoaded;


  const ExploreMap({
    super.key,
    this.selectedPlace,
    required this.placeType,
    this.onPlacesLoaded,

  });

  @override
  State<ExploreMap> createState() => _ExploreMapState();
}

class _ExploreMapState extends State<ExploreMap> {
  GoogleMapController? _mapController;

  CameraPosition _initialPosition = const CameraPosition(
    target: LatLng(16.5062, 80.6480),
    zoom: 14,
  );

  final Set<Marker> _markers = {};

  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }
  @override
  void didUpdateWidget(covariant ExploreMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.selectedPlace != oldWidget.selectedPlace) {
      _moveToSelectedPlace();
    }

    if (widget.placeType != oldWidget.placeType) {
      debugPrint("Category changed to: ${widget.placeType}");
      fetchNearbyPlaces(widget.placeType);
    }
  }
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) return;

    LocationPermission permission =
    await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    _latitude = position.latitude;
    _longitude = position.longitude;

    final current = LatLng(_latitude!, _longitude!);

    setState(() {
      _initialPosition = CameraPosition(
        target: current,
        zoom: 16,
      );

      _markers.add(
        Marker(
          markerId: const MarkerId("me"),
          position: current,
          infoWindow: const InfoWindow(
            title: "You are here",
          ),
        ),
      );
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(current, 16),
    );

    await fetchNearbyPlaces(widget.placeType);
  }

  Future<void> fetchNearbyPlaces(String type) async {
    debugPrint("Fetching nearby places: $type");

    if (_latitude == null || _longitude == null) return;

    try {
      final places = await GooglePlacesService.getNearbyPlaces(
        latitude: _latitude!,
        longitude: _longitude!,
        includedType: type,
      );
      widget.onPlacesLoaded?.call(places);
      debugPrint("Found ${places.length} places");
      setState(() {
        _markers.removeWhere(
              (marker) => marker.markerId.value != "me",
        );

        for (final place in places) {
          debugPrint(
            "${place.name} (${place.latitude}, ${place.longitude})",
          );

          _markers.add(
            Marker(
              markerId: MarkerId(place.placeId ?? place.name),
              position: LatLng(
                place.latitude,
                place.longitude,
              ),
              infoWindow: InfoWindow(
                title: place.name,
                snippet: "⭐ ${place.rating ?? "No Rating"}",
              ),
            ),
          );
        }
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> _moveToSelectedPlace() async {
    if (widget.selectedPlace == null || _mapController == null) {
      return;
    }

    final place = widget.selectedPlace!;

    final position = LatLng(
      place.latitude,
      place.longitude,
    );

    setState(() {
      _markers.removeWhere(
            (marker) => marker.markerId.value == "selectedPlace",
      );

      _markers.add(
        Marker(
          markerId: const MarkerId("selectedPlace"),
          position: position,
          infoWindow: InfoWindow(
            title: place.name,
            snippet: place.address,
          ),
        ),
      );
    });

    await _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(position, 17),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: GoogleMap(
          initialCameraPosition: _initialPosition,
          markers: _markers,
          myLocationEnabled: true,
          myLocationButtonEnabled: true,
          zoomControlsEnabled: true,
          mapToolbarEnabled: true,
          onMapCreated: (controller) {
            _mapController = controller;

            if (widget.selectedPlace != null) {
              Future.delayed(
                const Duration(milliseconds: 300),
                _moveToSelectedPlace,
              );
            }
          },
        ),
      ),
    );
  }
}