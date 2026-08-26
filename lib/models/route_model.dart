class TollDetail {
  final String? name;
  final double amount;
  final bool priceAvailable;

  const TollDetail({
    this.name,
    required this.amount,
    this.priceAvailable = true,
  });
}

class RouteModel {
  final String duration;
  final double distanceKm;

  final String traffic;

  final String polyline;

  final bool recommended;

  final double tollCost;

  final String? staticDuration;

  final List<TollDetail> tolls;

  const RouteModel({
    required this.duration,
    required this.distanceKm,
    required this.traffic,
    required this.polyline,
    required this.tollCost,
    this.recommended = false,
    this.staticDuration,
    this.tolls = const [],
  });

  // ============================================================
  // FORMATTED DURATION
  // ============================================================

  String get formattedDuration {
    final seconds =
        int.tryParse(
          duration.replaceAll("s", ""),
        ) ??
            0;

    final hours = seconds ~/ 3600;

    final minutes =
        (seconds % 3600) ~/ 60;

    if (hours == 0) {
      return "$minutes min";
    }

    return "$hours hr "
        "${minutes.toString().padLeft(2, '0')} min";
  }

  // ============================================================
  // NORMAL / STATIC DURATION
  // ============================================================

  String? get formattedStaticDuration {
    if (staticDuration == null) {
      return null;
    }

    final seconds =
        int.tryParse(
          staticDuration!.replaceAll("s", ""),
        ) ??
            0;

    final hours = seconds ~/ 3600;

    final minutes =
        (seconds % 3600) ~/ 60;

    if (hours == 0) {
      return "$minutes min";
    }

    return "$hours hr "
        "${minutes.toString().padLeft(2, '0')} min";
  }

  // ============================================================
  // TRAFFIC DELAY
  // ============================================================

  int get trafficDelaySeconds {
    if (staticDuration == null) {
      return 0;
    }

    final trafficSeconds =
        int.tryParse(
          duration.replaceAll("s", ""),
        ) ??
            0;

    final normalSeconds =
        int.tryParse(
          staticDuration!.replaceAll("s", ""),
        ) ??
            0;

    final delay =
        trafficSeconds - normalSeconds;

    return delay > 0 ? delay : 0;
  }

  // ============================================================
  // FORMATTED TRAFFIC DELAY
  // ============================================================

  String get formattedTrafficDelay {
    final seconds =
        trafficDelaySeconds;

    if (seconds <= 0) {
      return "No significant delay";
    }

    final minutes =
    (seconds / 60).round();

    if (minutes < 60) {
      return "+$minutes min delay";
    }

    final hours =
        minutes ~/ 60;

    final remainingMinutes =
        minutes % 60;

    if (remainingMinutes == 0) {
      return "+$hours hr delay";
    }

    return "+$hours hr "
        "$remainingMinutes min delay";
  }

  // ============================================================
  // TRAFFIC STATUS
  // ============================================================

  String get trafficStatus {
    final delay =
        trafficDelaySeconds;

    if (staticDuration == null) {
      return traffic;
    }

    if (delay <= 5 * 60) {
      return "Normal";
    }

    if (delay <= 20 * 60) {
      return "Moderate";
    }

    return "Heavy";
  }

  // ============================================================
  // TOLL COUNT
  // ============================================================

  int get tollCount {
    return tolls.length;
  }

  // ============================================================
  // TOTAL TOLL FROM DETAILS
  // ============================================================

  double get calculatedTollTotal {
    if (tolls.isEmpty) {
      return tollCost;
    }

    return tolls.fold(
      0.0,
          (total, toll) =>
      total + toll.amount,
    );
  }

  // ============================================================
  // TOLL PARSING
  // ============================================================

  factory RouteModel.fromJson(
      Map<String, dynamic> json, {
        bool recommended = false,
      }) {
    // ============================================================
    // ROUTE ADVISORY
    // ============================================================

    final routeAdvisory =
    json["travelAdvisory"];

    // ============================================================
    // TOLL INFORMATION
    // ============================================================

    final routeTollInfo =
    routeAdvisory?["tollInfo"];

    final routePrices =
    routeTollInfo?["estimatedPrice"];

    double routeToll = 0;

    final List<TollDetail> routeTolls = [];

    // ------------------------------------------------------------
    // ROUTE-LEVEL TOLL
    // ------------------------------------------------------------

    if (routePrices is List) {
      for (final price in routePrices) {
        if (price is! Map) {
          continue;
        }

        final amount =
        _priceToAmount(price);

        if (amount <= 0) {
          continue;
        }

        routeToll += amount;

        routeTolls.add(
          TollDetail(
            amount: amount,
            priceAvailable: true,
          ),
        );
      }
    }

    // ============================================================
    // LEG-LEVEL TOLLS
    // ============================================================

    final List<TollDetail> legTolls = [];

    final legs =
    json["legs"];

    if (legs is List) {
      for (final leg in legs) {
        if (leg is! Map<String, dynamic>) {
          continue;
        }

        final legAdvisory =
        leg["travelAdvisory"];

        final legTollInfo =
        legAdvisory?["tollInfo"];

        final legPrices =
        legTollInfo?["estimatedPrice"];

        if (legPrices is! List) {
          continue;
        }

        for (final price in legPrices) {
          if (price is! Map) {
            continue;
          }

          final amount =
          _priceToAmount(price);

          if (amount <= 0) {
            continue;
          }

          legTolls.add(
            TollDetail(
              amount: amount,
              priceAvailable: true,
            ),
          );
        }
      }
    }

    // ============================================================
    // IMPORTANT TOLL RULE
    //
    // Route-level toll is the authoritative total when available.
    //
    // DO NOT add:
    //
    // Route toll + Leg toll
    //
    // because they can represent the same toll amount.
    // ============================================================

    double totalToll = 0;

    List<TollDetail> finalTolls = [];

    if (routeTolls.isNotEmpty) {
      // Use route-level amount only.
      totalToll = routeToll;

      finalTolls = routeTolls;
    } else if (legTolls.isNotEmpty) {
      // Route-level price unavailable.
      // Use leg-level amounts as fallback.
      totalToll = legTolls.fold(
        0.0,
            (total, toll) =>
        total + toll.amount,
      );

      finalTolls = legTolls;
    } else if (routeTollInfo != null) {
      // Toll detected but price unavailable.
      totalToll = 0;

      finalTolls = [
        const TollDetail(
          amount: 0,
          priceAvailable: false,
        ),
      ];
    }

    // ============================================================
    // RETURN ROUTE
    // ============================================================

    return RouteModel(
      duration:
      json["duration"]?.toString() ??
          "0s",

      distanceKm:
      ((json["distanceMeters"] ?? 0) /
          1000)
          .toDouble(),

      traffic:
      routeAdvisory == null
          ? "Unknown"
          : "Traffic-aware",

      polyline:
      json["polyline"]
      ?["encodedPolyline"]
          ?.toString() ??
          "",

      tollCost:
      totalToll,

      recommended:
      recommended,

      staticDuration:
      json["staticDuration"]
          ?.toString(),

      tolls:
      finalTolls,
    );
  }

  // ============================================================
  // PRICE → DOUBLE
  // ============================================================

  static double _priceToAmount(
      Map price,
      ) {
    final units =
        double.tryParse(
          price["units"]?.toString() ??
              "0",
        ) ??
            0;

    final nanos =
        double.tryParse(
          price["nanos"]?.toString() ??
              "0",
        ) ??
            0;

    return units +
        (nanos / 1000000000);
  }
}