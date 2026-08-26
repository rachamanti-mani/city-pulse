import '../models/vehicle_model.dart';

class FuelPriceService {
  // V1 prices (can be updated anytime)

  static const double petrolPrice = 108.00; // ₹/L

  static const double dieselPrice = 96.00; // ₹/L

  static const double electricityPrice = 8.50; // ₹/kWh

  static double getPrice(FuelType fuelType) {
    switch (fuelType) {
      case FuelType.petrol:
        return petrolPrice;

      case FuelType.diesel:
        return dieselPrice;

      case FuelType.electric:
        return electricityPrice;
    }
  }
}