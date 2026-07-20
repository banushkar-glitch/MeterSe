const express = require("express");
const router = express.Router();

const auth = require("../middleware/auth");

const dashboardController =
require("../controllers/driverDashboardController");

// Dashboard API
router.get(
  "/dashboard",
  auth,
  dashboardController.getDashboard
);

// Toggle status API
router.post(
  "/toggle-status",
  auth,
  dashboardController.toggleStatus
);

module.exports = router;