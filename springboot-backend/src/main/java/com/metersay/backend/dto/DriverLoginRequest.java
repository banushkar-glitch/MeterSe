package com.metersay.backend.dto;

public class DriverLoginRequest {
    private Object phone;
    private String password;

    public DriverLoginRequest() {}

    public String getPhone() {
        return phone != null ? phone.toString().trim() : null;
    }

    public void setPhone(Object phone) {
        this.phone = phone;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}

