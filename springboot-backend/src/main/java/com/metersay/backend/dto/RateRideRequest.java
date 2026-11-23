package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class RateRideRequest {

    @JsonProperty("ride_id")
    private Long rideId;

    private Integer rating;
    private String review;

    public RateRideRequest() {}

    public Long getRideId() { return rideId; }
    public void setRideId(Long rideId) { this.rideId = rideId; }

    @JsonProperty("rideId")
    public void setRideIdAlt(Long rideId) { this.rideId = rideId; }

    public Integer getRating() { return rating; }
    public void setRating(Integer rating) { this.rating = rating; }

    public String getReview() { return review; }
    public void setReview(String review) { this.review = review; }
}
