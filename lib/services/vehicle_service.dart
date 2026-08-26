import '../models/vehicle_model.dart';

class VehicleService {
  static const List<VehicleModel> vehicles = [

    VehicleModel(
      name: "Bike",
      icon: "🏍",
      fuelType: FuelType.petrol,
      mileage: 45,
    ),

    VehicleModel(
      name: "Petrol Car",
      icon: "🚗",
      fuelType: FuelType.petrol,
      mileage: 15,
    ),

    VehicleModel(
      name: "Diesel Car",
      icon: "🚙",
      fuelType: FuelType.diesel,
      mileage: 20,
    ),

    VehicleModel(
      name: "Electric Car",
      icon: "⚡",
      fuelType: FuelType.electric,
      mileage: 6,
    ),
  ];
}