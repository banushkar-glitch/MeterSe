const pool = require("../config/db");

const getDashboard = async (driverId) => {

  const result = await pool.query(
    `SELECT
        id,
        name,
        vehicle_number,
        profile_image,
        is_online,
        today_earnings,
        total_rides
     FROM drivers
     WHERE id = $1`,
    [driverId]
  );

  return result.rows[0];
};

module.exports = {
  getDashboard,
};