package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class VerifyOtpRequest {

    @JsonProperty("ride_id")
    private Long rideId;

    private String otp;

    public VerifyOtpRequest() {}

    public Long getRideId() { return rideId; }
    public void setRideId(Long rideId) { this.rideId = rideId; }

    @JsonProperty("rideId")
    public void setRideIdAlt(Long rideId) { this.rideId = rideId; }

    public String getOtp() { return otp; }
    public void setOtp(String otp) { this.otp = otp; }
}
