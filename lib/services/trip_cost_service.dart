import '../models/vehicle_model.dart';
import 'fuel_price_service.dart';

class TripCostService {

  static double fuelRequired({
    required double distanceKm,
    required VehicleModel vehicle,
  }) {
    return distanceKm / vehicle.mileage;
  }

  static double fuelCost({
    required double distanceKm,
    required VehicleModel vehicle,
  }) {

    final fuel =
    fuelRequired(
      distanceKm: distanceKm,
      vehicle: vehicle,
    );

    final price =
    FuelPriceService.getPrice(
      vehicle.fuelType,
    );

    return fuel * price;
  }

  static double totalCost({
    required double distanceKm,
    required VehicleModel vehicle,
    required double tollCost,
  }) {

    return fuelCost(
      distanceKm: distanceKm,
      vehicle: vehicle,
    ) +
        tollCost;
  }
  static double getTollCost({
    required VehicleModel vehicle,
    required double apiTollCost,
  }) {
    // Two-wheelers are toll-exempt in India
    if (vehicle.name == "Bike") {
      return 0;
    }

    return apiTollCost;
  }
}