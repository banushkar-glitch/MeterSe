import 'package:flutter/material.dart';
import 'forgotpassword_screen.dart';
import '../utils/app_text.dart';
class ResetForgotPassScreen extends StatefulWidget {
  const ResetForgotPassScreen({super.key});

  @override
  State<ResetForgotPassScreen> createState() =>
      _ResetForgotPassScreenState();
}

class _ResetForgotPassScreenState
    extends State<ResetForgotPassScreen> {

  final _formKey = GlobalKey<FormState>();

  final newPass = TextEditingController();
  final confirmPass = TextEditingController();

  bool showNew = false;
  bool showConfirm = false;

  @override
  Widget build(BuildContext context) {

    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFE4C766),

      body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior:
            ScrollViewKeyboardDismissBehavior.onDrag,

            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
        child: Column(
          children: [

            /// 🔹 HEADER
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
              ),

              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

                children:  [

                  IconButton(
                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ForgotPasswordScreen(),
                        ),
                      );

                    },

                    icon: Icon(
                      Icons.arrow_back,
                      size: size.width * 0.09,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    AppText.getText("Reset Password"),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  Icon(Icons.notifications_none),
                ],
              ),
            ),

            const SizedBox(height: 10),

            /// 🔹 CARD

               Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.05,
                ),

                child: Container(
                  padding: EdgeInsets.all(
                    size.width * 0.05,
                  ),

                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEFEF),

                    borderRadius:
                    BorderRadius.circular(18),
                  ),

                  child: Column(
                    children: [

                      /// 🔹 TOP ICON + TEXT
                      Column(
                        children: [

                          const Icon(
                            Icons.lock_reset,
                            size: 60,
                          ),

                          const SizedBox(height: 10),

                          Text(
                            AppText.getText("Reset Your Password"),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                              FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            AppText.getText("Enter your new password below"),
                            textAlign: TextAlign.center,

                            style: const TextStyle(
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      /// 🔹 FORM

                        Form(
                          key: _formKey,

                          child: SingleChildScrollView(
                            child: Column(
                              children: [

                                /// 🔹 NEW PASSWORD
                                PasswordField(
                                  label: "New Password",
                                  controller: newPass,
                                  isVisible: showNew,

                                  toggle: () {
                                    setState(() {
                                      showNew = !showNew;
                                    });
                                  },
                                ),

                                /// 🔹 CONFIRM PASSWORD
                                PasswordField(
                                  label: "Confirm Password",
                                  controller: confirmPass,
                                  isVisible: showConfirm,

                                  toggle: () {
                                    setState(() {
                                      showConfirm =
                                      !showConfirm;
                                    });
                                  },
                                ),

                                const SizedBox(height: 15),

                                /// 🔹 PASSWORD RULES BOX
                                Container(
                                  padding:
                                  const EdgeInsets.all(12),

                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFFEAE6C8,
                                    ),

                                    borderRadius:
                                    BorderRadius
                                        .circular(12),
                                  ),

                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                    children: [

                                      Text(
                                        AppText.getText("Password must contain:"),
                                        style: const TextStyle(
                                          fontWeight:
                                          FontWeight
                                              .w600,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      RuleItem(
                                        text:
                                        AppText.getText("At least 8 characters"),
                                      ),

                                      RuleItem(
                                        text:
                                        AppText.getText("One uppercase letter"),
                                      ),

                                      RuleItem(
                                        text:
                                        AppText.getText("One lowercase letter"),
                                      ),

                                      RuleItem(
                                        text:
                                        AppText.getText("One number or special character"),
                                      ),
                                    ],
                                  ),
                                ),

                                SizedBox(
                                  height:
                                  size.height * 0.02,
                                ),
                              ],
                            ),
                          ),
                        ),


                      /// 🔹 BUTTON
                      SizedBox(
                        width: double.infinity,

                        child: ElevatedButton(
                          onPressed: () {

                            if (_formKey.currentState!
                                .validate()) {

                              if (newPass.text !=
                                  confirmPass.text) {

                                ScaffoldMessenger.of(
                                    context)
                                    .showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppText.getText("Passwords do not match"),
                                    ),
                                  ),
                                );

                                return;
                              }

                              // API CALL HERE
                            }
                          },

                          style:
                          ElevatedButton.styleFrom(
                            backgroundColor:
                            const Color(
                              0xFF4A423F,
                            ),

                            padding:
                            EdgeInsets.symmetric(
                              vertical:
                              size.height * 0.018,
                            ),

                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(
                                  14),
                            ),
                          ),

                          child: Text(
                            AppText.getText("Update Password"),

                            style: const TextStyle(
                              fontSize: 16,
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
      ),
    );
  }
}

/// 🔹 PASSWORD FIELD
class PasswordField extends StatelessWidget {

  final String label;
  final TextEditingController controller;
  final bool isVisible;
  final VoidCallback toggle;

  const PasswordField({
    super.key,
    required this.label,
    required this.controller,
    required this.isVisible,
    required this.toggle,
  });

  @override
  Widget build(BuildContext context) {

    final size = MediaQuery.of(context).size;

    return Padding(
      padding: EdgeInsets.only(
        bottom: size.height * 0.018,
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Text(
            AppText.getText(label),

            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 6),

          TextFormField(
            controller: controller,

            obscureText: !isVisible,

            decoration: InputDecoration(
              prefixIcon:
              const Icon(Icons.lock),

              suffixIcon: IconButton(
                icon: Icon(
                  isVisible
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),

                onPressed: toggle,
              ),

              hintText: AppText.getText("Enter password"),

              border: OutlineInputBorder(
                borderRadius:
                BorderRadius.circular(12),
              ),

              contentPadding:
              EdgeInsets.symmetric(
                horizontal:
                size.width * 0.03,
              ),
            ),

            validator: (val) {

              if (val == null ||
                  val.isEmpty) {
                return AppText.getText("Required");
              }

              if (val.length < 8) {
                return AppText.getText("Min 8 characters");
              }

              return null;
            },
          ),
        ],
      ),
    );
  }
}

/// 🔹 RULE ITEM
class RuleItem extends StatelessWidget {

  final String text;

  const RuleItem({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 2,
      ),

      child: Row(
        children: [

          const Icon(
            Icons.check_circle,
            size: 18,
          ),

          const SizedBox(width: 6),

          Expanded(
            child: Text(text),
          ),
        ],
      ),
    );
  }
}