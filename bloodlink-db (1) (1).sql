CREATE DATABASE bloodlink123;
USE bloodlink123;

CREATE TABLE Users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    password VARCHAR(255) NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    location VARCHAR(100) NOT NULL,
    gender ENUM('male', 'female', 'prefer_not_to_say') DEFAULT NULL,
    role ENUM('donor') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notifications_enabled TINYINT(1) DEFAULT 1,
    last_donation DATE DEFAULT NULL,
    age INT DEFAULT NULL,
    weight DECIMAL(5,2) DEFAULT NULL,
    health_status ENUM('good','fair','poor') DEFAULT 'good',
    password_changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    password_history JSON DEFAULT NULL,
    verified TINYINT(1) DEFAULT 0
);


CREATE TABLE admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNIQUE DEFAULT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20) DEFAULT NULL,
    role VARCHAR(50) DEFAULT 'admin',
    permissions JSON DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP DEFAULT NULL,
    two_factor_enabled TINYINT(1) DEFAULT 0,
    login_attempts INT DEFAULT 0,
    account_locked TINYINT(1) DEFAULT 0,
    last_password_change TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    password_expiry DATE DEFAULT (CURDATE() + INTERVAL 90 DAY)
);

CREATE TABLE Donations (
    donation_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    donation_date DATE NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    quantity INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    location_id INT DEFAULT NULL,
    blood_bank_id INT DEFAULT NULL,

    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
    FOREIGN KEY (blood_bank_id) REFERENCES BloodBanks(id) ON DELETE SET NULL
    );

CREATE TABLE Appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    donor_name VARCHAR(100) DEFAULT NULL,
    blood_type VARCHAR(5) DEFAULT NULL, -- Or consider ENUM for stricter validation
    blood_bank_id INT DEFAULT NULL,
    location_name VARCHAR(100) DEFAULT NULL,
    notes TEXT DEFAULT NULL,
    appointment_date DATETIME NOT NULL,
    status ENUM('scheduled', 'completed', 'canceled') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    appointment_date_date DATE GENERATED ALWAYS AS (DATE(appointment_date)) STORED,

    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
    FOREIGN KEY (blood_bank_id) REFERENCES BloodBanks(id) ON DELETE SET NULL
    );

CREATE TABLE DonationRequests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    request_date DATE NOT NULL,
    status ENUM('pending', 'fulfilled', 'canceled') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    quantity INT NOT NULL,
    is_urgent TINYINT(1) NOT NULL DEFAULT 0,
    notification_status ENUM('not_sent', 'sent', 'failed') DEFAULT 'not_sent',
    hospital_name VARCHAR(255) DEFAULT NULL,
    hospital_id INT DEFAULT NULL,

    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE SET NULL,
    FOREIGN KEY (hospital_id) REFERENCES Hospitals(hospital_id) ON DELETE SET NULL
);

CREATE TABLE Hospitals (
    hospital_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(255) NOT NULL,
    contact_info VARCHAR(100) DEFAULT 'Not provided',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    address TEXT NOT NULL,
    latitude DECIMAL(10,6) NOT NULL,
    longitude DECIMAL(10,6) NOT NULL,
    hours VARCHAR(255) NOT NULL
);

CREATE TABLE hospitalaccounts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    hospital_id INT DEFAULT NULL,
    email VARCHAR(255) UNIQUE DEFAULT NULL,
    password_hash VARCHAR(255) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (hospital_id) REFERENCES Hospitals(hospital_id) ON DELETE CASCADE
);

CREATE TABLE Notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    message TEXT NOT NULL,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE
);

CREATE TABLE Inventory (
    inventory_id INT AUTO_INCREMENT PRIMARY KEY,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    expiration_date DATE DEFAULT NULL,
    date_added DATE DEFAULT NULL,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE DonorEligibility (
    eligibility_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    check_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_eligible TINYINT(1) NOT NULL,
    reason TEXT DEFAULT NULL,
    criteria_met JSON DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id)
);


CREATE TABLE user_diseases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    disease VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE
);

CREATE TABLE user_medications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    medication VARCHAR(100) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(id) ON DELETE CASCADE
);

CREATE TABLE blood_banks (
    blood_bank_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(255) NOT NULL,
    address TEXT DEFAULT NULL,
    contact_info VARCHAR(100) DEFAULT NULL,
    operating_hours VARCHAR(255) DEFAULT NULL,
    latitude DECIMAL(10,6) DEFAULT NULL,
    longitude DECIMAL(10,6) DEFAULT NULL
);


