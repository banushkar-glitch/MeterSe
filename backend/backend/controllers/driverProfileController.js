// controllers/driverProfileController.js

// const driverModel = require("../models/driverProfileModel");
const driverModel = require("../models/driverModel");


// ✅ Get Profile
exports.getProfile = async (req, res) => {

  try {

    const driverId = req.user.id;

    const driver =
      await driverModel.getDriverById(driverId);

    res.json({
      success: true,
      data: driver,
    });

  } catch (error) {

    res.status(500).json({
      error: error.message,
    });

  }
};


// ✅ Update Personal Details
exports.updateProfile = async (req, res) => {
  try {

    const driverId = req.user.id;

    const {
      date_of_birth,
      batch_number,
      vehicle_type,
      vehicle_number,
      gender,
      criminal_record,
      is_terms_accepted
    } = req.body;

    const updated =
      await driverModel.updateDriverProfile(
        driverId,
        date_of_birth,
        batch_number,
        vehicle_type,
        vehicle_number,
        gender,
        criminal_record,
        is_terms_accepted
      );

    res.json({
      success: true,
      message: "Personal details updated successfully",
      data: updated
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }
};


// ✅ Logout
exports.logout = async (req, res) => {

  try {

    res.json({
      success: true,
      message: "Logout successful",
    });

  } catch (error) {

    res.status(500).json({
      error: error.message,
    });

  }
};

const bcrypt = require("bcryptjs");


// ✅ Change Password
exports.changePassword = async (req, res) => {

  try {

    const driverId = req.user.id;

    const {
      current_password,
      new_password,
      confirm_password
    } = req.body;

    // ✅ Check fields
    if (
      !current_password ||
      !new_password ||
      !confirm_password
    ) {
      return res.status(400).json({
        error: "All fields are required"
      });
    }

    // ✅ Password match
    if (new_password !== confirm_password) {
      return res.status(400).json({
        error: "Passwords do not match"
      });
    }

    // ✅ Get driver
    const driver =
      await driverModel.getDriverById(driverId);

    // ✅ Check current password
    const isMatch = await bcrypt.compare(
      current_password,
      driver.password
    );

    if (!isMatch) {
      return res.status(400).json({
        error: "Current password incorrect"
      });
    }

    // ✅ Hash new password
    const hashedPassword =
      await bcrypt.hash(new_password, 10);

    // ✅ Update password
    await driverModel.changePassword(
      driverId,
      hashedPassword
    );

    res.json({
      success: true,
      message: "Password updated successfully"
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};