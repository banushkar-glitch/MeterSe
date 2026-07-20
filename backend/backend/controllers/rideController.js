const pool = require("../config/db");

// Create Ride
exports.createRide = async (req, res) => {
  try {

    const customerId = req.user.id;

    const {
      pickup_address,
      drop_address,
      pickup_lat,
      pickup_lng,
      drop_lat,
      drop_lng,
      distance_km,
      fare,
      ride_type
    } = req.body;

    const result = await pool.query(
      `INSERT INTO rides (
        customer_id,
        pickup_address,
        drop_address,
        pickup_lat,
        pickup_lng,
        drop_lat,
        drop_lng,
        distance_km,
        fare,
        ride_type,
        otp
      )
      VALUES (
        $1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11
      )
      RETURNING *`,
      [
        customerId,
        pickup_address,
        drop_address,
        pickup_lat,
        pickup_lng,
        drop_lat,
        drop_lng,
        distance_km,
        fare,
        ride_type,
        Math.floor(1000 + Math.random() * 9000)
      ]
    );

    res.json({
      success: true,
      message: "Ride created successfully",
      data: result.rows[0],
    });

  } catch (error) {
    res.status(500).json({
      error: error.message,
    });
  }
};

exports.acceptRide = async (req, res) => {
  try {

    const driverId = req.user.id;

    const { ride_id } = req.body;

    await pool.query(
      `UPDATE rides
       SET driver_id = $1,
           status = 'accepted'
       WHERE id = $2`,
      [driverId, ride_id]
    );

    res.json({
      success: true,
      message: "Ride accepted",
    });

  } catch (error) {
    res.status(500).json({
      error: error.message,
    });
  }
};




exports.rejectRide = async (req, res) => {
  try {

    const { ride_id } = req.body;

    await pool.query(
      `UPDATE rides
       SET status = 'rejected'
       WHERE id = $1`,
      [ride_id]
    );

    res.json({
      success: true,
      message: "Ride rejected",
    });

  } catch (error) {
    res.status(500).json({
      error: error.message,
    });
  }
};



exports.getNewRideRequest = async (req, res) => {
  try {

    const result = await pool.query(
      `SELECT
        r.*,
        c.name AS customer_name
       FROM rides r
       JOIN customers c
       ON r.customer_id = c.id
       WHERE r.status = 'searching'
       ORDER BY r.created_at DESC
       LIMIT 1`
    );

    res.json({
      success: true,
      data: result.rows[0],
    });

  } catch (error) {
    res.status(500).json({
      error: error.message,
    });
  }
};