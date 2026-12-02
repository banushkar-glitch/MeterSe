import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Central Google Maps API Key (used across web, android, directions, and geocoding)
  static const String googleMapsApiKey = "AIzaSyBwvYyfR1gnz2zzG-l4Fd43PfqUGEIjUeU";

  // ==========================================
  // GOOGLE GEOCODING API
  // ==========================================

  /// Reverse geocodes coordinates (lat, lng) to a human-readable street address
  static Future<String> getAddressFromCoordinates(double lat, double lng) async {
    try {
      final url = Uri.parse(
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$googleMapsApiKey",
      );
      final res = await http.get(url).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'OK' &&
            data['results'] != null &&
            (data['results'] as List).isNotEmpty) {
          final formatted = data['results'][0]['formatted_address'];
          if (formatted != null && formatted.toString().isNotEmpty) {
            return formatted.toString();
          }
        }
      }
    } catch (e) {
      debugPrint("Google Geocoding error: $e");
    }
    return "Location (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})";
  }

  /// Forward geocodes an address string to LatLng coordinates
  static Future<Map<String, double>?> getCoordinatesFromAddress(String address) async {
    try {
      final url = Uri.parse(
        "https://maps.googleapis.com/maps/api/geocode/json?address=${Uri.encodeComponent(address)}&key=$googleMapsApiKey",
      );
      final res = await http.get(url).timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'OK' &&
            data['results'] != null &&
            (data['results'] as List).isNotEmpty) {
          final loc = data['results'][0]['geometry']['location'];
          return {
            'lat': (loc['lat'] as num).toDouble(),
            'lng': (loc['lng'] as num).toDouble(),
          };
        }
      }
    } catch (e) {
      debugPrint("Google Forward Geocoding error: $e");
    }
    return null;
  }

  static String? _cachedBaseUrl;

  static String get baseUrl {
    if (_cachedBaseUrl != null) return _cachedBaseUrl!;
    if (kIsWeb) {
      final host = Uri.base.host.isNotEmpty ? Uri.base.host : "localhost";
      return "http://$host:5000/api";
    }
    return "http://10.47.14.230:5000/api";
  }

  static void setBaseUrl(String url) {
    _cachedBaseUrl = url;
  }

  static List<String> get candidateBaseUrls {
    if (kIsWeb) {
      final host = Uri.base.host.isNotEmpty ? Uri.base.host : "localhost";
      return [
        "http://$host:5000/api",
        "http://localhost:5000/api",
        "http://127.0.0.1:5000/api",
      ];
    }
    return [
      "http://10.47.14.230:5000/api",
      "http://10.0.2.2:5000/api",
      "http://localhost:5000/api",
      "http://127.0.0.1:5000/api",
    ];
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("jwt_token");
  }

  static Future<Map<String, String>> _headers() async {
    final token = await getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  static Future<Map<String, dynamic>> acceptRide(int rideId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ride/accept"),
      headers: await _headers(),
      body: jsonEncode({"ride_id": rideId}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> rejectRide(
      int rideId, int driverId, String reason) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ride/reject"),
      headers: await _headers(),
      body: jsonEncode({
        "ride_id": rideId,
        "driver_id": driverId,
        "rejection_reason": reason,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> markArrived(int rideId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ride/arrived"),
      headers: await _headers(),
      body: jsonEncode({"ride_id": rideId}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> verifyOtp(int rideId, String otp) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ride/verify-otp"),
      headers: await _headers(),
      body: jsonEncode({
        "ride_id": rideId,
        "otp": otp,
      }),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> completeRide(int rideId) async {
    final response = await http.post(
      Uri.parse("$baseUrl/ride/complete"),
      headers: await _headers(),
      body: jsonEncode({"ride_id": rideId}),
    );
    return jsonDecode(response.body);
  }

  static Future<Map<String, dynamic>> cancelRide(int rideId) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/ride/cancel"),
        headers: await _headers(),
        body: jsonEncode({"ride_id": rideId}),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("cancelRide error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> submitRating(
      int rideId, int rating, String review) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/ride/rate"),
        headers: await _headers(),
        body: jsonEncode({
          "ride_id": rideId,
          "rating": rating,
          "review": review,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("submitRating error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<void> updateLiveLocation(
      int rideId, double lat, double lng) async {
    try {
      await http.post(
        Uri.parse("$baseUrl/ride/update-location"),
        headers: await _headers(),
        body: jsonEncode({
          "ride_id": rideId,
          "lat": lat,
          "lng": lng,
        }),
      );
    } catch (e) {
      debugPrint("updateLiveLocation error: $e");
    }
  }

  static Future<void> updateDriverStatus(bool isOnline) async {
    try {
      await http.post(
        Uri.parse("$baseUrl/driver/update-status"),
        headers: await _headers(),
        body: jsonEncode({"is_online": isOnline}),
      );
    } catch (e) {
      debugPrint("updateDriverStatus error: $e");
    }
  }

  static Future<void> updateDriverLocation(double lat, double lng) async {
    try {
      await http.post(
        Uri.parse("$baseUrl/driver/update-location"),
        headers: await _headers(),
        body: jsonEncode({"lat": lat, "lng": lng}),
      );
    } catch (e) {
      debugPrint("updateDriverLocation error: $e");
    }
  }

  static Future<Map<String, dynamic>> getDriverProfile() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/driver/profile"),
        headers: await _headers(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("getDriverProfile error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updateDriverProfile(
      Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/driver/update-profile"),
        headers: await _headers(),
        body: jsonEncode(data),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("updateDriverProfile error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getDriverTrips(String filter) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/driver/my-trips?filter=$filter"),
        headers: await _headers(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("getDriverTrips error: $e");
      return {"success": false, "message": e.toString(), "trips": [], "summary": {}};
    }
  }

  static Future<Map<String, dynamic>> getDriverDashboard() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/driver/dashboard"),
        headers: await _headers(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("getDriverDashboard error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> changePassword(
      String oldPassword, String newPassword) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/driver/change-password"),
        headers: await _headers(),
        body: jsonEncode({
          "old_password": oldPassword,
          "new_password": newPassword,
        }),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("changePassword error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getDocuments() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/documents/list"),
        headers: await _headers(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("getDocuments error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getDriverLanguage() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/driver/language"),
        headers: await _headers(),
      ).timeout(const Duration(seconds: 5));
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("getDriverLanguage error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updateDriverLanguage(
      String language) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/driver/language"),
        headers: await _headers(),
        body: jsonEncode({"language": language}),
      ).timeout(const Duration(seconds: 5));
      return jsonDecode(response.body);
    } catch (e) {
      debugPrint("updateDriverLanguage error: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  static Future<Map<String, dynamic>> logoutDriver() async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/driver/logout"),
        headers: await _headers(),
      );
      return jsonDecode(response.body);
    } catch (e) {
      return {"success": true};
    }
  }
}
