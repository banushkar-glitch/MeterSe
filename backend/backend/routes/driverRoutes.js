const express = require("express");

const router = express.Router();

const auth = require("../middleware/auth");

const profileController =
require("../controllers/driverProfileController");

const {
  registerDriver,
  loginDriver,
  updateDriverDetails,
    resetPassword,
    updateDriverStatus
} = require("../controllers/driverController");


// ✅ Register
router.post(
  "/register",
  registerDriver
);


// ✅ Login
router.post(
  "/login",
  loginDriver
);


// ✅ Update Details
router.post(
  "/update-details",
  auth,
  updateDriverDetails
);

router.post(
  "/change-password",
  auth,
  profileController.changePassword
);

router.post(
  "/reset-password",
  resetPassword
);

router.post(
  "/update-status",
  auth,
  updateDriverStatus
);


module.exports = router;