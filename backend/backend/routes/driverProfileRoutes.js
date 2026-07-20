const express = require("express");

const router = express.Router();

const auth = require("../middleware/auth");

const profileController =
require("../controllers/driverProfileController");

router.get(
  "/profile",
  auth,
  profileController.getProfile
);

router.post(
  "/update-profile",
  auth,
  profileController.updateProfile
);

router.post(
  "/logout",
  auth,
  profileController.logout
);

module.exports = router;