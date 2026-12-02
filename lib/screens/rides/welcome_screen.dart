import 'package:flutter/material.dart';
import '../subscription_screen.dart';
import '../../widgets/headerfooter_layout.dart';
import '../../utils/app_text.dart';
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {

  @override
  Widget build(BuildContext context) {

    return HeaderFooter(
      title: AppText.getText("Welcome To METERSAY!"),

      onBack: () {
        Navigator.pop(context);
      },

      footer: Container(
        width: double.infinity,
        height: 99,
        color: const Color(0xFF3C3A3A),
        child: Center(
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>  SubscriptionScreen(),
                ),
              );
            },
            child: Container(
              width: 290,
              height: 50.8,
              decoration: BoxDecoration(
                color: const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(25.3981),
              ),
              child:  Center(
                child: Text(
                  AppText.getText("Continue"),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),


      body: SafeArea(
        child: Column(
          children: [

            /// HEADER


            /// BODY
            Container(
                width: double.infinity,


                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: 17),

                     Column(
                        children: [

                          Padding(
                            padding: const EdgeInsets.only(
                              left: 20,
                              right: 16,
                            ),
                            child: Text(
                              AppText.getText(
                                "Namaste and Welcome! 🙏\n"
                                    "Thank you for joining us. You are\n"
                                    "the heartbeat of the city's daily\n"
                                    "commute. With your profile\n"
                                    "now active, finding local\n"
                                    "passengers just got easier. Start\n"
                                    "driving, keep the meter running,\n"
                                    "and let's grow together!",
                              ),
                              style: TextStyle(
                                fontFamily: 'Geologica',
                                fontSize: 28,
                                fontWeight: FontWeight.w400,
                                color: Colors.black,
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),

                          SizedBox(
                            width: double.infinity,
                            child: Image.asset(
                              "assets/rickshaw_road.png",
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                        ],
                      ),

                  ],
                ),
              ),



          ],
        ),
      ),
    );
  }
}