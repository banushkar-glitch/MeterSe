package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class RejectRideRequest {

    @JsonProperty("ride_id")
    private Long rideId;

    @JsonProperty("driver_id")
    private Long driverId;

    @JsonProperty("rejection_reason")
    private String rejectionReason;

    public RejectRideRequest() {}

    public Long getRideId() { return rideId; }
    public void setRideId(Long rideId) { this.rideId = rideId; }

    public Long getDriverId() { return driverId; }
    public void setDriverId(Long driverId) { this.driverId = driverId; }

    public String getRejectionReason() { return rejectionReason; }
    public void setRejectionReason(String rejectionReason) { this.rejectionReason = rejectionReason; }
}

