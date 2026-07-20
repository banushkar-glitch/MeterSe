const express = require("express");

const router = express.Router();

const auth = require("../middleware/auth");

const driverChatController =
require("../controllers/driverChatController");


// ✅ Send Message
router.post(
  "/send",
  auth,
  driverChatController.sendMessage
);


// ✅ Get Messages
router.get(
  "/messages",
  auth,
  driverChatController.getMessages
);


module.exports = router;