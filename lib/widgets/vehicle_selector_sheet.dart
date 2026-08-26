import 'package:flutter/material.dart';

import '../models/vehicle_model.dart';
import '../services/vehicle_service.dart';

class VehicleSelectorSheet extends StatelessWidget {
  final VehicleModel selectedVehicle;
  final ValueChanged<VehicleModel> onSelected;

  const VehicleSelectorSheet({
    super.key,
    required this.selectedVehicle,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            16,
            8,
            16,
            24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  "Choose Vehicle",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              ...VehicleService.vehicles.map(
                    (vehicle) {
                  final bool isSelected =
                      selectedVehicle.name == vehicle.name;

                  return Card(
                    elevation: 0,
                    margin: const EdgeInsets.symmetric(
                      vertical: 5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.blue
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ListTile(
                      contentPadding:
                      const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),

                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor:
                        Colors.blue.withValues(alpha: 0.1),
                        child: Text(
                          vehicle.icon,
                          style: const TextStyle(
                            fontSize: 24,
                          ),
                        ),
                      ),

                      title: Text(
                        vehicle.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),

                      subtitle: Text(
                        vehicle.fuelType == FuelType.electric
                            ? "${vehicle.mileage} km/kWh"
                            : "${vehicle.mileage} km/L",
                      ),

                      trailing: isSelected
                          ? const Icon(
                        Icons.check_circle,
                        color: Colors.blue,
                      )
                          : const Icon(
                        Icons.radio_button_unchecked,
                      ),

                      onTap: () {
                        onSelected(vehicle);

                        // Close ONLY the bottom sheet.
                        Navigator.of(context).pop();
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}