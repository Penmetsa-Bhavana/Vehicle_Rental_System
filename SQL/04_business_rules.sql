USE vehicle_rental_db;

-- Original report examples: run individually after adapting IDs to your database.
-- PAID changed to SUCCESS to match actual schema. Negative tests intentionally fail.
-- Report uses inclusive day pricing; notepad seed uses exclusive pricing.

-- Rule P1
-- INSERT INTO customers (full_name, email, phone, driving_license_no)
-- VALUES ('Karthik Reddy', 'karthik.reddy@example.com', '9849012345', 'TS0920210045678');

-- Rule P2
-- INSERT INTO vehicles (registration_no, make, model, category, daily_rate, status)
-- VALUES ('TS09UB4521', 'Hyundai', 'Creta SX', 'SUV', 2800.00, 'AVAILABLE');

-- Rule P3
-- SELECT vehicle_id, registration_no, make, model, category, daily_rate
-- FROM vehicles
-- WHERE status = 'AVAILABLE'
-- ORDER BY daily_rate ASC;

-- Rule P4
-- INSERT INTO bookings (customer_id, vehicle_id, start_date, end_date, daily_rate, estimated_amount, status)
-- SELECT 1, v.vehicle_id, '2026-12-10', '2026-12-13', v.daily_rate,
--        (DATEDIFF('2026-12-13', '2026-12-10') + 1) * v.daily_rate, 'PENDING'
-- FROM vehicles v WHERE v.vehicle_id = 1 AND v.status = 'AVAILABLE';

-- Rule P5
-- UPDATE bookings
-- SET status = 'CONFIRMED'
-- WHERE booking_id = 1 AND status = 'PENDING';

-- Rule P6
-- SELECT b.booking_id, c.full_name, v.registration_no,
--        (DATEDIFF(b.end_date, b.start_date) + 1) AS total_days,
--        b.daily_rate, b.estimated_amount
-- FROM bookings b
-- JOIN customers c ON b.customer_id = c.customer_id
-- JOIN vehicles v  ON b.vehicle_id  = v.vehicle_id
-- WHERE b.status = 'CONFIRMED';

-- Rule P7
-- INSERT INTO payments (booking_id, amount, payment_method, payment_status)
-- VALUES (1, 11200.00, 'UPI', 'SUCCESS');
-- 
-- SELECT b.booking_id, b.estimated_amount, COALESCE(SUM(p.amount), 0.00) AS total_paid
-- FROM bookings b
-- LEFT JOIN payments p ON b.booking_id = p.booking_id AND p.payment_status = 'SUCCESS'
-- WHERE b.booking_id = 1 GROUP BY b.booking_id, b.estimated_amount;

-- Rule P8
-- -- Trigger logic: validate_rental_booking & update_vehicle_status_on_rental
-- INSERT INTO rentals (booking_id, actual_pickup, rental_status)
-- VALUES (1, '2026-12-10 09:30:00', 'ACTIVE');

-- Rule P9
-- -- Trigger logic: calculate_late_fee & update_vehicle_status_on_return
-- UPDATE rentals
-- SET actual_return = '2026-12-15 14:00:00'
-- WHERE rental_id = 1;

-- Rule P10
-- INSERT INTO maintenance (vehicle_id, start_date, end_date, description, cost, maintenance_status)
-- VALUES (2, '2026-12-01', '2026-12-02', 'Periodic oil change and brake inspection', 4200.00, 'COMPLETED');
-- 
-- SELECT v.registration_no, COUNT(m.maintenance_id) AS services, COALESCE(SUM(m.cost), 0) AS total_cost
-- FROM vehicles v LEFT JOIN maintenance m ON v.vehicle_id = m.vehicle_id
-- GROUP BY v.vehicle_id, v.registration_no;

-- Rule N1
-- -- Expected Outcome: ERROR 1062 (23000): Duplicate entry for key 'customers.email'
-- INSERT INTO customers (full_name, email, phone, driving_license_no)
-- VALUES ('Ananya Sharma', 'karthik.reddy@example.com', '9849099999', 'TS0920220099999');

-- Rule N2
-- -- Expected Outcome: ERROR 1062 (23000): Duplicate entry for key 'vehicles.registration_no'
-- INSERT INTO vehicles (registration_no, make, model, category, daily_rate, status)
-- VALUES ('TS09UB4521', 'Maruti', 'Swift ZXI', 'Hatchback', 1600.00, 'AVAILABLE');

-- Rule N3
-- -- Expected Outcome: ERROR 45000: Booking rejected: Vehicle is already reserved for overlapping dates.
-- INSERT INTO bookings (customer_id, vehicle_id, start_date, end_date, daily_rate, estimated_amount, status)
-- VALUES (2, 1, '2026-12-11', '2026-12-14', 2800.00, 11200.00, 'CONFIRMED');

-- Rule N4
-- -- Expected Outcome: ERROR 45000: Payment rejected: Cannot record payment for a CANCELLED booking.
-- UPDATE bookings SET status = 'CANCELLED' WHERE booking_id = 3;
-- INSERT INTO payments (booking_id, amount, payment_method, payment_status)
-- VALUES (3, 5000.00, 'CARD', 'SUCCESS');

-- Rule N5
-- -- Expected Outcome: ERROR 45000: Rental rejected: Booking must be CONFIRMED before vehicle pickup.
-- INSERT INTO rentals (booking_id, actual_pickup, rental_status)
-- VALUES (2, '2026-12-18 10:00:00', 'ACTIVE');

-- Additional original notepad operations (historical IDs; review before running).
-- UPDATE bookings
-- SET status = 'CONFIRMED'
-- WHERE booking_id = 3
-- AND status = 'PENDING';

-- UPDATE rentals
-- SET actual_return = '2026-12-19 10:00:00',
--     rental_status = 'RETURNED'
-- WHERE rental_id = 4;

-- INSERT INTO customers
-- (full_name, email, phone, driving_license_no)
-- VALUES
-- ('Test Customer', 'aarav@gmail.com', '9000000099', 'DL-TS-9999');

-- INSERT INTO vehicles
-- (registration_no, make, model, category, daily_rate, status)
-- VALUES
-- ('TS09AB1234', 'Tata', 'Altroz', 'Hatchback', 1600, 'AVAILABLE');

-- INSERT INTO bookings
-- (customer_id, vehicle_id, start_date, end_date,
--  daily_rate, estimated_amount, status)
-- VALUES
-- (1, 12, '2026-12-06', '2026-12-08',
--  1900, 3800, 'CONFIRMED');

-- INSERT INTO payments
-- (booking_id, amount, payment_method, payment_status)
-- VALUES
-- (5, 3500, 'UPI', 'SUCCESS');

-- INSERT INTO bookings
-- (customer_id, vehicle_id, start_date, end_date,
--  daily_rate, estimated_amount, status)
-- VALUES
-- (12, 1, '2026-12-30', '2027-01-01',
--  1700, 3400, 'PENDING');

-- INSERT INTO rentals
-- (booking_id, actual_pickup, actual_return, late_fee, rental_status)
-- VALUES
-- (14, '2026-12-30 09:00:00', NULL, 0, 'ACTIVE');

-- DELETE FROM bookings
-- WHERE booking_id = 14;
