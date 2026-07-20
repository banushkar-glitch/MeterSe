const pool = require("../config/db");


// ✅ Send Message
const sendMessage = async (
  driver_id,
  sender,
  message
) => {

  const result = await pool.query(

    `INSERT INTO support_chats
    (driver_id, sender, message)

    VALUES ($1,$2,$3)

    RETURNING *`,

    [
      driver_id,
      sender,
      message
    ]
  );

  return result.rows[0];
};


// ✅ Get Messages
const getMessages = async (
  driver_id
) => {

  const result = await pool.query(

    `SELECT *
     FROM support_chats
     WHERE driver_id = $1
     ORDER BY created_at ASC`,

    [driver_id]
  );

  return result.rows;
};


module.exports = {
  sendMessage,
  getMessages
};