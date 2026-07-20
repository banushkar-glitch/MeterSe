const express = require("express");

const router = express.Router();

const auth = require("../middleware/auth");

const notificationController =
require("../controllers/notificationController");


// ✅ Get Notifications
router.get(
  "/list",
  auth,
  notificationController.getNotifications
);


// ✅ Mark All Read
router.post(
  "/mark-read",
  auth,
  notificationController.markAllRead
);


module.exports = router;