class TrafficModel {
  final String areaName;
  final String trafficStatus;
  final String delay;
  final bool hasAlternativeRoutes;

  const TrafficModel({
    required this.areaName,
    required this.trafficStatus,
    required this.delay,
    required this.hasAlternativeRoutes,
  });
}