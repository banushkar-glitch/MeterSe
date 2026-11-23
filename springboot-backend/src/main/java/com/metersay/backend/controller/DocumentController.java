package com.metersay.backend.controller;

import com.metersay.backend.entity.DriverDocument;
import com.metersay.backend.repository.DriverDocumentRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/documents")
public class DocumentController {

    @Autowired
    private DriverDocumentRepository driverDocumentRepository;

    private static final String UPLOAD_DIR = "uploads";

    private String saveFile(MultipartFile file, String fieldName) throws IOException {
        if (file == null || file.isEmpty()) {
            return null;
        }

        File uploadFolder = new File(UPLOAD_DIR);
        if (!uploadFolder.exists()) {
            uploadFolder.mkdirs();
        }

        String originalFilename = file.getOriginalFilename();
        String extension = "";
        if (originalFilename != null && originalFilename.contains(".")) {
            extension = originalFilename.substring(originalFilename.lastIndexOf("."));
        }

        String filename = System.currentTimeMillis() + "-" + fieldName + extension;
        Path targetPath = Paths.get(UPLOAD_DIR, filename);
        Files.copy(file.getInputStream(), targetPath);

        return filename;
    }

    // ✅ Upload Documents (Multipart)
    @PostMapping("/upload")
    public ResponseEntity<?> uploadDocuments(
            HttpServletRequest request,
            @RequestParam(value = "license_front", required = false) MultipartFile licenseFront,
            @RequestParam(value = "license_back", required = false) MultipartFile licenseBack,
            @RequestParam(value = "rc_front", required = false) MultipartFile rcFront,
            @RequestParam(value = "vehicle_photo", required = false) MultipartFile vehiclePhoto,
            @RequestParam(value = "aadhaar_front", required = false) MultipartFile aadhaarFront,
            @RequestParam(value = "aadhaar_back", required = false) MultipartFile aadhaarBack,
            @RequestParam(value = "selfie_photo", required = false) MultipartFile selfiePhoto
    ) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            DriverDocument doc = new DriverDocument();
            doc.setDriverId(driverId);
            doc.setLicenseFront(saveFile(licenseFront, "license_front"));
            doc.setLicenseBack(saveFile(licenseBack, "license_back"));
            doc.setRcFront(saveFile(rcFront, "rc_front"));
            doc.setVehiclePhoto(saveFile(vehiclePhoto, "vehicle_photo"));
            doc.setAadhaarFront(saveFile(aadhaarFront, "aadhaar_front"));
            doc.setAadhaarBack(saveFile(aadhaarBack, "aadhaar_back"));
            doc.setSelfiePhoto(saveFile(selfiePhoto, "selfie_photo"));

            DriverDocument saved = driverDocumentRepository.save(doc);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Documents uploaded successfully",
                    "data", saved
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Get Documents List
    @GetMapping("/list")
    public ResponseEntity<?> getDocuments(HttpServletRequest request) {
        try {
            Long driverId = (Long) request.getAttribute("userId");
            if (driverId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            Optional<DriverDocument> docOpt = driverDocumentRepository.findTopByDriverIdOrderByIdDesc(driverId);

            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("data", docOpt.orElse(null));

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}

