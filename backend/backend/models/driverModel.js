const pool = require("../config/db");


// ✅ Create Driver
const createDriver = async (
  name,
  phone,
  password
) => {

  const result = await pool.query(
    `INSERT INTO drivers (name, phone, password)
     VALUES ($1, $2, $3)
     RETURNING id, name, phone`,
    [name, phone, password]
  );

  return result.rows[0];
};


// ✅ Find Driver By Phone
const findDriverByPhone = async (phone) => {

  const result = await pool.query(
    `SELECT * FROM drivers WHERE phone = $1`,
    [phone]
  );

  return result.rows[0];
};


// ✅ Update Driver Details
const updateDriverDetails = async (
  driver_id,
  date_of_birth,
  batch_number,
  vehicle_type,
  vehicle_number,
  gender,
  criminal_record,
  is_terms_accepted
) => {

  await pool.query(
    `UPDATE drivers
     SET
      date_of_birth=$1,
      batch_number=$2,
      vehicle_type=$3,
      vehicle_number=$4,
      gender=$5,
      criminal_record=$6,
      is_terms_accepted=$7
     WHERE id=$8`,
    [
      date_of_birth,
      batch_number,
      vehicle_type,
      vehicle_number,
      gender,
      criminal_record,
      is_terms_accepted,
      driver_id
    ]
  );
};

// ✅ Get Driver By ID
const getDriverById = async (id) => {

  const result = await pool.query(
    `SELECT
      id,
      name,
      phone,
      birth_date,
      batch_no,
        password,
      gender,
      is_terms_accepted
     FROM drivers
     WHERE id = $1`,
    [id]
  );

  return result.rows[0];
};


const updateDriverProfile = async (
  id,
  name,
  phone,
  birth_date,
  batch_no,
  gender
) => {

  const result = await pool.query(
    `UPDATE drivers
     SET
      name = $1,
      phone = $2,
      birth_date = $3,
      batch_no = $4,
      gender = $5
     WHERE id = $6
     RETURNING *`,
    [
      name,
      phone,
      birth_date,
      batch_no,
      gender,
      id
    ]
  );

  return result.rows[0];
};
const changePassword = async (
  driverId,
  hashedPassword
) => {

  const result = await pool.query(
    `UPDATE drivers
     SET password = $1
     WHERE id = $2
     RETURNING id`,
    [hashedPassword, driverId]
  );

  return result.rows[0];
};

const resetPassword = async (
  phone,
  password
) => {

  await pool.query(
    `UPDATE drivers
     SET password = $1
     WHERE phone = $2`,
    [password, phone]
  );

};

const updateDriverStatus = async (driver_id, is_online) => {

  const result = await pool.query(
    `UPDATE drivers
     SET is_online = $1
     WHERE id = $2
     RETURNING id, is_online`,
    [is_online, driver_id]
  );

  return result.rows[0];
};

module.exports = {
  createDriver,
  findDriverByPhone,
  updateDriverDetails,
  getDriverById,
  updateDriverProfile,
  changePassword,
  resetPassword,
  updateDriverStatus,
};