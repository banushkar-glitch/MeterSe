const pool = require("../config/db");


// ✅ Create Notification
const createNotification = async (
  driver_id,
  title,
  message,
  type
) => {

  const result = await pool.query(

    `INSERT INTO notifications
    (driver_id, title, message, type)

    VALUES ($1,$2,$3,$4)

    RETURNING *`,

    [driver_id, title, message, type]
  );

  return result.rows[0];
};


// ✅ Get Notifications
const getNotifications = async (driver_id) => {

  const result = await pool.query(

    `SELECT *
     FROM notifications
     WHERE driver_id = $1
     ORDER BY created_at DESC`,

    [driver_id]
  );

  return result.rows;
};


// ✅ Mark All Read
const markAllRead = async (driver_id) => {

  await pool.query(

    `UPDATE notifications
     SET is_read = true
     WHERE driver_id = $1`,

    [driver_id]
  );
};


module.exports = {
  createNotification,
  getNotifications,
  markAllRead
};