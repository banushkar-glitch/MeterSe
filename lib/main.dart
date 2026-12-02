import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/splash_screen.dart';
import 'screens/settings/logout/logoutsettings_screen.dart';
import 'screens/rides/map_screen.dart';
import 'utils/app_text.dart';
import 'utils/app_localizations.dart';

import 'screens/paymentsubscription_screen.dart';
import 'screens/otp_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/driver_signin_screen.dart';
import 'screens/driver_details_screen.dart';
import 'screens/rides/rideaccept_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppText.loadSavedLanguage();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init bypassed: $e');
  }
  runApp(DriverApp());
}



  ///direct autologin sathi logic taklai
class AppStartScreen extends StatefulWidget {
  @override
  State<AppStartScreen> createState() => _AppStartScreenState();
}

class _AppStartScreenState extends State<AppStartScreen> {

  bool? isLoggedIn;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {

    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (loggedIn) {
      await AppText.syncLanguageFromBackend();
    }

    if (!mounted) return;
    setState(() {
      isLoggedIn = loggedIn;
    });
  }

  @override
  Widget build(BuildContext context) {

    if (isLoggedIn == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return isLoggedIn!
        ? const MapScreen()
        : SplashScreen();
  }
}
///ends here

class DriverApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppText.localeNotifier,
      builder: (context, locale, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AppStartScreen(),
        );
      },
    );
  }
}