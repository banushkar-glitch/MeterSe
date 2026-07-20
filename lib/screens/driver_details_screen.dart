import 'package:flutter/material.dart';
import 'accountcreated_screen.dart';
import '../utils/app_text.dart';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


class DriverDetailsScreen extends StatefulWidget {
  const DriverDetailsScreen({super.key});

  @override
  State<DriverDetailsScreen> createState() =>
      _DriverDetailsScreenState();
}

class _DriverDetailsScreenState
    extends State<DriverDetailsScreen> {

  //////////////////////////////////////////////////////
  /// DRIVER DETAILS VARIABLES
//////////////////////////////////////////////////////
  String? selectedVehicleType;
  String? selectedGender;
  String? criminalRecord;

  bool isTermsAccepted = false;

  DateTime? selectedDate;

  bool isUpdating = false;

//////////////////////////////////////////////////////
  /// CONTROLLERS
//////////////////////////////////////////////////////

  final TextEditingController batchNumberController =
  TextEditingController();

  final TextEditingController vehicleTypeController =
  TextEditingController();

  final TextEditingController vehicleNumberController =
  TextEditingController();

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: const Color(0xFFEAEAEA),

      body: Stack(
        children: [

      SafeArea(
        child: Column(
          children: [

            /// HEADER
            Container(
              height: isDesktop
                  ? 95
                  : isTablet
                  ? 85
                  : 75,
              width: double.infinity,
              color: const Color(0xFFFFD329),

              child: Row(
                children: [

                  const SizedBox(width: 10),

                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 35,
                      color: Colors.black,
                    ),
                  ),

                   Expanded(
                    child: Text(AppText.getText("Personal Details"),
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

            /// BODY AREA
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color(0xFFEAEAEA),

                child: Column(
                  children: [

                    const SizedBox(height: 41),

                GestureDetector(
                  onTap: () async {

                    DateTime? pickedDate =
                    await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now(),
                    );

                    if (pickedDate != null) {
                      setState(() {
                        selectedDate = pickedDate;
                      });
                    }
                  },

                  child: Container(
                    width: 303,
                    height: 49,

                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                        color: Colors.black,
                      ),
                      borderRadius: BorderRadius.circular(11),
                    ),

                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),

                      child: Row(
                        children: [

                          Expanded(
                            child: Text(
                              selectedDate == null
                                  ? AppText.getText("Date of Birth")
                                  : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                              style: TextStyle(
                                fontFamily: 'InriaSerif',
                                fontSize: 20,
                                fontWeight: FontWeight.w400,
                                height: 1.4,
                                letterSpacing: -0.4,
                                color: Color(0xCC000000), // 80% opacity black
                              ),
                            ),
                          ),

                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),



                    const SizedBox(height: 32),

                    Container(
                      width: 303,
                      height: 50,

                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.black,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),

                      child: TextField(
                        controller: batchNumberController,

                        textInputAction: TextInputAction.next,

                        decoration: InputDecoration(
                          hintText: "${AppText.getText("Batch Number")} (${AppText.getText("Optional")})",

                          border: InputBorder.none,

                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),


                    Container(
                      width: 303,
                      height: 50,

                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.black,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),

                        child: DropdownButtonHideUnderline(

                          child: DropdownButton<String>(

                            value: selectedVehicleType,

                            hint: Text(
                              AppText.getText("Vehicle Type"),
                              style: const TextStyle(
                                fontSize: 20,
                                color: Colors.black54,
                              ),
                            ),

                            isExpanded: true,

                            items: [

                              "Auto Rickshaw",
                              "Cab",
                              "Bike",

                            ].map((type) {

                              return DropdownMenuItem(

                                value: type,

                                child: Text(type),

                              );

                            }).toList(),

                            onChanged: (value) {

                              setState(() {

                                selectedVehicleType = value;

                                vehicleTypeController.text = value!;

                              });

                            },

                          ),

                        ),

                      ),

                    ),

                    const SizedBox(height: 32),

                    Container(
                      width: 303,
                      height: 50,

                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.black,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),

                      child: TextField(
                        controller: vehicleNumberController,

                        textCapitalization: TextCapitalization.characters,

                        textInputAction: TextInputAction.next,

                        decoration: InputDecoration(
                          hintText: AppText.getText("Vehicle Number"),

                          border: InputBorder.none,

                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    Container(
                      width: 303,
                      height: 49,

                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.black,
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),

                        child: Row(
                          children: [

                          Text(AppText.getText("Gender"),
                              style: TextStyle(
                                fontFamily: 'InriaSerif',
                                fontSize: 20,
                                fontWeight: FontWeight.w400,
                                height: 1.4,
                                letterSpacing: -0.4,
                                color: Color(0xCC000000), // 80% opacity black
                              ),
                            ),

                            const Spacer(),

                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedGender = "Male";
                                });
                              },

                              child: Container(
                                width: 92,
                                height: 28,

                                decoration: BoxDecoration(
                                  color: selectedGender == "Male"
                                      ? const Color(0xFFFFD329)
                                      : const Color(0xFFF5F3EB),

                                  borderRadius: BorderRadius.circular(9),

                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 2,
                                      offset: Offset(0, 2),
                                      color: Colors.black26,
                                    ),
                                  ],
                                ),

                                child: Center(
                                  child: Text(
                                    AppText.getText("Male"),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: selectedGender == "Male"
                                          ? Colors.black
                                          : Colors.black54,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  selectedGender = "Female";
                                });
                              },

                              child: Container(
                                width: 92,
                                height: 28,

                                decoration: BoxDecoration(
                                  color: selectedGender == "Female"
                                      ? const Color(0xFFFFD329)
                                      : const Color(0xFFF5F3EB),

                                  borderRadius: BorderRadius.circular(9),

                                  boxShadow: const [
                                    BoxShadow(
                                      blurRadius: 4,
                                      offset: Offset(0, 4),
                                      color: Colors.black26,
                                    ),
                                  ],
                                ),

                                child: Center(
                                  child: Text(
                                    AppText.getText("Female"),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: selectedGender == "Female"
                                          ? Colors.black
                                          : Colors.black54,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    Container(
                      width: 303,
                      height: 83,

                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.black,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(9),
                      ),

                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                             Text(AppText.getText("Do you have a criminal record?"),
                              style: TextStyle(
                                fontFamily: 'InriaSerif',
                                fontSize: 20,
                                fontWeight: FontWeight.w400,
                                height: 1.4,
                                letterSpacing: -0.4,
                                color: Color(0xCC000000), // 80% opacity black
                              ),
                            ),

                            const SizedBox(height: 10),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [

                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      criminalRecord = "Yes";
                                    });
                                  },

                                  child: Container(
                                    width: 92,
                                    height: 28,

                                    decoration: BoxDecoration(
                                      color: criminalRecord == "Yes"
                                          ? const Color(0xFFFFD329)
                                          : const Color(0xFFF5F3EB),

                                      borderRadius: BorderRadius.circular(9),

                                      boxShadow: const [
                                        BoxShadow(
                                          blurRadius: 4,
                                          offset: Offset(0, 4),
                                          color: Colors.black26,
                                        ),
                                      ],
                                    ),

                                    child: Center(
                                      child: Text(
                                        AppText.getText("Yes"),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: criminalRecord == "Yes"
                                              ? Colors.black
                                              : Colors.black54,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                GestureDetector(
                  onTap: () {
                    setState(() {
                      criminalRecord = "No";
                    });
                  },

                  child: Container(
                    width: 92,
                    height: 28,

                    decoration: BoxDecoration(
                      color: criminalRecord == "No"
                          ? const Color(0xFFFFD329)
                          : const Color(0xFFF5F3EB),

                      borderRadius: BorderRadius.circular(9),

                      boxShadow: const [
                        BoxShadow(
                          blurRadius: 4,
                          offset: Offset(0, 4),
                          color: Colors.black26,
                        ),
                      ],
                    ),

                    child: Center(
                      child: Text(
                        AppText.getText("No"),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: criminalRecord == "No"
                              ? Colors.black
                              : Colors.black54,
                        ),
                      ),
                    ),
                  ),
                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const SizedBox(width: 45),

                        GestureDetector(
                          onTap: () {
                            setState(() {
                              isTermsAccepted = !isTermsAccepted;
                            });
                          },

                          child: Container(
                            width: 20,
                            height: 20,

                            decoration: BoxDecoration(
                              color: isTermsAccepted
                                  ? const Color(0xFFFFD329)
                                  : Colors.white,

                              border: Border.all(
                                color: Colors.black,
                              ),
                            ),

                            child: isTermsAccepted
                                ? const Icon(
                              Icons.check,
                              size: 16,
                              color: Colors.black,
                            )
                                : null,
                          ),
                        ),

                        const SizedBox(width: 15),

                         SizedBox(
                          width: 250,
                          child: Text(AppText.getText("I have read and agree to the Terms & Conditions and Privacy Policy."),
                            style: TextStyle(
                              fontSize: 10,
                              height: 1.4,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),

                  ],
                ),
              ),
            ),



            /// FOOTER
            GestureDetector(
              onTap: () async{
                // YOUR ACTION HERE
                //////////////////////////////////////////////////////
                /// VALIDATE DETAILS
                //////////////////////////////////////////////////////

                if (!validateDetails()) {
                  return;
                }

                //////////////////////////////////////////////////////
                /// SHOW LOADER
                //////////////////////////////////////////////////////

                setState(() {
                  isUpdating = true;
                });

                //////////////////////////////////////////////////////
                /// CALL API
                //////////////////////////////////////////////////////

                bool success = await updateDriverDetails();

                //////////////////////////////////////////////////////
                /// HIDE LOADER
                //////////////////////////////////////////////////////

                if (mounted) {

                  setState(() {
                    isUpdating = false;
                  });

                }

                //////////////////////////////////////////////////////
                /// NEXT SCREEN
                //////////////////////////////////////////////////////

                if (success) {

                  Navigator.pushReplacement(

                    context,

                    MaterialPageRoute(
                      builder: (context) =>  AccountCreated(),
                    ),

                  );

                }

              },


              child: Container(
                height: 99,
                width: double.infinity,
                color: const Color(0xFF3C3A3A),

                child: Center(
                  child: Container(
                    width: 290,
                    height: 50.8,

                    decoration: BoxDecoration(
                      color: const Color(0xFFD9D9D9),
                      borderRadius: BorderRadius.circular(
                        25.3981,
                      ),
                    ),


                    child: Center(
                      child: Text(AppText.getText("Submit"),
                        style: TextStyle(
                          fontFamily: 'InriaSerif',
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                          letterSpacing: -0.4,
                          color: Color(0xCC000000),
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
          //////////////////////////////////////////////////////
          /// LOADER
          //////////////////////////////////////////////////////

          if (isUpdating)

            Container(

              color: Colors.black.withOpacity(0.45),

              child: Center(

                child: Image.asset(

                  "assets/loading_rickshaw.gif",

                  width: 220,
                  height: 220,

                ),

              ),

            ),

        ],
      ),
    );
  }

  //////////////////////////////////////////////////////
  /// VALIDATE PERSONAL DETAILS
//////////////////////////////////////////////////////

  bool validateDetails() {

    if (selectedDate == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Date of Birth."),
        ),
      );

      return false;
    }

    if (batchNumberController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter Batch Number."),
        ),
      );

      return false;
    }

    if (vehicleTypeController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Vehicle Type."),
        ),
      );

      return false;
    }

    if (vehicleNumberController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter Vehicle Number."),
        ),
      );

      return false;
    }

    if (selectedGender == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Gender."),
        ),
      );

      return false;
    }

    if (criminalRecord == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select Criminal Record."),
        ),
      );

      return false;
    }

    if (!isTermsAccepted) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please accept Terms & Conditions.",
          ),
        ),
      );

      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////////
  /// UPDATE DRIVER DETAILS API
//////////////////////////////////////////////////////

  Future<bool> updateDriverDetails() async {

    try {

      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("jwt_token");

      if (token == null) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Login expired. Please login again."),
          ),
        );

        return false;
      }

      final url = Uri.parse(
        "http://10.95.155.50:5000/api/driver/update-details",
      );

      final response = await http.post(

        url,

        headers: {

          "Content-Type": "application/json",

          "Authorization": "Bearer $token",

        },

        body: jsonEncode({

          "date_of_birth":
          "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}",

          "batch_number":
          batchNumberController.text.trim(),

          "vehicle_type":
          vehicleTypeController.text.trim(),

          "vehicle_number":
          vehicleNumberController.text.trim(),

          "gender":
          selectedGender,

          "criminal_record":
          criminalRecord,

          "is_terms_accepted":
          isTermsAccepted,

        }),

      );

      print("STATUS : ${response.statusCode}");
      print("BODY : ${response.body}");

      if (response.statusCode == 200) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Personal details updated successfully.",
            ),
          ),
        );

        return true;

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Update Failed : ${response.body}",
            ),
          ),
        );

        return false;
      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error : $e",
          ),
        ),
      );

      return false;
    }

  }
}