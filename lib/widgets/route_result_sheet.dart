import 'package:flutter/material.dart';

import '../models/route_model.dart';
import '../models/vehicle_model.dart';
import '../services/vehicle_service.dart';
import 'vehicle_selector_sheet.dart';
import '../services/trip_cost_service.dart';
import '../services/fuel_price_service.dart';
import '../services/navigation_service.dart';
import '../services/route_traffic_service.dart';

class RouteResultSheet extends StatefulWidget {
  final RouteModel route;
  final String destination;
  final double destinationLat;
  final double destinationLng;
  final Function(
      RouteModel route,
      String destination,
      double latitude,
      double longitude,
      )? onRouteChanged;
  const RouteResultSheet({
    super.key,
    required this.route,
    required this.destination,
    required this.destinationLat,
    required this.destinationLng,
    this.onRouteChanged,
  });

  @override
  State<RouteResultSheet> createState() =>
      _RouteResultSheetState();
}

class _RouteResultSheetState
    extends State<RouteResultSheet> {
  late VehicleModel selectedVehicle;

  @override
  void initState() {
    super.initState();
    selectedVehicle = VehicleService.vehicles.first;
  }

  @override
  Widget build(BuildContext context) {
    final fuelRequired = TripCostService.fuelRequired(
      distanceKm: widget.route.distanceKm,
      vehicle: selectedVehicle,
    );

    final fuelCost = TripCostService.fuelCost(
      distanceKm: widget.route.distanceKm,
      vehicle: selectedVehicle,
    );

    final fuelPrice = FuelPriceService.getPrice(
      selectedVehicle.fuelType,
    );
    final double tollCost = TripCostService.getTollCost(
      vehicle: selectedVehicle,
      apiTollCost: widget.route.tollCost,
    );    final totalCost =
    TripCostService.totalCost(
      distanceKm: widget.route.distanceKm,
      vehicle: selectedVehicle,
      tollCost: tollCost,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                "🚗 Trip Planner",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 25),

            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
              /* Navigator.pop(context);

                if (widget.onRouteChanged != null) {
                  widget.onRouteChanged!(
                    routes.first,
                    details.name,
                    details.latitude,
                    details.longitude,
                  );
                }*/
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  children: [

                    const Icon(
                      Icons.search,
                      color: Colors.blue,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        widget.destination,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const Icon(
                      Icons.edit_location_alt,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: ListTile(
                leading: Text(
                  selectedVehicle.icon,
                  style: const TextStyle(
                    fontSize: 28,
                  ),
                ),
                title: const Text("Selected Vehicle"),                subtitle: Text(selectedVehicle.name),
                trailing: const Icon(
                  Icons.keyboard_arrow_down,
                ),
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => VehicleSelectorSheet(
                      selectedVehicle: selectedVehicle,
                      onSelected: (vehicle) {
                        setState(() {
                          selectedVehicle = vehicle;
                        });
                      },
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "🛣 Route Summary",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.timer),
                    title: const Text("Estimated Arrival Time (ETA)"),                    subtitle: Text(
                      widget.route.formattedDuration,
                    ),
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(Icons.route),
                    title: const Text("Trip Distance"),
                    subtitle: Text(
                      "${widget.route.distanceKm.toStringAsFixed(1)} km",
                    ),
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(Icons.traffic),
                    title: const Text("Traffic Status"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Builder(
                          builder: (context) {

                            final status =
                            RouteTrafficService.getTrafficStatus(
                              duration: widget.route.duration,
                              staticDuration: widget.route.staticDuration,
                            );

                            Color color = Colors.green;

                            if (status.contains("Moderate")) {
                              color = Colors.orange;
                            }

                            if (status.contains("Heavy")) {
                              color = Colors.red;
                            }

                            return Text(
                              status,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 4),

                        Text(
                          RouteTrafficService.getDelay(
                            duration: widget.route.duration,
                            staticDuration: widget.route.staticDuration,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(Icons.toll),
                    title: const Text("Estimated Toll"),                    subtitle: Text(
                      selectedVehicle.name == "Bike"
                          ? "₹0 (Two-wheelers are toll-exempt)"
                          : tollCost == 0
                          ? "No Toll"
                          : "₹${tollCost.toStringAsFixed(0)}",
                    ),
                  ),

                  const Divider(height: 1),

                  const Divider(height: 1),

                  const Divider(height: 1),

                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "💰 Trip Cost Breakdown",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "⛽ Fuel Needed",
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          "${fuelRequired.toStringAsFixed(2)} "
                              "${selectedVehicle.fuelType == FuelType.electric ? "kWh" : "L"}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "💵 Fuel Cost",
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          "₹${fuelCost.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "🛣 Estimated Toll",
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          selectedVehicle.name == "Bike"
                              ? "₹0"
                              : "₹${tollCost.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const Divider(height: 30),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "💰 Estimated Total",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "₹${totalCost.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),
            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.amber.shade300,
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Trip costs are estimates based on the selected route, current fuel prices and available toll information. Actual expenses may vary.",
                      style: TextStyle(
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(

                onPressed: () async {
                  await NavigationService.openNavigation(
                    latitude: widget.destinationLat,
                    longitude: widget.destinationLng,
                  );
                },
                icon: const Icon(Icons.navigation),
                label: const Text(
    "Start Navigation",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}