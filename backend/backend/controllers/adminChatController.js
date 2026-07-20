const driverChatModel =
require("../models/driverChatModel");


// ✅ Admin Reply
exports.replyMessage = async (req, res) => {

  try {

    const {
      driver_id,
      message
    } = req.body;

    const chat =
      await driverChatModel.sendMessage(
        driver_id,
        "admin",
        message
      );

    res.json({
      success: true,
      message: "Reply sent",
      data: chat
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};