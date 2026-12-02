import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../slidedrawer/slidebar_screen.dart';
import 'rideaccept_screen.dart';
import '../slidedrawer/reject_slider.dart';
import '../../utils/app_text.dart';

/// these imports are of direction api
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../api_serive.dart';

///livelocation
import 'dart:async';
import 'package:geolocator/geolocator.dart';

class NewRideRequestScreen extends StatefulWidget {

  final Map<String, dynamic> ride;

  final VoidCallback onRideAccepted;

  const NewRideRequestScreen({
    super.key,
    required this.ride,
    required this.onRideAccepted,
  });

  @override
  State<NewRideRequestScreen> createState() =>
      _NewRideRequestScreenState();
}

class _NewRideRequestScreenState
    extends State<NewRideRequestScreen> {

  double sliderPosition = 0;

  GoogleMapController? mapController;

  ///livelocation

  LatLng currentPosition = const LatLng(18.5204, 73.8567);

  StreamSubscription<Position>? positionStream;


///direction api
  String get googleApiKey => ApiService.googleMapsApiKey;

   LatLng pickupPoint =
  const LatLng(18.5204, 73.8567);

   LatLng dropPoint =
  const LatLng(18.5912, 73.7389);

  Set<Marker> markers = {};

  Set<Polyline> polylines = {};

   ///direction api
  List<LatLng> polylineCoordinates = [];


  ///backend integration
  String pickupAddress = "";
  String dropAddress = "";

  double pickupLat = 0.0;
  double pickupLng = 0.0;

  double dropLat = 0.0;
  double dropLng = 0.0;

  double distanceKm = 0.0;

  double fare = 0.0;

  String rideType = "";
  String customerName = "";

  @override
  void initState() {
    super.initState();

    ///backend integrate till initlocation

    pickupAddress = widget.ride["pickup_address"] ?? "";

    dropAddress = widget.ride["drop_address"] ?? "";

    pickupLat =
        (widget.ride["pickup_lat"] ?? 0).toDouble();

    pickupLng =
        (widget.ride["pickup_lng"] ?? 0).toDouble();

    dropLat =
        (widget.ride["drop_lat"] ?? 0).toDouble();

    dropLng =
        (widget.ride["drop_lng"] ?? 0).toDouble();

    distanceKm = double.tryParse(
      widget.ride["distance_km"].toString(),
    ) ??
        0.0;

    fare = double.tryParse(
      widget.ride["fare"].toString(),
    ) ??
        0.0;

    rideType =
        widget.ride["ride_type"] ?? "";

    customerName = widget.ride["customer_name"] ?? "";

    print("Customer Name = ${widget.ride["customer_name"]}");


    // ADD THESE LINES
    pickupPoint = LatLng(
      pickupLat,
      pickupLng,
    );

    dropPoint = LatLng(
      dropLat,
      dropLng,
    );

    _initLocation();

    markers = {

      Marker(
        markerId:  MarkerId("pickup"),
        position: pickupPoint,
        infoWindow: InfoWindow(
            title: AppText.getText("Pickup"),
        ),
      ),

      Marker(
        markerId:  MarkerId("drop"),
        position: dropPoint,
        infoWindow:
         InfoWindow(title: AppText.getText("Drop"),
         ),
      ),
    };

    polylines = {};
    getDirections();
  }

  Future<void> _initLocation() async {
    await _getLocation();
    _startLiveTracking();
  }

  Future<void> _getLocation() async {

    bool serviceEnabled =
    await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) return;

    LocationPermission permission =
    await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission =
      await Geolocator.requestPermission();
    }

    if (permission ==
        LocationPermission.denied ||
        permission ==
            LocationPermission.deniedForever) {
      return;
    }

    Position position =
    await Geolocator.getCurrentPosition();

    currentPosition =
        LatLng(position.latitude, position.longitude);



    setState(() {});
  }

  void _startLiveTracking() {

    positionStream =
        Geolocator.getPositionStream(

          locationSettings:
           LocationSettings(

            accuracy:
            LocationAccuracy.high,

            distanceFilter: 10,

          ),

        ).listen((position) {

          currentPosition =

              LatLng(
                position.latitude,
                position.longitude,
              );



          setState(() {});
        });
  }



  ///get direction api
  Future<void> getDirections() async {

    final url =
        "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${pickupPoint.latitude},${pickupPoint.longitude}"
        "&destination=${dropPoint.latitude},${dropPoint.longitude}"
        "&key=$googleApiKey";

    print(url);

    final response = await http.get(Uri.parse(url));

    print("STATUS CODE = ${response.statusCode}");
    print("BODY = ${response.body}");
    try {
      final data = jsonDecode(response.body);
      if (data["status"] == "OK" && data["routes"] != null && (data["routes"] as List).isNotEmpty) {
        final points = data["routes"][0]["overview_polyline"]["points"];
        PolylinePoints polylinePoints = PolylinePoints();
        List<PointLatLng> result = polylinePoints.decodePolyline(points);
        polylineCoordinates.clear();
        for (var point in result) {
          polylineCoordinates.add(LatLng(point.latitude, point.longitude));
        }
      } else {
        polylineCoordinates = [pickupPoint, dropPoint];
      }
      if (mounted) {
        setState(() {
          polylines = {
            Polyline(
              polylineId: const PolylineId("route"),
              color: const Color(0xFF6FBF3A),
              width: 5,
              points: polylineCoordinates,
            ),
          };
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          polylines = {
            Polyline(
              polylineId: const PolylineId("route"),
              color: const Color(0xFF6FBF3A),
              width: 5,
              points: [pickupPoint, dropPoint],
            ),
          };
        });
      }
    }
  }

  /// backend integration
  Future<void> acceptRide() async {

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        print("JWT token not found");
        return;
      }

      print("TOKEN = $token");
      final response = await http.post(
        Uri.parse("${ApiService.baseUrl}/ride/accept"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "ride_id": widget.ride["id"],
        }),
      );

      print("Accept Ride Response: ${response.body}");

      if (response.statusCode == 200) {
        widget.onRideAccepted();

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppText.getText("Unable to accept ride")),
          ),
        );
      }
    } catch (e) {
      print("Accept Ride Error: $e");
    }
  }

  @override
  void dispose() {

    positionStream?.cancel();

    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Center(
        child: Container(
            width: size.width > 700
                ? 500
                : size.width * 0.85,
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.04,
            vertical: size.height * 0.02,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFF8D),
            borderRadius: BorderRadius.circular(24),
            boxShadow:  [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),

          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
              child: Column(

            children: [

              //-----------------------------------
              // HEADER
              //-----------------------------------
          Center(
          child:  Container(
            width: size.width * 0.65,
            height: 35,
                decoration: BoxDecoration(
                  color: const Color(0xFF3C3A3A),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:  [

                    Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 17,
                    ),

                    SizedBox(width: 9),

                    Text(AppText.getText("New Ride Request"),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.width < 600 ? 18 : 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ),
              SizedBox(height: size.height * 0.02),



              //-----------------------------------
              // MAP CARD
              //-----------------------------------

              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius:
                  BorderRadius.circular(24),
                ),
                child: ClipRRect(
                  borderRadius:
                  BorderRadius.circular(24),
                  child: AspectRatio(
                    aspectRatio: 1.2,
                    child: GoogleMap(
                      initialCameraPosition:
                      CameraPosition(
                        target: pickupPoint,
                        zoom: 13,
                      ),
                      markers: markers,
                      polylines: polylines,
                      zoomControlsEnabled: false,
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      onMapCreated: (controller) {
                        mapController = controller;
                      },
                    ),
                  ),
                ),
              ),

              SizedBox(height: size.height * 0.02),
              //-----------------------------------
              // RIDE INFO CARD
              //-----------------------------------

              Container(
                width: 305,
                height: 160,

                decoration: BoxDecoration(
                  color: const Color(0xFFD9D9D9),
                  borderRadius: BorderRadius.circular(24),
                ),

                child: Padding(
                  padding:  EdgeInsets.all(14),

                  child: Column(
                    children: [

                      /// PROFILE ROW
                      Row(
                        children: [


                           CircleAvatar(
                            radius: 18,
                            backgroundImage:
                            AssetImage("assets/Avatar.png"),
                          ),

                           SizedBox(width: 18),

                           Expanded(
                            child: Text(
                              customerName,
                              style: TextStyle(
                                fontSize: size.width < 600 ? 18 : 21,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),

                          Icon(
                            Icons.star,
                            size: 18,
                            color: Colors.black,
                          ),

                           SizedBox(width: 3),

                           Text(AppText.getText("4.9"),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                       SizedBox(height: 10),

                       Divider(
                        color: Colors.black12,
                        thickness: 1,
                      ),

                       SizedBox(height: 14),

                      /// PICKUP
                      Row(
                        children: [

                           Icon(
                            Icons.location_on,
                            color: Colors.green,
                            size: 20,
                          ),

                           SizedBox(width: 8),

                           Expanded(
                            child: Text(
                              pickupAddress,
                              style: TextStyle(
                                fontSize: size.width < 600 ? 14 : 16,
                              ),
                            ),
                          ),

                           Text(AppText.getText("0.5 km"),
                            style: TextStyle(
                              fontSize: size.width < 600 ? 14 : 16,
                            ),
                          ),
                        ],
                      ),

                       SizedBox(height: 14),

                      /// DROP
                      Row(
                        children: [

                           Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 20,
                          ),

                           SizedBox(width: 8),

                           Expanded(
                            child: Text(
                              dropAddress,
                              style: TextStyle(
                                fontSize: 15,
                              ),
                            ),
                          ),

                           Text(
                             "${distanceKm.toStringAsFixed(1)} km",
                            style: TextStyle(
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: size.height * 0.02),

              //-----------------------------------
              // ACCEPT SLIDER BUTTON
              //-----------------------------------

              Container(
                width: double.infinity,
                height: size.height * 0.07,
                decoration: BoxDecoration(
                  color: const Color(0xFF4B4B4B),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {

                    final maxSlide =
                        constraints.maxWidth - 70;

                    return Stack(
                      children: [

                        Center(
                          child: Text(AppText.getText("Swipe to Accept"),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: size.width * 0.050,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        Positioned(
                          left: sliderPosition,
                          top: 4,
                          bottom: 4,
                          child: GestureDetector(

                            onHorizontalDragUpdate: (details) {

                              setState(() {

                                sliderPosition +=
                                    details.delta.dx;

                                if (sliderPosition < 0) {
                                  sliderPosition = 0;
                                }

                                if (sliderPosition >
                                    maxSlide) {
                                  sliderPosition =
                                      maxSlide;
                                }
                              });
                            },

                            onHorizontalDragEnd: (_) async {

                              if (sliderPosition >= maxSlide * 0.8) {

                                await acceptRide();

                                return;
                              }

                              setState(() {
                                sliderPosition = 0;
                              });
                            },

                            child: Container(
                              width: 62,
                              decoration: BoxDecoration(
                                color:
                                const Color(0xFF616161),
                                borderRadius:
                                BorderRadius.circular(30),
                              ),
                              child: Center(
                                child: Text(
                                  ">>>",
                                  style: TextStyle(
                                    fontSize:
                                    size.width * 0.04,
                                    fontWeight:
                                    FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              SizedBox(height: size.height * 0.02),

              //-----------------------------------
              // REJECT BUTTON
              //-----------------------------------

          Center(
            child: SizedBox(
              width: size.width * 0.45,

                child: ElevatedButton.icon(
                  onPressed: () {
                    showRejectRideBottomSheet(context);
                  },
                  icon:  Icon(
                    Icons.close,
                    color: Colors.red,
                  ),
                  label: Text(AppText.getText("Reject"),
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: size.width * 0.045,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.symmetric(
                      vertical: size.height * 0.014,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(28),
                    ),
                  ),
                ),
              ),
          ),
              SizedBox(height: size.height * 0.01),
            ],
              ),

            ),
        ),
    );
  }
}