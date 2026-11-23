package com.metersay.backend.controller;

import com.metersay.backend.entity.Notification;
import com.metersay.backend.repository.NotificationRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/notifications")
public class NotificationController {

    @Autowired
    private NotificationRepository notificationRepository;

    // ✅ Get Notifications List
    @GetMapping("/list")
    public ResponseEntity<?> getNotifications(HttpServletRequest request) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            List<Notification> list = notificationRepository.findByDriverIdOrderByCreatedAtDesc(driverId);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", list
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Mark All Read
    @PostMapping("/mark-read")
    public ResponseEntity<?> markAllRead(HttpServletRequest request) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            notificationRepository.markAllReadForDriver(driverId);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "All notifications marked as read"
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}

