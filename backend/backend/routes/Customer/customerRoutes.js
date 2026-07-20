const express = require("express");
const router = express.Router();

const {
  registerCustomer,
  loginCustomer,
  logoutCustomer,
  updateProfile,
} = require("../../../backend/controllers/customer/customerController"); // ✅ FIXED
const auth = require("../../middleware/auth");
router.post("/register", registerCustomer);
router.post("/login", loginCustomer);
router.post("/logout", logoutCustomer);
router.post("/update-profile", auth, updateProfile);

module.exports = router;