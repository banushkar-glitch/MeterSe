import 'package:flutter/material.dart';
import 'ridestart_screen.dart';
import '../slidedrawer/reject_slider.dart';
import '../slidedrawer/slidebar_screen.dart';
import '../slidedrawer/rejectbox.dart';
import '../../utils/app_text.dart';
import '../../api_serive.dart';


import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';



///livelocation
import 'dart:async';
import 'package:geolocator/geolocator.dart';


class RideAcceptedScreen extends StatefulWidget {
  const RideAcceptedScreen({super.key});

  @override
  State<RideAcceptedScreen> createState() =>
      _RideAcceptedScreenState();
}

class _RideAcceptedScreenState
    extends State<RideAcceptedScreen> {


  ///drawer menu
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  GoogleMapController? mapController;

  ///livelocation

  LatLng currentPosition = const LatLng(18.5204, 73.8567);

  StreamSubscription<Position>? positionStream;


  String get googleApiKey => ApiService.googleMapsApiKey;

  final LatLng pickupPoint =
  const LatLng(18.5204, 73.8567);

  final LatLng dropPoint =
  const LatLng(18.5912, 73.7389);

  Set<Marker> markers = {};

  Set<Polyline> polylines = {};

  List<LatLng> polylineCoordinates = [];


  @override
  void initState() {
    super.initState();

    _initLocation();

    markers = {

      Marker(
        markerId: const MarkerId("pickup"),
        position: pickupPoint,
        infoWindow: InfoWindow(
          title: AppText.getText("Pickup"),
        ),
      ),

      Marker(
        markerId: const MarkerId("drop"),
        position: dropPoint,
        infoWindow: InfoWindow(
          title: AppText.getText("Drop"),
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
          const LocationSettings(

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



  Future<void> getDirections() async {
    final url =
        "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${pickupPoint.latitude},${pickupPoint.longitude}"
        "&destination=${dropPoint.latitude},${dropPoint.longitude}"
        "&key=$googleApiKey";

    final response =
    await http.get(Uri.parse(url));

    print(response.body);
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

  @override
  void dispose() {

    positionStream?.cancel();

    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    final size = MediaQuery
        .of(context)
        .size;

    return Scaffold(
      ///drawer menu
      key: _scaffoldKey,

      drawer: SizedBox(
        width: MediaQuery.of(context).size.width * 0.70,
        child: DrawerMenu(),
      ),
      /// till here
      backgroundColor: const Color(0xFFEAEAEA),

      body: Stack(
        children: [

          SafeArea(

            child: Column(
              children: [

                //----------------------------------
                // HEADER
                //----------------------------------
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
                        child: Text(AppText.getText(
                            "Active Ride"),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Geologica',
                            fontSize: 28,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                            letterSpacing: 0,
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

                SizedBox(height: size.height * 0.0),



                /// MAP CARD
                Expanded(
                  child: Column(
                    children: [

                      Container(
                        height: size.height * 0.45,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                          BorderRadius.circular(0),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(0),
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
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


                      SizedBox(
                          height: size.height * 0.0),

                      /// CUSTOMER CARD
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            children: [
                              Center(
                                child: Container(
                                  width: 365,
                                  height: 230,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFD9D9D9),
                                    borderRadius: BorderRadius.circular(24),
                                  ),

                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),

                                    child: Column(
                                      children: [

                                        Text(AppText.getText(
                                            "PICK UP DETAILS"),
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.black,
                                          ),
                                        ),

                                        const SizedBox(height: 25),

                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment
                                              .start,
                                          children: [

                                            CircleAvatar(
                                              radius: 28,
                                              backgroundImage:
                                              AssetImage("assets/Avatar.png"),
                                            ),

                                            const SizedBox(width: 12),

                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                                children: [

                                                  Text(
                                                    "Neha",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight
                                                          .w400,
                                                    ),
                                                  ),

                                                  SizedBox(height: 8),

                                                  Row(
                                                    children: [

                                                      Icon(
                                                        Icons.location_on,
                                                        size: 20,
                                                      ),

                                                      SizedBox(width: 4),

                                                      Text(
                                                        "Shivaji Nagar",
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  SizedBox(height: 6),

                                                  Padding(
                                                    padding:
                                                    EdgeInsets.only(left: 24),
                                                    child: Text(
                                                      "0.5 km",
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            Column(
                                              children: [

                                                SizedBox(
                                                  width: 122,
                                                  height: 33,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      // message api
                                                    },

                                                    style:
                                                    ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                      Colors.white,
                                                      elevation: 0,
                                                      shape:
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                        BorderRadius.circular(
                                                            9),
                                                      ),
                                                    ),

                                                    child: Text(AppText.getText(
                                                        "Message"),
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),

                                                const SizedBox(height: 8),

                                                SizedBox(
                                                  width: 122,
                                                  height: 33,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      // call api
                                                    },

                                                    style:
                                                    ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                      Colors.white,
                                                      elevation: 0,
                                                      shape:
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                        BorderRadius.circular(
                                                            9),
                                                      ),
                                                    ),

                                                    child: Text(AppText.getText(
                                                        "Call"),
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ),


                                              ],
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 25),

                                        Center(
                                          child: SizedBox(
                                            width: 220, // reduce width here
                                            height: 50,
                                            child: ElevatedButton(
                                              onPressed: () {
                                                // ARRIVED API HERE
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        RideStartedScreen(),
                                                  ),
                                                );
                                              },
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(
                                                    0xFF7ED321),
                                                elevation: 0,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius
                                                      .circular(10),
                                                ),
                                              ),
                                              child: Text(AppText.getText(
                                                  "Arrived At Location"),
                                                style: TextStyle(
                                                  color: Colors.black,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),


                            ],
                          ),
                        ),
                      ),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        color: const Color(0xFF3C3A3A),
                        child: SafeArea(
                          top: false,
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: 60,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 26,
                                ),
                                const SizedBox(width: 8),

                                Expanded(
                                  child: Text(
                                    AppText.getText(
                                      "Canceling rides more than 2 times in a single day may temporarily block your account for 24 hours. Please accept rides responsibly to maintain smooth service for customers.",
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                GestureDetector(
                                  onTap: () {
                                    // CANCEL API
                                  },
                                  child: Text(
                                    AppText.getText("Cancel Ride"),
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontWeight: FontWeight.bold,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}