CREATE TABLE rooms (
    room_id INT PRIMARY KEY,
    room_type VARCHAR(50),
    rate_per_night DECIMAL(10,2),
    is_available BOOLEAN DEFAULT TRUE
);

CREATE TABLE maintenance (
    maintenance_id INT PRIMARY KEY AUTO_INCREMENT,
    room_id INT,
    maintenance_date DATE,
    reason TEXT,
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    phone VARCHAR(15),
    email VARCHAR(100)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    room_id INT,
    checkin_date DATE,
    checkout_date DATE,
    total_cost DECIMAL(10,2),
    booking_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);
CREATE VIEW view_available_rooms AS
SELECT 
    room_id, room_type, rate_per_night
FROM 
    rooms
WHERE 
    is_available = TRUE;
DELIMITER $$

CREATE FUNCTION calculate_stay_cost(room INT, duration INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE rate DECIMAL(10,2);
    SELECT rate_per_night INTO rate FROM rooms WHERE room_id = room;
    RETURN rate * duration;
END $$

DELIMITER ;
DELIMITER $$

CREATE PROCEDURE book_room(
    IN p_customer_id INT,
    IN p_room_id INT,
    IN p_checkin DATE,
    IN p_checkout DATE
)
BEGIN
    DECLARE duration INT;
    DECLARE total DECIMAL(10,2);

    START TRANSACTION;

    SET duration = DATEDIFF(p_checkout, p_checkin);
    SET total = calculate_stay_cost(p_room_id, duration);

    INSERT INTO bookings (customer_id, room_id, checkin_date, checkout_date, total_cost)
    VALUES (p_customer_id, p_room_id, p_checkin, p_checkout, total);

    UPDATE rooms SET is_available = FALSE WHERE room_id = p_room_id;

    COMMIT;
END $$

DELIMITER ;
DELIMITER $$

CREATE TRIGGER after_booking
AFTER INSERT ON bookings
FOR EACH ROW
BEGIN
    UPDATE rooms SET is_available = FALSE WHERE room_id = NEW.room_id;
END $$

DELIMITER ;
CREATE VIEW view_receptionist_bookings AS
SELECT 
    b.booking_id, c.name AS customer_name, r.room_type,
    b.checkin_date, b.checkout_date
FROM 
    bookings b
JOIN customers c ON b.customer_id = c.customer_id
JOIN rooms r ON b.room_id = r.room_id;
