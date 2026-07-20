const express = require("express");
const router = express.Router();

const auth = require("../middleware/auth");

const tripController =
require("../controllers/driverTripController");

// Driver trips
router.get(
  "/my-trips",
  auth,
  tripController.getDriverTrips
);

module.exports = router;