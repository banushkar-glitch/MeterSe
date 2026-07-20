const express = require("express");

const router = express.Router();

const adminChatController =
require("../controllers/adminChatController");


// ✅ Admin Reply
router.post(
  "/reply",
  adminChatController.replyMessage
);

module.exports = router;