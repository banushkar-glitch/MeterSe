package com.metersay.backend.controller;

import com.metersay.backend.dto.AdminReplyRequest;
import com.metersay.backend.entity.SupportChat;
import com.metersay.backend.repository.SupportChatRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/admin/chat")
public class AdminChatController {

    @Autowired
    private SupportChatRepository supportChatRepository;

    // ✅ Admin Reply
    @PostMapping("/reply")
    public ResponseEntity<?> replyMessage(@RequestBody AdminReplyRequest req) {
        try {
            if (req.getDriverId() == null || req.getMessage() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Driver ID and message are required"));
            }

            SupportChat chat = new SupportChat();
            chat.setDriverId(req.getDriverId());
            chat.setSender("admin");
            chat.setMessage(req.getMessage());

            SupportChat saved = supportChatRepository.save(chat);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Reply sent",
                    "data", saved
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}

