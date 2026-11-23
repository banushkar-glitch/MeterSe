package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class CustomerLoginRequest {
    private Object phone;
    private String password;

    public CustomerLoginRequest() {}

    public String getPhone() {
        return phone != null ? phone.toString().trim() : null;
    }

    public void setPhone(Object phone) {
        this.phone = phone;
    }

    @JsonProperty("phoneNumber")
    public void setPhoneNumber(Object phoneNumber) {
        this.phone = phoneNumber;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}
