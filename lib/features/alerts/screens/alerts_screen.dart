import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../services/location_service.dart';
import '../models/alert_model.dart';
import '../services/alert_service.dart';
import '../widgets/alert_card.dart';
import '../widgets/empty_alerts.dart';
import 'alert_details_screen.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {

  final AlertService _alertService = AlertService();
  final LocationService _locationService = LocationService();

  bool loading = true;

  List<AlertModel> alerts = [];

  String locationName = "Detecting Location...";

  @override
  void initState() {
    super.initState();
    loadAlerts();
  }

  Future<void> loadAlerts() async {

    try {

      Position position =
      await _locationService.getCurrentLocation();

      locationName =
      "${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)}";

      alerts = await _alertService.getAlerts(
        latitude: position.latitude,
        longitude: position.longitude,
      );

    } catch (e) {

      debugPrint(e.toString());

    }

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Alerts"),
        centerTitle: true,
      ),

      body: loading

          ? const Center(
        child: CircularProgressIndicator(),
      )

          : RefreshIndicator(

        onRefresh: loadAlerts,

        child: alerts.isEmpty

            ? const EmptyAlerts()

            : ListView(
          padding: const EdgeInsets.all(16),
          children: [

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.location_on,
                  color: Colors.red,
                ),
                title: const Text(
                  "Current Location",
                ),
                subtitle: Text(locationName),
              ),
            ),

            const SizedBox(height: 15),

            ...alerts.map(

                  (alert) => AlertCard(

                alert: alert,

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AlertDetailsScreen(
                            alert: alert,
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