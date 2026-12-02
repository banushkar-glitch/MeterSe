package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class DriverDetailsRequest {

    @JsonProperty("date_of_birth")
    private String dateOfBirth;

    @JsonProperty("birth_date")
    private String birthDate;

    @JsonProperty("batch_number")
    private String batchNumber;

    @JsonProperty("batch_no")
    private String batchNo;

    @JsonProperty("vehicle_type")
    private String vehicleType;

    @JsonProperty("vehicle_number")
    private String vehicleNumber;

    private String gender;

    private String name;

    private String phone;

    private String address;

    @JsonProperty("license_number")
    private String licenseNumber;

    @JsonProperty("criminal_record")
    private Boolean criminalRecord = false;

    @JsonProperty("is_terms_accepted")
    private Boolean isTermsAccepted = false;

    private String language;

    public DriverDetailsRequest() {}

    public String getDateOfBirth() {
        return dateOfBirth != null ? dateOfBirth : birthDate;
    }
    public void setDateOfBirth(String dateOfBirth) { this.dateOfBirth = dateOfBirth; }

    public String getBirthDate() {
        return birthDate != null ? birthDate : dateOfBirth;
    }
    public void setBirthDate(String birthDate) { this.birthDate = birthDate; }

    public String getBatchNumber() {
        if (batchNumber != null && !batchNumber.isEmpty()) return batchNumber;
        if (batchNo != null && !batchNo.isEmpty()) return batchNo;
        return licenseNumber;
    }
    public void setBatchNumber(String batchNumber) { this.batchNumber = batchNumber; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getLicenseNumber() { return licenseNumber != null ? licenseNumber : getBatchNumber(); }
    public void setLicenseNumber(String licenseNumber) { this.licenseNumber = licenseNumber; }

    public String getBatchNo() {
        return batchNo != null ? batchNo : batchNumber;
    }
    public void setBatchNo(String batchNo) { this.batchNo = batchNo; }

    public String getVehicleType() { return vehicleType; }
    public void setVehicleType(String vehicleType) { this.vehicleType = vehicleType; }

    public String getVehicleNumber() { return vehicleNumber; }
    public void setVehicleNumber(String vehicleNumber) { this.vehicleNumber = vehicleNumber; }

    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }

    public Boolean getCriminalRecord() { return criminalRecord; }

    @JsonProperty("criminal_record")
    public void setCriminalRecord(Object value) {
        if (value == null) {
            this.criminalRecord = false;
        } else if (value instanceof Boolean) {
            this.criminalRecord = (Boolean) value;
        } else if (value instanceof String) {
            String str = ((String) value).trim().toLowerCase();
            this.criminalRecord = "yes".equals(str) || "true".equals(str) || "1".equals(str);
        } else if (value instanceof Number) {
            this.criminalRecord = ((Number) value).intValue() == 1;
        } else {
            this.criminalRecord = false;
        }
    }

    public Boolean getIsTermsAccepted() { return isTermsAccepted; }

    @JsonProperty("is_terms_accepted")
    public void setIsTermsAccepted(Object value) {
        if (value == null) {
            this.isTermsAccepted = false;
        } else if (value instanceof Boolean) {
            this.isTermsAccepted = (Boolean) value;
        } else if (value instanceof String) {
            String str = ((String) value).trim().toLowerCase();
            this.isTermsAccepted = "yes".equals(str) || "true".equals(str) || "1".equals(str);
        } else if (value instanceof Number) {
            this.isTermsAccepted = ((Number) value).intValue() == 1;
        } else {
            this.isTermsAccepted = false;
        }
    }

    public String getLanguage() { return language; }
    public void setLanguage(String language) { this.language = language; }
}
