package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class SubscribeRequest {

    @JsonProperty("plan_id")
    private Long planId;

    public SubscribeRequest() {}

    public Long getPlanId() { return planId; }
    public void setPlanId(Long planId) { this.planId = planId; }
}

