package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class RideActionRequest {

    @JsonProperty("ride_id")
    private Long rideId;

    public RideActionRequest() {}

    public Long getRideId() { return rideId; }
    public void setRideId(Long rideId) { this.rideId = rideId; }
}

