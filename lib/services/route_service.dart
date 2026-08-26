import 'dart:convert';

import 'package:http/http.dart' as http;
import '../models/route_model.dart';

class RouteService {
  // KEEP YOUR EXISTING GOOGLE API KEY HERE
  static const String apiKey =
      "AIzaSyC_T7yJrobRRhbIWwU86cyjrkwOhJweMrA";

  Future<List<RouteModel>> getBestRoute({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
    required String emissionType,
  }) async {
    // ==========================================================
    // ROUTES API
    // ==========================================================

    final url = Uri.parse(
      "https://routes.googleapis.com/directions/v2:computeRoutes",
    );

    // ==========================================================
    // REQUEST
    // ==========================================================

    final response = await http.post(
      url,

      headers: {
        "Content-Type": "application/json",

        "X-Goog-Api-Key": apiKey,

        // ------------------------------------------------------
        // RESPONSE FIELDS
        // ------------------------------------------------------

        "X-Goog-FieldMask":
        "routes.duration,"
            "routes.staticDuration,"
            "routes.distanceMeters,"
            "routes.polyline.encodedPolyline,"
            "routes.travelAdvisory.tollInfo,"
            "routes.legs.duration,"
            "routes.legs.staticDuration,"
            "routes.legs.distanceMeters,"
            "routes.legs.travelAdvisory.tollInfo",
      },

      body: jsonEncode({
        // ======================================================
        // ORIGIN
        // ======================================================

        "origin": {
          "location": {
            "latLng": {
              "latitude": originLat,
              "longitude": originLng,
            },
          },
        },

        // ======================================================
        // DESTINATION
        // ======================================================

        "destination": {
          "location": {
            "latLng": {
              "latitude": destinationLat,
              "longitude": destinationLng,
            },
          },
        },

        // ======================================================
        // TRAVEL MODE
        // ======================================================

        "travelMode": "DRIVE",
        "routeModifiers": {
          "vehicleInfo": {
            "emissionType": emissionType,
          },
        },

        // ======================================================
        // TRAFFIC AWARE
        // ======================================================

        "routingPreference": "TRAFFIC_AWARE",

        // ======================================================
        // ALTERNATIVE ROUTES
        // ======================================================

        "computeAlternativeRoutes": true,

        // ======================================================
        // TOLL CALCULATION
        // ======================================================

        "extraComputations": [
          "TOLLS",
        ],
      }),
    );

    // ==========================================================
    // API ERROR
    // ==========================================================

    if (response.statusCode != 200) {
      throw Exception(
        "Routes API error "
            "(${response.statusCode}): "
            "${response.body}",
      );
    }

    // ==========================================================
    // DECODE RESPONSE
    // ==========================================================

    final Map<String, dynamic> json =
    jsonDecode(response.body);

    final List<dynamic> routes =
        json["routes"] ?? [];

    // ==========================================================
    // NO ROUTES
    // ==========================================================

    if (routes.isEmpty) {
      return [];
    }

    // ==========================================================
    // CREATE ROUTE MODELS
    // ==========================================================

    return List.generate(
      routes.length,
          (index) {
        final route =
        routes[index] as Map<String, dynamic>;

        return RouteModel.fromJson(
          route,
          recommended: index == 0,
        );
      },
    );
  }
}