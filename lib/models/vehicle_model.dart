enum FuelType {
  petrol,
  diesel,
  electric,
}

class VehicleModel {
  final String name;
  final String icon;
  final FuelType fuelType;
  final double mileage;

  const VehicleModel({
    required this.name,
    required this.icon,
    required this.fuelType,
    required this.mileage,
  });
}