const documentModel = require("../models/documentModel");

exports.uploadDocuments = async (req, res) => {

  try {

    const driver_id = req.user.id;

    const document = await documentModel.saveDocuments({

      driver_id,

      license_front:
        req.files?.license_front?.[0]?.filename || null,

      license_back:
        req.files?.license_back?.[0]?.filename || null,

      rc_front:
        req.files?.rc_front?.[0]?.filename || null,

      vehicle_photo:
        req.files?.vehicle_photo?.[0]?.filename || null,

      aadhaar_front:
        req.files?.aadhaar_front?.[0]?.filename || null,

      aadhaar_back:
        req.files?.aadhaar_back?.[0]?.filename || null,

      selfie_photo:
        req.files?.selfie_photo?.[0]?.filename || null

    });

    res.json({
      success: true,
      message: "Documents uploaded successfully",
      data: document
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};

exports.getDocuments = async (req, res) => {

  try {

    const driver_id = req.user.id;

    const document =
      await documentModel.getDocuments(driver_id);

    res.json({
      success: true,
      data: document
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};