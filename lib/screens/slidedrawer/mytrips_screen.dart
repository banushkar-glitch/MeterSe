import 'package:flutter/material.dart';
import '../../api_serive.dart';

class RideHistoryModel {
  final String pickup;
  final String drop;
  final String date;
  final String time;
  final String status;

  const RideHistoryModel({
    required this.pickup,
    required this.drop,
    required this.date,
    required this.time,
    required this.status,
  });
}

class RidesCompletedScreen extends StatefulWidget {
  const RidesCompletedScreen({super.key});

  @override
  State<RidesCompletedScreen> createState() =>
      _RidesCompletedScreenState();
}

class _RidesCompletedScreenState extends State<RidesCompletedScreen> {
  // FILTER
  String selectedFilter = "Today";
  bool isLoading = true;

  // BACKEND DATA
  List<RideHistoryModel> rideList = [];

  // FOOTER DATA
  int totalTrips = 0;
  String totalDistance = "0 Km";

  @override
  void initState() {
    super.initState();
    _loadTrips(selectedFilter);
  }

  // =========================================================
  // BACKEND - KEEPING YOUR ORIGINAL API AND RESPONSE LOGIC
  // =========================================================

  Future<void> _loadTrips(String filter) async {
    setState(() => isLoading = true);

    try {
      final res = await ApiService.getDriverTrips(filter.toLowerCase());

      if (res["success"] == true) {
        final List tripsRaw = res["trips"] as List? ?? [];

        final Map<String, dynamic> summary =
        res["summary"] != null
            ? Map<String, dynamic>.from(res["summary"])
            : {};

        final List<RideHistoryModel> parsed = tripsRaw.map((t) {
          final m = Map<String, dynamic>.from(t);

          return RideHistoryModel(
            pickup: m["pickup_address"]?.toString() ?? "Pickup",
            drop: m["drop_address"]?.toString() ?? "Drop",
            date: m["date"]?.toString() ?? "Today",
            time: m["time"]?.toString() ?? "",
            status: m["status"]?.toString() ?? "Completed",
          );
        }).toList();

        final tripsCount = summary["total_trips"] != null
            ? int.tryParse(summary["total_trips"].toString()) ??
            parsed.length
            : parsed.length;

        final rawDist = summary["total_distance"];
        double distKm = 0.0;

        if (rawDist != null) {
          distKm = double.tryParse(rawDist.toString()) ?? 0.0;
        }

        if (!mounted) return;

        setState(() {
          rideList = parsed;
          totalTrips = tripsCount;
          totalDistance =
          distKm > 0 ? "${distKm.toStringAsFixed(1)} Km" : "0 Km";
          isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error loading trips: $e");

      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  // =========================================================
  // MAIN SCREEN
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFEAEAEA),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;

            // Responsive header and footer heights
            final headerHeight =
            (screenHeight * 0.12).clamp(66.0, 99.0);

            final footerHeight =
            (screenHeight * 0.12).clamp(70.0, 99.0);

            final horizontalPadding =
            screenWidth < 400 ? 12.0 : 20.0;

            return Column(
              children: [
                // =================================================
                // FIXED HEADER
                // =================================================

                Container(
                  width: double.infinity,
                  height: headerHeight,
                  color: const Color(0xFFFFD329),
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth < 350 ? 5 : 10,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 42,
                          minHeight: 42,
                        ),
                        icon: Icon(
                          Icons.arrow_back,
                          size: screenWidth < 350 ? 28 : 34,
                          color: Colors.black,
                        ),
                      ),

                      const Expanded(
                        child: Text(
                          "Rides Completed",
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ),

                      IconButton(
                        onPressed: () {
                          // Notification API
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 42,
                          minHeight: 42,
                        ),
                        icon: Icon(
                          Icons.notifications_none,
                          size: screenWidth < 350 ? 28 : 34,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                // =================================================
                // MIDDLE SECTION - ONLY THIS SECTION SCROLLS
                // =================================================

                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: const Color(0xFFEAEAEA),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        // CENTERED RESPONSIVE CONTENT
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 900,
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: horizontalPadding,
                              ),
                              child: Column(
                                children: [
                                  // =============================
                                  // FILTER BUTTONS
                                  // =============================

                                  Container(
                                    height: 42,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius:
                                      BorderRadius.circular(30),
                                    ),
                                    child: Row(
                                      children: [
                                        filterButton("Today"),
                                        filterButton("Weekly"),
                                        filterButton("Monthly"),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // =============================
                        // SCROLLABLE RIDE LIST
                        // =============================

                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 900,
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: horizontalPadding,
                                  ),
                                  child: isLoading
                                      ? const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.black,
                                    ),
                                  )
                                      : rideList.isEmpty
                                      ? Center(
                                    child: Padding(
                                      padding:
                                      const EdgeInsets.all(16),
                                      child: Text(
                                        "No rides completed for $selectedFilter",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors
                                              .grey.shade600,
                                          fontWeight:
                                          FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  )
                                      : ScrollConfiguration(
                                    behavior:
                                    ScrollConfiguration.of(
                                      context,
                                    ).copyWith(
                                      scrollbars: false,
                                    ),
                                    child: ListView.builder(
                                      physics:
                                      const BouncingScrollPhysics(),
                                      padding:
                                      const EdgeInsets.only(
                                        top: 2,
                                        bottom: 10,
                                      ),
                                      itemCount: rideList.length,
                                      itemBuilder:
                                          (context, index) {
                                        return rideCard(
                                          rideList[index],
                                          screenWidth,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // =================================================
                // FIXED FOOTER
                // =================================================

                Container(
                  width: double.infinity,
                  height: footerHeight,
                  color: const Color(0xFF3C3A3A),
                  child: Row(
                    children: [
                      // TOTAL TRIPS
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth < 350 ? 5 : 10,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                "assets/autodocument.png",
                                width: screenWidth < 350 ? 25 : 32,
                                height: screenWidth < 350 ? 25 : 32,
                                fit: BoxFit.contain,
                              ),

                              const SizedBox(width: 6),

                              Flexible(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Total Trips",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize:
                                        screenWidth < 350 ? 10 : 12,
                                      ),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "$totalTrips",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize:
                                          screenWidth < 350 ? 19 : 23,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // DIVIDER
                      Container(
                        width: 1,
                        height: footerHeight * 0.55,
                        color: Colors.white54,
                      ),

                      // TOTAL DISTANCE
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth < 350 ? 5 : 10,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.route,
                                color: Colors.white,
                                size: screenWidth < 350 ? 25 : 32,
                              ),

                              const SizedBox(width: 6),

                              Flexible(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Total Distance",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize:
                                        screenWidth < 350 ? 10 : 12,
                                      ),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        totalDistance,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize:
                                          screenWidth < 350 ? 19 : 23,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // =========================================================
  // FILTER BUTTON
  // =========================================================

  Widget filterButton(String title) {
    final bool isSelected = selectedFilter == title;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (selectedFilter != title) {
            setState(() {
              selectedFilter = title;
            });

            _loadTrips(title);
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: 4,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFD0D0D0)
                : Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // COMPACT RIDE CARD
  // =========================================================

  Widget rideCard(RideHistoryModel ride, double screenWidth) {
    final bool compact = screenWidth < 350;

    return InkWell(
      onTap: () {
        // OPEN RIDE DETAILS
      },
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 7),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 9 : 11,
          vertical: compact ? 8 : 9,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // PICKUP, DROP, DATE AND TIME
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // PICKUP
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.green,
                        size: compact ? 15 : 17,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          ride.pickup,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 12 : 13,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  // DROP
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: compact ? 15 : 17,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          ride.drop,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 12 : 13,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  // DATE AND TIME
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ride.date,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 10 : 11,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),

                      if (ride.time.isNotEmpty) ...[
                        const SizedBox(width: 5),
                        Text(
                          "|",
                          style: TextStyle(
                            fontSize: compact ? 10 : 11,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            ride.time,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: compact ? 10 : 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // STATUS
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: compact ? 65 : 80,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: compact ? 21 : 24,
                  ),

                  const SizedBox(height: 2),

                  Text(
                    ride.status,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF09AC32),
                      fontSize: compact ? 9 : 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // BACKEND PLACEHOLDERS - KEPT AS IN YOUR ORIGINAL FILE
  // =========================================================

  Future<void> getTodayRides() async {
    // TODAY API
  }

  Future<void> getWeeklyRides() async {
    // WEEKLY API
  }

  Future<void> getMonthlyRides() async {
    // MONTHLY API
  }
}