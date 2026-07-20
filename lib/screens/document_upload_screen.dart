import 'package:flutter/material.dart';
import 'driver_details_screen.dart';
import '../utils/app_text.dart';

///upload backend APi

import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/headerfooter_layout.dart';

class DocumentUploadScreen extends StatefulWidget {
  const DocumentUploadScreen({super.key});

  @override
  State<DocumentUploadScreen> createState() =>
      _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {

  //===================== DOCUMENT FILES =====================//

  File? licenseFront;
  File? licenseBack;

  File? rcFront;
  File? vehiclePhoto;

  File? aadhaarFront;
  File? aadhaarBack;

  File? selfiePhoto;

  bool isLicenseUploaded = false;
  bool isVehicleRCUploaded = false;
  bool isAadhaarUploaded = false;
  bool isSelfieUploaded = false;
  bool isUploading = false;
//===================== IMAGE PICKER =====================//

  final ImagePicker picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [

        HeaderFooter(

          title: AppText.getText("Upload Documents"),

          footer: Container(
            height: 99,
            width: double.infinity,
            color: const Color(0xFF3C3A3A),
            alignment: Alignment.center,

            child: SizedBox(
              width: 290,
              height: 50,

              child: ElevatedButton(

                onPressed: () async {

                  if (!validateDocuments()) return;

                  setState(() {
                    isUploading = true;
                  });

                  bool success = await uploadDocuments();

                  if (mounted) {
                    setState(() {
                      isUploading = false;
                    });
                  }

                  if (success) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DriverDetailsScreen(),
                      ),
                    );
                  }
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD9D9D9),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),

                child: Text(
                  AppText.getText("Submit"),
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),

          body: Column(

            children: [

              SizedBox(height: MediaQuery.of(context).size.height * 0.04),

              Text(
                AppText.getText(
                  "Please upload the original documents to start driving.",
                ),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w300,
                  height: 1.5,
                ),
              ),

              SizedBox(height: MediaQuery.of(context).size.height * 0.05),

              uploadButton(
                title: AppText.getText("Driving License"),
                onTap: () async {
                  await pickDrivingLicense();
                },
              ),

              SizedBox(height: MediaQuery.of(context).size.height * 0.06),

              uploadButton(
                title: AppText.getText("Vehicle RC"),
                onTap: () async {
                  await pickVehicleRC();
                },
              ),

              SizedBox(height: MediaQuery.of(context).size.height * 0.06),

              uploadButton(
                title: AppText.getText("Aadhaar Card"),
                onTap: () async {
                  await pickAadhaarCard();
                },
              ),

              SizedBox(height: MediaQuery.of(context).size.height * 0.06),

              uploadButton(
                title: AppText.getText("Profile Photo (Selfie)"),
                onTap: () async {
                  await pickSelfiePhoto();
                },
              ),

              const SizedBox(height: 30),

            ],
          ),
        ),

        if (isUploading)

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
    );
  }

  //////////////////////////////////////////////////////
  /// UPLOAD BUTTON
  //////////////////////////////////////////////////////

  //////////////////////////////////////////////////////
  /// PICK IMAGE FROM GALLERY
//////////////////////////////////////////////////////

  Future<File?> pickImage() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile == null) {
      return null;
    }

    return File(pickedFile.path);
  }


  ///selfie camera function
  Future<File?> pickSelfieFromCamera() async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (pickedFile == null) return null;

    return File(pickedFile.path);
  }

  //////////////////////////////////////////////////////
  /// PICK DRIVING LICENSE (FRONT & BACK)
//////////////////////////////////////////////////////

  Future<void> pickDrivingLicense() async {

    final List<XFile> images = await picker.pickMultiImage(
      imageQuality: 80,
    );

    if (images.isEmpty) return;

    if (images.length != 2) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select exactly 2 images (Front & Back).",
          ),
        ),
      );

      return;
    }

    setState(() {

      licenseFront = File(images[0].path);
      licenseBack = File(images[1].path);

      isLicenseUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Driving License uploaded successfully.",
        ),
      ),
    );
  }

  //////////////////////////////////////////////////////
  /// PICK VEHICLE RC & VEHICLE PHOTO
//////////////////////////////////////////////////////

  Future<void> pickVehicleRC() async {

    final List<XFile> images = await picker.pickMultiImage(
      imageQuality: 80,
    );

    if (images.isEmpty) return;

    if (images.length != 2) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select exactly 2 images (RC & Vehicle Photo).",
          ),
        ),
      );

      return;
    }

    setState(() {

      rcFront = File(images[0].path);
      vehiclePhoto = File(images[1].path);

      isVehicleRCUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Vehicle RC uploaded successfully.",
        ),
      ),
    );
  }


  //////////////////////////////////////////////////////
  /// PICK AADHAAR FRONT & BACK
//////////////////////////////////////////////////////

  Future<void> pickAadhaarCard() async {

    final List<XFile> images = await picker.pickMultiImage(
      imageQuality: 80,
    );

    if (images.isEmpty) return;

    if (images.length != 2) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select exactly 2 images (Aadhaar Front & Back).",
          ),
        ),
      );

      return;
    }

    setState(() {

      aadhaarFront = File(images[0].path);
      aadhaarBack = File(images[1].path);

      isAadhaarUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Aadhaar Card uploaded successfully.",
        ),
      ),
    );
  }


  //////////////////////////////////////////////////////
  /// PICK SELFIE PHOTO
//////////////////////////////////////////////////////

  Future<void> pickSelfiePhoto() async {

    File? image = await pickSelfieFromCamera();

    if (image == null) return;

    setState(() {

      selfiePhoto = image;

      isSelfieUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Profile Photo uploaded successfully.",
        ),
      ),
    );
  }


  //////////////////////////////////////////////////////
  /// CHECK ALL DOCUMENTS ARE SELECTED
//////////////////////////////////////////////////////

  bool validateDocuments() {

    if (licenseFront == null ||
        licenseBack == null ||
        rcFront == null ||
        vehiclePhoto == null ||
        aadhaarFront == null ||
        aadhaarBack == null ||
        selfiePhoto == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please upload all required documents.",
          ),
        ),
      );

      return false;
    }

    return true;
  }

  //////////////////////////////////////////////////////
  /// UPLOAD ALL DOCUMENTS TO SERVER
//////////////////////////////////////////////////////

  Future<bool> uploadDocuments() async {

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

      var request = http.MultipartRequest(

        "POST",

        Uri.parse(
          "http://10.95.155.50:5000/api/documents/upload",
        ),

      );

      request.headers["Authorization"] = "Bearer $token";

      request.files.add(
        await http.MultipartFile.fromPath(
          "license_front",
          licenseFront!.path,
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          "license_back",
          licenseBack!.path,
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          "rc_front",
          rcFront!.path,
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          "vehicle_photo",
          vehiclePhoto!.path,
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          "aadhaar_front",
          aadhaarFront!.path,
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          "aadhaar_back",
          aadhaarBack!.path,
        ),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          "selfie_photo",
          selfiePhoto!.path,
        ),
      );

      var response = await request.send();

      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Documents uploaded successfully.",
            ),
          ),
        );

        return true;

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Upload Failed : ${response.statusCode}",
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


  Widget uploadButton({

    required String title,

    required VoidCallback onTap,

  }) {

    return GestureDetector(

      onTap: onTap,

      child: Container(

        width: 230,

        height: 50,

        alignment: Alignment.center,

        decoration: BoxDecoration(

          color: const Color(0xFFD9D9D9),

          borderRadius: BorderRadius.circular(24.5),

          boxShadow: const [

            BoxShadow(

              color: Colors.black26,

              blurRadius: 4,

              offset: Offset(0, 4),

            ),

          ],

        ),

        child: Text(

          title,

          style: TextStyle(

            fontSize: 20,

            color: (title == AppText.getText("Driving License") &&
                isLicenseUploaded)  ||
                (title == AppText.getText("Vehicle RC") &&
                    isVehicleRCUploaded)  ||
                (title == AppText.getText("Aadhaar Card") &&
                    isAadhaarUploaded) ||
                (title == AppText.getText("Profile Photo (Selfie)") &&
                    isSelfieUploaded)
                ? Colors.green
                : Colors.black,

          ),

        ),

      ),


    );

  }

}