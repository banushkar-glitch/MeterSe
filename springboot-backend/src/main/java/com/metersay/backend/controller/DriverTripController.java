package com.metersay.backend.controller;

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

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@RestController
@RequestMapping("/api/driver")
public class DriverTripController {

    @Autowired
    private RideRepository rideRepository;

    @Autowired
    private DriverRepository driverRepository;

    @Autowired
    private UserRepository userRepository;

    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("d MMMM", Locale.ENGLISH);
    private static final DateTimeFormatter TIME_FORMATTER = DateTimeFormatter.ofPattern("hh:mm a", Locale.ENGLISH);

    @GetMapping("/my-trips")
    public ResponseEntity<?> getDriverTrips(HttpServletRequest request,
                                           @RequestParam(value = "filter", defaultValue = "today") String filter) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            // Normalize filter: today, weekly, monthly, or default all
            String normalizedFilter = filter != null ? filter.trim().toLowerCase() : "today";
            if (!List.of("today", "weekly", "monthly").contains(normalizedFilter)) {
                normalizedFilter = "all";
            }

            Long userEntityId = null;
            Optional<Driver> dOpt = driverRepository.findById(driverId);
            if (dOpt.isPresent()) {
                Optional<User> uOpt = userRepository.findByPhoneNumber(dOpt.get().getPhone());
                if (uOpt.isPresent()) {
                    userEntityId = uOpt.get().getId();
                }
            } else {
                Optional<User> uOpt = userRepository.findById(driverId);
                if (uOpt.isPresent()) {
                    userEntityId = uOpt.get().getId();
                    Optional<Driver> matchedDriver = driverRepository.findByPhone(uOpt.get().getPhoneNumber());
                    if (matchedDriver.isPresent()) {
                        driverId = matchedDriver.get().getId();
                    }
                }
            }

            List<Map<String, Object>> rawTrips = rideRepository.findDriverTripsByFilter(driverId, userEntityId, normalizedFilter);
            Map<String, Object> summaryRaw = rideRepository.findDriverTripSummaryByFilter(driverId, userEntityId, normalizedFilter);

            Map<String, Object> summary = new HashMap<>();
            if (summaryRaw != null) {
                summary.putAll(summaryRaw);
            }
            if (!summary.containsKey("total_trips") || summary.get("total_trips") == null) {
                summary.put("total_trips", 0);
            }
            if (!summary.containsKey("total_earnings") || summary.get("total_earnings") == null) {
                summary.put("total_earnings", 0);
            }
            if (!summary.containsKey("total_distance") || summary.get("total_distance") == null) {
                summary.put("total_distance", 0);
            }

            List<Map<String, Object>> trips = new ArrayList<>();
            for (Map<String, Object> r : rawTrips) {
                Map<String, Object> item = new HashMap<>(r);
                Object completedAtObj = r.get("completed_at") != null ? r.get("completed_at") : r.get("created_at");
                String dateStr = "Today";
                String timeStr = "";

                if (completedAtObj instanceof Timestamp ts) {
                    LocalDateTime ldt = ts.toLocalDateTime();
                    dateStr = ldt.format(DATE_FORMATTER);
                    timeStr = ldt.format(TIME_FORMATTER);
                } else if (completedAtObj instanceof LocalDateTime ldt) {
                    dateStr = ldt.format(DATE_FORMATTER);
                    timeStr = ldt.format(TIME_FORMATTER);
                }

                item.put("date", dateStr);
                item.put("time", timeStr);
                item.put("status", "Completed");
                trips.add(item);
            }

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "trips", trips,
                    "summary", summary
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}

