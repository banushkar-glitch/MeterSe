package com.metersay.backend.controller;

import com.metersay.backend.dto.ChatMessageRequest;
import com.metersay.backend.entity.SupportChat;
import com.metersay.backend.repository.SupportChatRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/driver/chat")
public class DriverChatController {

    @Autowired
    private SupportChatRepository supportChatRepository;

    // ✅ Driver Send Message
    @PostMapping("/send")
    public ResponseEntity<?> sendMessage(HttpServletRequest request,
                                         @RequestBody ChatMessageRequest req) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            SupportChat chat = new SupportChat();
            chat.setDriverId(driverId);
            chat.setSender("driver");
            chat.setMessage(req.getMessage());

            SupportChat saved = supportChatRepository.save(chat);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Message sent",
                    "data", saved
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Driver Get Messages
    @GetMapping("/messages")
    public ResponseEntity<?> getMessages(HttpServletRequest request) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            List<SupportChat> chats = supportChatRepository.findByDriverIdOrderByCreatedAtAsc(driverId);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", chats
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}

