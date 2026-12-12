USE vehicle_rental_db;

-- Fresh database seed. Explicit IDs preserve source booking relationships.
-- Source seed amounts use exclusive DATEDIFF; retained unchanged.

INSERT INTO customers
(customer_id, full_name, email, phone, driving_license_no)
VALUES
(7, 'Vikram Reddy', 'vikram@gmail.com', '9000000006', 'DL-TS-1006'),
(8, 'Ananya Mehta', 'ananya@gmail.com', '9000000007', 'DL-TS-1007'),
(9, 'Arjun Rao', 'arjun@gmail.com', '9000000008', 'DL-TS-1008'),
(10, 'Meera Sharma', 'meera@gmail.com', '9000000009', 'DL-TS-1009'),
(11, 'Rohit Kumar', 'rohit@gmail.com', '9000000010', 'DL-TS-1010');

INSERT INTO vehicles
(vehicle_id, registration_no, make, model, category, daily_rate, status)
VALUES
(7, 'TS12KL1234', 'Kia', 'Seltos', 'SUV', 2600, 'AVAILABLE'),
(8, 'TS13MN5678', 'Mahindra', 'Thar', 'SUV', 3200, 'AVAILABLE'),
(9, 'TS14OP9012', 'Hyundai', 'i20', 'Hatchback', 1500, 'AVAILABLE'),
(10, 'TS15QR3456', 'Honda', 'Amaze', 'Sedan', 1800, 'AVAILABLE'),
(11, 'TS16ST7890', 'MG', 'Hector', 'SUV', 3000, 'AVAILABLE');

INSERT INTO bookings
(booking_id, customer_id, vehicle_id, start_date, end_date,
 daily_rate, estimated_amount, status)
VALUES
(8, 7, 7, '2026-12-15', '2026-12-17', 2600, 5200, 'CONFIRMED'),
(9, 8, 8, '2026-12-18', '2026-12-20', 3200, 6400, 'CONFIRMED'),
(10, 9, 9, '2026-12-21', '2026-12-23', 1500, 3000, 'CONFIRMED'),
(11, 10, 10, '2026-12-24', '2026-12-26', 1800, 3600, 'CONFIRMED'),
(12, 11, 11, '2026-12-27', '2026-12-29', 3000, 6000, 'CONFIRMED');

INSERT INTO payments
(payment_id, booking_id, amount, payment_method, payment_status)
VALUES
(1, 8, 5200, 'UPI', 'SUCCESS'),
(2, 9, 6400, 'CARD', 'SUCCESS'),
(3, 10, 3000, 'CASH', 'SUCCESS'),
(4, 11, 3600, 'BANK_TRANSFER', 'SUCCESS'),
(5, 12, 6000, 'UPI', 'SUCCESS');

INSERT INTO rentals
(rental_id, booking_id, actual_pickup, actual_return, late_fee, rental_status)
VALUES
(1, 8, '2026-12-15 09:00:00', NULL, 0, 'ACTIVE'),
(2, 9, '2026-12-18 10:00:00', NULL, 0, 'ACTIVE'),
(3, 10, '2026-12-21 09:30:00', NULL, 0, 'ACTIVE'),
(4, 11, '2026-12-24 10:00:00', NULL, 0, 'ACTIVE'),
(5, 12, '2026-12-27 09:00:00', NULL, 0, 'ACTIVE');

INSERT INTO customers
(customer_id, full_name, email, phone, driving_license_no)
VALUES
(12, 'Pooja Nair', 'pooja.nair@gmail.com', '9000000011', 'DL-TS-1011');

INSERT INTO vehicles
(vehicle_id, registration_no, make, model, category, daily_rate, status)
VALUES
(12, 'TS17UV1234', 'Maruti Suzuki', 'Baleno', 'Hatchback', 1900, 'AVAILABLE');

INSERT INTO bookings
(booking_id, customer_id, vehicle_id, start_date, end_date,
 daily_rate, estimated_amount, status)
VALUES
(13, 12, 12, '2026-12-05', '2026-12-07',
 1900, 3800, 'CONFIRMED');

INSERT INTO payments
(booking_id, amount, payment_method, payment_status)
VALUES
(13, 3800, 'UPI', 'SUCCESS');

INSERT INTO rentals
(booking_id, actual_pickup, actual_return, late_fee, rental_status)
VALUES
(13, '2026-12-05 09:00:00', NULL, 0, 'ACTIVE');

INSERT INTO maintenance
(vehicle_id, start_date, end_date, description, cost, maintenance_status)
VALUES
(12, '2026-11-28', '2026-11-29',
 'Routine engine inspection', 1800, 'COMPLETED');
