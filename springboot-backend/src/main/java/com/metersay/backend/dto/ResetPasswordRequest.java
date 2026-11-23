package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class ResetPasswordRequest {

    private Object phone;

    @JsonProperty("new_password")
    private String newPassword;

    public ResetPasswordRequest() {}

    public String getPhone() {
        return phone != null ? phone.toString().trim() : null;
    }

    public void setPhone(Object phone) {
        this.phone = phone;
    }

    public String getNewPassword() {
        return newPassword;
    }

    public void setNewPassword(String newPassword) {
        this.newPassword = newPassword;
    }
}

