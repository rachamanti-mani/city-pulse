import 'package:flutter/material.dart';

import '../../models/route_model.dart';
import '../../models/vehicle_model.dart';
import '../../services/trip_cost_service.dart';

class RouteSummaryCard extends StatelessWidget {
  final RouteModel? route;
  final VehicleModel selectedVehicle;

  const RouteSummaryCard({
    super.key,
    required this.route,
    required this.selectedVehicle,
  });

  // ============================================================
  // TRAFFIC STATUS
  // ============================================================

  String _trafficStatus() {
    if (route == null || route!.staticDuration == null) {
      return "Traffic-aware";
    }

    final trafficSeconds =
    _durationToSeconds(route!.duration);

    final staticSeconds =
    _durationToSeconds(route!.staticDuration!);

    if (trafficSeconds <= 0 || staticSeconds <= 0) {
      return "Traffic-aware";
    }

    final delaySeconds =
        trafficSeconds - staticSeconds;

    if (delaySeconds <= 5 * 60) {
      return "Normal";
    }

    if (delaySeconds <= 20 * 60) {
      return "Moderate";
    }

    return "Heavy";
  }

  // ============================================================
  // TRAFFIC DELAY
  // ============================================================

  String _trafficDelay() {
    if (route == null || route!.staticDuration == null) {
      return "";
    }

    final trafficSeconds =
    _durationToSeconds(route!.duration);

    final staticSeconds =
    _durationToSeconds(route!.staticDuration!);

    if (trafficSeconds <= 0 || staticSeconds <= 0) {
      return "";
    }

    final delaySeconds =
        trafficSeconds - staticSeconds;

    if (delaySeconds <= 0) {
      return "No significant delay";
    }

    final minutes =
    (delaySeconds / 60).round();

    if (minutes < 60) {
      return "+$minutes min delay";
    }

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;

    if (remainingMinutes == 0) {
      return "+$hours hr delay";
    }

    return "+$hours hr $remainingMinutes min delay";
  }

  // ============================================================
  // TRAFFIC COLOR
  // ============================================================

  Color _trafficColor() {
    switch (_trafficStatus()) {
      case "Normal":
        return Colors.green;

      case "Moderate":
        return Colors.orange;

      case "Heavy":
        return Colors.red;

      default:
        return Colors.orange;
    }
  }

  // ============================================================
  // TRAFFIC ICON
  // ============================================================

  IconData _trafficIcon() {
    switch (_trafficStatus()) {
      case "Normal":
        return Icons.check_circle;

      case "Moderate":
        return Icons.warning_amber_rounded;

      case "Heavy":
        return Icons.traffic;

      default:
        return Icons.traffic;
    }
  }

  // ============================================================
  // DURATION PARSER
  // ============================================================

  int _durationToSeconds(String value) {
    final cleaned =
    value.trim().replaceAll("s", "");

    return int.tryParse(cleaned) ?? 0;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    if (route == null) {
      return const SizedBox();
    }

    final payableToll =
    TripCostService.getTollCost(
      vehicle: selectedVehicle,
      apiTollCost: route!.tollCost,
    );

    final trafficStatus =
    _trafficStatus();

    final trafficDelay =
    _trafficDelay();

    final trafficColor =
    _trafficColor();

    final trafficIcon =
    _trafficIcon();

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // ==================================================
            // TITLE
            // ==================================================

            const Text(
              "Route Summary",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            // ==================================================
            // ETA + DISTANCE
            // ==================================================

            Row(
              children: [
                Expanded(
                  child: _infoCard(
                    icon: Icons.schedule,
                    title: "ETA",
                    value: route!.formattedDuration,
                    color: Colors.blue,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _infoCard(
                    icon: Icons.route,
                    title: "Distance",
                    value:
                    "${route!.distanceKm.toStringAsFixed(1)} km",
                    color: Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ==================================================
            // TRAFFIC + TOLL
            // ==================================================

            Row(
              children: [
                Expanded(
                  child: _trafficCard(
                    status: trafficStatus,
                    delay: trafficDelay,
                    icon: trafficIcon,
                    color: trafficColor,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _infoCard(
                    icon: Icons.toll,
                    title: "Toll",
                    value:
                    selectedVehicle.name == "Bike"
                        ? "No Toll"
                        : "₹${payableToll.toStringAsFixed(0)}",
                    color: Colors.purple,
                  ),
                ),
              ],
            ),

            // ==================================================
            // RECOMMENDED ROUTE
            // ==================================================

            if (route!.recommended)
              Padding(
                padding:
                const EdgeInsets.only(top: 18),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius:
                    BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Recommended Route",
                          style: TextStyle(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // NORMAL INFO CARD
  // ============================================================

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 30,
          ),

          const SizedBox(height: 10),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // TRAFFIC CARD
  // ============================================================

  Widget _trafficCard({
    required String status,
    required String delay,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 30,
          ),

          const SizedBox(height: 10),

          const Text(
            "Traffic",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            status,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),

          if (delay.isNotEmpty) ...[
            const SizedBox(height: 4),

            Text(
              delay,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
        ],
      ),
    );
  }
}