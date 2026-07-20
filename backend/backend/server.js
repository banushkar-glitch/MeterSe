require("dotenv").config();

const express = require("express");
const cors = require("cors");

const app = express();

const path = require("path");

app.use(cors());
app.use(express.json());

app.use(
  "/api/driver",
  require("./routes/driverRoutes")
);

app.use(
  "/api/documents",
  require("./routes/documentRoutes")
);

// serve static images
app.use(
  "/uploads",
  express.static(path.join(__dirname, "uploads"))
);

app.use("/api/subscription", require("./routes/subscriptionRoutes"));

app.use("/api/customer", require("./routes/Customer/customerRoutes"));

app.use("/api/ride", require("./routes/Customer/rideRoutes"));

app.get("/", (req, res) => {
  res.send("API Running...");
});

app.use(
  "/api/driver",
  require("./routes/driverDashboardRoutes")
);


app.use("/api/ride", require("./routes/rideRoutes"));


app.use(
  "/api/driver",
  require("./routes/driverTripRoutes")
);


app.use(
  "/api/driver",
  require("./routes/driverProfileRoutes")
);


app.use(
  "/api/notifications",
  require("./routes/notificationRoutes")
);


app.use(
  "/api/driver/chat",
  require("./routes/driverChatRoutes")
);

app.use(
  "/api/admin/chat",
  require("./routes/adminChatRoutes")
);

const PORT = process.env.PORT || 5000;

//app.listen(PORT, () => {
//  console.log(`Server running on port ${PORT}`);
//});

// app.listen(PORT, "0.0.0.0", () => {
//   console.log(Server running on port ${PORT});
// });

 app.listen(PORT, "0.0.0.0", () => {
   console.log(`Server running on port ${PORT}`);
 });