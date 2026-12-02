package com.metersay.backend.controller;

import com.metersay.backend.dto.DriverDetailsRequest;
import com.metersay.backend.entity.Driver;
import com.metersay.backend.entity.User;
import com.metersay.backend.repository.DriverRepository;
import com.metersay.backend.repository.RideRepository;
import com.metersay.backend.repository.UserRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/driver")
public class DriverProfileController {

    @Autowired
    private DriverRepository driverRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RideRepository rideRepository;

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

    private String toLanguageCode(String normalized) {
        if ("हिंदी".equals(normalized)) return "hi";
        if ("मराठी".equals(normalized)) return "mr";
        return "en";
    }

    private Driver resolveDriver(Long driverId) {
        if (driverId == null) return null;
        Optional<Driver> driverOpt = driverRepository.findById(driverId);
        if (driverOpt.isPresent()) return driverOpt.get();
        Optional<User> uOpt = userRepository.findById(driverId);
        if (uOpt.isPresent()) {
            return driverRepository.findByPhone(uOpt.get().getPhoneNumber()).orElse(null);
        }
        return null;
    }

    private LocalDate parseFlexibleDate(String str) {
        if (str == null || str.trim().isEmpty()) return null;
        str = str.trim();
        try {
            return LocalDate.parse(str);
        } catch (Exception ignored) {
            try {
                return LocalDate.parse(str, DateTimeFormatter.ofPattern("d/M/yyyy"));
            } catch (Exception ignored2) {
                return null;
            }
        }
    }

    // ✅ Get Profile
    @GetMapping("/profile")
    public ResponseEntity<?> getProfile(HttpServletRequest request) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            Optional<Driver> driverOpt = driverRepository.findById(driverId);
            Long userEntityId = null;
            Driver driver = null;

            if (driverOpt.isPresent()) {
                driver = driverOpt.get();
                Optional<User> uOpt = userRepository.findByPhoneNumber(driver.getPhone());
                if (uOpt.isPresent()) userEntityId = uOpt.get().getId();
            } else {
                Optional<User> uOpt = userRepository.findById(driverId);
                if (uOpt.isPresent()) {
                    userEntityId = uOpt.get().getId();
                    Optional<Driver> dMatch = driverRepository.findByPhone(uOpt.get().getPhoneNumber());
                    if (dMatch.isPresent()) {
                        driver = dMatch.get();
                        driverId = driver.getId();
                    }
                }
            }

            if (driver == null) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("message", "Driver not found"));
            }

            Map<String, Object> summary = rideRepository.findDriverTripSummaryByFilter(driverId, userEntityId, "all");
            Object totalTripsObj = summary != null ? summary.get("total_trips") : 0;
            Object totalDistObj = summary != null ? summary.get("total_distance") : 0;

            String dlNumber = driver.getBatchNumber();
            if (dlNumber == null || dlNumber.trim().isEmpty()) {
                dlNumber = "MH 12 0018 125625"; // fallback standard default
            }

            Map<String, Object> data = new HashMap<>();
            data.put("id", driver.getId());
            data.put("name", driver.getName() != null && !driver.getName().isEmpty() ? driver.getName() : "Driver");
            data.put("phone", driver.getPhone() != null ? driver.getPhone() : "");
            data.put("date_of_birth", driver.getDateOfBirth() != null ? driver.getDateOfBirth().toString() : "");
            data.put("batch_number", dlNumber);
            data.put("dl_number", dlNumber);
            data.put("vehicle_number", driver.getVehicleNumber() != null ? driver.getVehicleNumber() : "MH 15UF2045");
            data.put("vehicle_type", driver.getVehicleType() != null ? driver.getVehicleType() : "Auto Rickshaw");
            data.put("gender", driver.getGender() != null ? driver.getGender() : "Male");
            data.put("rating", 4.8);
            data.put("total_rides", totalTripsObj != null ? totalTripsObj : 0);
            data.put("total_distance", totalDistObj != null ? totalDistObj : 0);
            data.put("is_online", driver.getIsOnline() != null ? driver.getIsOnline() : false);
            data.put("today_earnings", driver.getTodayEarnings() != null ? driver.getTodayEarnings() : 0);
            data.put("language", normalizeLanguage(driver.getLanguage()));

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", data
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Update Profile
    @PostMapping("/update-profile")
    public ResponseEntity<?> updateProfile(HttpServletRequest request,
                                           @RequestBody DriverDetailsRequest req) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            Optional<Driver> driverOpt = driverRepository.findById(driverId);
            Driver driver = null;
            if (driverOpt.isPresent()) {
                driver = driverOpt.get();
            } else {
                Optional<User> uOpt = userRepository.findById(driverId);
                if (uOpt.isPresent()) {
                    Optional<Driver> dMatch = driverRepository.findByPhone(uOpt.get().getPhoneNumber());
                    if (dMatch.isPresent()) driver = dMatch.get();
                }
            }

            if (driver == null) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("message", "Driver not found"));
            }

            if (req.getName() != null && !req.getName().trim().isEmpty()) {
                driver.setName(req.getName().trim());
            }
            if (req.getPhone() != null && !req.getPhone().trim().isEmpty()) {
                driver.setPhone(req.getPhone().trim());
            }
            LocalDate dob = parseFlexibleDate(req.getDateOfBirth());
            if (dob != null) {
                driver.setDateOfBirth(dob);
            }
            if (req.getBatchNumber() != null && !req.getBatchNumber().trim().isEmpty()) {
                driver.setBatchNumber(req.getBatchNumber().trim());
            }
            if (req.getVehicleType() != null && !req.getVehicleType().trim().isEmpty()) {
                driver.setVehicleType(req.getVehicleType().trim());
            }
            if (req.getVehicleNumber() != null && !req.getVehicleNumber().trim().isEmpty()) {
                driver.setVehicleNumber(req.getVehicleNumber().trim());
            }
            if (req.getGender() != null) driver.setGender(req.getGender().trim());
            if (req.getCriminalRecord() != null) driver.setCriminalRecord(req.getCriminalRecord());
            if (req.getIsTermsAccepted() != null) driver.setIsTermsAccepted(req.getIsTermsAccepted());
            if (req.getLanguage() != null && !req.getLanguage().trim().isEmpty()) {
                driver.setLanguage(normalizeLanguage(req.getLanguage()));
            }

            Driver updated = driverRepository.save(driver);

            // Synchronize with users table
            userRepository.findByPhoneNumber(driver.getPhone()).ifPresent(u -> {
                if (updated.getName() != null) u.setName(updated.getName());
                if (updated.getVehicleNumber() != null) u.setAutoNumber(updated.getVehicleNumber());
                if (updated.getVehicleType() != null) u.setAutoModel(updated.getVehicleType());
                userRepository.save(u);
            });

            Map<String, Object> respData = new HashMap<>();
            respData.put("id", updated.getId());
            respData.put("name", updated.getName());
            respData.put("phone", updated.getPhone());
            respData.put("date_of_birth", updated.getDateOfBirth() != null ? updated.getDateOfBirth().toString() : "");
            respData.put("batch_number", updated.getBatchNumber());
            respData.put("dl_number", updated.getBatchNumber());
            respData.put("vehicle_number", updated.getVehicleNumber());
            respData.put("vehicle_type", updated.getVehicleType());
            respData.put("rating", 4.8);
            respData.put("language", normalizeLanguage(updated.getLanguage()));

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Personal details updated successfully",
                    "data", respData
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Get Driver Language
    @GetMapping("/language")
    public ResponseEntity<?> getLanguage(HttpServletRequest request) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("success", false, "message", "Invalid token"));
            }

            Driver driver = resolveDriver(driverId);
            if (driver == null) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("success", false, "message", "Driver not found"));
            }

            String lang = normalizeLanguage(driver.getLanguage());
            Map<String, Object> data = new HashMap<>();
            data.put("id", driver.getId());
            data.put("language", lang);
            data.put("language_code", toLanguageCode(lang));

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", data
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("success", false, "error", e.getMessage()));
        }
    }

    // ✅ Update Driver Language (strictly drivers table; never alters customer preferences)
    @RequestMapping(value = "/language", method = {RequestMethod.POST, RequestMethod.PUT})
    public ResponseEntity<?> updateLanguage(HttpServletRequest request,
                                            @RequestBody Map<String, Object> body) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("success", false, "message", "Invalid token"));
            }

            Driver driver = resolveDriver(driverId);
            if (driver == null) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("success", false, "message", "Driver not found"));
            }

            Object rawLang = body.get("language");
            if (rawLang == null) rawLang = body.get("preferred_language");
            if (rawLang == null) rawLang = body.get("lang");
            if (rawLang == null || rawLang.toString().trim().isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("success", false, "message", "Language is required"));
            }

            String normalized = normalizeLanguage(rawLang.toString());
            driver.setLanguage(normalized);
            driverRepository.save(driver);

            Map<String, Object> data = new HashMap<>();
            data.put("id", driver.getId());
            data.put("language", normalized);
            data.put("language_code", toLanguageCode(normalized));

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Language updated successfully",
                    "data", data
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("success", false, "error", e.getMessage()));
        }
    }

    // ✅ Logout
    @PostMapping("/logout")
    public ResponseEntity<?> logout(HttpServletRequest request) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId != null) {
                driverRepository.findById(driverId).ifPresent(d -> {
                    d.setIsOnline(false);
                    driverRepository.save(d);
                    userRepository.findByPhoneNumber(d.getPhone()).ifPresent(u -> {
                        u.setIsAvailable(false);
                        userRepository.save(u);
                    });
                });
            }
        } catch (Exception ignored) {}

        return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Logout successful"
        ));
    }
}
