package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class UpdateStatusRequest {

    @JsonProperty("is_online")
    private Boolean isOnline;

    public UpdateStatusRequest() {}

    public Boolean getIsOnline() {
        return isOnline;
    }

    public void setIsOnline(Boolean isOnline) {
        this.isOnline = isOnline;
    }
}

