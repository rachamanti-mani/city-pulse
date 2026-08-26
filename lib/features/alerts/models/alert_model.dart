class AlertModel {
  final String id;
  final String title;
  final String description;
  final String severity;
  final String event;

  final DateTime? startTime;
  final DateTime? endTime;

  final String source;

  const AlertModel({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.event,
    this.startTime,
    this.endTime,
    required this.source,
  });

  factory AlertModel.fromApi(Map<String, dynamic> json) {
    return AlertModel(
      id: json["event"] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: json["event"] ?? "Weather Alert",
      description: json["description"] ?? "",
      severity: json["severity"] ?? "Unknown",
      event: json["event"] ?? "",
      startTime: json["start"] != null
          ? DateTime.fromMillisecondsSinceEpoch(
        json["start"] * 1000,
      )
          : null,
      endTime: json["end"] != null
          ? DateTime.fromMillisecondsSinceEpoch(
        json["end"] * 1000,
      )
          : null,
      source: json["sender_name"] ?? "Weather Service",
    );
  }
}