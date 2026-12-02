import 'package:flutter/material.dart';
import '../../api_serive.dart';
import '../../utils/app_text.dart';
import '../profile_screen.dart';
import '../settings/settings_screen.dart';
import '../settings/logout/logoutsettings_screen.dart';
import '../slidedrawer/mytrips_screen.dart';

class DrawerMenu extends StatefulWidget {
  const DrawerMenu({super.key});

  @override
  State<DrawerMenu> createState() => _DrawerMenuState();
}

class _DrawerMenuState extends State<DrawerMenu> {
  String driverName = "Driver";
  String driverPhone = "";

  @override
  void initState() {
    super.initState();
    _loadDriverInfo();
  }

  Future<void> _loadDriverInfo() async {
    try {
      final res = await ApiService.getDriverProfile();
      if (res["success"] == true && res["data"] != null) {
        final data = res["data"] as Map<String, dynamic>;
        setState(() {
          if (data["name"] != null && data["name"].toString().trim().isNotEmpty) {
            driverName = data["name"].toString().trim();
          }
          if (data["phone"] != null && data["phone"].toString().trim().isNotEmpty) {
            driverPhone = data["phone"].toString().trim();
          }
        });
      }
    } catch (e) {
      debugPrint("Error loading drawer info: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: Color(0xFFE3C65A),
            ),
            accountName: Text(
              driverName == "Driver" ? AppText.getText("Driver") : driverName,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              driverPhone.isNotEmpty ? driverPhone : AppText.getText("MeterSay Driver"),
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.blue, size: 40),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(AppText.getText("My Profile")),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(AppText.getText("My Trips")),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RidesCompletedScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: Text(AppText.getText("Driver Dashboard")),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(AppText.getText("Settings")),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: Text(
              AppText.getText("Logout"),
              style: const TextStyle(color: Colors.red),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LogoutScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
