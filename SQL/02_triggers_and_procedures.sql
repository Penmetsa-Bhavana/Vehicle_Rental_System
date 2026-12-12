USE vehicle_rental_db;

-- Report provides six trigger and three procedure definitions, not seven and four.
-- SUCCESS replaces PAID in reporting logic to match the exported payments enum.

DELIMITER $$

CREATE TRIGGER prevent_overlapping_bookings
BEFORE INSERT ON bookings FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM bookings
        WHERE vehicle_id = NEW.vehicle_id AND status IN ('PENDING', 'CONFIRMED')
          AND NEW.start_date <= end_date AND NEW.end_date >= start_date
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking rejected: Vehicle is already reserved for overlapping dates.';
    END IF;
END$$

CREATE TRIGGER prevent_cancelled_booking_payment
BEFORE INSERT ON payments FOR EACH ROW
BEGIN
    IF (SELECT status FROM bookings WHERE booking_id = NEW.booking_id) = 'CANCELLED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment rejected: Cannot record payment for a CANCELLED booking.';
    END IF;
END$$

CREATE TRIGGER validate_rental_booking
BEFORE INSERT ON rentals FOR EACH ROW
BEGIN
    IF (SELECT status FROM bookings WHERE booking_id = NEW.booking_id) <> 'CONFIRMED' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rental rejected: Booking must be CONFIRMED before vehicle pickup.';
    END IF;
END$$

CREATE TRIGGER update_vehicle_status_on_rental
AFTER INSERT ON rentals FOR EACH ROW
BEGIN
    UPDATE vehicles v JOIN bookings b ON v.vehicle_id = b.vehicle_id
    SET v.status = 'RENTED' WHERE b.booking_id = NEW.booking_id;
END$$

CREATE TRIGGER calculate_late_fee
BEFORE UPDATE ON rentals FOR EACH ROW
BEGIN
    DECLARE v_end DATE; DECLARE v_rate DECIMAL(10,2); DECLARE v_days INT;
    IF NEW.actual_return IS NOT NULL AND OLD.actual_return IS NULL THEN
        SELECT end_date, daily_rate INTO v_end, v_rate FROM bookings WHERE booking_id = NEW.booking_id;
        SET v_days = DATEDIFF(DATE(NEW.actual_return), v_end);
        SET NEW.late_fee = IF(v_days > 0, v_days * (v_rate * 1.50), 0.00);
        SET NEW.rental_status = 'RETURNED';
    END IF;
END$$

CREATE TRIGGER update_vehicle_status_on_return
AFTER UPDATE ON rentals FOR EACH ROW
BEGIN
    IF NEW.rental_status = 'RETURNED' AND OLD.rental_status <> 'RETURNED' THEN
        UPDATE vehicles v JOIN bookings b ON v.vehicle_id = b.vehicle_id
        SET v.status = 'AVAILABLE' WHERE b.booking_id = NEW.booking_id;
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE GetCustomerBookings(IN p_customer_id INT)
BEGIN
    SELECT b.booking_id, v.registration_no, v.make, v.model, b.start_date, b.end_date, b.estimated_amount, b.status
    FROM bookings b JOIN vehicles v ON b.vehicle_id = v.vehicle_id
    WHERE b.customer_id = p_customer_id ORDER BY b.start_date DESC;
END$$

CREATE PROCEDURE GetBookingPaymentTotal(IN p_booking_id INT)
BEGIN
    SELECT b.booking_id, b.estimated_amount, COALESCE(SUM(p.amount), 0.00) AS total_paid
    FROM bookings b LEFT JOIN payments p ON b.booking_id = p.booking_id AND p.payment_status = 'SUCCESS'
    WHERE b.booking_id = p_booking_id GROUP BY b.booking_id, b.estimated_amount;
END$$

CREATE PROCEDURE CountBookingsByStatus(IN p_status VARCHAR(20))
BEGIN
    SELECT p_status AS booking_status, COUNT(*) AS total_bookings
    FROM bookings WHERE status = p_status;
END$$

DELIMITER ;
