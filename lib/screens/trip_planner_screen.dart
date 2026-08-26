import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/route_model.dart';
import '../models/vehicle_model.dart';

import '../services/navigation_service.dart';
import '../services/place_service.dart';
import '../services/route_service.dart';
import '../services/trip_cost_service.dart';
import '../services/vehicle_service.dart';

import '../widgets/trip_planner/search_card.dart';
import '../widgets/trip_planner/vehicle_card.dart';
import '../widgets/trip_planner/route_summary_card.dart';
import '../widgets/trip_planner/cost_card.dart';
import '../widgets/trip_planner/loading_widget.dart';
import '../widgets/trip_planner/empty_state.dart';
import '../widgets/trip_planner/navigation_button.dart';

import '../widgets/vehicle_selector_sheet.dart';
import 'smart_dine_screen.dart';

class TripPlannerScreen extends StatefulWidget {
  final bool openRouteGuide;

  const TripPlannerScreen({
    super.key,
    this.openRouteGuide = false,
  });

  @override
  State<TripPlannerScreen> createState() =>
      _TripPlannerScreenState();
}

class _TripPlannerScreenState extends State<TripPlannerScreen> {
  // ============================================================
  // ROUTE
  // ============================================================

  RouteModel? selectedRoute;

  // ============================================================
  // DESTINATION
  // ============================================================

  String? destination;

  double? destinationLat;
  double? destinationLng;

  // ============================================================
  // CURRENT LOCATION
  // ============================================================

  Position? currentPosition;

  // ============================================================
  // VEHICLE
  // ============================================================

  late VehicleModel selectedVehicle;

  // ============================================================
  // SEARCH
  // ============================================================

  final TextEditingController _searchController =
  TextEditingController();

  final FocusNode _searchFocus =
  FocusNode();

  List<Map<String, dynamic>> suggestions = [];

  bool isSearchingPlaces = false;
  bool isLoadingRoute = false;

  bool _ignoreSearch = false;

  // Used to invalidate old autocomplete requests.
  int _searchRequestId = 0;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    selectedVehicle =
        VehicleService.vehicles.first;
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();

    super.dispose();
  }

  // ============================================================
  // SEARCH PLACES
  // ============================================================

  Future<void> _searchPlace(String value) async {
    if (_ignoreSearch) {
      return;
    }

    final query = value.trim();

    // Every new search invalidates the previous search.
    final int requestId = ++_searchRequestId;

    // ----------------------------------------------------------
    // EMPTY SEARCH
    // ----------------------------------------------------------

    if (query.isEmpty) {
      if (!mounted) return;

      setState(() {
        suggestions.clear();
        isSearchingPlaces = false;
      });

      return;
    }

    // ----------------------------------------------------------
    // START SEARCH
    // ----------------------------------------------------------

    setState(() {
      isSearchingPlaces = true;
    });

    try {
      final result =
      await PlaceService().searchPlaces(query);

      if (!mounted) return;

      // --------------------------------------------------------
      // IGNORE OLD SEARCH RESPONSE
      // --------------------------------------------------------

      if (requestId != _searchRequestId) {
        return;
      }

      // Make sure the response belongs to the current text.
      if (_searchController.text.trim() != query) {
        return;
      }

      setState(() {
        suggestions = result;
        isSearchingPlaces = false;
      });
    } catch (e) {
      if (!mounted) return;

      // Ignore errors belonging to an old request.
      if (requestId != _searchRequestId) {
        return;
      }

      setState(() {
        suggestions.clear();
        isSearchingPlaces = false;
      });
    }
  }

  // ============================================================
  // SELECT DESTINATION
  // ============================================================

  Future<void> _selectSuggestion(
      Map<String, dynamic> place,
      ) async {
    // ----------------------------------------------------------
    // INVALIDATE ALL PREVIOUS SEARCH REQUESTS
    // ----------------------------------------------------------

    _searchRequestId++;

    // ----------------------------------------------------------
    // LOCK SEARCH WHILE SELECTING
    // ----------------------------------------------------------

    _ignoreSearch = true;

    final String placeText =
        place["text"]?.toString() ?? "";

    final String? placeId =
    place["placeId"]?.toString();

    _searchController.text = placeText;

    // ----------------------------------------------------------
    // IMMEDIATELY CLOSE SUGGESTIONS
    // ----------------------------------------------------------

    setState(() {
      suggestions.clear();
      isSearchingPlaces = false;

      // Remove old route while calculating the new one.
      selectedRoute = null;

      destination = null;
      destinationLat = null;
      destinationLng = null;

      isLoadingRoute = true;
    });

    _ignoreSearch = false;

    FocusScope.of(context).unfocus();

    // ----------------------------------------------------------
    // VALIDATE PLACE ID
    // ----------------------------------------------------------

    if (placeId == null || placeId.isEmpty) {
      if (!mounted) return;

      setState(() {
        isLoadingRoute = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Unable to identify this destination.",
          ),
        ),
      );

      return;
    }

    try {
      // --------------------------------------------------------
      // CURRENT LOCATION
      // --------------------------------------------------------

      currentPosition ??=
      await Geolocator.getCurrentPosition();

      // --------------------------------------------------------
      // DESTINATION DETAILS
      // --------------------------------------------------------

      final details =
      await PlaceService().getPlaceDetails(
        placeId,
      );

      // --------------------------------------------------------
      // FIND BEST ROUTE
      // --------------------------------------------------------

      final String emissionType;

      switch (selectedVehicle.fuelType) {
        case FuelType.petrol:
          emissionType = "GASOLINE";
          break;

        case FuelType.diesel:
          emissionType = "DIESEL";
          break;

        case FuelType.electric:
          emissionType = "ELECTRIC";
          break;
      }

      final routes = await RouteService().getBestRoute(
        originLat: currentPosition!.latitude,
        originLng: currentPosition!.longitude,
        destinationLat: details.latitude,
        destinationLng: details.longitude,
        emissionType: emissionType,
      );

      if (!mounted) return;

      // --------------------------------------------------------
      // NO ROUTE
      // --------------------------------------------------------

      if (routes.isEmpty) {
        setState(() {
          isLoadingRoute = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "No route found.",
            ),
          ),
        );

        return;
      }

      // --------------------------------------------------------
      // SAVE NEW ROUTE
      // --------------------------------------------------------

      setState(() {
        selectedRoute = routes.first;

        destination = details.name;

        destinationLat =
            details.latitude;

        destinationLng =
            details.longitude;

        isLoadingRoute = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingRoute = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Unable to calculate route.",
          ),
        ),
      );
    }
  }

  // ============================================================
  // CHANGE VEHICLE
  // ============================================================

  void _changeVehicle() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) {
        return VehicleSelectorSheet(
          selectedVehicle:
          selectedVehicle,
          onSelected: (vehicle) {
            setState(() {
              selectedVehicle = vehicle;
            });
          },
        );
      },
    );
  }

  // ============================================================
  // START NAVIGATION
  // ============================================================

  Future<void> _startNavigation() async {
    if (destinationLat == null ||
        destinationLng == null) {
      return;
    }

    await NavigationService.openNavigation(
      latitude: destinationLat!,
      longitude: destinationLng!,
    );
  }

  // ============================================================
  // FUEL COST
  // ============================================================

  double get fuelCost {
    if (selectedRoute == null) {
      return 0;
    }

    return TripCostService.fuelCost(
      distanceKm:
      selectedRoute!.distanceKm,
      vehicle:
      selectedVehicle,
    );
  }

  // ============================================================
  // TOLL COST
  // ============================================================

  double get tollCost {
    if (selectedRoute == null) {
      return 0;
    }

    return TripCostService.getTollCost(
      vehicle:
      selectedVehicle,
      apiTollCost:
      selectedRoute!.tollCost,
    );
  }

  // ============================================================
  // TOTAL COST
  // ============================================================

  double get totalCost {
    if (selectedRoute == null) {
      return 0;
    }

    return TripCostService.totalCost(
      distanceKm:
      selectedRoute!.distanceKm,
      vehicle:
      selectedVehicle,
      tollCost:
      tollCost,
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  Widget _buildRouteGuide(BuildContext context) {
    final bool showEmptyState =
        !isSearchingPlaces &&
            !isLoadingRoute &&
            suggestions.isEmpty &&
            selectedRoute == null;

    final bool showRouteDetails =
        !isLoadingRoute &&
            selectedRoute != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchCard(
              currentLocation: "Current Location",
              controller: _searchController,
              focusNode: _searchFocus,
              suggestions: suggestions,
              isLoading: isSearchingPlaces,
              onSearch: _searchPlace,
              onSuggestionTap: _selectSuggestion,
            ),

            const SizedBox(height: 20),

            if (isLoadingRoute)
              const LoadingWidget(),

            if (showEmptyState)
              const EmptyState(),

            if (showRouteDetails) ...[
              VehicleCard(
                selectedVehicle: selectedVehicle,
                onTap: _changeVehicle,
              ),

              const SizedBox(height: 20),

              RouteSummaryCard(
                route: selectedRoute,
                selectedVehicle: selectedVehicle,
              ),

              const SizedBox(height: 20),

              CostCard(
                fuelCost: fuelCost,
                tollCost: tollCost,
                totalCost: totalCost,
              ),

              const SizedBox(height: 25),

              NavigationButton(
                enabled:
                destinationLat != null &&
                    destinationLng != null,
                onPressed: _startNavigation,
              ),
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.openRouteGuide) {
      return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text(
            "Route Guide",
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: _buildRouteGuide(context),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Trip Planner",
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "What would you like to plan?",
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Choose a guide to get started.",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _buildGuideButton(
                      icon: Icons.map_rounded,
                      title: "Route Guide",
                      subtitle: "Plan your journey",
                      color: const Color(0xFF1976D2),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TripPlannerScreen(openRouteGuide: true),                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildGuideButton(
                      icon: Icons.restaurant_rounded,
                      title: "Smart Dine",
                      subtitle: "Coming Soon",
                      color: const Color(0xFFF57C00),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SmartDineScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 170,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 18,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 31,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
