import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;
import '../api_serive.dart';

class DirectionResult {
  final List<LatLng> polylinePoints;
  final String distanceText;
  final double distanceKm;
  final String durationText;
  final int durationSeconds;

  DirectionResult({
    required this.polylinePoints,
    required this.distanceText,
    required this.distanceKm,
    required this.durationText,
    required this.durationSeconds,
  });
}

class DirectionsService {
  /// Fetches real Google Directions route, with fallback if API is unavailable.
  static Future<DirectionResult> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final apiKey = ApiService.googleMapsApiKey;
      final url = "https://maps.googleapis.com/maps/api/directions/json?"
          "origin=${origin.latitude},${origin.longitude}"
          "&destination=${destination.latitude},${destination.longitude}"
          "&mode=driving"
          "&key=$apiKey";

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 8),
          );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["status"] == "OK" &&
            data["routes"] != null &&
            (data["routes"] as List).isNotEmpty) {
          final route = data["routes"][0];
          final leg = route["legs"][0];

          final distanceText = leg["distance"]["text"] ?? "";
          final distanceMeters = (leg["distance"]["value"] ?? 0) as int;
          final durationText = leg["duration"]["text"] ?? "";
          final durationSeconds = (leg["duration"]["value"] ?? 0) as int;

          final polylineString = route["overview_polyline"]["points"];
          final polylinePoints = PolylinePoints();
          final decoded = polylinePoints.decodePolyline(polylineString);

          final List<LatLng> points = decoded
              .map((p) => LatLng(p.latitude, p.longitude))
              .toList();

          return DirectionResult(
            polylinePoints: points,
            distanceText: distanceText,
            distanceKm: distanceMeters / 1000.0,
            durationText: durationText,
            durationSeconds: durationSeconds,
          );
        } else {
          debugPrint("Google Directions API status: ${data["status"]}");
        }
      }
    } catch (e) {
      debugPrint("DirectionsService exception: $e");
    }

    // Fallback: Haversine distance and direct points
    return _calculateFallbackRoute(origin, destination);
  }

  static DirectionResult _calculateFallbackRoute(
      LatLng origin, LatLng destination) {
    const double p = 0.017453292519943295; // Math.PI / 180
    final a = 0.5 -
        cos((destination.latitude - origin.latitude) * p) / 2 +
        cos(origin.latitude * p) *
            cos(destination.latitude * p) *
            (1 - cos((destination.longitude - origin.longitude) * p)) /
            2;
    final double distKm = 12742 * asin(sqrt(a)); // 2 * R * asin...

    // Average auto-rickshaw speed: ~25 km/h in city traffic
    final int estimatedMinutes = max(1, (distKm / 25.0 * 60).round());
    final int estimatedSeconds = estimatedMinutes * 60;

    // Generate smooth line between origin and destination (5 steps)
    final List<LatLng> points = [];
    const int steps = 10;
    for (int i = 0; i <= steps; i++) {
      final double fraction = i / steps;
      points.add(LatLng(
        origin.latitude + (destination.latitude - origin.latitude) * fraction,
        origin.longitude +
            (destination.longitude - origin.longitude) * fraction,
      ));
    }

    return DirectionResult(
      polylinePoints: points,
      distanceText: "${distKm.toStringAsFixed(1)} km",
      distanceKm: distKm,
      durationText: "$estimatedMinutes mins",
      durationSeconds: estimatedSeconds,
    );
  }
}

