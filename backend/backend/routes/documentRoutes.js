const express = require("express");
const router = express.Router();

const auth = require("../middleware/auth");
const upload = require("../middleware/upload");

const documentController =
require("../controllers/documentController");

router.post(
  "/upload",
  auth,
  upload.fields([
    { name: "license_front", maxCount: 1 },
    { name: "license_back", maxCount: 1 },
    { name: "rc_front", maxCount: 1 },
    { name: "vehicle_photo", maxCount: 1 },
    { name: "aadhaar_front", maxCount: 1 },
    { name: "aadhaar_back", maxCount: 1 },
    { name: "selfie_photo", maxCount: 1 }
  ]),
  documentController.uploadDocuments
);

router.get(
  "/list",
  auth,
  documentController.getDocuments
);

module.exports = router;