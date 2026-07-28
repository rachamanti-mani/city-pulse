class AreaStatus {
  final String traffic;
  final String trafficMessage;

  final String electricity;
  final String electricityMessage;

  final String water;
  final String waterMessage;

  final String waste;
  final String wasteMessage;

  AreaStatus({
    required this.traffic,
    required this.trafficMessage,
    required this.electricity,
    required this.electricityMessage,
    required this.water,
    required this.waterMessage,
    required this.waste,
    required this.wasteMessage,
  });

  factory AreaStatus.fromMap(Map<String, dynamic> map) {
    return AreaStatus(
      traffic: map['traffic'] ?? '',
      trafficMessage: map['trafficMessage'] ?? '',

      electricity: map['electricity'] ?? '',
      electricityMessage: map['electricityMessage'] ?? '',

      water: map['water'] ?? '',
      waterMessage: map['waterMessage'] ?? '',

      waste: map['waste'] ?? '',
      wasteMessage: map['wasteMessage'] ?? '',
    );
  }
}