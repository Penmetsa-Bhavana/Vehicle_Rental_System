-- MySQL 8.0; fresh schema. Exported auto-increment counters removed.
CREATE SCHEMA vehicle_rental_db;
USE vehicle_rental_db;

CREATE TABLE `customers` (
   `customer_id` int NOT NULL AUTO_INCREMENT,
   `full_name` varchar(100) NOT NULL,
   `email` varchar(120) NOT NULL,
   `phone` varchar(20) NOT NULL,
   `driving_license_no` varchar(40) NOT NULL,
   `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
   PRIMARY KEY (`customer_id`),
   UNIQUE KEY `email` (`email`),
   UNIQUE KEY `phone` (`phone`),
   UNIQUE KEY `driving_license_no` (`driving_license_no`)
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `vehicles` (
   `vehicle_id` int NOT NULL AUTO_INCREMENT,
   `registration_no` varchar(20) NOT NULL,
   `make` varchar(50) NOT NULL,
   `model` varchar(50) NOT NULL,
   `category` varchar(30) NOT NULL,
   `daily_rate` decimal(10,2) NOT NULL,
   `status` enum('AVAILABLE','RESERVED','RENTED','MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE',
   PRIMARY KEY (`vehicle_id`),
   UNIQUE KEY `registration_no` (`registration_no`),
   CONSTRAINT `vehicles_chk_1` CHECK ((`daily_rate` > 0))
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Reconstructed from the truncated export and report section 3.
-- Verify data types, defaults and constraints with SHOW CREATE TABLE bookings.
CREATE TABLE bookings (
    booking_id INT NOT NULL AUTO_INCREMENT,
    customer_id INT NOT NULL,
    vehicle_id INT NOT NULL,
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    daily_rate DECIMAL(10,2) NOT NULL,
    estimated_amount DECIMAL(12,2) NOT NULL,
    status ENUM('PENDING','CONFIRMED','CANCELLED','COMPLETED') NOT NULL DEFAULT 'PENDING',
    PRIMARY KEY (booking_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (vehicle_id) REFERENCES vehicles(vehicle_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `payments` (
   `payment_id` int NOT NULL AUTO_INCREMENT,
   `booking_id` int NOT NULL,
   `amount` decimal(12,2) NOT NULL,
   `payment_date` datetime DEFAULT CURRENT_TIMESTAMP,
   `payment_method` enum('CASH','CARD','UPI','BANK_TRANSFER') NOT NULL,
   `payment_status` enum('SUCCESS','FAILED','REFUNDED') DEFAULT 'SUCCESS',
   PRIMARY KEY (`payment_id`),
   KEY `fk_payment_booking` (`booking_id`),
   CONSTRAINT `fk_payment_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`booking_id`),
   CONSTRAINT `chk_payment_amount` CHECK ((`amount` > 0))
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `rentals` (
   `rental_id` int NOT NULL AUTO_INCREMENT,
   `booking_id` int NOT NULL,
   `actual_pickup` datetime NOT NULL,
   `actual_return` datetime DEFAULT NULL,
   `late_fee` decimal(10,2) NOT NULL DEFAULT '0.00',
   `rental_status` enum('ACTIVE','RETURNED') NOT NULL DEFAULT 'ACTIVE',
   PRIMARY KEY (`rental_id`),
   UNIQUE KEY `booking_id` (`booking_id`),
   CONSTRAINT `fk_rental_booking` FOREIGN KEY (`booking_id`) REFERENCES `bookings` (`booking_id`),
   CONSTRAINT `chk_late_fee` CHECK ((`late_fee` >= 0)),
   CONSTRAINT `chk_return_after_pickup` CHECK (((`actual_return` is null) or (`actual_return` >= `actual_pickup`)))
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `maintenance` (
   `maintenance_id` int NOT NULL AUTO_INCREMENT,
   `vehicle_id` int NOT NULL,
   `start_date` date NOT NULL,
   `end_date` date DEFAULT NULL,
   `description` varchar(255) NOT NULL,
   `cost` decimal(10,2) NOT NULL DEFAULT '0.00',
   `maintenance_status` enum('SCHEDULED','IN_PROGRESS','COMPLETED') NOT NULL DEFAULT 'SCHEDULED',
   PRIMARY KEY (`maintenance_id`),
   KEY `fk_maintenance_vehicle` (`vehicle_id`),
   CONSTRAINT `fk_maintenance_vehicle` FOREIGN KEY (`vehicle_id`) REFERENCES `vehicles` (`vehicle_id`),
   CONSTRAINT `chk_maintenance_cost` CHECK ((`cost` >= 0)),
   CONSTRAINT `chk_maintenance_dates` CHECK (((`end_date` is null) or (`end_date` >= `start_date`)))
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
