const driverModel = require("../models/driverModel");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");


// ✅ Register Driver
const registerDriver = async (req, res) => {

  try {

    const { name, phone, password } = req.body;

    if (!name || !phone || !password) {
      return res.status(400).json({
        message: "All fields are required",
      });
    }

    const existing =
      await driverModel.findDriverByPhone(phone);

    if (existing) {
      return res.status(400).json({
        message: "Phone number already exists",
      });
    }

    const hashedPassword =
      await bcrypt.hash(password, 10);

    const driver =
      await driverModel.createDriver(
        name,
        phone,
        hashedPassword
      );

    res.json({
      success: true,
      message: "Driver registered successfully",
      data: driver,
    });

  } catch (error) {

    res.status(500).json({
      error: error.message,
    });

  }

};


// ✅ Login Driver
const loginDriver = async (req, res) => {

  try {

    const { phone, password } = req.body;

    const driver =
      await driverModel.findDriverByPhone(phone);

    if (!driver) {
      return res.status(400).json({
        message: "Driver not found",
      });
    }

    const isMatch =
      await bcrypt.compare(password, driver.password);

    if (!isMatch) {
      return res.status(400).json({
        message: "Invalid password",
      });
    }

    const token = jwt.sign(
      { id: driver.id },
      process.env.JWT_SECRET,
      { expiresIn: "1d" }
    );

    res.json({
      success: true,
      message: "Login successful",
      token,
      data: {
        id: driver.id,
        name: driver.name,
        phone: driver.phone,
      },
    });

  } catch (error) {

    res.status(500).json({
      error: error.message,
    });

  }

};


// ✅ Update Driver Details
const updateDriverDetails = async (req, res) => {
  try {

    const driver_id = req.user.id;

    const {
      date_of_birth,
      batch_number,
      vehicle_type,
      vehicle_number,
      gender,
      criminal_record,
      is_terms_accepted
    } = req.body;

    console.log(req.body);

    await driverModel.updateDriverDetails(
      driver_id,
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
      message: "Details updated successfully"
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }
};


const resetPassword = async (req, res) => {

  try {

    const { phone, new_password } = req.body;

    // ✅ Check fields
    if (!phone || !new_password) {
      return res.status(400).json({
        error: "Phone and password required"
      });
    }

    // ✅ Find driver
    const driver =
      await driverModel.findDriverByPhone(phone);

    if (!driver) {
      return res.status(404).json({
        error: "Driver not found"
      });
    }

    // ✅ Hash password
    const hashedPassword =
      await bcrypt.hash(new_password, 10);

    // ✅ Update password
    await driverModel.resetPassword(
      phone,
      hashedPassword
    );

    res.json({
      success: true,
      message: "Password reset successful"
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};

// ✅ Update Driver Online / Offline Status
const updateDriverStatus = async (req, res) => {
  try {
    const { is_online } = req.body;

    // Get logged-in driver ID from JWT
    const driver_id = req.user.id;

    // Validate is_online
    if (typeof is_online !== "boolean") {
      return res.status(400).json({
        success: false,
        message: "is_online must be true or false",
      });
    }

    // Update driver status using model
    const driver = await driverModel.updateDriverStatus(
      driver_id,
      is_online
    );

    if (!driver) {
      return res.status(404).json({
        success: false,
        message: "Driver not found",
      });
    }

    return res.status(200).json({
      success: true,
      message: is_online
        ? "Driver is now online"
        : "Driver is now offline",
      data: driver,
    });

  } catch (error) {
    console.error("Update Driver Status Error:", error);

    return res.status(500).json({
      success: false,
      message: "Internal Server Error",
      error: error.message,
    });
  }
};


module.exports = {
  registerDriver,
  loginDriver,
  updateDriverDetails,
  resetPassword,
  updateDriverStatus,
};