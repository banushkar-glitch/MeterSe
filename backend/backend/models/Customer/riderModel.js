const pool = require("../../config/db");

const getCustomerTrips = async (customerId) => {

  const result = await pool.query(
    `SELECT 
        id,
        pickup_address,
        drop_address,
        created_at,
        end_time,
        status
     FROM rides
     WHERE customer_id = $1
     ORDER BY created_at DESC`,
    [customerId]
  );

  return result.rows;
};

module.exports = {
  getCustomerTrips,
};