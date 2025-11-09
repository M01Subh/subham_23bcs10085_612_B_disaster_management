-- ============================================================================
-- Disaster Management & Emergency Response System
-- Database Schema and Initial Data
-- LOGIN: Phone Number Based Authentication
-- SMS ALERTS: Twilio Integration for Nearby Disasters
-- ============================================================================

-- Create Database
CREATE DATABASE IF NOT EXISTS disaster_management;
USE disaster_management;

-- Drop existing tables if they exist (for clean setup)
DROP TABLE IF EXISTS alerts;
DROP TABLE IF EXISTS help_requests;
DROP TABLE IF EXISTS disasters;
DROP TABLE IF EXISTS rescue_teams;
DROP TABLE IF EXISTS resources;
DROP TABLE IF EXISTS users;

-- ============================================================================
-- TABLE: users
-- Stores user accounts for Admin, Rescue Teams, and Citizens
-- PRIMARY LOGIN: Phone Number (instead of email)
-- ============================================================================
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'rescue', 'citizen') NOT NULL,
    email VARCHAR(255),
    team_id VARCHAR(50),
    latitude DECIMAL(10, 7),
    longitude DECIMAL(10, 7),
    location VARCHAR(255),
    receive_alerts BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_phone (phone),
    INDEX idx_role (role),
    INDEX idx_location (latitude, longitude)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: rescue_teams
-- Manages rescue team information and their current status
-- ============================================================================
CREATE TABLE rescue_teams (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    members INT NOT NULL,
    location VARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    status ENUM('IDLE', 'ASSIGNED', 'EN_ROUTE', 'ON_SITE', 'IN_PROGRESS', 'COMPLETED') DEFAULT 'IDLE',
    assigned_disaster_id INT,
    contact VARCHAR(20) NOT NULL,
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: disasters
-- Tracks all disaster incidents and their status
-- ============================================================================
CREATE TABLE disasters (
    id INT PRIMARY KEY AUTO_INCREMENT,
    type ENUM('Flood', 'Earthquake', 'Fire', 'Cyclone', 'Landslide', 'Tsunami') NOT NULL,
    location VARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL,
    status ENUM('Active', 'Team Assigned', 'In Progress', 'Resolved') DEFAULT 'Active',
    description TEXT,
    affected_people INT DEFAULT 0,
    alert_radius_km INT DEFAULT 5,
    reported_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    assigned_team_id VARCHAR(50),
    sms_sent BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (assigned_team_id) REFERENCES rescue_teams(id) ON DELETE SET NULL,
    INDEX idx_status (status),
    INDEX idx_severity (severity),
    INDEX idx_type (type),
    INDEX idx_location (latitude, longitude)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Update rescue_teams foreign key
ALTER TABLE rescue_teams
    ADD FOREIGN KEY (assigned_disaster_id) REFERENCES disasters(id) ON DELETE SET NULL;

-- ============================================================================
-- TABLE: help_requests
-- Stores emergency help requests from citizens
-- ============================================================================
CREATE TABLE help_requests (
    id INT PRIMARY KEY AUTO_INCREMENT,
    citizen_name VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    location VARCHAR(255) NOT NULL,
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(10, 7) NOT NULL,
    description TEXT NOT NULL,
    status ENUM('Pending', 'Assigned', 'Resolved') DEFAULT 'Pending',
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_timestamp (timestamp)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: resources
-- Tracks available emergency resources and inventory
-- ============================================================================
CREATE TABLE resources (
    id INT PRIMARY KEY AUTO_INCREMENT,
    type ENUM('Ambulance', 'Food', 'Medical Kit', 'Shelter', 'Water') NOT NULL,
    quantity INT NOT NULL,
    location VARCHAR(255) NOT NULL,
    available BOOLEAN DEFAULT TRUE,
    INDEX idx_type (type),
    INDEX idx_available (available)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: alerts
-- System-wide alert notifications
-- ============================================================================
CREATE TABLE alerts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    message TEXT NOT NULL,
    type ENUM('danger', 'warning', 'info', 'success') NOT NULL,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_read BOOLEAN DEFAULT FALSE,
    INDEX idx_read (is_read),
    INDEX idx_type (type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- TABLE: sms_log
-- Tracks all SMS sent for debugging and auditing
-- ============================================================================
CREATE TABLE sms_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    phone VARCHAR(20) NOT NULL,
    message TEXT NOT NULL,
    disaster_id INT,
    status ENUM('sent', 'failed', 'pending') DEFAULT 'pending',
    twilio_sid VARCHAR(100),
    error_message TEXT,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_phone (phone),
    INDEX idx_disaster (disaster_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- INITIAL DATA: Sample Users for Testing (Phone-based Login)
-- Note: Passwords are stored in plain text as configured
-- ============================================================================

-- Admin Users (with location for testing nearby alerts)
INSERT INTO users (name, phone, password, role, email, latitude, longitude, location, receive_alerts) VALUES
('System Administrator', '+917302204871', 'admin123', 'admin', 'admin@disaster.com', 30.7333, 76.7794, 'Chandigarh City Center', TRUE),
('Admin User Two', '+917302204872', 'admin456', 'admin', 'admin2@disaster.com', 28.6139, 77.2090, 'Delhi Central', TRUE);

-- Rescue Team Users
INSERT INTO users (name, phone, password, role, email, team_id, latitude, longitude, location, receive_alerts) VALUES
('Rescue Team Leader', '+919876543210', 'rescue123', 'rescue', 'rescue@disaster.com', 'RT001', 30.7333, 76.7794, 'RT001 Base', TRUE),
('Rescue Member Alpha', '+919876543211', 'alpha123', 'rescue', 'alpha@rescue.com', 'RT001', 30.7400, 76.7850, 'RT002 Base', TRUE),
('Rescue Member Beta', '+919876543212', 'beta123', 'rescue', 'beta@rescue.com', 'RT002', 31.1048, 77.1734, 'RT003 Base', TRUE),
('Rescue Member Gamma', '+919876543213', 'gamma123', 'rescue', 'gamma@rescue.com', 'RT003', 30.7200, 76.7650, 'RT004 Base', TRUE),
('Emergency Medical Lead', '+919876543214', 'medical123', 'rescue', 'medical@rescue.com', 'RT004', 28.7041, 77.1025, 'Medical Center', TRUE);

-- Citizen Users (with various locations for proximity testing)
INSERT INTO users (name, phone, password, role, email, latitude, longitude, location, receive_alerts) VALUES
('John Citizen', '+919999000001', 'citizen123', 'citizen', 'citizen@disaster.com', 30.7280, 76.7750, 'Sector 17, Chandigarh', TRUE),
('Mary Johnson', '+919999000002', 'mary123', 'citizen', 'mary@citizen.com', 30.7350, 76.7820, 'Sector 21, Chandigarh', TRUE),
('Robert Smith', '+919999000003', 'robert123', 'citizen', 'robert@citizen.com', 30.7200, 76.7650, 'Sector 9, Chandigarh', TRUE),
('Sarah Williams', '+919999000004', 'sarah123', 'citizen', 'sarah@citizen.com', 31.1020, 77.1700, 'Shimla Town', TRUE),
('Amit Patel', '+919999000005', 'amit123', 'citizen', 'amit@citizen.com', 28.6200, 77.2100, 'Connaught Place, Delhi', TRUE),
('Priya Sharma', '+919999000006', 'priya123', 'citizen', 'priya@citizen.com', 28.6100, 77.2000, 'Karol Bagh, Delhi', TRUE),
('Rajesh Kumar', '+919999000007', 'rajesh123', 'citizen', 'rajesh@citizen.com', 30.7400, 76.7900, 'Industrial Area, Chandigarh', TRUE),
('Sunita Verma', '+919999000008', 'sunita123', 'citizen', 'sunita@citizen.com', 30.7250, 76.7700, 'Sector 22, Chandigarh', TRUE);

-- ============================================================================
-- INITIAL DATA: Rescue Teams
-- ============================================================================

INSERT INTO rescue_teams (id, name, members, location, latitude, longitude, status, contact) VALUES
('RT001', 'Alpha Rescue Squad', 12, 'City Center', 30.7333, 76.7794, 'IDLE', '+919876543210'),
('RT002', 'Fire Response Team Beta', 8, 'Industrial Area', 30.7400, 76.7850, 'IDLE', '+919876543211'),
('RT003', 'Mountain Rescue Unit', 10, 'Base Station', 31.1048, 77.1734, 'IDLE', '+919876543212'),
('RT004', 'Emergency Medical Team', 6, 'City Hospital', 30.7200, 76.7650, 'IDLE', '+919876543213'),
('RT005', 'Coastal Guard Team', 15, 'Port Area', 28.7041, 77.1025, 'IDLE', '+919876543214'),
('RT006', 'Special Response Unit', 9, 'Command Center', 30.7200, 76.7900, 'IDLE', '+919876543215');

-- ============================================================================
-- INITIAL DATA: Emergency Resources
-- ============================================================================

INSERT INTO resources (type, quantity, location, available) VALUES
('Ambulance', 5, 'City Hospital', TRUE),
('Food', 1000, 'Relief Center A', TRUE),
('Medical Kit', 150, 'Emergency Depot 1', TRUE),
('Shelter', 20, 'Community Center North', TRUE),
('Water', 5000, 'Relief Center A', TRUE),
('Ambulance', 3, 'District Hospital', TRUE),
('Food', 800, 'Relief Center B', TRUE),
('Medical Kit', 100, 'Emergency Depot 2', TRUE),
('Shelter', 15, 'Community Center South', TRUE),
('Water', 3000, 'Relief Center B', TRUE),
('Ambulance', 2, 'Rural Health Center', TRUE),
('Medical Kit', 75, 'Mobile Medical Unit', TRUE);

-- ============================================================================
-- INITIAL DATA: Sample Disasters (for testing SMS alerts)
-- ============================================================================

INSERT INTO disasters (type, location, latitude, longitude, severity, status, description, affected_people, alert_radius_km, assigned_team_id) VALUES
('Flood', 'Rajpur District', 30.3165, 78.0322, 'High', 'Active', 'Heavy monsoon rains causing flooding in residential areas. Water levels rising rapidly.', 250, 10, NULL),
('Earthquake', 'Shimla Region', 31.1048, 77.1734, 'Critical', 'Team Assigned', 'Magnitude 6.5 earthquake detected. Multiple building collapses reported.', 1200, 15, 'RT003'),
('Fire', 'Industrial Zone B', 30.7400, 76.7850, 'Medium', 'In Progress', 'Factory fire spreading to adjacent warehouses. Toxic fumes detected.', 45, 5, 'RT002');

-- Update rescue teams with their assigned disasters
UPDATE rescue_teams SET assigned_disaster_id = 2, status = 'ASSIGNED' WHERE id = 'RT003';
UPDATE rescue_teams SET assigned_disaster_id = 3, status = 'EN_ROUTE' WHERE id = 'RT002';

-- ============================================================================
-- INITIAL DATA: Sample Help Requests
-- ============================================================================

INSERT INTO help_requests (citizen_name, phone, location, latitude, longitude, description, status) VALUES
('Ramesh Kumar', '+919988776655', 'Green Park Colony', 30.7280, 76.7750, 'Trapped on second floor, water level rising. Need immediate rescue.', 'Pending'),
('Priya Sharma', '+919876543298', 'Sector 21 Main Road', 30.7350, 76.7820, 'Elderly parents need medical assistance and evacuation.', 'Pending'),
('Amit Patel', '+919123456789', 'Lake View Apartments', 31.1020, 77.1700, 'Building damaged, multiple people injured. Need ambulance urgently.', 'Assigned'),
('Sunita Verma', '+919234567890', 'Factory Road', 30.7420, 76.7860, 'Smoke inhalation, need immediate medical help.', 'Pending');

-- ============================================================================
-- INITIAL DATA: Sample Alerts
-- ============================================================================

INSERT INTO alerts (message, type, timestamp) VALUES
('Flash flood warning issued for Rajpur District. Residents advised to move to higher ground.', 'danger', NOW()),
('Rescue operations in progress at Shimla. Citizens are advised to stay indoors.', 'warning', NOW()),
('Emergency services are on high alert. Report any emergencies immediately.', 'info', NOW()),
('All rescue teams have been deployed. Response time estimated at 15-20 minutes.', 'info', NOW());

-- ============================================================================
-- DATABASE PERMISSIONS
-- Grant appropriate privileges (adjust credentials as needed)
-- ============================================================================

-- For root user (development)
GRANT ALL PRIVILEGES ON disaster_management.* TO 'root'@'localhost';

-- For production, create dedicated user:
-- CREATE USER 'disaster_app'@'localhost' IDENTIFIED BY 'secure_password';
-- GRANT SELECT, INSERT, UPDATE, DELETE ON disaster_management.* TO 'disaster_app'@'localhost';

FLUSH PRIVILEGES;

-- ============================================================================
-- STORED PROCEDURE: Get Users Within Radius of Disaster
-- Used for sending SMS alerts to nearby users
-- ============================================================================

DELIMITER $$

CREATE PROCEDURE GetUsersNearDisaster(
    IN disaster_lat DECIMAL(10, 7),
    IN disaster_lng DECIMAL(10, 7),
    IN radius_km INT
)
BEGIN
    -- Calculate distance using Haversine formula (approximate)
    -- Returns users within the specified radius
    SELECT 
        id,
        name,
        phone,
        email,
        role,
        latitude,
        longitude,
        location,
        (
            6371 * acos(
                cos(radians(disaster_lat)) 
                * cos(radians(latitude)) 
                * cos(radians(longitude) - radians(disaster_lng)) 
                + sin(radians(disaster_lat)) 
                * sin(radians(latitude))
            )
        ) AS distance_km
    FROM users
    WHERE 
        receive_alerts = TRUE
        AND latitude IS NOT NULL 
        AND longitude IS NOT NULL
        AND (
            6371 * acos(
                cos(radians(disaster_lat)) 
                * cos(radians(latitude)) 
                * cos(radians(longitude) - radians(disaster_lng)) 
                + sin(radians(disaster_lat)) 
                * sin(radians(latitude))
            )
        ) <= radius_km
    ORDER BY distance_km ASC;
END$$

DELIMITER ;

-- ============================================================================
-- VERIFICATION QUERIES
-- Run these to verify the setup
-- ============================================================================

-- Check user accounts (phone-based)
-- SELECT id, name, phone, role, location FROM users;

-- Check rescue teams
-- SELECT id, name, status, location FROM rescue_teams;

-- Check resources
-- SELECT type, SUM(quantity) as total FROM resources WHERE available = TRUE GROUP BY type;

-- Check active disasters
-- SELECT id, type, severity, status, location FROM disasters WHERE status != 'Resolved';

-- Check pending help requests
-- SELECT id, citizen_name, phone, location, status FROM help_requests WHERE status = 'Pending';

-- Test proximity search (users within 10km of Chandigarh city center)
-- CALL GetUsersNearDisaster(30.7333, 76.7794, 10);

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================
