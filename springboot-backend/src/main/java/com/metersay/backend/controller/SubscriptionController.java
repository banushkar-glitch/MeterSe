package com.metersay.backend.controller;

import com.metersay.backend.dto.SubscribeRequest;
import com.metersay.backend.entity.DriverSubscription;
import com.metersay.backend.entity.Plan;
import com.metersay.backend.repository.DriverSubscriptionRepository;
import com.metersay.backend.repository.PlanRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/subscription")
public class SubscriptionController {

    @Autowired
    private PlanRepository planRepository;

    @Autowired
    private DriverSubscriptionRepository driverSubscriptionRepository;

    // ✅ Get all plans
    @GetMapping("/plans")
    public ResponseEntity<?> getPlans() {
        try {
            List<Plan> plans = planRepository.findAllByOrderByPriceAsc();
            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", plans
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Subscribe to plan
    @PostMapping("/subscribe")
    public ResponseEntity<?> subscribePlan(HttpServletRequest request,
                                          @RequestBody SubscribeRequest req) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            if (req.getPlanId() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Plan ID is required"));
            }

            Optional<Plan> planOpt = planRepository.findById(req.getPlanId());
            if (planOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Plan not found"));
            }

            Plan plan = planOpt.get();
            LocalDateTime start = LocalDateTime.now();
            int durationHours = plan.getDurationHours() != null ? plan.getDurationHours() : 24;
            LocalDateTime end = start.plusHours(durationHours);

            DriverSubscription subscription = new DriverSubscription();
            subscription.setDriverId(driverId);
            subscription.setPlanId(plan.getId());
            subscription.setStartTime(start);
            subscription.setEndTime(end);

            DriverSubscription saved = driverSubscriptionRepository.save(subscription);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Subscription activated",
                    "data", saved
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}

