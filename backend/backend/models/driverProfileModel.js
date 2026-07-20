const driverModel =
require("../models/driverProfileModel");


// ✅ Get Profile
const getProfile = async (req, res) => {

  try {

    const driverId = req.user.id;

    const driver =
      await driverModel.getDriverById(driverId);

    res.json({
      success: true,
      data: driver,
    });

  } catch (error) {

    res.status(500).json({
      error: error.message,
    });

  }
};


// ✅ Update Profile
const updateDriverProfile = async (
  id,
  date_of_birth,
  batch_number,
  vehicle_type,
  vehicle_number,
  gender,
  criminal_record,
  is_terms_accepted
) => {

  const result = await pool.query(

    `UPDATE drivers
     SET
       date_of_birth = $1,
       batch_number = $2,
       vehicle_type = $3,
       vehicle_number = $4,
       gender = $5,
       criminal_record = $6,
       is_terms_accepted = $7
     WHERE id = $8
     RETURNING *`,

    [
      date_of_birth,
      batch_number,
      vehicle_type,
      vehicle_number,
      gender,
      criminal_record,
      is_terms_accepted,
      id
    ]
  );

  return result.rows[0];

};


// ✅ Logout
const logout = async (req, res) => {

  res.json({
    success: true,
    message: "Logout successful",
  });

};


module.exports = {
  getProfile,
  updateProfile,
  logout,
  updateDriverProfile
};