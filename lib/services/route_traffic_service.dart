class RouteTrafficService {
  static String getTrafficStatus({
    required String duration,
    String? staticDuration,
  }) {
    if (staticDuration == null) {
      return "🟢 Light Traffic";
    }

    final trafficSeconds =
        int.tryParse(duration.replaceAll("s", "")) ?? 0;

    final normalSeconds =
        int.tryParse(staticDuration.replaceAll("s", "")) ?? 0;

    if (normalSeconds == 0) {
      return "🟢 Light Traffic";
    }

    final delay = trafficSeconds - normalSeconds;

    if (delay <= 300) {
      return "🟢 Light Traffic";
    }

    if (delay <= 1200) {
      return "🟡 Moderate Traffic";
    }

    return "🔴 Heavy Traffic";
  }

  static String getDelay({
    required String duration,
    String? staticDuration,
  }) {
    if (staticDuration == null) {
      return "No significant delay";
    }

    final trafficSeconds =
        int.tryParse(duration.replaceAll("s", "")) ?? 0;

    final normalSeconds =
        int.tryParse(staticDuration.replaceAll("s", "")) ?? 0;

    final delay = trafficSeconds - normalSeconds;

    if (delay <= 60) {
      return "No significant delay";
    }

    final minutes = (delay / 60).round();

    return "Approx. $minutes min delay";
  }
}