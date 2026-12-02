import 'package:flutter/material.dart';
import '../../../utils/app_text.dart';

class PromotionsOffersHelpScreen extends StatefulWidget {
  const PromotionsOffersHelpScreen({super.key});

  @override
  State<PromotionsOffersHelpScreen> createState() =>
      _PromotionsOffersHelpScreenState();
}

class _PromotionsOffersHelpScreenState
    extends State<PromotionsOffersHelpScreen> {

  final TextEditingController searchController =
  TextEditingController();

  final List<Map<String, String>> issues = [

    {
      "title": "Promo Code Not Working",
      "subtitle": "Facing issues while applying promo code?"
    },

    {
      "title": "Offer Not Received",
      "subtitle": "Didn't receive the offer or bonus?"
    },

    {
      "title": "Offer Validity & Expiry",
      "subtitle": "Check offer validity and expiry related issues"
    },

    {
      "title": "Missed Bonus or Incentive",
      "subtitle": "Didn't receive your expected bonus or incentive?"
    },

    {
      "title": "Incorrect Bonus Amount",
      "subtitle": "Received lower bonus than expected?"
    },

  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      resizeToAvoidBottomInset: false,

      body: SafeArea(

        child: Column(

          children: [

            //////////////////////////////////////////////////////
            /// HEADER
            //////////////////////////////////////////////////////

            Container(

              width: double.infinity,
              height: 99,
              color: const Color(0xFFFFD329),

              child: Row(

                children: [

                  const SizedBox(width: 10),

                  IconButton(

                    onPressed: () {

                      /// BACK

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

                      AppText.getText("Promotion & Offers"),

                      textAlign: TextAlign.center,

                      style: const TextStyle(

                        fontSize: 20,

                        fontWeight: FontWeight.w400,

                      ),

                    ),

                  ),

                  IconButton(

                    onPressed: () {

                      /// NOTIFICATION API

                    },

                    icon: const Icon(
                      Icons.notifications_none,
                      size: 38,
                    ),

                  ),

                  const SizedBox(width: 10),

                ],

              ),

            ),

            //////////////////////////////////////////////////////
            /// FIXED TOP CONTENT
            //////////////////////////////////////////////////////

            Container(

              color: const Color(0xFFEAEAEA),

              padding: const EdgeInsets.fromLTRB(
                18,
                20,
                18,
                15,
              ),

              child: Column(

                children: [

                  Text(

                    AppText.getText("Have questions about offers?"),

                    style: const TextStyle(

                      fontSize: 20,

                      fontWeight: FontWeight.w500,

                    ),

                  ),

                  const SizedBox(height: 8),

                  SizedBox(

                    width: 300,

                    child: Text(

                      AppText.getText("Find answers to all your questions related to promotions and offers."),

                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        fontSize: 12,
                      ),

                    ),

                  ),

                  const SizedBox(height: 15),

                  //////////////////////////////////////////////////////
                  /// SEARCH BAR
                  //////////////////////////////////////////////////////

                  SizedBox(

                    height: 40,

                    child: TextField(

                      controller: searchController,

                      onChanged: (value) {

                        /// SEARCH API

                      },

                      decoration: InputDecoration(

                        hintText:
                        AppText.getText("Search promotions and offers issues"),

                        hintStyle: const TextStyle(
                          fontSize: 11,
                        ),

                        prefixIcon: const Padding(

                          padding: EdgeInsets.only(left: 8),

                          child: Icon(
                            Icons.search,
                            size: 28,
                            color: Colors.black,
                          ),

                        ),

                        prefixIconConstraints:
                        const BoxConstraints(
                          minWidth: 48,
                        ),

                        contentPadding:
                        const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 8,
                        ),

                        filled: true,

                        fillColor: Colors.white,

                        border: OutlineInputBorder(

                          borderRadius:
                          BorderRadius.circular(10),

                        ),

                        enabledBorder:
                        OutlineInputBorder(

                          borderRadius:
                          BorderRadius.circular(10),

                          borderSide: BorderSide(
                            color: Colors.black26,
                          ),

                        ),

                      ),

                    ),

                  ),

                ],

              ),

            ),

            //////////////////////////////////////////////////////
            /// ONLY THIS SECTION SCROLLS
            //////////////////////////////////////////////////////

            Expanded(

              child: Container(

                color: const Color(0xFFEAEAEA),

                child: ListView(

                  padding: const EdgeInsets.fromLTRB(
                    18,
                    0,
                    18,
                    0,
                  ),

                  children: [

                    const SizedBox(height: 8),

                    Text(

                      AppText.getText("Common Promotions & Offers Issues"),

                      style: const TextStyle(

                        fontSize: 13,

                        fontWeight: FontWeight.w700,

                      ),

                    ),

                    const SizedBox(height: 10),

                    //////////////////////////////////////////////////////
                    /// ISSUES LIST
                    //////////////////////////////////////////////////////

                    ...List.generate(

                      issues.length,

                          (index) {

                        return InkWell(

                          onTap: () {

                            //////////////////////////////////////////
                            /// BACKEND API
                            ///
                            /// Open selected help page
                            ///
                            /// Pass:
                            /// issues[index]["title"]
                            //////////////////////////////////////////

                          },

                          child: Container(

                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),

                            decoration: BoxDecoration(

                              border: Border(

                                bottom: BorderSide(
                                  color: Colors.grey.shade300,
                                ),

                              ),

                            ),

                            child: Row(

                              children: [

                                Expanded(

                                  child: Column(

                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                    children: [

                                      Text(

                                        AppText.getText(issues[index]["title"]!),

                                        style: const TextStyle(

                                          fontSize: 12,

                                          fontWeight:
                                          FontWeight.w700,

                                        ),

                                      ),

                                      const SizedBox(height: 5),

                                      Text(

                                        AppText.getText(issues[index]["subtitle"]!),

                                        style: const TextStyle(

                                          fontSize: 12,

                                          color: Colors.black54,

                                        ),

                                      ),

                                    ],

                                  ),

                                ),

                                IconButton(

                                  onPressed: () {

                                    ////////////////////////////////////
                                    /// BACKEND API
                                    ///
                                    /// Same action as tile click
                                    ////////////////////////////////////

                                  },

                                  icon: const Icon(

                                    Icons.chevron_right,

                                    color: Colors.black,

                                    size: 24,

                                  ),

                                ),

                              ],

                            ),

                          ),

                        );

                      },

                    ),

                    const SizedBox(height: 18),

                    //////////////////////////////////////////////////////
                    /// STILL NEED HELP
                    //////////////////////////////////////////////////////

                    Container(

                      height: 86,

                      decoration: BoxDecoration(

                        color: Colors.white,

                        border: Border.all(
                          color: Colors.black26,
                        ),

                        borderRadius:
                        BorderRadius.circular(5),

                      ),

                      child: Column(

                        children: [

                          Expanded(

                            child: Padding(

                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),

                              child: Row(

                                children: [

                                  Image.asset(

                                    "assets/help.png",

                                    width: 32,
                                    height: 32,

                                    fit: BoxFit.contain,

                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(

                                    child: Column(

                                      mainAxisAlignment:
                                      MainAxisAlignment.center,

                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,

                                      children: [

                                        Text(

                                          AppText.getText("Still need help?"),

                                          style: const TextStyle(

                                            fontSize: 12,

                                            fontWeight:
                                            FontWeight.w700,

                                          ),

                                        ),

                                      ],

                                    ),

                                  ),

                                  SizedBox(

                                    width: 112,

                                    height: 28,

                                    child: ElevatedButton(

                                      onPressed: () {

                                        ////////////////////////////////////
                                        /// BACKEND API
                                        ///
                                        /// Open Chat Support
                                        ////////////////////////////////////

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

                          const SizedBox(height: 0),

                          Divider(
                            height: 1,
                            color: Colors.grey.shade300,
                          ),

                          const SizedBox(height: 0),

                          InkWell(

                            onTap: () {

                              ////////////////////////////////////
                              /// BACKEND API
                              ///
                              /// Launch Email
                              ////////////////////////////////////

                            },

                            child: Padding(

                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),

                              child: Row(

                                children: [

                                  Image.asset(

                                    "assets/message.png",


                                    width: 32,
                                    height: 32,

                                  ),

                                  const SizedBox(width: 12),

                                  Column(

                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,

                                    children: [

                                      Text(

                                        AppText.getText("Email us"),

                                        style: const TextStyle(

                                          fontSize: 10,

                                          fontWeight:
                                          FontWeight.w500,

                                        ),

                                      ),

                                      const SizedBox(height: 2),

                                      Text(

                                        AppText.getText("Support@metersay.com"),

                                        style: TextStyle(

                                          fontSize: 8,

                                          color: Colors.black54,

                                        ),

                                      ),

                                    ],

                                  ),

                                  const Spacer(),

                                  const Icon(

                                    Icons.chevron_right,

                                    size: 20,

                                  ),

                                ],

                              ),

                            ),

                          ),

                        ],

                      ),

                    ),

                    const SizedBox(height: 20),

                  ],

                ),

              ),

            ),

            //////////////////////////////////////////////////////
            /// FIXED FOOTER
            //////////////////////////////////////////////////////

            Container(

              width: double.infinity,

              height: 99,

              color: const Color(0xFF3C3A3A),

            ),

          ],

        ),

      ),

    );

  }

}