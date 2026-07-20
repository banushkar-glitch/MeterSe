const pool = require("../config/db");

// Dashboard API
exports.getDashboard = async (req, res) => {
  try {

    const driverId = req.user.id;

    const result = await pool.query(
      `SELECT
        id,
        name,
        phone,
        vehicle_number,
        is_online,
        today_earnings,
        total_rides
       FROM drivers
       WHERE id = $1`,
      [driverId]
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

// Toggle Status API
exports.toggleStatus = async (req, res) => {
  try {

    const driverId = req.user.id;

    const { is_online } = req.body;

    const result = await pool.query(
      `UPDATE drivers
       SET is_online = $1
       WHERE id = $2
       RETURNING *`,
      [is_online, driverId]
    );

    res.json({
      success: true,
      message: "Driver status updated",
      data: result.rows[0],
    });

  } catch (error) {
    res.status(500).json({
      error: error.message,
    });
  }
};