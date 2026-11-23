# 🚗 MeterSay Spring Boot Backend

Complete, high-performance Spring Boot 3 & Java 17 backend for the **MeterSay Driver Application** and **Customer Application**, fully replacing the legacy Node.js backend with **zero breaking changes** to the Flutter frontend.

---

## 📌 Technology Stack
- **Framework:** Spring Boot 3.2.5 (Java 17)
- **Database:** PostgreSQL (Database name: `meterssay`)
- **Security:** Spring Security + JWT (HS256) + BCrypt password hashing
- **File Uploads:** Spring Multipart File Handling (auto-creates `uploads/` directory)
- **Static Assets:** `/uploads/**` mapped to `uploads/`
- **Default Port:** `5000` (matching frontend configurations)

---

## 🚀 How to Run

### 1. Database Setup
Make sure PostgreSQL is running and the database `meterssay` exists:
```sql
CREATE DATABASE meterssay;
```

Check `src/main/resources/application.properties` to ensure your PostgreSQL credentials match:
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/meterssay
spring.datasource.username=postgres
spring.datasource.password=postgres
```
*(You can also set these via environment variables `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME`, `SPRING_DATASOURCE_PASSWORD`)*

On startup, `schema.sql` automatically runs and creates all necessary tables (`drivers`, `customers`, `rides`, `driver_documents`, `plans`, `driver_subscriptions`, `notifications`, `support_chats`, `ride_rejections`) and seeds initial subscription plans.

### 2. Run via IDE (IntelliJ IDEA / Eclipse / VS Code)
1. Open the `springboot-backend` directory as a Maven project.
2. Locate `com.metersay.backend.MeterSayBackendApplication`.
3. Right-click and choose **Run 'MeterSayBackendApplication'**.
4. The backend will start on **`http://localhost:5000`** (and is accessible on LAN `http://<your-ip>:5000`).

### 3. Run via Command Line (Maven)
```bash
cd springboot-backend
mvn spring-boot:run
```

---

## 📡 API Endpoints Reference

### 🟢 Root
- `GET /` -> `"API Running..."`

### 🟢 Driver Auth & Account (`/api/driver`)
- `POST /api/driver/register` -> Register new driver
- `POST /api/driver/login` -> Login driver (returns JWT token and driver data)
- `POST /api/driver/update-details` -> Update DOB, batch number, vehicle info, terms [Auth]
- `POST /api/driver/change-password` -> Change driver password [Auth]
- `POST /api/driver/reset-password` -> Reset password with phone
- `POST /api/driver/update-status` -> Set driver online/offline (`is_online`) [Auth]
- `GET /api/driver/dashboard` -> Get earnings, completed rides, driver details [Auth]
- `POST /api/driver/toggle-status` -> Toggle driver online/offline [Auth]
- `GET /api/driver/my-trips?filter=today|weekly|monthly` -> Get trips list and earnings summary [Auth]
- `GET /api/driver/profile` -> Get driver profile [Auth]
- `POST /api/driver/update-profile` -> Update driver profile [Auth]
- `POST /api/driver/logout` -> Logout driver [Auth]

### 🟢 Driver Documents (`/api/documents`)
- `POST /api/documents/upload` -> Multipart upload (`license_front`, `license_back`, `rc_front`, `vehicle_photo`, `aadhaar_front`, `aadhaar_back`, `selfie_photo`) [Auth]
- `GET /api/documents/list` -> Get uploaded document URLs [Auth]
- `GET /uploads/{filename}` -> Static access to uploaded photos and documents

### 🟢 Subscriptions (`/api/subscription`)
- `GET /api/subscription/plans` -> Get available driver plans (Daily, Weekly, Monthly)
- `POST /api/subscription/subscribe` -> Subscribe to a plan (`plan_id`) [Auth]

### 🟢 Rides (`/api/ride`)
- `GET /api/ride/new-request` -> Polled by `MapScreen` for incoming ride requests (`status = 'searching'`)
- `POST /api/ride/accept` -> Accept ride (`ride_id`) [Auth]
- `POST /api/ride/reject` -> Reject ride with reason (`ride_id`, `driver_id`, `rejection_reason`)
- `POST /api/ride/create` -> Create new ride (`pickup_lat`, `pickup_lng`, `fare`, etc.) [Auth]
- `GET /api/ride/customer-trips` -> Customer trip history [Auth]

### 🟢 Support Chat & Notifications
- `POST /api/driver/chat/send` -> Driver sends message [Auth]
- `GET /api/driver/chat/messages` -> Get chat history [Auth]
- `POST /api/admin/chat/reply` -> Admin replies to driver
- `GET /api/notifications/list` -> Get driver notifications [Auth]
- `POST /api/notifications/mark-read` -> Mark all notifications as read [Auth]

### 🟢 Customer (`/api/customer`)
- `POST /api/customer/register` -> Register customer
- `POST /api/customer/login` -> Customer login (returns JWT token)
- `POST /api/customer/logout` -> Customer logout
- `POST /api/customer/update-profile` -> Update customer profile [Auth]

