const rideModel = require("../../models/Customer/riderModel");

exports.getCustomerTrips = async (req, res) => {
  try {

    // ✅ from JWT token
    const customerId = req.user.id;

    const trips =
      await rideModel.getCustomerTrips(customerId);

    res.json({
      success: true,
      data: trips,
    });

  } catch (error) {
    res.status(500).json({
      error: error.message,
    });
  }
};