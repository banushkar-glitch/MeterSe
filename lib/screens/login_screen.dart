import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'forgotpassword_screen.dart';
import 'driver_signin_screen.dart';
import 'document_upload_screen.dart';
import 'driver_details_screen.dart';
import '../screens/rides/map_screen.dart';
import '../utils/app_text.dart';
import '../api_serive.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  // 🔹 CONTROLLERS
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;

  // 🔥 LOGIN API FUNCTION
  Future<void> loginDriver() async {
    if (_isLoading) return;

    final phone = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppText.getText("Please enter both phone number and password")),
          backgroundColor: Colors.black,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      print("PHONE SENT: $phone");
      print("PASSWORD SENT: $password");

      // Auto-failover across candidate base URLs (localhost, 127.0.0.1, host IP)
      final candidateUrls = ApiService.candidateBaseUrls;
      http.Response? response;
      String? workingBase;
      String? lastError;

      for (final candidate in candidateUrls) {
        try {
          final url = Uri.parse("$candidate/driver/login");
          final res = await http.post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "phone": phone,
              "password": password,
            }),
          ).timeout(const Duration(seconds: 5));

          response = res;
          workingBase = candidate;
          break;
        } catch (e) {
          lastError = e.toString();
          print("Candidate $candidate failed: $e");
        }
      }

      if (response != null && workingBase != null) {
        // Lock onto working base URL for entire session
        ApiService.setBaseUrl(workingBase);

        print("API CALLED successfully on $workingBase");
        print("STATUS: ${response.statusCode}");
        print("BODY: ${response.body}");

        if (response.statusCode == 200) {
          final responseData = jsonDecode(response.body);
          if (responseData['token'] != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('jwt_token', responseData['token']);
            await prefs.setBool('isLoggedIn', true);
            print("TOKEN SAVED: ${responseData['token']}");
          }

          final driverData = responseData['data'] is Map ? responseData['data'] as Map : {};
          final savedBackendLang = (driverData['language'] ?? responseData['language'])?.toString();
          if (savedBackendLang != null && savedBackendLang.trim().isNotEmpty) {
            await AppText.setLanguage(savedBackendLang, syncBackend: false);
          } else {
            await AppText.setLanguage(AppText.selectedLanguage, syncBackend: true);
          }

          if (!mounted) return;
          final bool hasDocuments = driverData['has_documents'] == true;
          final bool isDetailsCompleted = driverData['is_details_completed'] == true;

          Widget targetScreen;
          if (!hasDocuments) {
            targetScreen = DocumentUploadScreen();
          } else if (!isDetailsCompleted) {
            targetScreen = DriverDetailsScreen();
          } else {
            targetScreen = const MapScreen();
          }

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => targetScreen,
            ),
            (route) => false,
          );
          return;
        } else {
          // Parse server error message cleanly
          String errorMessage = AppText.getText("Login failed. Please check your credentials.");
          try {
            final errJson = jsonDecode(response.body);
            if (errJson is Map && errJson['message'] != null) {
              errorMessage = errJson['message'].toString();
            } else if (errJson is Map && errJson['error'] != null) {
              errorMessage = errJson['error'].toString();
            }
          } catch (_) {
            if (response.body.isNotEmpty) {
              errorMessage = response.body;
            }
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(errorMessage),
                backgroundColor: Colors.black,
              ),
            );
          }
        }
      } else {
        // No server responded on any candidate URL
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppText.getText("Unable to connect to server. Please ensure the backend server is running on port 5000.")),
              backgroundColor: Colors.black,
            ),
          );
        }
      }
    } catch (e, stack) {
      print("LOGIN ERROR: $e");
      print(stack);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppText.getText("Connection error. Please ensure the backend server is running on port 5000.")),
            backgroundColor: Colors.black,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFFEAEAEA),

      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(width * 0.05),

          child: Column(
            children: [

              SizedBox(height: height * 0.12),

              Container(
                width: width * 0.55,
                height: width * 0.55,
                child: Image.asset(
                  'assets/logo.png',
                  fit: BoxFit.contain,
                ),
              ),

              SizedBox(height: height * 0.08),

              // TITLE
          Text(AppText.getText("Driver Login"),
                style: TextStyle(
                  fontSize: width * 0.06,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: height * 0.04),

              // USERNAME
              TextField(
                controller: usernameController,
                decoration: InputDecoration(
                  hintText: AppText.getText("Enter Phone Number"),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),

              SizedBox(height: height * 0.025),

              // PASSWORD
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText : AppText.getText("Enter Password"),
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),

              SizedBox(height: height * 0.03),

              // LOGIN BUTTON
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  minimumSize: Size(double.infinity, height * 0.07),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _isLoading
                    ? null
                    : () {
                        loginDriver();
                      },
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Text(
                        AppText.getText("Login"),
                        style: TextStyle(fontSize: width * 0.045),
                      ),
              ),

              SizedBox(height: height * 0.02),

              GestureDetector(
                onTap: () {

                  // Navigate to Forgot Password Screen
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ForgotPasswordScreen(),
                    ),
                  );

                },
                child: Text(AppText.getText
                  ("Forgot Password"),
                  style: TextStyle(
                    fontSize: width * 0.04,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                    color: Colors.black,
                  ),
                ),
              ),

              SizedBox(height: height * 0.025),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppText.getText("Don't have an account? "),
                    style: TextStyle(fontSize: width * 0.038, color: Colors.black54),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DriverSigninScreen(),
                        ),
                      );
                    },
                    child: Text(
                      AppText.getText("Create Account"),
                      style: TextStyle(
                        fontSize: width * 0.038,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: height * 0.02),
            ],
          ),
        ),
      ),
    );
  }
}