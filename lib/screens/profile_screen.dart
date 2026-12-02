import 'package:flutter/material.dart';
import '../api_serive.dart';
import '../utils/app_text.dart';
import 'settings/personal_info/personalinfo_screen.dart';
import 'settings/language_select/languagesetting_screen.dart';
import 'settings/help_support/helpsupportsettings_screen.dart';
import 'settings/terms_condition/termscondition_screen.dart';
import 'settings/logout/logoutsettings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String driverName = "Ramesh Kumar";
  String rating = "4.5";
  String dlNumber = "MH 12 0018 125625";
  String vehicleNumber = "MH 15UF2045";
  String phone = "+917842048166";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await ApiService.getDriverProfile();
      if (res["success"] == true && res["data"] != null) {
        final data = res["data"] as Map<String, dynamic>;
        setState(() {
          if (data["name"] != null && data["name"].toString().trim().isNotEmpty) {
            driverName = data["name"].toString().trim();
          }
          if (data["phone"] != null && data["phone"].toString().trim().isNotEmpty) {
            phone = data["phone"].toString().trim();
          }
          if (data["dl_number"] != null && data["dl_number"].toString().trim().isNotEmpty) {
            dlNumber = data["dl_number"].toString().trim();
          } else if (data["batch_number"] != null && data["batch_number"].toString().trim().isNotEmpty) {
            dlNumber = data["batch_number"].toString().trim();
          }
          if (data["vehicle_number"] != null && data["vehicle_number"].toString().trim().isNotEmpty) {
            vehicleNumber = data["vehicle_number"].toString().trim();
          }
          if (data["rating"] != null) {
            rating = data["rating"].toString();
          }
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE3C65A),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // 🔝 TOP BAR
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(Icons.menu, size: 28),
                    ),
                    Text(
                      AppText.getText("My Profile"),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.notifications_none, size: 28),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 👤 PROFILE IMAGE
              const CircleAvatar(
                radius: 55,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
              ),

              const SizedBox(height: 15),

              // 👤 NAME (Backend replace)
              Text(
                driverName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 8),

              // ⭐ RATING (Backend replace)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber),
                  const SizedBox(width: 5),
                  Text(rating, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),

              const SizedBox(height: 25),

              // 📄 DETAILS CARD
              _buildInfoCard(),

              const SizedBox(height: 20),

              // ⚙️ SETTINGS CARD
              _buildSettingsCard(context),

              const SizedBox(height: 25),

              // 🔴 LOGOUT BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black87,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LogoutScreen(),
                        ),
                      );
                    },
                    child: Text(
                      AppText.getText("Logout"),
                      style: const TextStyle(color: Colors.red, fontSize: 18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // 📄 INFO CARD
  Widget _buildInfoCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            _infoRow(Icons.credit_card, AppText.getText("DL Number"), dlNumber),
            const Divider(),
            _infoRow(Icons.directions_car, AppText.getText("Vehicle Number"), vehicleNumber),
            const Divider(),
            _infoRow(Icons.phone, AppText.getText("Phone"), phone),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 16)),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ⚙️ SETTINGS CARD
  Widget _buildSettingsCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            _settingItem(
              context,
              Icons.person_outline,
              AppText.getText("Edit Profile"),
              onTap: () async {
                final updated = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PersonalInfoScreen(),
                  ),
                );
                if (updated == true || updated != null) {
                  _loadProfile();
                }
              },
            ),
            const Divider(),
            _settingItem(
              context,
              Icons.language,
              AppText.getText("Language"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LanguageSettingScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            _settingItem(
              context,
              Icons.help_outline,
              AppText.getText("Help"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HelpSupportScreen(),
                  ),
                );
              },
            ),
            const Divider(),
            _settingItem(
              context,
              Icons.description_outlined,
              AppText.getText("Terms & Conditions"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TermsConditionsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingItem(
      BuildContext context,
      IconData icon,
      String title, {
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: const TextStyle(fontSize: 16)),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}
