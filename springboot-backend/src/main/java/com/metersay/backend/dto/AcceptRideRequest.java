package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class AcceptRideRequest {

    @JsonProperty("ride_id")
    private Long rideId;

    public AcceptRideRequest() {}

    public Long getRideId() { return rideId; }
    public void setRideId(Long rideId) { this.rideId = rideId; }

    @JsonProperty("rideId")
    public void setRideIdAlt(Long rideId) { this.rideId = rideId; }
}
