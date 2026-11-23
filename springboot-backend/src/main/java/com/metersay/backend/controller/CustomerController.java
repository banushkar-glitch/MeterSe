package com.metersay.backend.controller;

import com.metersay.backend.config.JwtUtils;
import com.metersay.backend.dto.CustomerLoginRequest;
import com.metersay.backend.dto.CustomerRegisterRequest;
import com.metersay.backend.dto.CustomerUpdateRequest;
import com.metersay.backend.entity.Customer;
import com.metersay.backend.repository.CustomerRepository;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping({"/api/customer", "/api/auth"})
public class CustomerController {

    @Autowired
    private CustomerRepository customerRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private JwtUtils jwtUtils;

    // ✅ Customer Register
    @PostMapping("/register")
    public ResponseEntity<?> registerCustomer(@RequestBody CustomerRegisterRequest req) {
        try {
            String name = req.getName();
            String phone = req.getPhone();
            String password = req.getPassword();

            if (name == null || phone == null || password == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Name, phone and password are required"));
            }

            phone = phone.trim();
            Optional<Customer> existingOpt = customerRepository.findByPhone(phone);
            Customer customer;
            if (existingOpt.isPresent()) {
                customer = existingOpt.get();
                customer.setName(name.trim());
                customer.setPassword(passwordEncoder.encode(password.trim()));
                if (req.getEmail() != null) customer.setEmail(req.getEmail().trim());
            } else {
                customer = new Customer();
                customer.setName(name.trim());
                customer.setPhone(phone);
                customer.setEmail(req.getEmail() != null ? req.getEmail().trim() : null);
                customer.setPassword(passwordEncoder.encode(password.trim()));
            }

            Customer saved = customerRepository.save(customer);
            String token = jwtUtils.generateToken(saved.getId());

            Map<String, Object> res = new java.util.HashMap<>();
            res.put("success", true);
            res.put("message", "Registration successful");
            res.put("token", token);
            res.put("id", saved.getId());
            res.put("name", saved.getName());
            res.put("phoneNumber", saved.getPhone());
            res.put("role", "CUSTOMER");
            res.put("data", saved);

            return ResponseEntity.ok(res);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Customer Login
    @PostMapping("/login")
    public ResponseEntity<?> loginCustomer(@RequestBody CustomerLoginRequest req) {
        try {
            String phone = req.getPhone();
            if (phone == null || req.getPassword() == null) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Phone and password required"));
            }

            Optional<Customer> customerOpt = customerRepository.findByPhone(phone.trim());
            if (customerOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Customer not found"));
            }

            Customer customer = customerOpt.get();
            if (!passwordEncoder.matches(req.getPassword().trim(), customer.getPassword())) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST)
                        .body(Map.of("message", "Invalid password"));
            }

            String token = jwtUtils.generateToken(customer.getId());

            Map<String, Object> res = new java.util.HashMap<>();
            res.put("success", true);
            res.put("message", "Login successful");
            res.put("token", token);
            res.put("id", customer.getId());
            res.put("name", customer.getName());
            res.put("phoneNumber", customer.getPhone());
            res.put("role", "CUSTOMER");
            res.put("data", customer);

            return ResponseEntity.ok(res);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Customer Profile
    @GetMapping({"/profile", "/me"})
    public ResponseEntity<?> getCustomerProfile(HttpServletRequest request) {
        try {
            Long customerId = (Long) request.getAttribute("userId");
            if (customerId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            Optional<Customer> customerOpt = customerRepository.findById(customerId);
            if (customerOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("message", "Customer not found"));
            }

            Customer customer = customerOpt.get();
            Map<String, Object> data = new java.util.HashMap<>();
            data.put("id", customer.getId());
            data.put("name", customer.getName());
            data.put("phone", customer.getPhone());
            data.put("phoneNumber", customer.getPhone());
            data.put("email", customer.getEmail());
            data.put("role", "CUSTOMER");

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "data", data
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }

    // ✅ Customer Logout
    @PostMapping("/logout")
    public ResponseEntity<?> logoutCustomer() {
        return ResponseEntity.ok(Map.of(
                "success", true,
                "message", "Logout successful"
        ));
    }

    // ✅ Customer Update Profile
    @PostMapping("/update-profile")
    public ResponseEntity<?> updateProfile(HttpServletRequest request,
                                          @RequestBody CustomerUpdateRequest req) {
        try {
            Long customerId = (Long) request.getAttribute("userId");
            if (customerId == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(Map.of("message", "Invalid token"));
            }

            Optional<Customer> customerOpt = customerRepository.findById(customerId);
            if (customerOpt.isEmpty()) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND)
                        .body(Map.of("message", "Customer not found"));
            }

            Customer customer = customerOpt.get();
            if (req.getName() != null) customer.setName(req.getName().trim());
            if (req.getPhone() != null) customer.setPhone(req.getPhone().trim());
            if (req.getEmail() != null) customer.setEmail(req.getEmail().trim());

            Customer updated = customerRepository.save(customer);

            return ResponseEntity.ok(Map.of(
                    "success", true,
                    "message", "Profile updated successfully",
                    "data", updated
            ));
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("error", e.getMessage()));
        }
    }
}

