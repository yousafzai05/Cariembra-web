-- CariEmbra Database Schema
-- Created for the care connection platform

-- ===== DATABASE CREATION =====
CREATE DATABASE IF NOT EXISTS cariembra;
USE cariembra;

-- ===== ENUM TYPES =====
CREATE TABLE user_roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE service_categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    icon VARCHAR(50),
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE booking_status (
    id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE payment_status (
    id INT AUTO_INCREMENT PRIMARY KEY,
    status_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- ===== CORE TABLES =====
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    profile_picture_url VARCHAR(500),
    date_of_birth DATE,
    role_id INT NOT NULL,
    is_email_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES user_roles(id)
);

CREATE TABLE user_addresses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    address_line1 VARCHAR(255) NOT NULL,
    address_line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    zip_code VARCHAR(20) NOT NULL,
    country VARCHAR(100) DEFAULT 'United States',
    is_primary BOOLEAN DEFAULT FALSE,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===== SERVICE PROVIDER SPECIFIC TABLES =====
CREATE TABLE service_providers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    business_name VARCHAR(255),
    business_bio TEXT,
    years_of_experience INT,
    hourly_rate DECIMAL(10, 2),
    is_verified BOOLEAN DEFAULT FALSE,
    verification_document_url VARCHAR(500),
    verification_status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    total_earnings DECIMAL(12, 2) DEFAULT 0.00,
    average_rating DECIMAL(3, 2) DEFAULT 0.00,
    total_reviews INT DEFAULT 0,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE provider_services (
    id INT AUTO_INCREMENT PRIMARY KEY,
    provider_id INT NOT NULL,
    category_id INT NOT NULL,
    service_title VARCHAR(255) NOT NULL,
    service_description TEXT,
    base_price DECIMAL(10, 2) NOT NULL,
    price_type ENUM('hourly', 'fixed', 'session') DEFAULT 'hourly',
    duration_minutes INT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (provider_id) REFERENCES service_providers(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES service_categories(id)
);

CREATE TABLE provider_availability (
    id INT AUTO_INCREMENT PRIMARY KEY,
    provider_id INT NOT NULL,
    day_of_week ENUM('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday') NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (provider_id) REFERENCES service_providers(id) ON DELETE CASCADE
);

CREATE TABLE provider_documents (
    id INT AUTO_INCREMENT PRIMARY KEY,
    provider_id INT NOT NULL,
    document_type ENUM('license', 'certification', 'insurance', 'id_proof', 'other') NOT NULL,
    document_url VARCHAR(500) NOT NULL,
    document_name VARCHAR(255),
    verified BOOLEAN DEFAULT FALSE,
    verified_by INT,
    verified_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (provider_id) REFERENCES service_providers(id) ON DELETE CASCADE
);

-- ===== BOOKING & APPOINTMENT TABLES =====
CREATE TABLE bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_reference VARCHAR(20) UNIQUE NOT NULL,
    customer_id INT NOT NULL,
    provider_service_id INT NOT NULL,
    booking_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    status_id INT NOT NULL,
    special_instructions TEXT,
    service_address_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id),
    FOREIGN KEY (provider_service_id) REFERENCES provider_services(id),
    FOREIGN KEY (status_id) REFERENCES booking_status(id),
    FOREIGN KEY (service_address_id) REFERENCES user_addresses(id)
);

CREATE TABLE booking_status_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    status_id INT NOT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
    FOREIGN KEY (status_id) REFERENCES booking_status(id)
);

-- ===== PAYMENT TABLES =====
CREATE TABLE payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    payment_method ENUM('credit_card', 'debit_card', 'paypal', 'bank_transfer') NOT NULL,
    payment_status_id INT NOT NULL,
    transaction_id VARCHAR(255),
    payment_gateway_response TEXT,
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(id),
    FOREIGN KEY (payment_status_id) REFERENCES payment_status(id)
);

-- ===== REVIEWS & RATINGS =====
CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    rating TINYINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(255),
    comment TEXT,
    is_approved BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(id)
);

CREATE TABLE provider_ratings_summary (
    provider_id INT PRIMARY KEY,
    average_rating DECIMAL(3, 2) DEFAULT 0.00,
    total_ratings INT DEFAULT 0,
    five_star INT DEFAULT 0,
    four_star INT DEFAULT 0,
    three_star INT DEFAULT 0,
    two_star INT DEFAULT 0,
    one_star INT DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (provider_id) REFERENCES service_providers(id) ON DELETE CASCADE
);

-- ===== FAVORITES & PREFERENCES =====
CREATE TABLE customer_favorites (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    provider_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (provider_id) REFERENCES service_providers(id) ON DELETE CASCADE,
    UNIQUE KEY unique_favorite (customer_id, provider_id)
);

CREATE TABLE user_preferences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    preference_type VARCHAR(100) NOT NULL,
    preference_value TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===== MESSAGING SYSTEM =====
CREATE TABLE conversations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    provider_id INT NOT NULL,
    last_message_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id),
    FOREIGN KEY (provider_id) REFERENCES service_providers(id)
);

CREATE TABLE messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    conversation_id INT NOT NULL,
    sender_id INT NOT NULL,
    message_text TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id)
);

-- ===== NOTIFICATIONS =====
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    notification_type ENUM('booking', 'message', 'system', 'promotion') NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    related_entity_type VARCHAR(50),
    related_entity_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ===== ADMIN & SUPPORT TABLES =====
CREATE TABLE admin_users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('super_admin', 'admin', 'moderator') DEFAULT 'admin',
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE support_tickets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    subject VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    status ENUM('open', 'in_progress', 'resolved', 'closed') DEFAULT 'open',
    priority ENUM('low', 'medium', 'high', 'urgent') DEFAULT 'medium',
    assigned_to INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (assigned_to) REFERENCES admin_users(id)
);

-- ===== INSERT DEFAULT DATA =====
INSERT INTO user_roles (role_name, description) VALUES
('customer', 'Users seeking care services'),
('provider', 'Service providers offering care'),
('admin', 'Platform administrators');

INSERT INTO service_categories (name, icon, description) VALUES
('Home Care', '🏠', 'Compassionate in-home care services'),
('Therapy', '🧠', 'Mental health and wellness support'),
('Nursing', '💊', 'Professional medical care at home'),
('Companion', '🤝', 'Friendship and daily support'),
('Specialized', '🌟', 'Condition-specific care expertise'),
('Respite', '🌿', 'Temporary relief for caregivers'),
('Palliative', '🕊️', 'Comfort and dignity in care'),
('Recovery', '💪', 'Post-treatment support and rehab');

INSERT INTO booking_status (status_name, description) VALUES
('pending', 'Booking request sent, waiting for provider confirmation'),
('confirmed', 'Provider has confirmed the booking'),
('in_progress', 'Service is currently being provided'),
('completed', 'Service has been completed successfully'),
('cancelled', 'Booking was cancelled'),
('rejected', 'Provider rejected the booking request');

INSERT INTO payment_status (status_name, description) VALUES
('pending', 'Payment is pending'),
('completed', 'Payment has been completed successfully'),
('failed', 'Payment failed'),
('refunded', 'Payment has been refunded'),
('cancelled', 'Payment was cancelled');

-- ===== INDEXES FOR PERFORMANCE =====
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role_id);
CREATE INDEX idx_providers_verified ON service_providers(is_verified);
CREATE INDEX idx_providers_available ON service_providers(is_available);
CREATE INDEX idx_bookings_customer ON bookings(customer_id);
CREATE INDEX idx_bookings_provider_service ON bookings(provider_service_id);
CREATE INDEX idx_bookings_status ON bookings(status_id);
CREATE INDEX idx_bookings_date ON bookings(booking_date);
CREATE INDEX idx_reviews_booking ON reviews(booking_id);
CREATE INDEX idx_messages_conversation ON messages(conversation_id);
CREATE INDEX idx_messages_sender ON messages(sender_id);
CREATE INDEX idx_notifications_user ON notifications(user_id);
CREATE INDEX idx_notifications_read ON notifications(is_read);

-- ===== VIEWS FOR REPORTING =====
CREATE VIEW provider_performance AS
SELECT 
    sp.id,
    sp.business_name,
    u.full_name,
    sp.average_rating,
    sp.total_reviews,
    COUNT(b.id) as total_bookings,
    COALESCE(SUM(b.total_amount), 0) as total_earnings
FROM service_providers sp
JOIN users u ON sp.user_id = u.id
LEFT JOIN provider_services ps ON sp.id = ps.provider_id
LEFT JOIN bookings b ON ps.id = b.provider_service_id AND b.status_id = 4 -- completed
GROUP BY sp.id, sp.business_name, u.full_name, sp.average_rating, sp.total_reviews;

CREATE VIEW customer_activity AS
SELECT 
    u.id,
    u.full_name,
    u.email,
    COUNT(DISTINCT b.id) as total_bookings,
    COUNT(DISTINCT f.provider_id) as favorite_providers,
    MAX(b.created_at) as last_booking_date
FROM users u
LEFT JOIN bookings b ON u.id = b.customer_id
LEFT JOIN customer_favorites f ON u.id = f.customer_id
WHERE u.role_id = 1 -- customers
GROUP BY u.id, u.full_name, u.email;

-- ===== STORED PROCEDURES =====
DELIMITER //

CREATE PROCEDURE CalculateProviderRating(IN provider_id_param INT)
BEGIN
    DECLARE avg_rating DECIMAL(3,2);
    DECLARE total_count INT;
    DECLARE five_star_count INT;
    DECLARE four_star_count INT;
    DECLARE three_star_count INT;
    DECLARE two_star_count INT;
    DECLARE one_star_count INT;
    
    SELECT 
        AVG(r.rating),
        COUNT(r.id),
        SUM(CASE WHEN r.rating = 5 THEN 1 ELSE 0 END),
        SUM(CASE WHEN r.rating = 4 THEN 1 ELSE 0 END),
        SUM(CASE WHEN r.rating = 3 THEN 1 ELSE 0 END),
        SUM(CASE WHEN r.rating = 2 THEN 1 ELSE 0 END),
        SUM(CASE WHEN r.rating = 1 THEN 1 ELSE 0 END)
    INTO avg_rating, total_count, five_star_count, four_star_count, three_star_count, two_star_count, one_star_count
    FROM reviews r
    JOIN bookings b ON r.booking_id = b.id
    JOIN provider_services ps ON b.provider_service_id = ps.id
    WHERE ps.provider_id = provider_id_param;
    
    INSERT INTO provider_ratings_summary 
    (provider_id, average_rating, total_ratings, five_star, four_star, three_star, two_star, one_star)
    VALUES (provider_id_param, avg_rating, total_count, five_star_count, four_star_count, three_star_count, two_star_count, one_star_count)
    ON DUPLICATE KEY UPDATE
        average_rating = avg_rating,
        total_ratings = total_count,
        five_star = five_star_count,
        four_star = four_star_count,
        three_star = three_star_count,
        two_star = two_star_count,
        one_star = one_star_count,
        last_updated = CURRENT_TIMESTAMP;
        
    UPDATE service_providers 
    SET average_rating = avg_rating, 
        total_reviews = total_count,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = provider_id_param;
END//

DELIMITER ;

-- ===== TRIGGERS =====
DELIMITER //

CREATE TRIGGER after_review_insert
    AFTER INSERT ON reviews
    FOR EACH ROW
BEGIN
    DECLARE provider_id_val INT;
    
    SELECT ps.provider_id INTO provider_id_val
    FROM bookings b
    JOIN provider_services ps ON b.provider_service_id = ps.id
    WHERE b.id = NEW.booking_id;
    
    CALL CalculateProviderRating(provider_id_val);
END//

CREATE TRIGGER after_review_update
    AFTER UPDATE ON reviews
    FOR EACH ROW
BEGIN
    DECLARE provider_id_val INT;
    
    SELECT ps.provider_id INTO provider_id_val
    FROM bookings b
    JOIN provider_services ps ON b.provider_service_id = ps.id
    WHERE b.id = NEW.booking_id;
    
    CALL CalculateProviderRating(provider_id_val);
END//

DELIMITER ;

-- Display success message
SELECT 'CariEmbra database schema created successfully!' as message;