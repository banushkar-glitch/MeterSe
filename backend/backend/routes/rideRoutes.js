const express = require("express");
const router = express.Router();

const auth = require("../middleware/auth");

const rideController =
require("../controllers/rideController");

router.post(
  "/create",
  auth,
  rideController.createRide
);

router.post(
  "/accept",
  auth,
  rideController.acceptRide
);

router.post(
  "/reject",
  auth,
  rideController.rejectRide
);

router.get(
  "/new-request",
  auth,
  rideController.getNewRideRequest
);



module.exports = router;