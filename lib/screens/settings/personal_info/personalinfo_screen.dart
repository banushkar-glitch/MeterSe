import 'package:flutter/material.dart';
import '../settings_screen.dart';
import '../../../api_serive.dart';
import '../../../utils/app_text.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() =>
      _PersonalInfoScreenState();
}

class _PersonalInfoScreenState
    extends State<PersonalInfoScreen> {

  final _formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final dobController = TextEditingController();
  final licenseController = TextEditingController();
  final vehicleController = TextEditingController();
  final addressController = TextEditingController();

  bool isSaving = false;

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
          fullNameController.text = data["name"]?.toString() ?? "";
          phoneController.text = data["phone"]?.toString() ?? "";
          dobController.text = data["date_of_birth"]?.toString() ?? "";
          licenseController.text = data["dl_number"]?.toString() ?? data["batch_number"]?.toString() ?? "";
          vehicleController.text = data["vehicle_number"]?.toString() ?? "";
          addressController.text = data["address"]?.toString() ?? "";
        });
      }
    } catch (e) {
      debugPrint("Error loading profile details: $e");
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    dobController.dispose();
    licenseController.dispose();
    vehicleController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      dobController.text =
      "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  @override
  Widget build(BuildContext context) {

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },

      child:Scaffold(
        resizeToAvoidBottomInset: false,

        body: SafeArea(
          child: Column(
            children: [

              /// HEADER
              Container(
                height: 99,
                width: double.infinity,
                color: const Color(0xFFFFD329),

                child: Row(
                  children: [

                    const SizedBox(width: 10),

                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(
                        Icons.arrow_back,
                        size: 35,
                        color: Colors.black,
                      ),
                    ),

                    Expanded(
                      child: Text(
                        AppText.getText("Personal Information"),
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
                        size: 35,
                        color: Colors.black,
                      ),
                    ),

                    const SizedBox(width: 10),
                  ],
                ),
              ),

              /// BODY
              Expanded(
                child: Container(
                  color: const Color(0xFFEAEAEA),

                  child: SingleChildScrollView(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 20),

                    child: Form(
                      key: _formKey,

                      child: Column(
                        children: [

                          const SizedBox(height: 15),

                          /// PROFILE IMAGE
                          InkWell(
                            onTap: () {

                              /// PICK IMAGE API

                            },
                            child: const CircleAvatar(
                              radius: 45,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.person,
                                size: 50,
                                color: Colors.black,
                              ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            AppText.getText("Tap to change profile photo"),
                            style: const TextStyle(
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 15),

                          buildField(
                            label: AppText.getText("Full Name"),
                            icon: Icons.badge,
                            controller: fullNameController,
                          ),

                          buildField(
                            label: AppText.getText("Phone Number"),
                            icon: Icons.phone,
                            controller: phoneController,
                            keyboard:
                            TextInputType.phone,
                          ),

                          buildDateField(),

                          buildField(
                            label:
                            AppText.getText("Driving License Number"),
                            icon: Icons.credit_card,
                            controller:
                            licenseController,
                          ),

                          buildField(
                            label: AppText.getText("Vehicle Number"),
                            icon:
                            Icons.directions_car,
                            controller:
                            vehicleController,
                          ),

                          buildAddressField(),

                          const SizedBox(height: 10),

                          /// SAVE BUTTON
                          InkWell(
                            onTap: isSaving ? null : () async {
                              if (_formKey.currentState!.validate()) {
                                setState(() => isSaving = true);
                                final body = {
                                  "name": fullNameController.text.trim(),
                                  "phone": phoneController.text.trim(),
                                  "date_of_birth": dobController.text.trim(),
                                  "batch_number": licenseController.text.trim(),
                                  "license_number": licenseController.text.trim(),
                                  "vehicle_number": vehicleController.text.trim(),
                                  "address": addressController.text.trim(),
                                };
                                final res = await ApiService.updateDriverProfile(body);
                                setState(() => isSaving = false);
                                if (!mounted) return;
                                if (res["success"] == true) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(AppText.getText("Profile updated successfully")),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  Navigator.pop(context, true);
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(res["message"] ?? AppText.getText("Failed to update profile")),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },

                            child: Container(
                              width: 209,
                              height: 45,

                              decoration: BoxDecoration(
                                color:
                                const Color(
                                    0xFFD9D9D9),
                                borderRadius:
                                BorderRadius.circular(
                                    25),
                              ),

                              child: Center(
                                child: isSaving
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.black,
                                        ),
                                      )
                                    : Text(
                                        AppText.getText("Save"),
                                        style: const TextStyle(
                                          fontSize: 14,
                                        ),
                                      ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              /// FOOTER
              Container(
                width: double.infinity,
                height: 99,
                color: const Color(0xFF3C3A3A),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboard =
        TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          Padding(
            padding:
            const EdgeInsets.only(top: 32),
            child: Icon(icon, size: 32),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                SizedBox(
                  height: 65,

                  child: TextFormField(
                    controller: controller,
                    keyboardType: keyboard,

                    validator: (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return AppText.getText("Required");
                      }
                      return null;
                    },

                    decoration:
                    InputDecoration(
                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                            10),
                      ),
                      contentPadding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 10,
                      ),
                      errorStyle: const TextStyle(
                        height: 0.8,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [

          const Padding(
            padding:
            EdgeInsets.only(top: 32),
            child: Icon(
              Icons.calendar_month,
              size: 32,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  AppText.getText("Date Of Birth"),
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 5),

                SizedBox(
                  height: 65,

                  child: TextFormField(
                    controller: dobController,
                    readOnly: true,

                    onTap: pickDate,

                    validator: (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return AppText.getText("Required");
                      }
                      return null;
                    },

                    decoration:
                    InputDecoration(
                      border:
                      OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(
                            10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAddressField() {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        const Padding(
          padding: EdgeInsets.only(top: 35),
          child: Icon(
            Icons.location_on,
            size: 32,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [

              Text(
                AppText.getText("Address"),
                style: const TextStyle(
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 5),

              SizedBox(
                height: 76,

                child: TextFormField(
                  controller:
                  addressController,
                  maxLines: 3,

                  validator: (value) {
                    if (value == null ||
                        value.isEmpty) {
                      return "Required";
                    }
                    return null;
                  },

                  decoration:
                  InputDecoration(
                    border:
                    OutlineInputBorder(
                      borderRadius:
                      BorderRadius.circular(
                          10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}