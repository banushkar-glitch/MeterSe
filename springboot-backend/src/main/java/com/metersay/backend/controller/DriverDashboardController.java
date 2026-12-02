package com.metersay.backend.controller;

import com.metersay.backend.dto.UpdateStatusRequest;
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

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/driver")
public class DriverDashboardController {

    @Autowired
    private DriverRepository driverRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RideRepository rideRepository;

    // ✅ Get Dashboard Data
    @GetMapping("/dashboard")
    public ResponseEntity<?> getDashboard(HttpServletRequest request) {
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
            Object totalTrips = summary != null ? summary.get("total_trips") : 0;
            Object totalDist = summary != null ? summary.get("total_distance") : 0;

            Map<String, Object> data = new HashMap<>();
            data.put("id", driver.getId());
            data.put("name", driver.getName() != null ? driver.getName() : "");
            data.put("phone", driver.getPhone() != null ? driver.getPhone() : "");
            data.put("vehicle_number", driver.getVehicleNumber() != null ? driver.getVehicleNumber() : "");
            data.put("vehicle_type", driver.getVehicleType() != null ? driver.getVehicleType() : "");
            data.put("is_online", driver.getIsOnline() != null ? driver.getIsOnline() : true);
            data.put("today_earnings", driver.getTodayEarnings() != null ? driver.getTodayEarnings() : 0);
            data.put("total_rides", totalTrips != null ? totalTrips : 0);
            data.put("total_distance", totalDist != null ? totalDist : 0);
            data.put("rating", driver.getRating() != null ? driver.getRating() : 4.8);
            data.put("language", driver.getLanguage() != null ? driver.getLanguage() : "ENGLISH");

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", data
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Toggle Online Status
    @PostMapping("/toggle-status")
    public ResponseEntity<?> toggleStatus(HttpServletRequest request,
                                         @RequestBody UpdateStatusRequest req) {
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
            boolean isOnline = req.getIsOnline() != null ? req.getIsOnline() : false;
            driver.setIsOnline(isOnline);
            driverRepository.save(driver);

            // Synchronize with users table
            userRepository.findByPhoneNumber(driver.getPhone()).ifPresent(u -> {
                u.setIsAvailable(isOnline);
                userRepository.save(u);
            });

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Driver status updated",
                    "data", driver
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Update Driver Live Location (Idle or Driving)
    @PostMapping("/update-location")
    public ResponseEntity<?> updateLocation(HttpServletRequest request,
                                           @RequestBody Map<String, Object> body) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            Double lat = body.get("lat") != null ? Double.valueOf(body.get("lat").toString()) : null;
            Double lng = body.get("lng") != null ? Double.valueOf(body.get("lng").toString()) : null;

            if (lat != null && lng != null) {
                Optional<Driver> driverOpt = driverRepository.findById(driverId);
                if (driverOpt.isPresent()) {
                    Driver driver = driverOpt.get();
                    userRepository.findByPhoneNumber(driver.getPhone()).ifPresent(u -> {
                        u.setCurrentLatitude(lat);
                        u.setCurrentLongitude(lng);
                        userRepository.save(u);
                    });
                }
            }

            return ResponseEntity.ok(Map.of("success", true));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}
