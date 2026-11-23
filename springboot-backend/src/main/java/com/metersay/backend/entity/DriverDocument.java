package com.metersay.backend.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "driver_documents")
public class DriverDocument {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "driver_id")
    private Long driverId;

    @Column(name = "license_front")
    private String licenseFront;

    @Column(name = "license_back")
    private String licenseBack;

    @Column(name = "rc_front")
    private String rcFront;

    @Column(name = "vehicle_photo")
    private String vehiclePhoto;

    @Column(name = "aadhaar_front")
    private String aadhaarFront;

    @Column(name = "aadhaar_back")
    private String aadhaarBack;

    @Column(name = "selfie_photo")
    private String selfiePhoto;

    @Column(name = "created_at")
    private LocalDateTime createdAt = LocalDateTime.now();

    public DriverDocument() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getDriverId() { return driverId; }
    public void setDriverId(Long driverId) { this.driverId = driverId; }

    public String getLicenseFront() { return licenseFront; }
    public void setLicenseFront(String licenseFront) { this.licenseFront = licenseFront; }

    public String getLicenseBack() { return licenseBack; }
    public void setLicenseBack(String licenseBack) { this.licenseBack = licenseBack; }

    public String getRcFront() { return rcFront; }
    public void setRcFront(String rcFront) { this.rcFront = rcFront; }

    public String getVehiclePhoto() { return vehiclePhoto; }
    public void setVehiclePhoto(String vehiclePhoto) { this.vehiclePhoto = vehiclePhoto; }

    public String getAadhaarFront() { return aadhaarFront; }
    public void setAadhaarFront(String aadhaarFront) { this.aadhaarFront = aadhaarFront; }

    public String getAadhaarBack() { return aadhaarBack; }
    public void setAadhaarBack(String aadhaarBack) { this.aadhaarBack = aadhaarBack; }

    public String getSelfiePhoto() { return selfiePhoto; }
    public void setSelfiePhoto(String selfiePhoto) { this.selfiePhoto = selfiePhoto; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}

