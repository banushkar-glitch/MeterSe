-- Schema initialization for MeterSay Database: meterssay

CREATE TABLE IF NOT EXISTS drivers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    phone VARCHAR(50) UNIQUE,
    password VARCHAR(255),
    date_of_birth DATE,
    birth_date DATE,
    batch_number VARCHAR(100),
    batch_no VARCHAR(100),
    vehicle_type VARCHAR(50),
    vehicle_number VARCHAR(50),
    gender VARCHAR(20),
    criminal_record BOOLEAN DEFAULT FALSE,
    is_terms_accepted BOOLEAN DEFAULT FALSE,
    is_online BOOLEAN DEFAULT FALSE,
    today_earnings NUMERIC DEFAULT 0,
    total_rides INT DEFAULT 0,
    language VARCHAR(30) DEFAULT 'ENGLISH',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    phone VARCHAR(50) UNIQUE,
    email VARCHAR(100),
    password VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS driver_documents (
    id SERIAL PRIMARY KEY,
    driver_id INT REFERENCES drivers(id) ON DELETE CASCADE,
    license_front VARCHAR(255),
    license_back VARCHAR(255),
    rc_front VARCHAR(255),
    vehicle_photo VARCHAR(255),
    aadhaar_front VARCHAR(255),
    aadhaar_back VARCHAR(255),
    selfie_photo VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS rides (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id) ON DELETE SET NULL,
    driver_id INT REFERENCES drivers(id) ON DELETE SET NULL,
    pickup_address TEXT,
    drop_address TEXT,
    pickup_lat NUMERIC,
    pickup_lng NUMERIC,
    drop_lat NUMERIC,
    drop_lng NUMERIC,
    distance_km NUMERIC,
    fare NUMERIC,
    ride_type VARCHAR(50),
    otp VARCHAR(10),
    status VARCHAR(50) DEFAULT 'searching',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    end_time TIMESTAMP
);

CREATE TABLE IF NOT EXISTS ride_rejections (
    id SERIAL PRIMARY KEY,
    ride_id INT REFERENCES rides(id) ON DELETE CASCADE,
    driver_id INT REFERENCES drivers(id) ON DELETE CASCADE,
    rejection_reason TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS plans (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price NUMERIC,
    duration_hours INT,
    description TEXT
);

CREATE TABLE IF NOT EXISTS driver_subscriptions (
    id SERIAL PRIMARY KEY,
    driver_id INT REFERENCES drivers(id) ON DELETE CASCADE,
    plan_id INT REFERENCES plans(id) ON DELETE CASCADE,
    start_time TIMESTAMP,
    end_time TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    driver_id INT REFERENCES drivers(id) ON DELETE CASCADE,
    title VARCHAR(255),
    message TEXT,
    type VARCHAR(50),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS support_chats (
    id SERIAL PRIMARY KEY,
    driver_id INT REFERENCES drivers(id) ON DELETE CASCADE,
    sender VARCHAR(50),
    message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seed basic plans if empty
INSERT INTO plans (name, price, duration_hours, description)
SELECT 'Daily Pass', 49.00, 24, 'Access for 24 hours of unlimited rides'
WHERE NOT EXISTS (SELECT 1 FROM plans WHERE name = 'Daily Pass');

INSERT INTO plans (name, price, duration_hours, description)
SELECT 'Weekly Pass', 299.00, 168, 'Access for 7 days of unlimited rides'
WHERE NOT EXISTS (SELECT 1 FROM plans WHERE name = 'Weekly Pass');

INSERT INTO plans (name, price, duration_hours, description)
SELECT 'Monthly Pass', 999.00, 720, 'Access for 30 days of unlimited rides'
WHERE NOT EXISTS (SELECT 1 FROM plans WHERE name = 'Monthly Pass');

