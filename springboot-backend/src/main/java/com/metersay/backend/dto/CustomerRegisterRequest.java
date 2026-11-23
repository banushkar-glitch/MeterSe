package com.metersay.backend.dto;

import com.fasterxml.jackson.annotation.JsonProperty;

public class CustomerRegisterRequest {
    private String name;
    private String phone;
    private String email;
    private String password;

    public CustomerRegisterRequest() {}

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    @JsonProperty("phoneNumber")
    public void setPhoneNumber(String phoneNumber) { this.phone = phoneNumber; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
}
