-- Run this file once in MySQL before starting the project
-- mysql -u root -p < database.sql

CREATE DATABASE IF NOT EXISTS rentease_db;
USE rentease_db;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    phone VARCHAR(15),
    role VARCHAR(20) NOT NULL
);

CREATE TABLE properties (
    property_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    property_type VARCHAR(30),
    location VARCHAR(150),
    city VARCHAR(60),
    state VARCHAR(60),
    monthly_rent DOUBLE,
    security_deposit DOUBLE,
    rental_type VARCHAR(30),
    bedrooms INT,
    bathrooms INT,
    area INT,
    furnished_status VARCHAR(30),
    available_from DATE,
    image_url VARCHAR(500),
    status VARCHAR(20) DEFAULT 'AVAILABLE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (owner_id) REFERENCES users(user_id)
);

CREATE TABLE saved_properties (
    saved_id INT AUTO_INCREMENT PRIMARY KEY,
    renter_id INT NOT NULL,
    property_id INT NOT NULL,
    saved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (renter_id, property_id),
    FOREIGN KEY (renter_id) REFERENCES users(user_id),
    FOREIGN KEY (property_id) REFERENCES properties(property_id)
);

CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    property_id INT NOT NULL,
    renter_id INT NOT NULL,
    owner_id INT NOT NULL,
    booking_date DATE,
    move_in_date DATE,
    move_out_date DATE,
    total_amount DOUBLE,
    booking_status VARCHAR(20) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (property_id) REFERENCES properties(property_id),
    FOREIGN KEY (renter_id) REFERENCES users(user_id),
    FOREIGN KEY (owner_id) REFERENCES users(user_id)
);

CREATE TABLE lease_agreements (
    lease_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT,
    property_id INT NOT NULL,
    renter_id INT NOT NULL,
    owner_id INT NOT NULL,
    agreement_number VARCHAR(30),
    lease_start_date DATE,
    lease_end_date DATE,
    monthly_rent DOUBLE,
    security_deposit DOUBLE,
    agreement_status VARCHAR(20),
    terms TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (property_id) REFERENCES properties(property_id),
    FOREIGN KEY (renter_id) REFERENCES users(user_id),
    FOREIGN KEY (owner_id) REFERENCES users(user_id)
);

CREATE TABLE conversations (
    conversation_id INT AUTO_INCREMENT PRIMARY KEY,
    renter_id INT NOT NULL,
    owner_id INT NOT NULL,
    property_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_message_at TIMESTAMP NULL,
    FOREIGN KEY (renter_id) REFERENCES users(user_id),
    FOREIGN KEY (owner_id) REFERENCES users(user_id),
    FOREIGN KEY (property_id) REFERENCES properties(property_id)
);

CREATE TABLE messages (
    message_id INT AUTO_INCREMENT PRIMARY KEY,
    conversation_id INT NOT NULL,
    sender_id INT NOT NULL,
    receiver_id INT NOT NULL,
    property_id INT NOT NULL,
    message TEXT NOT NULL,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (conversation_id) REFERENCES conversations(conversation_id),
    FOREIGN KEY (sender_id) REFERENCES users(user_id),
    FOREIGN KEY (receiver_id) REFERENCES users(user_id),
    FOREIGN KEY (property_id) REFERENCES properties(property_id)
);

-- some sample data for testing (passwords of owner and renter are 1234)
INSERT INTO users (full_name, email, phone, password, role) VALUES
('Sandesh Kumar', 'sandesh@example.com', '9876543210', '1234', 'OWNER'),
('Sanvi Singhal', 'sanvi@example.com', '9123456780', '1234', 'RENTER');

-- admin cannot register from the website, so it is inserted here (password is admin123)
-- if you already created the database earlier, just run this one insert:
INSERT INTO users (full_name, email, phone, password, role) VALUES
('Admin', 'admin@rentease.com', '9000000000', 'admin123', 'ADMIN');

INSERT INTO properties (owner_id, title, description, property_type, location, city, state, monthly_rent, security_deposit, rental_type, bedrooms, bathrooms, area, furnished_status, available_from, image_url, status) VALUES
(1, '3 BHK Luxury Apartment', 'Spacious 3 BHK in a gated society with 24x7 security and lift.', 'Apartment', 'Gaur City 1', 'Greater Noida', 'Uttar Pradesh', 28000, 56000, 'Long term', 3, 2, 1450, 'Semi furnished', '2026-12-01', 'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?w=600', 'AVAILABLE'),
(1, 'Modern Studio near Knowledge Park', 'Fully furnished studio, good for students.', 'Studio', 'Knowledge Park 3', 'Greater Noida', 'Uttar Pradesh', 9500, 19000, 'Long term', 1, 1, 450, 'Furnished', '2026-12-05', 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=600', 'AVAILABLE'),
(1, '2 BHK Independent House', 'Independent house with parking and small garden.', 'House', 'Pari Chowk', 'Greater Noida', 'Uttar Pradesh', 18000, 36000, 'Long term', 2, 2, 1100, 'Unfurnished', '2026-12-10', 'https://images.unsplash.com/photo-1568605114967-8130f3a36994?w=600', 'AVAILABLE');
