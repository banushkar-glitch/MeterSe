const driverChatModel =
require("../models/driverChatModel");


// ✅ Driver Send Message
exports.sendMessage = async (req, res) => {

  try {

    const driver_id = req.user.id;

    const { message } = req.body;

    const chat =
      await driverChatModel.sendMessage(
        driver_id,
        "driver",
        message
      );

    res.json({
      success: true,
      message: "Message sent",
      data: chat
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};


// ✅ Driver Get Messages
exports.getMessages = async (req, res) => {

  try {

    const driver_id = req.user.id;

    const chats =
      await driverChatModel.getMessages(
        driver_id
      );

    res.json({
      success: true,
      data: chats
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};