USE vehicle_rental_db;

-- Reporting views from report; SUCCESS aligned with exported schema.
CREATE OR REPLACE VIEW available_vehicles AS
SELECT vehicle_id, registration_no, make, model, category, daily_rate
FROM vehicles WHERE status = 'AVAILABLE';

CREATE OR REPLACE VIEW customer_booking_summary AS
SELECT b.booking_id, c.full_name, v.registration_no, b.start_date, b.end_date, b.estimated_amount, b.status
FROM bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN vehicles v  ON b.vehicle_id  = v.vehicle_id;

CREATE OR REPLACE VIEW payment_summary AS
SELECT b.booking_id, c.full_name, b.estimated_amount, COALESCE(r.late_fee, 0.00) AS late_fee,
       COALESCE(SUM(p.amount), 0.00) AS total_paid
FROM bookings b
JOIN customers c   ON b.customer_id = c.customer_id
LEFT JOIN rentals r  ON b.booking_id = r.booking_id
LEFT JOIN payments p ON b.booking_id = p.booking_id AND p.payment_status = 'SUCCESS'
GROUP BY b.booking_id, c.full_name, b.estimated_amount, r.late_fee;

-- Original notepad queries (historical IDs may return no rows).
SELECT * FROM customers
ORDER BY customer_id;

SELECT customer_id, full_name, email
FROM customers
ORDER BY customer_id;

SELECT * FROM vehicles
ORDER BY vehicle_id;

SELECT vehicle_id, registration_no, make, model, status
FROM vehicles
ORDER BY vehicle_id;

SELECT * FROM bookings
ORDER BY booking_id;

SELECT * FROM payments
ORDER BY payment_id;

SELECT * FROM rentals
ORDER BY rental_id;

-- SELECT vehicle_id, brand, model, vehicle_status
-- FROM vehicles
-- ORDER BY vehicle_id;

DESCRIBE vehicles;

SELECT vehicle_id, make, model, status
FROM vehicles
ORDER BY vehicle_id;

SELECT * FROM maintenance
ORDER BY maintenance_id;

SELECT
    (SELECT COUNT(*) FROM customers) AS customers,
    (SELECT COUNT(*) FROM vehicles) AS vehicles,
    (SELECT COUNT(*) FROM bookings) AS bookings,
    (SELECT COUNT(*) FROM payments) AS payments,
    (SELECT COUNT(*) FROM rentals) AS rentals,
    (SELECT COUNT(*) FROM maintenance) AS maintenance;

SELECT * FROM customers
WHERE email = 'pooja.nair@gmail.com';

SELECT * FROM vehicles
WHERE registration_no = 'TS17UV1234';

SELECT vehicle_id, registration_no, make, model, daily_rate, status
FROM vehicles
WHERE status = 'AVAILABLE';

SELECT customer_id, full_name
FROM customers
WHERE email = 'pooja.nair@gmail.com';

SELECT vehicle_id, make, model
FROM vehicles
WHERE registration_no = 'TS17UV1234';

DESCRIBE bookings;

SELECT *
FROM bookings
WHERE customer_id = 12
ORDER BY booking_id DESC
LIMIT 1;

SELECT booking_id, customer_id, vehicle_id, status
FROM bookings
WHERE booking_id = 3;

SELECT
    booking_id,
    start_date,
    end_date,
    daily_rate,
    estimated_amount,
    DATEDIFF(end_date, start_date) * daily_rate AS calculated_amount
FROM bookings
WHERE booking_id IN (8, 9, 10, 11, 12, 13);

SELECT *
FROM payments
WHERE booking_id = 13;

SELECT
    r.rental_id,
    r.booking_id,
    r.rental_status,
    v.make,
    v.model,
    v.status AS vehicle_status
FROM rentals r
JOIN bookings b ON r.booking_id = b.booking_id
JOIN vehicles v ON b.vehicle_id = v.vehicle_id
WHERE r.booking_id = 13;

SELECT rental_id, booking_id, actual_pickup,
       actual_return, late_fee, rental_status
FROM rentals
WHERE rental_id = 4;

SELECT
    r.rental_id,
    r.actual_return,
    r.late_fee,
    r.rental_status,
    v.status AS vehicle_status
FROM rentals r
JOIN bookings b ON r.booking_id = b.booking_id
JOIN vehicles v ON b.vehicle_id = v.vehicle_id
WHERE r.rental_id = 4;

SELECT *
FROM maintenance
WHERE vehicle_id = 12
ORDER BY maintenance_id DESC
LIMIT 1;

SELECT booking_id, customer_id, vehicle_id, status
FROM bookings
WHERE status = 'PENDING';

SELECT booking_id, customer_id, vehicle_id, status
FROM bookings
WHERE customer_id = 12
AND status = 'PENDING';

SELECT *
FROM bookings
WHERE booking_id = 14;

-- Procedure examples
CALL GetCustomerBookings(1);
CALL GetBookingPaymentTotal(1);
CALL CountBookingsByStatus('CONFIRMED');

SELECT * FROM available_vehicles;
SELECT * FROM customer_booking_summary;
SELECT * FROM payment_summary;
