package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.math.BigDecimal;

public class CreateRideRequest {

    @JsonProperty("pickup_address")
    private String pickupAddress;

    @JsonProperty("drop_address")
    private String dropAddress;

    @JsonProperty("pickup_lat")
    private BigDecimal pickupLat;

    @JsonProperty("pickup_lng")
    private BigDecimal pickupLng;

    @JsonProperty("drop_lat")
    private BigDecimal dropLat;

    @JsonProperty("drop_lng")
    private BigDecimal dropLng;

    @JsonProperty("distance_km")
    private BigDecimal distanceKm;

    private BigDecimal fare;

    @JsonProperty("ride_type")
    private String rideType;

    public CreateRideRequest() {}

    public String getPickupAddress() { return pickupAddress; }
    public void setPickupAddress(String pickupAddress) { this.pickupAddress = pickupAddress; }

    @JsonProperty("pickupAddress")
    public void setPickupAddressAlt(String pickupAddress) { this.pickupAddress = pickupAddress; }

    public String getDropAddress() { return dropAddress; }
    public void setDropAddress(String dropAddress) { this.dropAddress = dropAddress; }

    @JsonProperty("dropAddress")
    public void setDropAddressAlt(String dropAddress) { this.dropAddress = dropAddress; }

    public BigDecimal getPickupLat() { return pickupLat; }
    public void setPickupLat(BigDecimal pickupLat) { this.pickupLat = pickupLat; }

    @JsonProperty("pickupLatitude")
    public void setPickupLatitude(BigDecimal pickupLat) { this.pickupLat = pickupLat; }

    public BigDecimal getPickupLng() { return pickupLng; }
    public void setPickupLng(BigDecimal pickupLng) { this.pickupLng = pickupLng; }

    @JsonProperty("pickupLongitude")
    public void setPickupLongitude(BigDecimal pickupLng) { this.pickupLng = pickupLng; }

    public BigDecimal getDropLat() { return dropLat; }
    public void setDropLat(BigDecimal dropLat) { this.dropLat = dropLat; }

    @JsonProperty("dropLatitude")
    public void setDropLatitude(BigDecimal dropLat) { this.dropLat = dropLat; }

    public BigDecimal getDropLng() { return dropLng; }
    public void setDropLng(BigDecimal dropLng) { this.dropLng = dropLng; }

    @JsonProperty("dropLongitude")
    public void setDropLongitude(BigDecimal dropLng) { this.dropLng = dropLng; }

    public BigDecimal getDistanceKm() { return distanceKm; }
    public void setDistanceKm(BigDecimal distanceKm) { this.distanceKm = distanceKm; }

    @JsonProperty("distanceKm")
    public void setDistanceKmAlt(BigDecimal distanceKm) { this.distanceKm = distanceKm; }

    public BigDecimal getFare() { return fare; }
    public void setFare(BigDecimal fare) { this.fare = fare; }

    public String getRideType() { return rideType; }
    public void setRideType(String rideType) { this.rideType = rideType; }

    @JsonProperty("rideType")
    public void setRideTypeAlt(String rideType) { this.rideType = rideType; }
}
