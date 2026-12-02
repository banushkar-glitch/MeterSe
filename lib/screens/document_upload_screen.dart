import 'package:flutter/material.dart';
import 'driver_details_screen.dart';
import '../utils/app_text.dart';
import '../api_serive.dart';

///upload backend APi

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

  XFile? licenseFront;
  XFile? licenseBack;

  XFile? rcFront;
  XFile? vehiclePhoto;

  XFile? aadhaarFront;
  XFile? aadhaarBack;

  XFile? selfiePhoto;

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

  Future<XFile?> pickImage() async {
    return await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
  }


  ///selfie camera function
  Future<XFile?> pickSelfieFromCamera() async {
    return await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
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
        SnackBar(
          content: Text(
            AppText.getText("Please select exactly 2 images (Front & Back)."),
          ),
        ),
      );

      return;
    }

    setState(() {

      licenseFront = images[0];
      licenseBack = images[1];

      isLicenseUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.getText("Driving License uploaded successfully."),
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
        SnackBar(
          content: Text(
            AppText.getText("Please select exactly 2 images (RC & Vehicle Photo)."),
          ),
        ),
      );

      return;
    }

    setState(() {

      rcFront = images[0];
      vehiclePhoto = images[1];

      isVehicleRCUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.getText("Vehicle RC uploaded successfully."),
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
        SnackBar(
          content: Text(
            AppText.getText("Please select exactly 2 images (Aadhaar Front & Back)."),
          ),
        ),
      );

      return;
    }

    setState(() {

      aadhaarFront = images[0];
      aadhaarBack = images[1];

      isAadhaarUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.getText("Aadhaar Card uploaded successfully."),
        ),
      ),
    );
  }


  //////////////////////////////////////////////////////
  /// PICK SELFIE PHOTO
//////////////////////////////////////////////////////

  Future<void> pickSelfiePhoto() async {

    XFile? image = await pickSelfieFromCamera();

    if (image == null) return;

    setState(() {

      selfiePhoto = image;

      isSelfieUploaded = true;

    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.getText("Profile Photo uploaded successfully."),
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
        SnackBar(
          content: Text(
            AppText.getText("Please upload all required documents."),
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
          SnackBar(
            content: Text(AppText.getText("Login expired. Please login again.")),
          ),
        );

        return false;
      }

      var request = http.MultipartRequest(

        "POST",

        Uri.parse(
          "${ApiService.baseUrl}/documents/upload",
        ),

      );

      request.headers["Authorization"] = "Bearer $token";

      final licenseFrontBytes = await licenseFront!.readAsBytes();
      final licenseBackBytes = await licenseBack!.readAsBytes();
      final rcFrontBytes = await rcFront!.readAsBytes();
      final vehiclePhotoBytes = await vehiclePhoto!.readAsBytes();
      final aadhaarFrontBytes = await aadhaarFront!.readAsBytes();
      final aadhaarBackBytes = await aadhaarBack!.readAsBytes();
      final selfiePhotoBytes = await selfiePhoto!.readAsBytes();

      request.files.add(
        http.MultipartFile.fromBytes(
          "license_front",
          licenseFrontBytes,
          filename: licenseFront!.name.isNotEmpty ? licenseFront!.name : "license_front.jpg",
        ),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          "license_back",
          licenseBackBytes,
          filename: licenseBack!.name.isNotEmpty ? licenseBack!.name : "license_back.jpg",
        ),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          "rc_front",
          rcFrontBytes,
          filename: rcFront!.name.isNotEmpty ? rcFront!.name : "rc_front.jpg",
        ),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          "vehicle_photo",
          vehiclePhotoBytes,
          filename: vehiclePhoto!.name.isNotEmpty ? vehiclePhoto!.name : "vehicle_photo.jpg",
        ),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          "aadhaar_front",
          aadhaarFrontBytes,
          filename: aadhaarFront!.name.isNotEmpty ? aadhaarFront!.name : "aadhaar_front.jpg",
        ),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          "aadhaar_back",
          aadhaarBackBytes,
          filename: aadhaarBack!.name.isNotEmpty ? aadhaarBack!.name : "aadhaar_back.jpg",
        ),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          "selfie_photo",
          selfiePhotoBytes,
          filename: selfiePhoto!.name.isNotEmpty ? selfiePhoto!.name : "selfie_photo.jpg",
        ),
      );

      var response = await request.send();

      if (response.statusCode == 200 ||
          response.statusCode == 201) {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppText.getText("Documents uploaded successfully."),
            ),
          ),
        );

        return true;

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "${AppText.getText("Upload Failed")} : ${response.statusCode}",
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