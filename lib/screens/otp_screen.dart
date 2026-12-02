import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../utils/app_text.dart';
import '../widgets/headerfooter_layout.dart';

import 'document_upload_screen.dart';
class OTPScreen extends StatefulWidget {
  final String verificationId;
  final String phone;

  OTPScreen({required this.verificationId, required this.phone});

  @override
  _OTPScreenState createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {

  TextEditingController otpController =
  TextEditingController();



  @override
  void dispose() {

    otpController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return HeaderFooter(

      title: AppText.getText("Registration"),

      onBack: () {
        Navigator.pop(context);
      },

      footer: Container(

        height: MediaQuery.of(context).size.height * 0.11,

        width: double.infinity,

        color: const Color(0xFF3C3A3A),

        child: Center(

          child: SizedBox(

            width: MediaQuery.of(context).size.width * 0.82,

            height: 55,

            child: ElevatedButton(

              onPressed: () async {

                String otp = otpController.text.trim();

                if (otp.length != 6) {

                  ScaffoldMessenger.of(context).showSnackBar(

                    SnackBar(

                      content: Text(
                        AppText.getText("Enter valid 6-digit OTP"),
                      ),

                    ),

                  );

                  return;
                }

                if (otp == "123456") {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) => const DocumentUploadScreen(),

                    ),

                  );

                } else {

                  ScaffoldMessenger.of(context).showSnackBar(

                    SnackBar(

                      content: Text(AppText.getText("Invalid OTP")),

                    ),

                  );

                }

              },

              style: ElevatedButton.styleFrom(

                backgroundColor: const Color(0xFFD9D9D9),

                elevation: 0,

                shape: RoundedRectangleBorder(

                  borderRadius: BorderRadius.circular(25),

                ),

              ),

              child: Text(

                AppText.getText("Verify"),

                style: const TextStyle(

                  color: Colors.black,

                  fontSize: 20,

                ),

              ),

            ),

          ),

        ),

      ),

      body: Column(

        children: [

          SizedBox(height: size.height * 0.05),

          CircleAvatar(

            radius: size.width * 0.10,

            backgroundColor: Colors.white,

            child: Icon(

              Icons.verified_user_outlined,

              size: size.width * 0.10,

              color: Colors.black,

            ),

          ),

          SizedBox(height: size.height * 0.02),

          Text(

            AppText.getText("Verify OTP"),

            style: TextStyle(

              fontSize: size.width * 0.055,

              fontWeight: FontWeight.bold,

            ),

          ),

          SizedBox(height: size.height * 0.03),

          Text(

            AppText.getText(
              "Enter your 6 digit code sent to your registered phone number.",
            ),

            textAlign: TextAlign.center,

            style: TextStyle(

              fontSize: size.width * 0.04,

              color: Colors.black87,

            ),

          ),

          SizedBox(height: size.height * 0.04),

          Align(

            alignment: Alignment.centerLeft,

            child: Text(

              AppText.getText("Enter OTP"),

              style: TextStyle(

                fontSize: size.width * 0.05,

                fontWeight: FontWeight.w500,

              ),

            ),

          ),

          SizedBox(height: size.height * 0.02),

          LayoutBuilder(

            builder: (context, constraints) {

              final boxWidth =
              ((constraints.maxWidth - 40) / 6).clamp(40.0, 48.0);

              return PinCodeTextField(

                appContext: context,

                length: 6,

                controller: otpController,

                autoDisposeControllers: false,

                autoDismissKeyboard: false,

                keyboardType: TextInputType.number,

                animationType: AnimationType.fade,

                beforeTextPaste: (text) => true,

                pinTheme: PinTheme(

                  shape: PinCodeFieldShape.box,

                  borderRadius: BorderRadius.circular(10),

                  fieldHeight: 55,

                  fieldWidth: boxWidth,

                  activeColor: Colors.white,

                  inactiveColor: Colors.white,

                  selectedColor: Colors.white,

                  activeFillColor: Colors.white,

                  inactiveFillColor: Colors.white,

                  selectedFillColor: Colors.white,

                ),

                enableActiveFill: true,

                onChanged: (value) {

                  if (value.length == 6) {

                    FocusScope.of(context).unfocus();

                  }

                },

              );

            },

          ),

          SizedBox(height: size.height * 0.03),

          SizedBox(

            width: 120,

            height: 42,

            child: OutlinedButton(

              onPressed: () {},

              style: OutlinedButton.styleFrom(

                backgroundColor: const Color(0xFFD9D9D9),

                side: const BorderSide(color: Colors.black),

                shape: RoundedRectangleBorder(

                  borderRadius: BorderRadius.circular(24.5),

                ),

              ),

              child: Text(

                AppText.getText("Resend"),

                style: const TextStyle(

                  color: Colors.black,

                  fontSize: 18,

                ),

              ),

            ),

          ),

          const SizedBox(height: 20),

        ],

      ),

    );
  }
}