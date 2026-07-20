const customerModel = require("../../models/Customer/customerModel");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");

// 📌 Register (Create Account)
exports.registerCustomer = async (req, res) => {
  try {
    const { name, phone, email, password } = req.body;

    // ✅ email optional
    if (!name || !phone || !password) {
      return res.status(400).json({
        message: "Name, phone and password are required",
      });
    }

    const existing = await customerModel.findCustomerByPhone(phone);

    if (existing) {
      return res.status(400).json({
        message: "Phone already exists",
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const customer = await customerModel.createCustomer(
      name,
      phone,
      email,
      hashedPassword
    );

    res.json({
      success: true,
      message: "Customer registered successfully",
      data: customer,
    });

  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};


// 📌 Login
exports.loginCustomer = async (req, res) => {
  try {
    const { phone, password } = req.body;

    const customer = await customerModel.findCustomerByPhone(phone);

    if (!customer) {
      return res.status(400).json({ message: "Customer not found" });
    }

    const isMatch = await bcrypt.compare(password, customer.password);

    if (!isMatch) {
      return res.status(400).json({ message: "Invalid password" });
    }

    const token = jwt.sign(
      { id: customer.id },
      process.env.JWT_SECRET,
      { expiresIn: "1d" }
    );

    res.json({
      success: true,
      message: "Login successful",
      token,
      data: customer,
    });

  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

/// update Profile
exports.updateProfile = async (req, res) => {
  try {
    const { name, phone, email } = req.body;

    const userId = req.user.id; // from JWT

    const updatedUser = await customerModel.updateCustomer(
      userId,
      name,
      phone,
      email
    );

    res.json({
      success: true,
      message: "Profile updated successfully",
      data: updatedUser,
    });

  } catch (error) {
    res.status(500).json({ error: error.message });
  }
};

// 📌 Logout (simple)
exports.logoutCustomer = (req, res) => {
  res.json({
    success: true,
    message: "Logout successful",
  });
};

exports.updateProfile = async (req, res) => {
  res.send("Update working");
};