import 'package:flutter/material.dart';

import '../../models/vehicle_model.dart';

class VehicleCard extends StatelessWidget {
  final VehicleModel? selectedVehicle;
  final VoidCallback onTap;

  const VehicleCard({
    super.key,
    required this.selectedVehicle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [

              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.blue.withValues(alpha: .1),
                child: Text(
                  selectedVehicle?.icon ?? "🚗",
                  style: const TextStyle(
                    fontSize: 28,
                  ),
                ),
              ),

              const SizedBox(width: 18),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      "Selected Vehicle",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      selectedVehicle?.name ?? "Choose Vehicle",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      selectedVehicle == null
                          ? ""
                          : selectedVehicle!.fuelType == FuelType.electric
                          ? "Mileage : ${selectedVehicle!.mileage} km/kWh"
                          : "Mileage : ${selectedVehicle!.mileage} km/L",
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                )
              ),

              const Icon(
                Icons.keyboard_arrow_down,
                size: 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}