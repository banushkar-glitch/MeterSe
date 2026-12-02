package com.metersay.backend.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.persistence.*;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "drivers")
public class Driver {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String name;

    @Column(unique = true)
    private String phone;

    @JsonIgnore
    private String password;

    @Column(name = "date_of_birth")
    private LocalDate dateOfBirth;

    @Column(name = "birth_date")
    private LocalDate birthDate;

    @Column(name = "batch_number")
    private String batchNumber;

    @Column(name = "batch_no")
    private String batchNo;

    @Column(name = "vehicle_type")
    private String vehicleType;

    @Column(name = "vehicle_number")
    private String vehicleNumber;

    private String gender;

    @Column(name = "criminal_record")
    private Boolean criminalRecord = false;

    @Column(name = "is_terms_accepted")
    private Boolean isTermsAccepted = false;

    @Column(name = "is_online")
    private Boolean isOnline = false;

    @Column(name = "today_earnings")
    private BigDecimal todayEarnings = BigDecimal.ZERO;

    @Column(name = "total_rides")
    private Integer totalRides = 0;

    private Double rating = 4.8;

    @Column(name = "rating_count")
    private Integer ratingCount = 0;

    @Column(name = "language", length = 30)
    private String language = "ENGLISH";

    @Column(name = "created_at")
    private LocalDateTime createdAt = LocalDateTime.now();

    public Driver() {}

    public Double getRating() { return rating != null ? rating : 4.8; }
    public void setRating(Double rating) { this.rating = rating; }

    public Integer getRatingCount() { return ratingCount != null ? ratingCount : 0; }
    public void setRatingCount(Integer ratingCount) { this.ratingCount = ratingCount; }

    public String getLanguage() { return (language != null && !language.trim().isEmpty()) ? language : "ENGLISH"; }
    public void setLanguage(String language) { this.language = language; }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    @JsonIgnore
    public String getPassword() { return password; }
    @JsonProperty
    public void setPassword(String password) { this.password = password; }

    public LocalDate getDateOfBirth() { return dateOfBirth != null ? dateOfBirth : birthDate; }
    public void setDateOfBirth(LocalDate dateOfBirth) {
        this.dateOfBirth = dateOfBirth;
        this.birthDate = dateOfBirth;
    }

    public LocalDate getBirthDate() { return birthDate != null ? birthDate : dateOfBirth; }
    public void setBirthDate(LocalDate birthDate) {
        this.birthDate = birthDate;
        this.dateOfBirth = birthDate;
    }

    public String getBatchNumber() { return batchNumber != null ? batchNumber : batchNo; }
    public void setBatchNumber(String batchNumber) {
        this.batchNumber = batchNumber;
        this.batchNo = batchNumber;
    }

    public String getBatchNo() { return batchNo != null ? batchNo : batchNumber; }
    public void setBatchNo(String batchNo) {
        this.batchNo = batchNo;
        this.batchNumber = batchNo;
    }

    public String getVehicleType() { return vehicleType; }
    public void setVehicleType(String vehicleType) { this.vehicleType = vehicleType; }

    public String getVehicleNumber() { return vehicleNumber; }
    public void setVehicleNumber(String vehicleNumber) { this.vehicleNumber = vehicleNumber; }

    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }

    public Boolean getCriminalRecord() { return criminalRecord; }
    public void setCriminalRecord(Boolean criminalRecord) { this.criminalRecord = criminalRecord; }

    public Boolean getIsTermsAccepted() { return isTermsAccepted; }
    public void setIsTermsAccepted(Boolean isTermsAccepted) { this.isTermsAccepted = isTermsAccepted; }

    public Boolean getIsOnline() { return isOnline; }
    public void setIsOnline(Boolean isOnline) { this.isOnline = isOnline; }

    public BigDecimal getTodayEarnings() { return todayEarnings; }
    public void setTodayEarnings(BigDecimal todayEarnings) { this.todayEarnings = todayEarnings; }

    public Integer getTotalRides() { return totalRides; }
    public void setTotalRides(Integer totalRides) { this.totalRides = totalRides; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}

