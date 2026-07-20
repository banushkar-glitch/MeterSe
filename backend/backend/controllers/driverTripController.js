const pool = require("../config/db");

// Driver Trips
exports.getDriverTrips = async (req, res) => {
  try {

    const driverId = req.user.id;

    const filter = req.query.filter || "today";

    let condition = "";

    // Today
    if (filter === "today") {
      condition =
      `DATE(completed_at) = CURRENT_DATE`;
    }

    // Weekly
    else if (filter === "weekly") {
      condition =
      `completed_at >= NOW() - INTERVAL '7 days'`;
    }

    // Monthly
    else if (filter === "monthly") {
      condition =
      `completed_at >= NOW() - INTERVAL '30 days'`;
    }

    // Trips list
    const tripsResult = await pool.query(
      `SELECT
          id,
          pickup_address,
          drop_address,
          fare,
          status,
          completed_at
       FROM rides
       WHERE driver_id = $1
       AND status = 'completed'
       AND ${condition}
       ORDER BY completed_at DESC`,
      [driverId]
    );

    // Total summary
    const summaryResult = await pool.query(
      `SELECT
          COUNT(*) AS total_trips,
          COALESCE(SUM(fare),0) AS total_earnings
       FROM rides
       WHERE driver_id = $1
       AND status = 'completed'
       AND ${condition}`,
      [driverId]
    );

    res.json({
      success: true,
      trips: tripsResult.rows,
      summary: summaryResult.rows[0],
    });

  } catch (error) {
    res.status(500).json({
      error: error.message,
    });
  }
};