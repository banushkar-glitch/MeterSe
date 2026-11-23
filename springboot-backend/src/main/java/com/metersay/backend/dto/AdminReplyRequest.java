package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class AdminReplyRequest {

    @JsonProperty("driver_id")
    private Long driverId;

    private String message;

    public AdminReplyRequest() {}

    public Long getDriverId() { return driverId; }
    public void setDriverId(Long driverId) { this.driverId = driverId; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
}

