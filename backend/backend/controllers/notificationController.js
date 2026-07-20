const notificationModel =
require("../models/notificationModel");


// ✅ Get Notifications
exports.getNotifications = async (req, res) => {

  try {

    const driver_id = req.user.id;

    const notifications =
      await notificationModel.getNotifications(driver_id);

    res.json({
      success: true,
      data: notifications
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};


// ✅ Mark All Read
exports.markAllRead = async (req, res) => {

  try {

    const driver_id = req.user.id;

    await notificationModel.markAllRead(driver_id);

    res.json({
      success: true,
      message: "All notifications marked as read"
    });

  } catch (error) {

    res.status(500).json({
      error: error.message
    });

  }

};