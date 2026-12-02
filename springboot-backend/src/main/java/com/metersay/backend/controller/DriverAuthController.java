package com.metersay.backend.controller;

import com.metersay.backend.config.JwtUtils;
import com.metersay.backend.dto.*;
import com.metersay.backend.entity.Driver;
import com.metersay.backend.entity.User;
import com.metersay.backend.repository.DriverRepository;
import com.metersay.backend.repository.DriverDocumentRepository;
import com.metersay.backend.repository.UserRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/driver")
public class DriverAuthController {

    @Autowired
    private DriverRepository driverRepository;

    @Autowired
    private DriverDocumentRepository driverDocumentRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private JwtUtils jwtUtils;

    private String normalizeLanguage(String raw) {
        if (raw == null || raw.trim().isEmpty()) return "ENGLISH";
        String val = raw.trim();
        String lower = val.toLowerCase();
        if ("hi".equals(lower) || "hindi".equals(lower) || "हिंदी".equals(val) || "हिन्दी".equals(val)) {
            return "हिंदी";
        }
        if ("mr".equals(lower) || "marathi".equals(lower) || "मराठी".equals(val)) {
            return "मराठी";
        }
        return "ENGLISH";
    }

    // ✅ Register Driver
    @PostMapping("/register")
    public ResponseEntity<?> registerDriver(@RequestBody DriverRegisterRequest req) {
        try {
            if (req.getName() == null || req.getPhone() == null || req.getPassword() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "All fields are required"));
            }

            String phone = req.getPhone().trim();
            Optional<Driver> existingDriverOpt = driverRepository.findByPhone(phone);
            Driver driver;
            if (existingDriverOpt.isPresent()) {
                driver = existingDriverOpt.get();
                driver.setName(req.getName().trim());
                driver.setPassword(passwordEncoder.encode(req.getPassword()));
                if (req.getLanguage() != null && !req.getLanguage().trim().isEmpty()) {
                    driver.setLanguage(normalizeLanguage(req.getLanguage()));
                }
            } else {
                driver = new Driver();
                driver.setName(req.getName().trim());
                driver.setPhone(phone);
                driver.setPassword(passwordEncoder.encode(req.getPassword()));
                driver.setLanguage(normalizeLanguage(req.getLanguage()));
            }

            Driver saved = driverRepository.save(driver);

            // Also sync/ensure user in users table with role 'DRIVER'
            Optional<User> userOpt = userRepository.findByPhoneNumber(phone);
            User user = userOpt.orElseGet(() -> {
                User u = new User();
                u.setPhoneNumber(phone);
                u.setPassword(saved.getPassword());
                u.setRole("DRIVER");
                return u;
            });
            user.setName(saved.getName());
            if (user.getPassword() == null || user.getPassword().isEmpty()) {
                user.setPassword(saved.getPassword());
            }
            user.setRole("DRIVER");
            user.setIsAvailable(true);
            userRepository.save(user);

            Map<String, Object> driverData = new HashMap<>();
            driverData.put("id", saved.getId());
            driverData.put("name", saved.getName());
            driverData.put("phone", saved.getPhone());

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Driver registered successfully",
                    "data", driverData
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Login Driver
    @PostMapping("/login")
    public ResponseEntity<?> loginDriver(@RequestBody DriverLoginRequest req) {
        try {
            String phone = req.getPhone();
            if (phone == null || req.getPassword() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Phone and password required"));
            }

            Optional<Driver> driverOpt = driverRepository.findByPhone(phone.trim());
            if (driverOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Driver not found"));
            }

            Driver driver = driverOpt.get();
            if (!passwordEncoder.matches(req.getPassword(), driver.getPassword())) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Invalid password"));
            }

            driver.setIsOnline(true);
            driverRepository.save(driver);

            // Sync/ensure user in users table with role 'DRIVER'
            Optional<User> userOpt = userRepository.findByPhoneNumber(driver.getPhone().trim());
            User user = userOpt.orElseGet(() -> {
                User u = new User();
                u.setPhoneNumber(driver.getPhone().trim());
                u.setPassword(driver.getPassword());
                u.setRole("DRIVER");
                return u;
            });
            user.setName(driver.getName());
            if (user.getPassword() == null || user.getPassword().isEmpty()) {
                user.setPassword(driver.getPassword());
            }
            user.setRole("DRIVER");
            user.setIsAvailable(true);
            if (driver.getVehicleNumber() != null) user.setAutoNumber(driver.getVehicleNumber());
            if (driver.getVehicleType() != null) user.setAutoModel(driver.getVehicleType());
            userRepository.save(user);

            String token = jwtUtils.generateToken(driver.getId());

            boolean hasDocuments = driverDocumentRepository.findTopByDriverIdOrderByIdDesc(driver.getId()).isPresent();
            boolean isDetailsCompleted = driver.getVehicleNumber() != null && !driver.getVehicleNumber().trim().isEmpty();

            Map<String, Object> driverData = new HashMap<>();
            driverData.put("id", driver.getId());
            driverData.put("name", driver.getName());
            driverData.put("phone", driver.getPhone());
            driverData.put("has_documents", hasDocuments);
            driverData.put("is_details_completed", isDetailsCompleted);
            driverData.put("language", normalizeLanguage(driver.getLanguage()));

            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("message", "Login successful");
            response.put("token", token);
            response.put("language", normalizeLanguage(driver.getLanguage()));
            response.put("data", driverData);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Update Driver Details
    @PostMapping("/update-details")
    public ResponseEntity<?> updateDriverDetails(HttpServletRequest request,
                                                @RequestBody DriverDetailsRequest req) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            Optional<Driver> driverOpt = driverRepository.findById(driverId);
            if (driverOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("message", "Driver not found"));
            }

            Driver driver = driverOpt.get();

            if (req.getDateOfBirth() != null && !req.getDateOfBirth().trim().isEmpty()) {
                try {
                    driver.setDateOfBirth(LocalDate.parse(req.getDateOfBirth().trim()));
                } catch (Exception ignored) {}
            }
            if (req.getBatchNumber() != null) driver.setBatchNumber(req.getBatchNumber().trim());
            if (req.getVehicleType() != null) driver.setVehicleType(req.getVehicleType().trim());
            if (req.getVehicleNumber() != null) driver.setVehicleNumber(req.getVehicleNumber().trim());
            if (req.getGender() != null) driver.setGender(req.getGender().trim());
            if (req.getCriminalRecord() != null) driver.setCriminalRecord(req.getCriminalRecord());
            if (req.getIsTermsAccepted() != null) driver.setIsTermsAccepted(req.getIsTermsAccepted());

            driverRepository.save(driver);

            // Sync vehicle details to users table
            userRepository.findByPhoneNumber(driver.getPhone()).ifPresent(u -> {
                if (driver.getVehicleNumber() != null) u.setAutoNumber(driver.getVehicleNumber());
                if (driver.getVehicleType() != null) u.setAutoModel(driver.getVehicleType());
                userRepository.save(u);
            });

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Details updated successfully"
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Change Password
    @PostMapping("/change-password")
    public ResponseEntity<?> changePassword(HttpServletRequest request,
                                           @RequestBody ChangePasswordRequest req) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            if (req.getOldPassword() == null || req.getNewPassword() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Old password and new password are required"));
            }

            Optional<Driver> driverOpt = driverRepository.findById(driverId);
            if (driverOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("message", "Driver not found"));
            }

            Driver driver = driverOpt.get();
            if (!passwordEncoder.matches(req.getOldPassword(), driver.getPassword())) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Old password does not match"));
            }

            driver.setPassword(passwordEncoder.encode(req.getNewPassword()));
            driverRepository.save(driver);

            userRepository.findByPhoneNumber(driver.getPhone()).ifPresent(u -> {
                u.setPassword(driver.getPassword());
                userRepository.save(u);
            });

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Password updated successfully"
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Reset Password
    @PostMapping("/reset-password")
    public ResponseEntity<?> resetPassword(@RequestBody ResetPasswordRequest req) {
        try {
            String phone = req.getPhone();
            if (phone == null || req.getNewPassword() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("error", "Phone and password required"));
            }

            Optional<Driver> driverOpt = driverRepository.findByPhone(phone);
            if (driverOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("error", "Driver not found"));
            }

            Driver driver = driverOpt.get();
            driver.setPassword(passwordEncoder.encode(req.getNewPassword()));
            driverRepository.save(driver);

            userRepository.findByPhoneNumber(driver.getPhone()).ifPresent(u -> {
                u.setPassword(driver.getPassword());
                userRepository.save(u);
            });

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Password reset successful"
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Update Driver Online / Offline Status
    @PostMapping("/update-status")
    public ResponseEntity<?> updateDriverStatus(HttpServletRequest request,
                                               @RequestBody UpdateStatusRequest req) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            if (req.getIsOnline() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("success", false, "message", "is_online must be true or false"));
            }

            Optional<Driver> driverOpt = driverRepository.findById(driverId);
            if (driverOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("success", false, "message", "Driver not found"));
            }

            Driver driver = driverOpt.get();
            driver.setIsOnline(req.getIsOnline());
            driverRepository.save(driver);

            // Synchronize with users table
            userRepository.findByPhoneNumber(driver.getPhone()).ifPresent(u -> {
                u.setIsAvailable(req.getIsOnline());
                if (u.getRole() == null || !"CUSTOMER".equalsIgnoreCase(u.getRole())) {
                    u.setRole("DRIVER");
                }
                userRepository.save(u);
            });

            Map<String, Object> data = new HashMap<>();
            data.put("id", driver.getId());
            data.put("is_online", driver.getIsOnline());

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", req.getIsOnline() ? "Driver is now online" : "Driver is now offline",
                    "data", data
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("success", false, "message", "Internal Server Error", "error", e.getMessage()));
        }
    }
}
