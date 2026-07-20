const pool = require("../config/db");

const saveDocuments = async (data) => {

  const {

    driver_id,

    license_front,
    license_back,
    rc_front,
    vehicle_photo,
    aadhaar_front,
    aadhaar_back,
    selfie_photo

  } = data;

  const result = await pool.query(

    `INSERT INTO driver_documents
    (
      driver_id,
      license_front,
      license_back,
      rc_front,
      vehicle_photo,
      aadhaar_front,
      aadhaar_back,
      selfie_photo
    )

    VALUES
    ($1,$2,$3,$4,$5,$6,$7,$8)

    RETURNING *`,

    [
      driver_id,
      license_front,
      license_back,
      rc_front,
      vehicle_photo,
      aadhaar_front,
      aadhaar_back,
      selfie_photo
    ]

  );

  return result.rows[0];

};

const getDocuments = async (driver_id) => {

  const result = await pool.query(

    `SELECT *
     FROM driver_documents
     WHERE driver_id = $1
     ORDER BY id DESC`,

    [driver_id]

  );

  return result.rows[0];

};

module.exports = {
  saveDocuments,
  getDocuments
};