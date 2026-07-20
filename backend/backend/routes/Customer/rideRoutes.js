const express = require("express");
const router = express.Router();

const { getCustomerTrips } = require("../../controllers/customer/rideController");
const auth = require("../../middleware/auth");

router.get("/customer-trips", auth, getCustomerTrips);

module.exports = router;