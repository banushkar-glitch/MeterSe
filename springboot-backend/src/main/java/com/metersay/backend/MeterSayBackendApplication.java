package com.metersay.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

import java.io.File;

@SpringBootApplication
public class MeterSayBackendApplication {

    public static void main(String[] args) {
        // Ensure uploads directory exists on startup (fixes the Multer ENOENT bug from Node.js)
        File uploadDir = new File("uploads");
        if (!uploadDir.exists()) {
            boolean created = uploadDir.mkdirs();
            if (created) {
                System.out.println("✅ Created uploads directory: " + uploadDir.getAbsolutePath());
            }
        }

        SpringApplication.run(MeterSayBackendApplication.class, args);
        System.out.println("🚀 MeterSay Spring Boot Backend running on port 5000");
    }
}

