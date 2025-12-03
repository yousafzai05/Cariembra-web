-- SIMPLIFIED CariEmbra Schema (Without Stored Procedures)
-- Created for easier setup

-- ===== CREATE DATABASE =====
CREATE DATABASE IF NOT EXISTS cariembra;
USE cariembra;

-- ===== BASIC TABLES =====
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    profile_picture_url VARCHAR(500),
    role ENUM('customer', 'provider', 'admin') DEFAULT 'customer',
    is_email_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS service_categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    icon VARCHAR(50),
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS service_providers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    business_name VARCHAR(255),
    business_bio TEXT,
    hourly_rate DECIMAL(10, 2),
    is_verified BOOLEAN DEFAULT FALSE,
    average_rating DECIMAL(3, 2) DEFAULT 0.00,
    total_reviews INT DEFAULT 0,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS provider_services (
    id INT AUTO_INCREMENT PRIMARY KEY,
    provider_id INT NOT NULL,
    category_id INT,
    service_title VARCHAR(255) NOT NULL,
    service_description TEXT,
    base_price DECIMAL(10, 2) NOT NULL,
    price_type ENUM('hourly', 'fixed', 'session') DEFAULT 'hourly',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (provider_id) REFERENCES service_providers(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_reference VARCHAR(20) UNIQUE NOT NULL,
    customer_id INT NOT NULL,
    provider_service_id INT NOT NULL,
    booking_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'confirmed', 'in_progress', 'completed', 'cancelled', 'rejected') DEFAULT 'pending',
    special_instructions TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id),
    FOREIGN KEY (provider_service_id) REFERENCES provider_services(id)
);

CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    rating TINYINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(255),
    comment TEXT,
    is_approved BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(id)
);

-- ===== INSERT SAMPLE DATA =====
INSERT INTO service_categories (name, icon, description) VALUES
('Home Care', '🏠', 'Compassionate in-home care services'),
('Therapy', '🧠', 'Mental health and wellness support'),
('Nursing', '💊', 'Professional medical care at home'),
('Companion', '🤝', 'Friendship and daily support'),
('Specialized', '🌟', 'Condition-specific care expertise');

INSERT INTO users (email, password_hash, full_name, phone_number, role, is_email_verified) VALUES
('customer@cariembra.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'John Smith', '555-123-4567', 'customer', TRUE),
('provider@cariembra.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Sarah Johnson', '555-987-6543', 'provider', TRUE),
('admin@cariembra.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin User', '555-000-0000', 'admin', TRUE);

INSERT INTO service_providers (user_id, business_name, business_bio, hourly_rate, is_verified, average_rating, total_reviews) VALUES
(2, 'Compassionate Care Inc.', 'Specialized in dementia care with 10+ years experience. We provide compassionate, personalized care for your loved ones.', 25.00, TRUE, 4.8, 127),
(3, 'Admin Care Services', 'Premium care services managed directly by our platform administrators.', 30.00, TRUE, 4.9, 45);

INSERT INTO provider_services (provider_id, category_id, service_title, service_description, base_price) VALUES
(1, 1, 'Elderly Home Care', 'Daily assistance and companionship for elderly clients', 25.00),
(1, 3, 'Medical Nursing', 'Professional medical care and medication management', 30.00),
(2, 4, 'Companion Services', 'Friendship and daily activity support', 22.00);

-- Create booking reference function
DELIMITER $$
CREATE FUNCTION generate_booking_ref() RETURNS VARCHAR(20)
BEGIN
    DECLARE ref VARCHAR(20);
    SET ref = CONCAT('CE', DATE_FORMAT(NOW(), '%y%m%d'), LPAD(FLOOR(RAND() * 10000), 4, '0'));
    RETURN ref;
END$$
DELIMITER ;

-- Create sample booking
INSERT INTO bookings (booking_reference, customer_id, provider_service_id, booking_date, start_time, end_time, total_amount, status) VALUES
(generate_booking_ref(), 1, 1, CURDATE(), '10:00:00', '12:00:00', 50.00, 'completed'),
(generate_booking_ref(), 1, 2, DATE_ADD(CURDATE(), INTERVAL 7 DAY), '14:00:00', '16:00:00', 60.00, 'confirmed');

-- Create sample review
INSERT INTO reviews (booking_id, rating, title, comment) VALUES
(1, 5, 'Excellent Care!', 'Sarah was amazing with my mother. Very professional and caring.');

SELECT '✅ Simplified CariEmbra database created successfully!' as message;