import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../api_serive.dart';
import '../../services/directions_service.dart';
import '../../utils/app_text.dart';
import '../slidedrawer/slidebar_screen.dart';

enum DriverTripState {
  idle,
  requestReceived,
  headingToPickup,
  arrivedAtPickup,
  inTransitToDrop,
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Map & Location
  GoogleMapController? mapController;
  BitmapDescriptor? rickshawIcon;
  LatLng currentPosition = const LatLng(18.5204, 73.8567);
  LatLng? previousPosition;
  StreamSubscription<Position>? positionStream;
  Timer? animationTimer;

  // Real-time trip state
  DriverTripState tripState = DriverTripState.idle;
  Map<String, dynamic>? activeRide;

  // Active Trip Coordinates & Details
  LatLng? pickupLatLng;
  LatLng? dropLatLng;
  String pickupAddress = "";
  String dropAddress = "";
  String customerName = "Customer";
  String customerPhone = "";
  double tripFare = 0.0;
  String tripDistanceText = "";
  String pickupDistanceText = "";
  String tripEtaText = "";

  // Markers and Polylines
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};

  // Timers
  Timer? rideRequestTimer;
  Timer? locationSyncTimer;
  DateTime? lastRouteRecalculationTime;

  // State flags
  bool isOnline = true;
  bool isFetchingRide = false;
  bool isProcessingAction = false;
  bool isLoadingDashboard = false;

  // Dashboard Data
  String driverName = "";
  String vehicleNumber = "";
  String vehicleType = "";
  String phone = "";
  int driverId = 0;
  int totalRides = 0;
  double todayEarnings = 0.0;

  // OTP Controller
  final TextEditingController otpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadRickshawIcon();
    _initLocation();
    fetchDashboard();
    _startRidePolling();
  }

  // ---------------------------------------------------------------------------
  // 1. LOCATION & GPS TRACKING
  // ---------------------------------------------------------------------------

  Future<void> _initLocation() async {
    await _getLocation();
    _startLiveTracking();
  }

  Future<void> _getLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        debugPrint("Location permission denied");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final newPosition = LatLng(position.latitude, position.longitude);

      if (mounted) {
        setState(() {
          currentPosition = newPosition;
          _updateMarkers();
        });
      }

      ApiService.updateDriverLocation(newPosition.latitude, newPosition.longitude);

      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(newPosition, 16),
      );

      fetchNewRideRequest();
    } catch (e) {
      debugPrint("Get location error: $e");
    }
  }

  void _startLiveTracking() {
    try {
      positionStream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 5,
        ),
      ).listen((position) {
        final newPosition = LatLng(position.latitude, position.longitude);

        if (previousPosition == null) {
          previousPosition = newPosition;
          if (mounted) {
            setState(() {
              currentPosition = newPosition;
              _updateMarkers();
            });
          }
        } else {
          _animateMarker(previousPosition!, newPosition);
          previousPosition = newPosition;
        }

        // Live location sync to backend during active trips (every 3s)
        if (tripState == DriverTripState.headingToPickup ||
            tripState == DriverTripState.inTransitToDrop) {
          _handleActiveTripLiveUpdates(newPosition);
        }
      }, onError: (e) {
        debugPrint("Live tracking stream error: $e");
      });
    } catch (e) {
      debugPrint("Live tracking init error: $e");
    }
  }

  void _animateMarker(LatLng start, LatLng end) {
    animationTimer?.cancel();
    const int steps = 20;
    int currentStep = 0;

    animationTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      currentStep++;
      double lat =
          start.latitude + (end.latitude - start.latitude) * (currentStep / steps);
      double lng = start.longitude +
          (end.longitude - start.longitude) * (currentStep / steps);

      if (mounted) {
        setState(() {
          currentPosition = LatLng(lat, lng);
          _updateMarkers();
        });
      }

      if (currentStep >= steps) {
        timer.cancel();
      }
    });
  }

  void _handleActiveTripLiveUpdates(LatLng pos) {
    if (activeRide == null) return;
    final rideId = (activeRide!["id"] as num).toInt();

    // Sync coordinates to backend
    ApiService.updateLiveLocation(rideId, pos.latitude, pos.longitude);

    // Recalculate route periodically (every 15s) or if distance changed
    final now = DateTime.now();
    if (lastRouteRecalculationTime == null ||
        now.difference(lastRouteRecalculationTime!).inSeconds >= 15) {
      lastRouteRecalculationTime = now;

      if (tripState == DriverTripState.headingToPickup && pickupLatLng != null) {
        _drawRoute(origin: pos, destination: pickupLatLng!);
      } else if (tripState == DriverTripState.inTransitToDrop && dropLatLng != null) {
        _drawRoute(origin: pos, destination: dropLatLng!);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 2. MARKERS & ROUTE POLYLINES
  // ---------------------------------------------------------------------------

  Future<BitmapDescriptor> getAutoEmojiMarker() async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    const double size = 76.0;

    // Shadow
    final shadowPaint = Paint()..color = Colors.black26;
    canvas.drawCircle(
        const Offset(size / 2, size / 2 + 2), size / 2 - 2, shadowPaint);

    // Yellow background circle
    final bgPaint = Paint()..color = const Color(0xFFFFD329);
    canvas.drawCircle(const Offset(size / 2, size / 2), size / 2 - 4, bgPaint);

    // Black border ring
    final borderPaint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(
        const Offset(size / 2, size / 2), size / 2 - 4, borderPaint);

    // Auto Emoji
    final textPainter = TextPainter(
      text: const TextSpan(
        text: "🛺",
        style: TextStyle(fontSize: 34),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset((size - textPainter.width) / 2,
          (size - textPainter.height) / 2 - 1),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await img.toByteData(format: ImageByteFormat.png);
    return BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  Future<void> loadRickshawIcon() async {
    try {
      final emojiDescriptor = await getAutoEmojiMarker();
      if (mounted) {
        setState(() {
          rickshawIcon = emojiDescriptor;
          _updateMarkers();
        });
      }
      return;
    } catch (e) {
      debugPrint("Auto emoji marker error: $e");
    }

    try {
      final assetIcon = await BitmapDescriptor.asset(
        const ImageConfiguration(size: Size(60, 60)),
        "assets/transport.png",
      );
      if (mounted) {
        setState(() {
          rickshawIcon = assetIcon;
          _updateMarkers();
        });
      }
    } catch (e) {
      debugPrint("Asset transport.png error: $e");
    }
  }

  void _updateMarkers() {
    final Set<Marker> newMarkers = {};

    // 1. Driver's Auto Marker
    newMarkers.add(
      Marker(
        markerId: const MarkerId("driver_auto"),
        position: currentPosition,
        icon: rickshawIcon ??
            BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        anchor: const Offset(0.5, 0.5),
        zIndex: 5,
        infoWindow: InfoWindow(
          title: "🛺 ${driverName.isNotEmpty ? driverName : AppText.getText('My Auto')}",
          snippet: vehicleNumber.isNotEmpty
              ? "${AppText.getText('Vehicle')}: $vehicleNumber"
              : AppText.getText("Live Location"),
        ),
      ),
    );

    // 2. Pickup Marker (Green)
    if (pickupLatLng != null &&
        tripState != DriverTripState.idle &&
        tripState != DriverTripState.inTransitToDrop) {
      newMarkers.add(
        Marker(
          markerId: const MarkerId("pickup_point"),
          position: pickupLatLng!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(
            title: "🟢 ${AppText.getText('Pickup')}: $customerName",
            snippet: pickupAddress,
          ),
        ),
      );
    }

    // 3. Drop Marker (Red)
    if (dropLatLng != null &&
        (tripState == DriverTripState.requestReceived ||
            tripState == DriverTripState.inTransitToDrop)) {
      newMarkers.add(
        Marker(
          markerId: const MarkerId("drop_point"),
          position: dropLatLng!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: "🔴 ${AppText.getText('Destination (Drop)')}",
            snippet: dropAddress,
          ),
        ),
      );
    }

    markers = newMarkers;
  }

  Future<void> _drawRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    final result = await DirectionsService.getRoute(
      origin: origin,
      destination: destination,
    );

    if (mounted) {
      setState(() {
        tripDistanceText = result.distanceText;
        tripEtaText = result.durationText;

        polylines = {
          Polyline(
            polylineId: const PolylineId("active_route"),
            color: const Color(0xFF6FBF3A),
            width: 6,
            points: result.polylinePoints,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
          ),
        };
      });

      _fitRouteInCamera(origin, destination);
    }
  }

  void _fitRouteInCamera(LatLng p1, LatLng p2) {
    if (mapController == null) return;

    double south = min(p1.latitude, p2.latitude);
    double north = max(p1.latitude, p2.latitude);
    double west = min(p1.longitude, p2.longitude);
    double east = max(p1.longitude, p2.longitude);

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 65),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. DASHBOARD & RIDE REQUEST POLLING
  // ---------------------------------------------------------------------------

  Future<void> fetchDashboard() async {
    try {
      final token = await ApiService.getToken();
      if (token == null) return;

      final response = await http.get(
        Uri.parse("${ApiService.baseUrl}/driver/dashboard"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data["success"] == true) {
        final backendLang = data["data"]?["language"]?.toString();
        if (backendLang != null &&
            backendLang.trim().isNotEmpty &&
            AppText.normalizeLanguage(backendLang) != AppText.selectedLanguage) {
          await AppText.setLanguage(backendLang, syncBackend: false);
        }
        if (mounted) {
          setState(() {
            driverName = data["data"]["name"] ?? "";
            driverId = data["data"]["id"] ?? 0;
            phone = data["data"]["phone"] ?? "";
            vehicleNumber = data["data"]["vehicle_number"] ?? "";
            vehicleType = data["data"]["vehicle_type"] ?? "";
            totalRides = data["data"]["total_rides"] ?? 0;
            todayEarnings =
                double.tryParse(data["data"]["today_earnings"].toString()) ?? 0.0;
            isOnline = data["data"]["is_online"] ?? true;
          });
        }
      }
    } catch (e) {
      debugPrint("Dashboard Exception: $e");
    }
  }

  void _startRidePolling() {
    rideRequestTimer?.cancel();
    rideRequestTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (isOnline && tripState == DriverTripState.idle) {
        fetchNewRideRequest();
      }
    });
  }

  Future<void> fetchNewRideRequest() async {
    if (isFetchingRide || !isOnline || tripState != DriverTripState.idle) {
      return;
    }

    isFetchingRide = true;
    try {
      final token = await ApiService.getToken();
      if (token == null) return;

      final url =
          "${ApiService.baseUrl}/ride/new-request?lat=${currentPosition.latitude}&lng=${currentPosition.longitude}&range=1000";
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          data["success"] == true &&
          data["data"] != null) {
        final ride = data["data"];

        if (mounted && tripState == DriverTripState.idle) {
          final pLat = (ride["pickup_lat"] as num).toDouble();
          final pLng = (ride["pickup_lng"] as num).toDouble();
          final dLat = (ride["drop_lat"] as num).toDouble();
          final dLng = (ride["drop_lng"] as num).toDouble();

          // Calculate actual distance from driver to pickup location
          double? distMeters;
          if (ride["distance_meters"] != null) {
            distMeters = (ride["distance_meters"] as num).toDouble();
          } else {
            distMeters = Geolocator.distanceBetween(
              currentPosition.latitude,
              currentPosition.longitude,
              pLat,
              pLng,
            );
          }

          String formattedPickupDist = "";
          if (distMeters < 1000) {
            formattedPickupDist = "${distMeters.round()} ${AppText.getText("m to pickup")}";
          } else {
            formattedPickupDist = "${(distMeters / 1000).toStringAsFixed(1)} ${AppText.getText("km to pickup")}";
          }

          setState(() {
            activeRide = ride;
            tripState = DriverTripState.requestReceived;
            pickupLatLng = LatLng(pLat, pLng);
            dropLatLng = LatLng(dLat, dLng);
            pickupAddress = ride["pickup_address"] ?? "";
            dropAddress = ride["drop_address"] ?? "";
            customerName = ride["customer_name"] ?? AppText.getText("Customer");
            pickupDistanceText = formattedPickupDist;
            tripFare = double.tryParse(ride["fare"].toString()) ?? 0.0;
            _updateMarkers();
          });

          // Draw overview route between pickup and drop
          _drawRoute(origin: pickupLatLng!, destination: dropLatLng!);
        }
      }
    } catch (e) {
      debugPrint("Ride polling error: $e");
    } finally {
      isFetchingRide = false;
    }
  }

  Future<void> updateDriverOnlineStatus(bool status) async {
    try {
      await ApiService.updateDriverStatus(status);
    } catch (e) {
      debugPrint("Status update error: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // 4. RIDE ACTIONS (ACCEPT, REJECT, ARRIVED, OTP, COMPLETE)
  // ---------------------------------------------------------------------------

  Future<void> _handleAcceptRide() async {
    if (activeRide == null || isProcessingAction) return;

    setState(() => isProcessingAction = true);
    final rideId = (activeRide!["id"] as num).toInt();

    try {
      final res = await ApiService.acceptRide(rideId);
      if (res["success"] == true) {
        if (mounted) {
          setState(() {
            tripState = DriverTripState.headingToPickup;
            _updateMarkers();
          });

          // Draw route from Driver's live GPS to customer pickup
          if (pickupLatLng != null) {
            _drawRoute(origin: currentPosition, destination: pickupLatLng!);
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppText.getText("Ride Accepted! Navigating to Pickup...")),
              backgroundColor: const Color(0xFF6FBF3A),
            ),
          );
        }
      } else {
        _showErrorSnackBar(res["message"] ?? AppText.getText("Failed to accept ride"));
      }
    } catch (e) {
      _showErrorSnackBar("${AppText.getText("Error accepting ride")}: $e");
    } finally {
      if (mounted) setState(() => isProcessingAction = false);
    }
  }

  Future<void> _handleRejectRide() async {
    if (activeRide == null || isProcessingAction) return;

    setState(() => isProcessingAction = true);
    final rideId = (activeRide!["id"] as num).toInt();

    try {
      await ApiService.rejectRide(rideId, driverId, "Driver declined");
      _resetTripToIdle();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.getText("Ride Request Declined"))),
      );
    } catch (e) {
      _showErrorSnackBar("${AppText.getText("Error rejecting ride")}: $e");
    } finally {
      if (mounted) setState(() => isProcessingAction = false);
    }
  }

  Future<void> _handleDriverArrived() async {
    if (activeRide == null || isProcessingAction) return;

    setState(() => isProcessingAction = true);
    final rideId = (activeRide!["id"] as num).toInt();

    try {
      final res = await ApiService.markArrived(rideId);
      if (res["success"] == true) {
        if (mounted) {
          setState(() {
            tripState = DriverTripState.arrivedAtPickup;
            polylines.clear(); // Reached pickup
            _updateMarkers();
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppText.getText("You have arrived at the pickup location!")),
              backgroundColor: const Color(0xFF6FBF3A),
            ),
          );
        }
      } else {
        _showErrorSnackBar(res["message"] ?? AppText.getText("Failed to update arrival"));
      }
    } catch (e) {
      _showErrorSnackBar("${AppText.getText("Arrival error")}: $e");
    } finally {
      if (mounted) setState(() => isProcessingAction = false);
    }
  }

  Future<void> _handleVerifyOtpAndStart() async {
    final otp = otpController.text.trim();
    if (otp.length != 4) {
      _showErrorSnackBar(AppText.getText("Please enter the 4-digit OTP provided by customer"));
      return;
    }

    if (activeRide == null || isProcessingAction) return;
    setState(() => isProcessingAction = true);
    final rideId = (activeRide!["id"] as num).toInt();

    try {
      final res = await ApiService.verifyOtp(rideId, otp);
      if (res["success"] == true) {
        if (mounted) {
          otpController.clear();
          setState(() {
            tripState = DriverTripState.inTransitToDrop;
            _updateMarkers();
          });

          // Draw route from Driver's live GPS to customer Drop
          if (dropLatLng != null) {
            _drawRoute(origin: currentPosition, destination: dropLatLng!);
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppText.getText("OTP Verified! Heading to destination...")),
              backgroundColor: const Color(0xFF6FBF3A),
            ),
          );
        }
      } else {
        _showErrorSnackBar(
            res["message"] ?? AppText.getText("Invalid OTP. Please check customer OTP."));
      }
    } catch (e) {
      _showErrorSnackBar("${AppText.getText("OTP verification error")}: $e");
    } finally {
      if (mounted) setState(() => isProcessingAction = false);
    }
  }

  Future<void> _handleCompleteRide() async {
    if (activeRide == null || isProcessingAction) return;

    setState(() => isProcessingAction = true);
    final rideId = (activeRide!["id"] as num).toInt();

    try {
      final res = await ApiService.completeRide(rideId);
      if (res["success"] == true) {
        final earnedFare = tripFare;
        _resetTripToIdle();
        await fetchDashboard();

        if (mounted) {
          _showTripCompletionDialog(earnedFare);
        }
      } else {
        _showErrorSnackBar(res["message"] ?? AppText.getText("Failed to complete ride"));
      }
    } catch (e) {
      _showErrorSnackBar("${AppText.getText("Complete ride error")}: $e");
    } finally {
      if (mounted) setState(() => isProcessingAction = false);
    }
  }

  void _resetTripToIdle() {
    setState(() {
      tripState = DriverTripState.idle;
      activeRide = null;
      pickupLatLng = null;
      dropLatLng = null;
      pickupAddress = "";
      dropAddress = "";
      tripFare = 0.0;
      tripDistanceText = "";
      pickupDistanceText = "";
      tripEtaText = "";
      polylines.clear();
      _updateMarkers();
    });

    if (mapController != null) {
      mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(currentPosition, 16),
      );
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
      ),
    );
  }

  void _showTripCompletionDialog(double fare) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF6FBF3A), size: 68),
            const SizedBox(height: 12),
            Text(
              AppText.getText("Trip Completed!"),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              AppText.getText("Collect fare as per auto meter"),
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFD329),
                foregroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                AppText.getText("Back to Dashboard"),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. BUILD METHODS & UI
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    positionStream?.cancel();
    animationTimer?.cancel();
    rideRequestTimer?.cancel();
    locationSyncTimer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      key: _scaffoldKey,
      drawer: SizedBox(
        width: MediaQuery.of(context).size.width * 0.70,
        child: DrawerMenu(),
      ),
      backgroundColor: const Color(0xFFEAEAEA),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // ----------------------------------
                // HEADER
                // ----------------------------------
                Container(
                  height: 75,
                  width: double.infinity,
                  color: const Color(0xFFFFD329),
                  child: Row(
                    children: [
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: () {
                          _scaffoldKey.currentState?.openDrawer();
                        },
                        icon: Icon(
                          Icons.menu,
                          size: size.width * 0.07,
                          color: Colors.black,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          tripState == DriverTripState.idle
                              ? AppText.getText("Dashboard")
                              : _getTripStatusTitle(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Geologica',
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {},
                        icon: const Icon(
                          Icons.notifications_none,
                          size: 28,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                  ),
                ),

                // ----------------------------------
                // GOOGLE MAP
                // ----------------------------------
                Expanded(
                  child: Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: currentPosition,
                          zoom: 15,
                        ),
                        myLocationEnabled: true,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        markers: markers,
                        polylines: polylines,
                        onMapCreated: (controller) {
                          mapController = controller;
                          controller.animateCamera(
                            CameraUpdate.newLatLngZoom(currentPosition, 16),
                          );
                        },
                      ),

                      // Re-center GPS button
                      Positioned(
                        right: 16,
                        top: 16,
                        child: FloatingActionButton.small(
                          heroTag: "recenter_gps",
                          backgroundColor: Colors.white,
                          onPressed: () {
                            mapController?.animateCamera(
                              CameraUpdate.newLatLngZoom(currentPosition, 17),
                            );
                          },
                          child: const Icon(Icons.my_location,
                              color: Colors.black87),
                        ),
                      ),

                      // Floating Ride Cards based on current lifecycle
                      if (tripState == DriverTripState.requestReceived)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: _buildIncomingRequestCard(),
                        ),

                      if (tripState == DriverTripState.headingToPickup)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: _buildHeadingToPickupCard(),
                        ),

                      if (tripState == DriverTripState.arrivedAtPickup)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: _buildArrivedAtPickupCard(),
                        ),

                      if (tripState == DriverTripState.inTransitToDrop)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: _buildInTransitCard(),
                        ),
                    ],
                  ),
                ),

                // ----------------------------------
                // IDLE DASHBOARD FOOTER (Only shown when idle)
                // ----------------------------------
                if (tripState == DriverTripState.idle) _buildDashboardFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getTripStatusTitle() {
    switch (tripState) {
      case DriverTripState.requestReceived:
        return AppText.getText("New Request");
      case DriverTripState.headingToPickup:
        return AppText.getText("Heading to Pickup");
      case DriverTripState.arrivedAtPickup:
        return AppText.getText("At Pickup Point");
      case DriverTripState.inTransitToDrop:
        return AppText.getText("Trip in Progress");
      case DriverTripState.idle:
        return AppText.getText("Dashboard");
    }
  }

  // ---------------------------------------------------------------------------
  // 6. RIDE OVERLAY CARDS (UBER-STYLE BOTTOM PANELS)
  // ---------------------------------------------------------------------------

  Widget _buildIncomingRequestCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "🚖 $customerName",
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.circle, color: Colors.green, size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pickupAddress,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.circle, color: Colors.red, size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  dropAddress,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ],
          ),
          if (pickupDistanceText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              tripEtaText.isNotEmpty
                  ? "📍 $pickupDistanceText • ⏱ $tripEtaText ${AppText.getText('away')}"
                  : "📍 $pickupDistanceText",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ] else if (tripDistanceText.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              "📍 $tripDistanceText • ⏱ $tripEtaText ${AppText.getText('away')}",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isProcessingAction ? null : _handleRejectRide,
                  child: Text(AppText.getText("Decline")),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6FBF3A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isProcessingAction ? null : _handleAcceptRide,
                  child: isProcessingAction
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          AppText.getText("Accept Ride"),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeadingToPickupCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Colors.black26, blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFFFD329),
                child: Icon(Icons.person, color: Colors.black),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      pickupAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.phone, color: Color(0xFF6FBF3A)),
              ),
            ],
          ),
          if (tripDistanceText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              "📍 $tripDistanceText ${AppText.getText('to pickup')} • ⏱ $tripEtaText",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6FBF3A),
              ),
            ),
          ],
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6FBF3A),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: isProcessingAction ? null : _handleDriverArrived,
            child: isProcessingAction
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    AppText.getText("I Have Arrived"),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildArrivedAtPickupCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Colors.black26, blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppText.getText("Enter Customer 4-Digit OTP"),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            AppText.getText("Ask customer for the OTP to start the ride"),
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 180,
            child: TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 4,
              style: const TextStyle(
                fontSize: 26,
                letterSpacing: 10,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                counterText: "",
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6FBF3A),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: isProcessingAction ? null : _handleVerifyOtpAndStart,
            child: isProcessingAction
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    AppText.getText("Verify OTP & Start Trip"),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInTransitCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Colors.black26, blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppText.getText("Destination (Drop)"),
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.red),
                    ),
                    Text(
                      dropAddress,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (tripDistanceText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              "📍 $tripDistanceText ${AppText.getText('remaining')} • ⏱ $tripEtaText",
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE53935),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: isProcessingAction ? null : _handleCompleteRide,
            child: isProcessingAction
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2),
                  )
                : Text(
                    AppText.getText("Complete Ride"),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. ORIGINAL DASHBOARD FOOTER (PRESERVED EXACTLY)
  // ---------------------------------------------------------------------------

  Widget _buildDashboardFooter() {
    int completedRides = totalRides;

    return Column(
      children: [
        // RIDES CARD
        Container(
          width: double.infinity,
          height: 195,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Top Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppText.getText("Todays Rides"),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "$completedRides ${AppText.getText("Rides Completed")}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "💎 ${AppText.getText('Diamond')}",
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        children: [
                          Icon(Icons.star, color: Colors.black, size: 20),
                          SizedBox(width: 4),
                          Text(
                            "4.8",
                            style: TextStyle(fontSize: 20),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Bottom Row
              Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    backgroundColor: Color(0xFFD9D9D9),
                    child: Icon(Icons.person, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          driverName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${AppText.getText('Vehicle')}: $vehicleNumber",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          "${AppText.getText('Unique Id')}: $driverId",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: isOnline,
                    activeColor: Colors.white,
                    activeTrackColor: const Color(0xFF5EC25C),
                    onChanged: (value) async {
                      setState(() {
                        isOnline = value;
                      });
                      await updateDriverOnlineStatus(value);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // TIME LEFT FOOTER BAR
        Container(
          width: double.infinity,
          height: 80,
          color: const Color(0xFF3C3A3A),
          child: Center(
            child: Container(
              width: 240,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppText.getText("Time left today: "),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 13,
                          ),
                        ),
                        const TextSpan(
                          text: "03 : 30 : 20",
                          style: TextStyle(
                            color: Color(0xFF6FBF3A),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppText.getText("Days Left: "),
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 13,
                          ),
                        ),
                        const TextSpan(
                          text: "2",
                          style: TextStyle(
                            color: Color(0xFF6FBF3A),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

