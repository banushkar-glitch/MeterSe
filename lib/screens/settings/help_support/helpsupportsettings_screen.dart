import 'package:flutter/material.dart';
import 'promotionoffer_screen.dart';
import 'riderelatedissuehelpsupport_screen.dart';
import 'accountprofile_screen.dart';
import 'paymentissuehelpsupport_screen.dart';
import 'chatus_screen.dart';
import '../../../utils/app_text.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() =>
      _HelpSupportScreenState();
}

class _HelpSupportScreenState
    extends State<HelpSupportScreen> {

  /////////////////////////////////////////////////////////
  /// QUICK HELP (Backend API Later)
  /////////////////////////////////////////////////////////

  final List<Map<String, String>> quickHelp = [

    {
      "title": "FAQ's",
      "icon": "assets/faq.png",
    },

    {
      "title": "Payments",
      "icon": "assets/payment.png",
    },

    {
      "title": "Trips",
      "icon": "assets/autodocument.png",
    },

    {
      "title": "Account",
      "icon": "assets/account.png",
    },

  ];

  /////////////////////////////////////////////////////////
  /// POPULAR TOPICS (Backend API Later)
  /////////////////////////////////////////////////////////

  final List<Map<String, String>> topics = [

    {
      "title": "Payment Issues",
      "subtitle":
      "Facing issues with payment or refund?"
    },

    {
      "title": "Ride Related Issues",
      "subtitle":
      "Issues during booking, ride, or drop-off?"
    },

    {
      "title": "Account & Profile",
      "subtitle":
      "Update info, change password, or verify account."
    },

    {
      "title": "Promotions & Offers",
      "subtitle":
      "Have questions about offers or discounts?"
    },

  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

        resizeToAvoidBottomInset: false,

        backgroundColor: Colors.white,

        body: SafeArea(

            child: Column(

              children: [

              //////////////////////////////////////////////////////
              /// HEADER
              //////////////////////////////////////////////////////

              Container(

              height: 99,

              width: double.infinity,

              color: const Color(0xFFFFD329),

              child: Row(

                children: [

                  const SizedBox(width: 12),

                  IconButton(

                    onPressed: () {

                      Navigator.pop(context);

                    },

                    icon: const Icon(
                      Icons.arrow_back,
                      size: 38,
                      color: Colors.black,
                    ),

                  ),

                  Expanded(

                    child: Text(

                      AppText.getText("Help & Support"),

                      textAlign: TextAlign.center,

                      style: const TextStyle(

                        fontSize: 20,

                        fontWeight: FontWeight.w400,

                      ),

                    ),

                  ),

                  IconButton(

                    onPressed: () {

                      /// Notification API

                    },

                    icon: const Icon(
                      Icons.notifications_none,
                      size: 38,
                    ),

                  ),

                  const SizedBox(width: 12),

                ],

              ),

            ),

            //////////////////////////////////////////////////////
            /// BODY
            //////////////////////////////////////////////////////

            Expanded(

                child: Container(

                  color: const Color(0xFFEAEAEA),

                  child: Column(

                      children: [

                      const SizedBox(height: 10),

                        CircleAvatar(
                          radius: 50, // Increase avatar size
                          backgroundColor: Colors.white,
                          child: Image.asset(
                            "assets/help.png",
                            width: 70,
                            height: 70,
                            fit: BoxFit.contain,
                          ),
                        ),

                  const SizedBox(height: 12),

                  Text(

                    AppText.getText("We're here to help you!"),

                    style: const TextStyle(

                      fontSize: 20,

                      fontWeight: FontWeight.w600,

                    ),

                  ),

                  const SizedBox(height: 4),

                  Text(

                    AppText.getText("Get support for your queries and concerns."),

                    style: const TextStyle(

                      fontSize: 13,

                    ),

                  ),

                  const SizedBox(height: 18),

                  Padding(

                    padding: const EdgeInsets.symmetric(horizontal: 15),

                    child: Align(

                      alignment: Alignment.centerLeft,

                      child: Text(

                        AppText.getText("Quick Help"),

                        style: const TextStyle(

                          fontSize: 20,

                          fontWeight: FontWeight.w500,

                        ),

                      ),

                    ),

                  ),

                  const SizedBox(height: 12),

                  //////////////////////////////////////////////////////
                  /// QUICK HELP CARDS
                  //////////////////////////////////////////////////////

                  Padding(

                    padding: const EdgeInsets.symmetric(horizontal: 12),

                    child: Row(

                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,

                      children: List.generate(

                        quickHelp.length,

                            (index) {

                          return InkWell(

                            onTap: () {

                              //////////////////////////////////////////////////
                              /// BACKEND API
                              ///
                              /// FAQ Screen
                              /// Payment Help
                              /// Trips Help
                              /// Account Help
                              //////////////////////////////////////////////////

                              //
                              // if (index == 0) {
                              //   // FAQ
                              //   Navigator.push(
                              //     context,
                              //     MaterialPageRoute(
                              //       builder: (context) => (),
                              //     ),
                              //   );
                              // }
                              //
                              // else if (index == 1) {
                              //   // Payments
                              //   Navigator.push(
                              //     context,
                              //     MaterialPageRoute(
                              //       builder: (context) => (),
                              //     ),
                              //   );
                              // }
                              //
                              // else if (index == 2) {
                              //   // Trips
                              //   Navigator.push(
                              //     context,
                              //     MaterialPageRoute(
                              //       builder: (context) => (),
                              //     ),
                              //   );
                              // }
                              //
                              // else if (index == 3) {
                              //   // Account
                              //   Navigator.push(
                              //     context,
                              //     MaterialPageRoute(
                              //       builder: (context) => (),
                              //     ),
                              //   );
                              // }

                            },

                            borderRadius:
                            BorderRadius.circular(10),

                            child: SizedBox(

                              width: 75,

                              child: Column(

                                children: [

                                  Container(

                                    width: 70,
                                    height: 65,

                                    decoration: BoxDecoration(

                                      color: Colors.white,

                                      borderRadius:
                                      BorderRadius.circular(10),

                                    ),

                                    child: Center(

                                      child: Image.asset(

                                        quickHelp[index]["icon"]!,

                                        width: 40,
                                        height: 40,

                                        fit: BoxFit.contain,

                                      ),

                                    ),

                                  ),

                                  const SizedBox(height: 6),

                                  Text(

                                    AppText.getText(quickHelp[index]["title"]!),

                                    style: const TextStyle(

                                      fontSize: 14,

                                      fontWeight:
                                      FontWeight.w300,

                                    ),

                                  ),

                                ],

                              ),

                            ),

                          );

                        },

                      ),

                    ),

                  ),

                  const SizedBox(height: 20),

                  //////////////////////////////////////////////////////
                  /// POPULAR TOPICS TITLE
                  //////////////////////////////////////////////////////

                  Padding(

                    padding:
                    const EdgeInsets.symmetric(horizontal: 15),

                    child: Align(

                      alignment: Alignment.centerLeft,

                      child: Text(

                        AppText.getText("Popular Topics"),

                        style: const TextStyle(

                          fontSize: 20,

                          fontWeight: FontWeight.w500,

                        ),

                      ),

                    ),

                  ),

                  const SizedBox(height: 10),

                    //////////////////////////////////////////////////////
                    /// POPULAR TOPICS LIST
                    //////////////////////////////////////////////////////

                    Expanded(

                      child: ListView.builder(

                        physics: const NeverScrollableScrollPhysics(),

                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),

                        itemCount: topics.length,

                        itemBuilder: (context, index) {

                          return InkWell(

                            onTap: () {

                              ///////////////////////////////////////////
                              /// BACKEND API
                              ///
                              /// Open selected help topic
                              ///
                              /// Pass:
                              /// topics[index]["title"]
                              ///////////////////////////////////////////
                              if (index == 0) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PaymentIssuesScreen(),
                                  ),
                                );
                              }

                              else if (index == 1) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RideIssuesScreen(),
                                  ),
                                );
                              }

                              else if (index == 2) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AccountProfileHelpScreen(),
                                  ),
                                );
                              }

                              else if (index == 3) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PromotionsOffersHelpScreen(),
                                  ),
                                );
                              }


                            },

                            child: Container(

                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),

                              decoration: BoxDecoration(

                                border: Border(

                                  bottom: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),

                                ),

                              ),

                              child: Row(

                                crossAxisAlignment:
                                CrossAxisAlignment.start,

                                children: [

                                  Expanded(

                                    child: Column(

                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,

                                      children: [

                                        Text(

                                          AppText.getText(topics[index]["title"]!),

                                          style: const TextStyle(

                                            fontSize: 13,

                                            fontWeight:
                                            FontWeight.w600,

                                          ),

                                        ),

                                        const SizedBox(height: 4),

                                        Text(

                                          AppText.getText(topics[index]["subtitle"]!),

                                          style: const TextStyle(

                                            fontSize: 12,

                                            color: Colors.black54,

                                          ),

                                        ),

                                      ],

                                    ),

                                  ),

                                  const SizedBox(width: 8),

                                  const Icon(

                                    Icons.chevron_right,

                                    size: 22,

                                    color: Colors.black,

                                  ),

                                ],

                              ),

                            ),

                          );

                        },

                      ),

                    ),

                    //////////////////////////////////////////////////////
                    /// STILL NEED HELP CONTAINER
                    //////////////////////////////////////////////////////

                    Container(

                      margin: const EdgeInsets.fromLTRB(
                        20,
                        8,
                        20,
                        12,
                      ),

                      height: 86,

                      decoration: BoxDecoration(

                        color: Colors.white,

                        border: Border.all(
                          color: Colors.black26,
                        ),

                        borderRadius:
                        BorderRadius.circular(5),

                      ),

                      child: Padding(

                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),

                        child: Row(

                          children: [

                            //////////////////////////////////////////////////////
                            /// SUPPORT ICON
                            //////////////////////////////////////////////////////

                            Image.asset(
                              "assets/help.png",
                              width: 33,
                              height: 33,
                              fit: BoxFit.contain,
                            ),

                            const SizedBox(width: 10),

                            //////////////////////////////////////////////////////
                            /// TEXT
                            //////////////////////////////////////////////////////

                            Expanded(

                              child: Column(

                                crossAxisAlignment:
                                CrossAxisAlignment.start,

                                mainAxisAlignment:
                                MainAxisAlignment.center,

                                children: [

                                  Text(

                                    AppText.getText("Still need help?"),

                                    style: const TextStyle(

                                      fontSize: 12,

                                      fontWeight:
                                      FontWeight.w600,

                                    ),

                                  ),

                                  const SizedBox(height: 2),

                                  Text(

                                    AppText.getText("Support@metersay.com"),

                                    style: const TextStyle(

                                      fontSize: 8,

                                      color: Colors.black54,

                                    ),

                                  ),

                                  const SizedBox(height: 5),

                                  Text(

                                    AppText.getText("Email us"),

                                    style: const TextStyle(

                                      fontSize: 10,

                                      fontWeight:
                                      FontWeight.w400,

                                    ),

                                  ),

                                ],

                              ),

                            ),

                            //////////////////////////////////////////////////////
                            /// CHAT BUTTON
                            //////////////////////////////////////////////////////

                            SizedBox(

                              width: 112,
                              height: 28,

                              child: ElevatedButton(

                                onPressed: () {

                                  //////////////////////////////////////////////////
                                  /// BACKEND API
                                  ///
                                  /// Open Chat Screen
                                  ///
                                  /// OR
                                  ///
                                  /// Open WhatsApp
                                  ///
                                  /// OR
                                  ///
                                  /// Live Support
                                  //////////////////////////////////////////////////

                                },

                                style: ElevatedButton.styleFrom(

                                  backgroundColor:
                                  const Color(0xFF4C4545),

                                  shape:
                                  RoundedRectangleBorder(

                                    borderRadius:
                                    BorderRadius.circular(5),

                                  ),

                                ),

                                child: Text(

                                  AppText.getText("Chat with Us"),

                                  style: TextStyle(

                                    fontSize: 9,

                                    color: Colors.white,

                                  ),

                                ),

                              ),

                            ),

                          ],

                        ),

                      ),

                    ),

                      ],

                  ),

                ),

            ),

                //////////////////////////////////////////////////////
                /// FOOTER
                //////////////////////////////////////////////////////

                Container(

                  width: double.infinity,

                  height: 60,

                  color: const Color(0xFF3C3A3A),

                ),

              ],

            ),

        ),

    );

  }

}